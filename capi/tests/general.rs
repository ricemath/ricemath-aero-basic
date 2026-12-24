//! Replays the reference files of `tests/data/` (read in place) through the C exports of the
//! general vortex lattice and lifting line, and checks invalid inputs.
#![cfg(test)]

use core::ffi::c_void;
use ricemath_aero_basic_capi as c;

type Detail = c::RmAerobasicErrorDetail;

const VLM: &str = include_str!("../../tests/data/vlm_general.tsv");
const LL: &str = include_str!("../../tests/data/lifting_line_general.tsv");

fn data_lines(text: &str) -> impl Iterator<Item = Vec<&str>> {
    text.lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
        .map(|l| l.split('\t').collect())
}

#[test]
fn vlm_general_matches_the_reference_f64() {
    let mut rows = 0;
    for f in data_lines(VLM) {
        let a: Vec<&str> = f[2].split(',').collect();
        let p = |i: usize| a[i].parse::<f64>().unwrap();
        let slopes: Vec<f64> = if a[10] == "-" {
            vec![]
        } else {
            a[10].split(';').map(|s| s.parse().unwrap()).collect()
        };
        let (n, m): (usize, usize) = (a[5].parse().unwrap(), a[6].parse().unwrap());
        let spacing = i32::from(a[7] == "cosine");
        let mref = [p(8), p(9)];
        let mut work = vec![0.0; n * m * (n * m + 1)];
        let mut out = [0.0; 3];
        let mut d = Detail::default();
        // SAFETY: every buffer is valid for the length passed with it.
        let code = unsafe {
            c::rm_aerobasic_vlm_general(
                p(0),
                p(1),
                p(2),
                p(3),
                n,
                m,
                spacing,
                p(4),
                slopes.as_ptr(),
                slopes.len(),
                mref.as_ptr(),
                work.as_mut_ptr(),
                work.len(),
                out.as_mut_ptr(),
                &raw mut d,
            )
        };
        assert_eq!(code, 0, "{}", f[1]);
        let index: usize = f[3].parse().unwrap();
        let want: f64 = f[4].parse().unwrap();
        let err = (out[index] - want).abs() / want.abs().max(1e-3);
        assert!(
            err < 1e-10,
            "{} index {index}: {} vs {want}",
            f[1],
            out[index]
        );
        rows += 1;
    }
    assert_eq!(rows, 30);
}

extern "C" fn curve(_: usize, angle: f64, ctx: *mut c_void) -> f64 {
    // SAFETY: the test passes a pointer to two live f64 values.
    let k = unsafe { core::slice::from_raw_parts(ctx.cast::<f64>(), 2) };
    k[0] * angle / (1.0 + k[1] * angle * angle)
}

#[test]
fn lifting_line_exports_match_the_reference_f64() {
    let mut rows = 0;
    for f in data_lines(LL) {
        let args: Vec<f64> = f[3].split(',').map(|s| s.parse().unwrap()).collect();
        let alpha = &args[4..];
        let mut work = vec![0.0; alpha.len() * (alpha.len() + 1)];
        let mut out = [0.0; 3];
        let mut d = Detail::default();
        let code = if f[0] == "lifting_line_general" {
            // SAFETY: every buffer is valid for the length passed with it.
            unsafe {
                c::rm_aerobasic_lifting_line_general(
                    args[0],
                    args[1],
                    alpha.as_ptr(),
                    alpha.len(),
                    args[2],
                    work.as_mut_ptr(),
                    work.len(),
                    out.as_mut_ptr(),
                    &raw mut d,
                )
            }
        } else {
            let mut k = [args[2], args[3]];
            // SAFETY: `k` outlives the call and the callback reads two values.
            unsafe {
                c::rm_aerobasic_lifting_line_nonlinear(
                    args[0],
                    args[1],
                    alpha.as_ptr(),
                    alpha.len(),
                    Some(curve),
                    k.as_mut_ptr().cast(),
                    0.025,
                    f64::EPSILON * 0.5,
                    20000,
                    work.as_mut_ptr(),
                    work.len(),
                    out.as_mut_ptr(),
                    &raw mut d,
                )
            }
        };
        assert_eq!(code, 0, "{}", f[3]);
        let index: usize = f[4].parse().unwrap();
        let oracle: f64 = f[5].parse().unwrap();
        let kf: f64 = f[7].parse().unwrap();
        let bound = kf * f64::EPSILON * oracle.abs().max(0.01);
        assert!(
            (out[index] - oracle).abs() <= bound,
            "{}: {} vs {oracle}",
            f[3],
            out[index]
        );
        rows += 1;
    }
    assert_eq!(rows, 63);
}

#[test]
fn invalid_inputs_report_an_error() {
    let mut work = [0.0_f64; 64];
    let mut out = [0.0; 3];
    let mut d = Detail::default();
    let mref = [0.0; 2];
    let none: [f64; 0] = [];
    // SAFETY: every buffer is valid for the length passed with it.
    let code = unsafe {
        c::rm_aerobasic_vlm_general(
            6.0,
            1.0,
            0.0,
            0.1,
            3,
            1,
            0,
            0.0,
            none.as_ptr(),
            0,
            mref.as_ptr(),
            work.as_mut_ptr(),
            work.len(),
            out.as_mut_ptr(),
            &raw mut d,
        )
    };
    assert_eq!(code & 0xff, c::RM_AEROBASIC_INVALID_INPUT);
    let alpha = [0.1_f64; 4];
    // SAFETY: as above; the missing callback is the invalid input.
    let code = unsafe {
        c::rm_aerobasic_lifting_line_nonlinear(
            8.0,
            0.4,
            alpha.as_ptr(),
            4,
            None,
            core::ptr::null_mut(),
            0.5,
            1e-9,
            100,
            work.as_mut_ptr(),
            work.len(),
            out.as_mut_ptr(),
            &raw mut d,
        )
    };
    assert_eq!(code & 0xff, c::RM_AEROBASIC_NULL_POINTER);
    // SAFETY: as above.
    let code = unsafe {
        c::rm_aerobasic_lifting_line_general(
            8.0,
            0.4,
            alpha.as_ptr(),
            4,
            -1.0,
            work.as_mut_ptr(),
            work.len(),
            out.as_mut_ptr(),
            &raw mut d,
        )
    };
    assert_eq!(code & 0xff, c::RM_AEROBASIC_INVALID_INPUT);
}
