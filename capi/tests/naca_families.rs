//! Replays `tests/data/naca5_reflexed.tsv` and `tests/data/naca6.tsv` through the C exports.
#![cfg(test)]

use ricemath_aero_basic::Float;
use ricemath_aero_basic_capi as c;

const R5: &str = include_str!("../../tests/data/naca5_reflexed.tsv");
const R6: &str = include_str!("../../tests/data/naca6.tsv");

fn rows(data: &str) -> Vec<Vec<&str>> {
    data.lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
        .map(|l| l.split('\t').collect())
        .collect()
}

fn args(f: &[&str]) -> Vec<f64> {
    f[2].split(',').map(|s| s.parse().unwrap()).collect()
}

fn within(got: f64, f: &[&str], eps: f64) {
    let o: f64 = f[4].parse().unwrap();
    let k: f64 = f[5].parse().unwrap();
    assert!(
        (got - o).abs() <= k * eps * o.abs().max(0.01),
        "{}: {got}",
        f.join(" ")
    );
}

macro_rules! replay {
    ($name:ident, $t:ty, $eps:expr, $c:ident, $camber:ident, $m:ident, $gh:ident) => {
        #[test]
        fn $name() {
            let mut n = 0;
            for f in rows(R5) {
                let a = args(&f);
                let idx: usize = f[3].parse().unwrap();
                let mut out = [<$t as Float>::from_f64(0.0); 3];
                let nul = core::ptr::null_mut();
                let designation: i32 = f[2].split(',').next().unwrap().parse().unwrap();
                // SAFETY: out holds three writable values, and null detail storage is allowed.
                let code = unsafe {
                    if f[0] == "naca5_reflex_constants" {
                        c::$c(designation, out.as_mut_ptr(), nul)
                    } else {
                        c::$camber(
                            designation,
                            <$t as Float>::from_f64(a[1]),
                            <$t as Float>::from_f64(a[2]),
                            out.as_mut_ptr(),
                            nul,
                        )
                    }
                };
                assert_eq!(code, 0, "{}", f.join(" "));
                within(out[idx].to_f64(), &f, $eps);
                n += 1;
            }
            assert!(n > 200);
            for f in rows(R6) {
                let a = args(&f);
                let idx: usize = f[3].parse().unwrap();
                let mut out = [<$t as Float>::from_f64(0.0); 2];
                let nul = core::ptr::null_mut();
                // SAFETY: out holds two writable values, and null detail storage is allowed.
                let code = unsafe {
                    if f[0] == "naca6_mean_line_g_h" {
                        c::$gh(<$t as Float>::from_f64(a[0]), out.as_mut_ptr(), nul)
                    } else {
                        c::$m(
                            <$t as Float>::from_f64(a[0]),
                            <$t as Float>::from_f64(a[1]),
                            <$t as Float>::from_f64(a[2]),
                            out.as_mut_ptr(),
                            nul,
                        )
                    }
                };
                assert_eq!(code, 0, "{}", f.join(" "));
                within(out[idx].to_f64(), &f, $eps);
                n += 1;
            }
            assert!(n > 300);
        }
    };
}

replay!(
    replay_f64,
    f64,
    f64::EPSILON,
    rm_aerobasic_naca5_reflex_constants,
    rm_aerobasic_naca5_reflex_camber,
    rm_aerobasic_naca6_mean_line,
    rm_aerobasic_naca6_mean_line_g_h
);
replay!(
    replay_f32,
    f32,
    f64::from(f32::EPSILON),
    rm_aerobasic_naca5_reflex_constants_f32,
    rm_aerobasic_naca5_reflex_camber_f32,
    rm_aerobasic_naca6_mean_line_f32,
    rm_aerobasic_naca6_mean_line_g_h_f32
);

#[test]
fn invalid_input_is_reported() {
    let mut out = [7.0f64; 3];
    // SAFETY: an all-zero detail record is valid.
    let mut d: c::RmAerobasicErrorDetail = unsafe { core::mem::zeroed() };
    // SAFETY: out holds 3 values and d is writable.
    let code = unsafe { c::rm_aerobasic_naca5_reflex_constants(210, out.as_mut_ptr(), &raw mut d) };
    assert_eq!(code & 0xff, c::RM_AEROBASIC_INVALID_INPUT);
    assert_eq!(out, [7.0; 3]);
    // SAFETY: out holds 3 values and d is writable.
    let code =
        unsafe { c::rm_aerobasic_naca6_mean_line(1.0, 0.3, 0.5, out.as_mut_ptr(), &raw mut d) };
    assert_eq!(code & 0xff, c::RM_AEROBASIC_INVALID_INPUT);
}
