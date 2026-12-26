//! Replays `tests/data/naca6_thickness.tsv` through the C exports of the 6-series thickness forms.
#![cfg(test)]

use ricemath_aero_basic_capi as c;

const DATA: &str = include_str!("../../tests/data/naca6_thickness.tsv");

#[test]
fn replay_thickness_f64_and_f32() {
    let mut n = 0;
    for l in DATA
        .lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
    {
        let f: Vec<&str> = l.split('\t').collect();
        let a: Vec<f64> = f[2].split(',').map(|s| s.parse().unwrap()).collect();
        let (o, k): (f64, f64) = (f[4].parse().unwrap(), f[5].parse().unwrap());
        let (fam, t, x) = (a[0] as i32, a[1] / 100.0, a[2] / 100.0);
        let mut out = [0.0_f64; 2];
        let mut out32 = [0.0_f32; 2];
        // SAFETY: out holds two writable values; null detail storage is allowed.
        let (c64, c32) = unsafe {
            (
                c::rm_aerobasic_naca6_thickness(fam, t, x, out.as_mut_ptr(), core::ptr::null_mut()),
                c::rm_aerobasic_naca6_thickness_f32(
                    fam,
                    t as f32,
                    x as f32,
                    out32.as_mut_ptr(),
                    core::ptr::null_mut(),
                ),
            )
        };
        assert_eq!((c64, c32), (0, 0), "{l}");
        assert!((out[0] - o).abs() <= k * 1e-5, "{l}: {}", out[0]);
        assert!(
            (f64::from(out32[0]) - o).abs() <= k * 1e-5 + 1e-6,
            "{l}: {}",
            out32[0]
        );
        n += 1;
    }
    assert!(n > 500);
}

#[test]
fn max_radius_surface_and_invalid_family() {
    let mut o = [0.0_f64; 4];
    let nul = core::ptr::null_mut();
    let mut d = c::RmAerobasicErrorDetail::default();
    // SAFETY: out holds four writable values; detail points at a live struct.
    unsafe {
        assert_eq!(
            c::rm_aerobasic_naca6_thickness_max(64, o.as_mut_ptr(), nul),
            0
        );
        assert!(o[0] > 0.3 && o[0] < 0.5);
        assert_eq!(
            c::rm_aerobasic_naca6_leading_edge_radius(63, 0.09, o.as_mut_ptr(), nul),
            0
        );
        assert!(o[0] > 0.0);
        assert_eq!(
            c::rm_aerobasic_naca6_surface(64, 0.12, 1.0, 0.4, 0.5, o.as_mut_ptr(), nul),
            0
        );
        assert!(o[1] > 0.0 && o[3] < o[1]);
        let code = c::rm_aerobasic_naca6_thickness(62, 0.12, 0.5, o.as_mut_ptr(), &mut d);
        assert_eq!(code & 255, c::RM_AEROBASIC_INVALID_INPUT);
        assert_eq!(
            c::rm_aerobasic_naca6_thickness_max(67, o.as_mut_ptr(), nul) & 255,
            1
        );
    }
}
