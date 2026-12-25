//! AVX2 batch kernels. Each lane does the operations of the scalar code in the same order:
//! no fused multiply-add and no reordered sum. Input checks stay scalar; an invalid lane
//! takes its error from the scalar function. The rest of a chunk uses the scalar function.
use crate::error::{check_finite, check_in, check_positive, finite};
use crate::naca4::check_mp;
use crate::{Error, Float, TrailingEdge, elliptic_wing, naca4_camber, naca4_thickness};
use core::arch::x86_64::{
    __m256, __m256d, _CMP_LT_OQ, _mm256_add_pd, _mm256_add_ps, _mm256_blendv_pd, _mm256_blendv_ps,
    _mm256_cmp_pd, _mm256_cmp_ps, _mm256_div_pd, _mm256_div_ps, _mm256_loadu_pd, _mm256_loadu_ps,
    _mm256_mul_pd, _mm256_mul_ps, _mm256_set1_pd, _mm256_set1_ps, _mm256_sqrt_pd, _mm256_storeu_pd,
    _mm256_storeu_ps, _mm256_sub_pd, _mm256_sub_ps,
};
use core::mem::size_of;
use core::sync::atomic::{AtomicBool, Ordering as O};
static FORCE_SCALAR: AtomicBool = AtomicBool::new(false);

/// Forces the scalar kernel (`true`) or lets the processor check choose (`false`).
/// # Usage
/// This is a test hook. It does not change any result bit.
/// # Examples
/// ```
/// # #[cfg(all(feature = "simd", target_arch = "x86_64"))]
/// ricemath_aero_basic::batch::force_scalar_kernel(true);
/// # #[cfg(all(feature = "simd", target_arch = "x86_64"))]
/// assert_eq!(ricemath_aero_basic::batch_kernel(), "scalar");
/// ```
/// # See also
/// [`crate::batch_kernel`].
///
/// # References
///
/// Method: `docs/methods/batch.md#force_scalar_kernel`.
///
/// Complete: the method page gives the definition.
pub fn force_scalar_kernel(on: bool) {
    FORCE_SCALAR.store(on, O::Relaxed);
}

/// Whether the AVX2 kernels are in use.
pub(crate) fn active() -> bool {
    #[cfg(feature = "std")]
    let found = is_x86_feature_detected!("avx2");
    #[cfg(not(feature = "std"))]
    let found = false;
    found && !FORCE_SCALAR.load(O::Relaxed)
}

/// Reinterprets a slice as the same type under another name.
/// Callers pass `T` and `U` that are the same type: `Float` has only `f32` and `f64`.
fn same<T, U>(s: &[T]) -> &[U] {
    // SAFETY: T and U are the same type (see above), so layout, length and validity match.
    unsafe { core::slice::from_raw_parts(s.as_ptr().cast::<U>(), s.len()) }
}

fn same_mut<T, U>(s: &mut [T]) -> &mut [U] {
    // SAFETY: T and U are the same type, so layout, length and validity match.
    unsafe { core::slice::from_raw_parts_mut(s.as_mut_ptr().cast::<U>(), s.len()) }
}

