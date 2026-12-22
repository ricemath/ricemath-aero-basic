//! Given independent wing references, C calls in both precisions meet the Rust test bounds.
//! Given invalid pointers, controls or callbacks, failures preserve the output and write detail.
use core::ffi::c_void;
use core::ptr;
use ricemath_aero_basic::Float;
use ricemath_aero_basic_capi as c;

macro_rules! suite {
    ($test:ident, $ty:ty, $linear:ident, $nonlinear:ident, $vlm:ident) => {
        #[test]
        fn $test() {
            extern "C" fn curve(_: usize, angle: $ty, ctx: *mut c_void) -> $ty {
                // SAFETY: this test passes a live, aligned pair for the duration of the call.
                let p = unsafe { &*ctx.cast::<[$ty; 2]>() };
                p[0] * angle / (1.0 + p[1] * angle * angle)
            }
            extern "C" fn bad_curve(_: usize, _: $ty, _: *mut c_void) -> $ty {
                <$ty>::NAN
            }
            let real = |v: &str| <$ty as Float>::from_f64(v.parse().unwrap());
            let mut detail = c::RmAerobasicErrorDetail::default();
            let mut out = [0.0; 3];
            let data = include_str!("../../tests/data/lifting_line_general.tsv");
            let mut count = 0;
            for line in data.lines().filter(|l| !l.starts_with('#')).skip(1) {
                let f: Vec<_> = line.split('\t').collect();
                let a: Vec<$ty> = f[3].split(',').map(real).collect();
                let alpha = &a[4..];
                let n = alpha.len();
                let mut work = vec![0.0; n * (n + 1) + 1];
                *work.last_mut().unwrap() = 99.0;
                let mut ctx = [a[2], a[3]];
                // SAFETY: arrays have the stated lengths, are disjoint, and remain live.
                let status = unsafe {
                    if f[0] == "lifting_line_general" {
                        c::$linear(
                            a[0],
                            a[1],
                            alpha.as_ptr(),
                            n,
                            a[2],
                            work.as_mut_ptr(),
                            work.len(),
                            out.as_mut_ptr(),
                            &raw mut detail,
                        )
                    } else {
                        c::$nonlinear(
                            a[0],
                            a[1],
                            alpha.as_ptr(),
                            n,
                            Some(curve),
                            (&raw mut ctx).cast(),
                            real("0.025"),
                            <$ty>::EPSILON * 0.5,
                            20000,
                            work.as_mut_ptr(),
                            work.len(),
                            out.as_mut_ptr(),
                            &raw mut detail,
                        )
                    }
                };
                assert_eq!(status, 0, "{line}: {detail:?}");
                assert_eq!(*work.last().unwrap(), 99.0);
                let index: usize = f[4].parse().unwrap();
                let oracle: f64 = f[5].parse().unwrap();
                let k: f64 = f[7].parse().unwrap();
                let bound = k * f64::from(<$ty>::EPSILON) * oracle.abs().max(0.01);
                assert!((f64::from(out[index]) - oracle).abs() <= bound, "{line}");
                count += 1;
            }
            assert_eq!(count, 63);
            let data = include_str!("../../tests/data/vlm_general.tsv");
            let mut count = 0;
            for line in data.lines().filter(|l| !l.starts_with('#')).skip(1) {
                let f: Vec<_> = line.split('\t').collect();
                if size_of::<$ty>() == 4 && f[1] == "converge_16" {
                    continue;
                }
                let a: Vec<_> = f[2].split(',').collect();
                let slopes: Vec<$ty> = if a[10] == "-" {
                    vec![]
                } else {
                    a[10].split(';').map(real).collect()
                };
                let n: usize = a[5].parse().unwrap();
                let rows: usize = a[6].parse().unwrap();
                let mut work = vec![0.0; n * rows * (n * rows + 1)];
                // SAFETY: arrays have the stated lengths and are disjoint.
                let status = unsafe {
                    c::$vlm(
                        real(a[0]),
                        real(a[1]),
                        real(a[2]),
                        real(a[3]),
                        n,
                        rows,
                        i32::from(a[7] == "cosine"),
                        real(a[4]),
                        slopes.as_ptr(),
                        slopes.len(),
                        real(a[8]),
                        real(a[9]),
                        work.as_mut_ptr(),
                        work.len(),
                        out.as_mut_ptr(),
                        &raw mut detail,
                    )
                };
                assert_eq!(status, 0, "{line}: {detail:?}");
                let index: usize = f[3].parse().unwrap();
                let oracle: f64 = f[4].parse().unwrap();
                let tolerance = if size_of::<$ty>() == 4 { 2e-3 } else { 1e-10 };
                assert!(
                    (f64::from(out[index]) - oracle).abs() < tolerance * oracle.abs().max(1e-3),
                    "{line}"
                );
                count += 1;
            }
            assert!(count >= 27);
            let alpha = [real("0.1")];
            let mut work = [0.0; 6];
            out.fill(99.0);
            // SAFETY: buffers are live and disjoint; null is deliberately tested at the boundary.
            unsafe {
                let status = c::$linear(
                    0.0,
                    1.0,
                    alpha.as_ptr(),
                    1,
                    6.0,
                    work.as_mut_ptr(),
                    6,
                    out.as_mut_ptr(),
                    &raw mut detail,
                );
                assert_eq!(
                    c::rm_aerobasic_error_kind(status),
                    c::RM_AEROBASIC_INVALID_INPUT
                );
                assert_eq!(out, [99.0; 3]);
                let status = c::$nonlinear(
                    8.0,
                    1.0,
                    alpha.as_ptr(),
                    1,
                    None,
                    ptr::null_mut(),
                    0.025,
                    1e-6,
                    100,
                    work.as_mut_ptr(),
                    6,
                    out.as_mut_ptr(),
                    &raw mut detail,
                );
                assert_eq!(
                    c::rm_aerobasic_error_kind(status),
                    c::RM_AEROBASIC_NULL_POINTER
                );
                let status = c::$nonlinear(
                    8.0,
                    1.0,
                    alpha.as_ptr(),
                    1,
                    Some(bad_curve),
                    ptr::null_mut(),
                    0.025,
                    1e-6,
                    100,
                    work.as_mut_ptr(),
                    6,
                    out.as_mut_ptr(),
                    &raw mut detail,
                );
                assert_eq!(
                    c::rm_aerobasic_error_kind(status),
                    c::RM_AEROBASIC_NOT_FINITE
                );
                let status = c::$nonlinear(
                    8.0,
                    1.0,
                    alpha.as_ptr(),
                    1,
                    Some(bad_curve),
                    ptr::null_mut(),
                    0.0,
                    1e-6,
                    100,
                    work.as_mut_ptr(),
                    6,
                    out.as_mut_ptr(),
                    &raw mut detail,
                );
                assert_eq!(
                    c::rm_aerobasic_error_kind(status),
                    c::RM_AEROBASIC_INVALID_INPUT
                );
                let status = c::$vlm(
                    8.0,
                    1.0,
                    0.0,
                    0.1,
                    2,
                    1,
                    7,
                    0.0,
                    alpha.as_ptr(),
                    0,
                    0.0,
                    0.0,
                    work.as_mut_ptr(),
                    6,
                    out.as_mut_ptr(),
                    &raw mut detail,
                );
                assert_eq!(
                    c::rm_aerobasic_error_kind(status),
                    c::RM_AEROBASIC_INVALID_INPUT
                );
                assert_eq!(out, [99.0; 3]);
                assert_eq!(detail.code, status);
                let status = c::$linear(
                    8.0,
                    1.0,
                    ptr::null(),
                    1,
                    6.0,
                    work.as_mut_ptr(),
                    6,
                    out.as_mut_ptr(),
                    ptr::null_mut(),
                );
                assert_eq!(
                    c::rm_aerobasic_error_kind(status),
                    c::RM_AEROBASIC_NULL_POINTER
                );
            }
        }
    };
}
suite!(
    references_and_errors_f64,
    f64,
    rm_aerobasic_lifting_line_general,
    rm_aerobasic_lifting_line_nonlinear,
    rm_aerobasic_vlm_general
);
suite!(
    references_and_errors_f32,
    f32,
    rm_aerobasic_lifting_line_general_f32,
    rm_aerobasic_lifting_line_nonlinear_f32,
    rm_aerobasic_vlm_general_f32
);
