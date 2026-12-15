//! NEON batch kernels. Each lane does the operations of the scalar code in the same order:
//! no fused multiply-add and no reordered sum. Input checks stay scalar; an invalid lane
//! takes its error from the scalar function. The rest of a chunk uses the scalar function.
use crate::error::{check_finite, check_in, check_positive, finite};
use crate::naca4::check_mp;
use crate::{Error, Float, TrailingEdge, elliptic_wing, naca4_camber, naca4_thickness};
use core::arch::aarch64::{
    float32x4_t, float64x2_t, vaddq_f32, vaddq_f64, vbslq_f32, vbslq_f64, vcltq_f32, vcltq_f64,
    vdivq_f32, vdivq_f64, vdupq_n_f32, vdupq_n_f64, vld1q_f32, vld1q_f64, vmulq_f32, vmulq_f64,
    vsqrtq_f64, vst1q_f32, vst1q_f64, vsubq_f32, vsubq_f64,
};
use core::mem::size_of;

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
     $sub:ident, $mul:ident, $div:ident, $lt:ident, $sel:ident) => {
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

            #[target_feature(enable = "neon")]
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

            #[target_feature(enable = "neon")]
            fn camber_math(m: &[$ty; $n], p: &[$ty; $n], x: &[$ty; $n]) -> [[$ty; $n]; 2] {
                let (m, p, x) = (ld(m), ld(p), ld(x));
                let one = $set(1.0);
                let lo_c = $div(m, $mul(p, p));
                let lo_y = $mul(lo_c, $mul(x, $sub($add(p, p), x)));
                let q = $sub(one, p);
                let hi_c = $div(m, $mul(q, q));
                let hi_y = $mul(hi_c, $mul($sub(one, x), $add(q, $sub(x, p))));
                let below = $lt(x, p);
                let c = $sel(below, lo_c, hi_c);
                let slope = $mul($add(c, c), $sub(p, x));
                let mut out = [[0.0; $n]; 2];
                let [o0, o1] = &mut out;
                st(o0, $sel(below, lo_y, hi_y));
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
                    // SAFETY: NEON is part of every ARM64 processor.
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
                    // SAFETY: NEON is part of every ARM64 processor.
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
    2,
    float64x2_t,
    vld1q_f64,
    vst1q_f64,
    vdupq_n_f64,
    vaddq_f64,
    vsubq_f64,
    vmulq_f64,
    vdivq_f64,
    vcltq_f64,
    vbslq_f64
);
lanes!(
    l32,
    f32,
    4,
    float32x4_t,
    vld1q_f32,
    vst1q_f32,
    vdupq_n_f32,
    vaddq_f32,
    vsubq_f32,
    vmulq_f32,
    vdivq_f32,
    vcltq_f32,
    vbslq_f32
);

/// The half thickness of 2 lanes in `f64`, as the scalar code (`T` values are widened first).
#[target_feature(enable = "neon")]
fn thickness_math(t: &[f64; 2], x: &[f64; 2], a4: f64) -> [f64; 2] {
    // SAFETY: each array has exactly the 2 lanes that an unaligned load reads.
    let (t, x) = (unsafe { vld1q_f64(t.as_ptr()) }, unsafe {
        vld1q_f64(x.as_ptr())
    });
    let c = |v: f64| vdupq_n_f64(v);
    let mut r = vaddq_f64(c(0.2843), vmulq_f64(x, c(a4)));
    r = vaddq_f64(c(-0.3516), vmulq_f64(x, r));
    r = vaddq_f64(c(-0.1260), vmulq_f64(x, r));
    r = vaddq_f64(vmulq_f64(c(0.2969), vsqrtq_f64(x)), vmulq_f64(x, r));
    let y = vmulq_f64(vmulq_f64(c(5.0), t), r);
    let mut out = [0.0; 2];
    // SAFETY: the array has exactly the 2 lanes that an unaligned store writes.
    unsafe { vst1q_f64(out.as_mut_ptr(), y) };
    out
}

fn thickness<T: Float>(t: &[T], x: &[T], te: TrailingEdge, out: &mut [Result<T, Error>]) {
    let a4 = match te {
        TrailingEdge::Open => -0.1015,
        TrailingEdge::Closed => -0.1036,
    };
    let head = out.len() / 2 * 2;
    let (o, o_tail) = out.split_at_mut(head);
    let (t, t_tail) = t.split_at(head);
    let (x, x_tail) = x.split_at(head);
    let chunks = o
        .chunks_exact_mut(2)
        .zip(t.chunks_exact(2))
        .zip(x.chunks_exact(2));
    for ((o, t), x) in chunks {
        let wide = |s: &[T]| <[T; 2]>::try_from(s).map(|a| a.map(Float::to_f64));
        let (Ok(tw), Ok(xw)) = (wide(t), wide(x)) else {
            continue;
        };
        // SAFETY: NEON is part of every ARM64 processor.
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

/// Runs the NEON thickness kernel. Always gives `true`: NEON is part of every ARM64 processor.
pub(crate) fn naca4_thickness_batch<T: Float>(
    t: &[T],
    x: &[T],
    te: TrailingEdge,
    out: &mut [Result<T, Error>],
) -> bool {
    thickness(t, x, te, out);
    true
}

/// Runs the NEON camber kernel. Always gives `true`: NEON is part of every ARM64 processor.
pub(crate) fn naca4_camber_batch<T: Float>(
    m: &[T],
    p: &[T],
    x: &[T],
    out: &mut [Result<[T; 2], Error>],
) -> bool {
    match size_of::<T>() {
        8 => l64::camber(same(m), same(p), same(x), same_mut(out)),
        _ => l32::camber(same(m), same(p), same(x), same_mut(out)),
    }
    true
}

/// Runs the NEON elliptic-wing kernel. Always gives `true`: NEON is part of every ARM64 processor.
pub(crate) fn elliptic_wing_batch<T: Float>(
    ar: &[T],
    a0: &[T],
    al: &[T],
    out: &mut [Result<[T; 2], Error>],
) -> bool {
    match size_of::<T>() {
        8 => l64::wing(same(ar), same(a0), same(al), same_mut(out)),
        _ => l32::wing(same(ar), same(a0), same(al), same_mut(out)),
    }
    true
}