macro_rules! lanes {
    ($m:ident, $ty:ty, $n:literal, $v:ty, $ld:ident, $st:ident, $set:ident, $add:ident,
     $sub:ident, $mul:ident, $div:ident, $cmp:ident, $blend:ident) => {
        mod $m {
            use super::*;

            fn ld(a: &[$ty; $n]) -> $v {
                // SAFETY: the array has exactly the lanes that an unaligned load reads.
                unsafe { $ld(a.as_ptr()) }
            }

            fn st(a: &mut [$ty; $n], v: $v) {
                // SAFETY: the array has exactly the lanes that an unaligned store writes.
                unsafe { $st(a.as_mut_ptr(), v) }
            }

            #[target_feature(enable = "avx2")]
            fn wing_math(ar: &[$ty; $n], a0: &[$ty; $n], al: &[$ty; $n]) -> [[$ty; $n]; 2] {
                let (ar, a0, al) = (ld(ar), ld(a0), ld(al));
                let pa = $mul($set(<$ty as Float>::PI), ar);
                let cl = $div($mul(a0, al), $add($set(1.0), $div(a0, pa)));
                let cd = $div($mul(cl, cl), pa);
                let mut out = [[0.0; $n]; 2];
                let [o0, o1] = &mut out;
                st(o0, cl);
                st(o1, cd);
                out
            }

            #[target_feature(enable = "avx2")]
            fn camber_math(m: &[$ty; $n], p: &[$ty; $n], x: &[$ty; $n]) -> [[$ty; $n]; 2] {
                let (m, p, x) = (ld(m), ld(p), ld(x));
                let one = $set(1.0);
                let lo_c = $div(m, $mul(p, p));
                let lo_y = $mul(lo_c, $mul(x, $sub($add(p, p), x)));
                let q = $sub(one, p);
                let hi_c = $div(m, $mul(q, q));
                let hi_y = $mul(hi_c, $mul($sub(one, x), $add(q, $sub(x, p))));
                let below = $cmp::<_CMP_LT_OQ>(x, p);
                let c = $blend(hi_c, lo_c, below);
                let slope = $mul($add(c, c), $sub(p, x));
                let mut out = [[0.0; $n]; 2];
                let [o0, o1] = &mut out;
                st(o0, $blend(hi_y, lo_y, below));
                st(o1, slope);
                out
            }

            pub(super) fn wing(
                ar: &[$ty],
                a0: &[$ty],
                al: &[$ty],
                out: &mut [Result<[$ty; 2], Error>],
            ) {
                let head = out.len() / $n * $n;
                let (o, o_tail) = out.split_at_mut(head);
                let (ar, ar_tail) = ar.split_at(head);
                let (a0, a0_tail) = a0.split_at(head);
                let (al, al_tail) = al.split_at(head);
                let chunks = o
                    .chunks_exact_mut($n)
                    .zip(ar.chunks_exact($n))
                    .zip(a0.chunks_exact($n))
                    .zip(al.chunks_exact($n));
                for (((o, ar), a0), al) in chunks {
                    let (Ok(ar), Ok(a0), Ok(al)) = (
                        <&[$ty; $n]>::try_from(ar),
                        <&[$ty; $n]>::try_from(a0),
                        <&[$ty; $n]>::try_from(al),
                    ) else {
                        continue;
                    };
                    // SAFETY: the caller found AVX2 with `active` before this call.
                    let [cl, cd] = unsafe { wing_math(ar, a0, al) };
                    let lanes = o.iter_mut().zip(cl.into_iter().zip(cd));
                    for (k, (slot, (cl, cd))) in lanes.enumerate() {
                        let at = |v: &[$ty; $n]| v.get(k).copied().unwrap_or(<$ty>::NAN);
                        let ok = check_positive("aspect_ratio", at(ar)).is_ok()
                            && check_positive("a0", at(a0)).is_ok()
                            && check_finite("alpha", at(al)).is_ok();
                        *slot = if ok {
                            finite(cl).and_then(|cl| Ok([cl, finite(cd)?]))
                        } else {
                            elliptic_wing(at(ar), at(a0), at(al))
                        };
                    }
                }
                let tail = o_tail
                    .iter_mut()
                    .zip(ar_tail.iter().zip(a0_tail).zip(al_tail));
                for (slot, ((&ar, &a0), &al)) in tail {
                    *slot = elliptic_wing(ar, a0, al);
                }
            }

            pub(super) fn camber(
                m: &[$ty],
                p: &[$ty],
                x: &[$ty],
                out: &mut [Result<[$ty; 2], Error>],
            ) {
                let head = out.len() / $n * $n;
                let (o, o_tail) = out.split_at_mut(head);
                let (m, m_tail) = m.split_at(head);
                let (p, p_tail) = p.split_at(head);
                let (x, x_tail) = x.split_at(head);
                let chunks = o
                    .chunks_exact_mut($n)
                    .zip(m.chunks_exact($n))
                    .zip(p.chunks_exact($n))
                    .zip(x.chunks_exact($n));
                for (((o, m), p), x) in chunks {
                    let (Ok(m), Ok(p), Ok(x)) = (
                        <&[$ty; $n]>::try_from(m),
                        <&[$ty; $n]>::try_from(p),
                        <&[$ty; $n]>::try_from(x),
                    ) else {
                        continue;
                    };
                    // SAFETY: the caller found AVX2 with `active` before this call.
                    let [yc, sl] = unsafe { camber_math(m, p, x) };
                    let lanes = o.iter_mut().zip(yc.into_iter().zip(sl));
                    for (k, (slot, (yc, sl))) in lanes.enumerate() {
                        let at = |v: &[$ty; $n]| v.get(k).copied().unwrap_or(<$ty>::NAN);
                        let (m, p, x) = (at(m), at(p), at(x));
                        let ok = check_mp(m, p).is_ok() && check_in("x", x, 0.0, 1.0).is_ok();
                        *slot = if !ok || m <= 0.0 {
                            naca4_camber(m, p, x)
                        } else {
                            finite(yc).and_then(|yc| Ok([yc, finite(sl)?]))
                        };
                    }
                }
                let tail = o_tail.iter_mut().zip(m_tail.iter().zip(p_tail).zip(x_tail));
                for (slot, ((&m, &p), &x)) in tail {
                    *slot = naca4_camber(m, p, x);
                }
            }
        }
    };
}

