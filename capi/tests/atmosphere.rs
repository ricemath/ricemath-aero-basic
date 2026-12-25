//! Replays `tests/fixtures/atmosphere.tsv` through the C exports and tests one invalid input.
#![cfg(test)]

use ricemath_aero_basic_capi as c;

const DATA: &str = include_str!("../../tests/fixtures/atmosphere.tsv");

fn close(got: f64, want: f64, rel: f64, abs: f64) -> bool {
    (got - want).abs() <= rel * want.abs().max(1e-300) || (got - want).abs() < abs
}

#[test]
fn rows_agree_through_the_c_exports() {
    let nul = core::ptr::null_mut();
    let mut n = 0;
    for l in DATA
        .lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
    {
        let f: Vec<&str> = l.split('\t').collect();
        let a: Vec<f64> = f[2].split(',').map(|s| s.parse().unwrap()).collect();
        let want: f64 = f[3].parse().unwrap();
        let mut out = [0.0_f64; 4];
        let o = out.as_mut_ptr();
        let (code, got) = match f[0] {
            "standard_atmosphere" => {
                let k = ["T", "P", "rho", "a"]
                    .iter()
                    .position(|x| *x == f[1])
                    .unwrap();
                // SAFETY: `out` holds 4 values; the detail pointer is null.
                let code = unsafe { c::rm_aerobasic_standard_atmosphere(a[0], o, nul) };
                (code, (k, 1e-12, 0.0))
            }
            "geopotential_altitude" => {
                // SAFETY: `out` holds 4 values; the detail pointer is null.
                let code = unsafe { c::rm_aerobasic_geopotential_altitude(a[0], a[1], o, nul) };
                (code, (0, 1e-14, 1e-9))
            }
            "geometric_altitude" => {
                // SAFETY: `out` holds 4 values; the detail pointer is null.
                let code = unsafe { c::rm_aerobasic_geometric_altitude(a[0], a[1], o, nul) };
                (code, (0, 1e-14, 1e-9))
            }
            "pressure_altitude" => {
                // SAFETY: `out` holds 4 values; the detail pointer is null.
                let code = unsafe { c::rm_aerobasic_pressure_altitude(a[0], o, nul) };
                (code, (0, 0.0, 1e-7))
            }
            "density_altitude" => {
                // SAFETY: `out` holds 4 values; the detail pointer is null.
                let code = unsafe { c::rm_aerobasic_density_altitude(a[0], o, nul) };
                (code, (0, 0.0, 1e-7))
            }
            "prandtl_glauert" => {
                // SAFETY: `out` holds 4 values; the detail pointer is null.
                let code = unsafe { c::rm_aerobasic_prandtl_glauert(a[0], a[1], o, nul) };
                (code, (0, 1e-14, 0.0))
            }
            other => panic!("unknown function {other}"),
        };
        assert_eq!(code, 0, "{l}");
        let (k, rel, abs) = got;
        assert!(close(out[k], want, rel, abs), "{l}: {}", out[k]);
        n += 1;
    }
    assert!(n > 100);
}

#[test]
fn f32_standard_atmosphere_and_invalid_input() {
    let nul = core::ptr::null_mut();
    let mut out = [0.0_f32; 4];
    // SAFETY: `out` holds 4 values; the detail pointer is null.
    let code = unsafe { c::rm_aerobasic_standard_atmosphere_f32(0.0, out.as_mut_ptr(), nul) };
    assert_eq!(code, 0);
    assert!((f64::from(out[1]) - 101_325.0).abs() < 1.0);
    let mut o64 = [7.0_f64; 4];
    // SAFETY: as above; the altitude is out of range, so the call must fail.
    let code = unsafe { c::rm_aerobasic_standard_atmosphere(90_000.0, o64.as_mut_ptr(), nul) };
    assert_eq!(code & 0xff, 1);
    assert_eq!(code >> 8, 1);
    assert_eq!(o64, [7.0; 4]);
    // SAFETY: a null output pointer is reported, not dereferenced.
    let code = unsafe { c::rm_aerobasic_prandtl_glauert(1.0, 0.5, core::ptr::null_mut(), nul) };
    assert_eq!(code & 0xff, 5);
}
