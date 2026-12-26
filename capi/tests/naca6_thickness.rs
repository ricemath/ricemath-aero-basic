//! Replays `tests/data/naca6_thickness.tsv` through the C exports of the 6-series thickness forms.
#![cfg(test)]

use ricemath_aero_basic_capi as c;

const DATA: &str = include_str!("../../tests/data/naca6_thickness.tsv");

type Det = *mut c::RmAerobasicErrorDetail;

fn th64(fam: i32, t: f64, x: f64, out: &mut [f64; 4], d: Det) -> i32 {
    // SAFETY: out holds four writable values; d is null or points at a live struct.
    unsafe { c::rm_aerobasic_naca6_thickness(fam, t, x, out.as_mut_ptr(), d) }
}

fn th32(fam: i32, t: f32, x: f32, out: &mut [f32; 2]) -> i32 {
    // SAFETY: out holds two writable values; null detail storage is allowed.
    unsafe {
        c::rm_aerobasic_naca6_thickness_f32(fam, t, x, out.as_mut_ptr(), core::ptr::null_mut())
    }
}

#[test]
fn replay_thickness_f64_and_f32() {
    let mut n = 0;
    for l in DATA
        .lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
    {
        let f: Vec<&str> = l.split('\t').collect();
        let a: Vec<&str> = f[2].split(',').collect();
        let (o, k): (f64, f64) = (f[4].parse().unwrap(), f[5].parse().unwrap());
        let fam: i32 = a[0].parse().unwrap();
        let (t, x): (f64, f64) = (
            a[1].parse::<f64>().unwrap() / 100.0,
            a[2].parse::<f64>().unwrap() / 100.0,
        );
        let (t32, x32): (f32, f32) = (
            a[1].parse::<f32>().unwrap() / 100.0,
            a[2].parse::<f32>().unwrap() / 100.0,
        );
        let mut out = [0.0_f64; 4];
        let mut out32 = [0.0_f32; 2];
        let c64 = th64(fam, t, x, &mut out, core::ptr::null_mut());
        let c32 = th32(fam, t32, x32, &mut out32);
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

fn tmax(fam: i32, o: &mut [f64; 4]) -> i32 {
    // SAFETY: o holds four writable values; null detail storage is allowed.
    unsafe { c::rm_aerobasic_naca6_thickness_max(fam, o.as_mut_ptr(), core::ptr::null_mut()) }
}

fn radius(fam: i32, t: f64, o: &mut [f64; 4]) -> i32 {
    // SAFETY: o holds four writable values; null detail storage is allowed.
    unsafe {
        c::rm_aerobasic_naca6_leading_edge_radius(fam, t, o.as_mut_ptr(), core::ptr::null_mut())
    }
}

fn surface(o: &mut [f64; 4]) -> i32 {
    // SAFETY: o holds four writable values; null detail storage is allowed.
    unsafe {
        c::rm_aerobasic_naca6_surface(
            64,
            0.12,
            1.0,
            0.4,
            0.5,
            o.as_mut_ptr(),
            core::ptr::null_mut(),
        )
    }
}

#[test]
fn max_radius_surface_and_invalid_family() {
    let mut o = [0.0_f64; 4];
    assert_eq!(tmax(64, &mut o), 0);
    assert!(o[0] > 0.3 && o[0] < 0.5);
    assert_eq!(radius(63, 0.09, &mut o), 0);
    assert!(o[0] > 0.0);
    assert_eq!(surface(&mut o), 0);
    assert!(o[1] > 0.0 && o[3] < o[1]);
    let mut d = c::RmAerobasicErrorDetail::default();
    let code = th64(62, 0.12, 0.5, &mut o, core::ptr::from_mut(&mut d));
    assert_eq!(code & 255, c::RM_AEROBASIC_INVALID_INPUT);
    assert_eq!(tmax(67, &mut o) & 255, 1);
}