lanes!(
    l64,
    f64,
    4,
    __m256d,
    _mm256_loadu_pd,
    _mm256_storeu_pd,
    _mm256_set1_pd,
    _mm256_add_pd,
    _mm256_sub_pd,
    _mm256_mul_pd,
    _mm256_div_pd,
    _mm256_cmp_pd,
    _mm256_blendv_pd
);
lanes!(
    l32,
    f32,
    8,
    __m256,
    _mm256_loadu_ps,
    _mm256_storeu_ps,
    _mm256_set1_ps,
    _mm256_add_ps,
    _mm256_sub_ps,
    _mm256_mul_ps,
    _mm256_div_ps,
    _mm256_cmp_ps,
    _mm256_blendv_ps
);

/// The half thickness of 4 lanes in `f64`, as the scalar code (`T` values are widened first).
#[target_feature(enable = "avx2")]
fn thickness_math(t: &[f64; 4], x: &[f64; 4], a4: f64) -> [f64; 4] {
    // SAFETY: the array has exactly the 4 lanes that an unaligned load reads.
    let t = unsafe { _mm256_loadu_pd(t.as_ptr()) };
    // SAFETY: the array has exactly the 4 lanes that an unaligned load reads.
    let x = unsafe { _mm256_loadu_pd(x.as_ptr()) };
    let c = |v: f64| _mm256_set1_pd(v);
    let mut r = _mm256_add_pd(c(0.2843), _mm256_mul_pd(x, c(a4)));
    r = _mm256_add_pd(c(-0.3516), _mm256_mul_pd(x, r));
    r = _mm256_add_pd(c(-0.1260), _mm256_mul_pd(x, r));
    r = _mm256_add_pd(
        _mm256_mul_pd(c(0.2969), _mm256_sqrt_pd(x)),
        _mm256_mul_pd(x, r),
    );
    let y = _mm256_mul_pd(_mm256_mul_pd(c(5.0), t), r);
    let mut out = [0.0; 4];
    // SAFETY: the array has exactly the 4 lanes that an unaligned store writes.
    unsafe { _mm256_storeu_pd(out.as_mut_ptr(), y) };
    out
}

fn thickness<T: Float>(t: &[T], x: &[T], te: TrailingEdge, out: &mut [Result<T, Error>]) {
    let a4 = match te {
        TrailingEdge::Open => -0.1015,
        TrailingEdge::Closed => -0.1036,
    };
    let head = out.len() / 4 * 4;
    let (o, o_tail) = out.split_at_mut(head);
    let (t, t_tail) = t.split_at(head);
    let (x, x_tail) = x.split_at(head);
    let chunks = o
        .chunks_exact_mut(4)
        .zip(t.chunks_exact(4))
        .zip(x.chunks_exact(4));
    for ((o, t), x) in chunks {
        let wide = |s: &[T]| <[T; 4]>::try_from(s).map(|a| a.map(Float::to_f64));
        let (Ok(tw), Ok(xw)) = (wide(t), wide(x)) else {
            continue;
        };
        // SAFETY: the caller found AVX2 with `active` before this call.
        let y = unsafe { thickness_math(&tw, &xw, a4) };
        for (k, (slot, y)) in o.iter_mut().zip(y).enumerate() {
            let at = |v: &[T]| v.get(k).copied().unwrap_or(T::NAN);
            let (t, x) = (at(t), at(x));
            let ok = check_positive("t", t).is_ok()
                && t <= T::ONE
                && check_in("x", x, T::ZERO, T::ONE).is_ok();
            *slot = if ok {
                Ok(T::from_f64(y))
            } else {
                naca4_thickness(t, x, te)
            };
        }
    }
    for (slot, (&t, &x)) in o_tail.iter_mut().zip(t_tail.iter().zip(x_tail)) {
        *slot = naca4_thickness(t, x, te);
    }
}

/// Runs the AVX2 thickness kernel. Gives `false` when the scalar kernel must run.
pub(crate) fn naca4_thickness_batch<T: Float>(
    t: &[T],
    x: &[T],
    te: TrailingEdge,
    out: &mut [Result<T, Error>],
) -> bool {
    active() && {
        thickness(t, x, te, out);
        true
    }
}

/// Runs the AVX2 camber kernel. Gives `false` when the scalar kernel must run.
pub(crate) fn naca4_camber_batch<T: Float>(
    m: &[T],
    p: &[T],
    x: &[T],
    out: &mut [Result<[T; 2], Error>],
) -> bool {
    active() && {
        match size_of::<T>() {
            8 => l64::camber(same(m), same(p), same(x), same_mut(out)),
            _ => l32::camber(same(m), same(p), same(x), same_mut(out)),
        }
        true
    }
}

/// Runs the AVX2 elliptic-wing kernel. Gives `false` when the scalar kernel must run.
pub(crate) fn elliptic_wing_batch<T: Float>(
    ar: &[T],
    a0: &[T],
    al: &[T],
    out: &mut [Result<[T; 2], Error>],
) -> bool {
    active() && {
        match size_of::<T>() {
            8 => l64::wing(same(ar), same(a0), same(al), same_mut(out)),
            _ => l32::wing(same(ar), same(a0), same(al), same_mut(out)),
        }
        true
    }
}
