//! Tests of the NACA 6-series thickness forms (AERO-NACA6-COMPLETE-SECTIONS-RS).
//! Printed values: `tests/fixtures/naca6_printed.csv` (transcribed from NACA report 824).

use ricemath_aero_basic::naca6::{
    Naca6Family, naca6_leading_edge_radius, naca6_mean_line, naca6_surface, naca6_thickness,
    naca6_thickness_max,
};

fn family(s: &str) -> Naca6Family {
    match s {
        "63" => Naca6Family::S63,
        "64" => Naca6Family::S64,
        "65" => Naca6Family::S65,
        _ => Naca6Family::S66,
    }
}

/// Measured largest difference from the printed coordinates (chord units); see the expansion note.
const PRINTED_TOL: f64 = 1.2e-4;
/// Measured relative difference of the leading edge radius from the printed one.
const RADIUS_TOL: f64 = 0.10;

#[test]
fn printed_coordinates_and_radius() {
    let text = std::fs::read_to_string("tests/fixtures/naca6_printed.csv").unwrap();
    let (mut worst, mut worst_r) = (0.0_f64, 0.0_f64);
    let mut seen = 0;
    for line in text.lines().skip(1) {
        let f: Vec<&str> = line.split(',').collect();
        let t = f[1].parse::<f64>().unwrap() / 100.0;
        let v = f[4].parse::<f64>().unwrap() / 100.0;
        let fam = family(f[0]);
        if f[2] == "y" {
            let x = f[3].parse::<f64>().unwrap() / 100.0;
            let [y, _] = naca6_thickness(fam, t, x).unwrap();
            worst = worst.max((y - v).abs());
            seen += 1;
        } else {
            let r: f64 = naca6_leading_edge_radius(fam, t).unwrap();
            worst_r = worst_r.max((r - v).abs() / v);
        }
    }
    assert!(seen > 500);
    assert!(
        worst <= PRINTED_TOL,
        "worst coordinate difference {worst:e}"
    );
    assert!(worst_r <= RADIUS_TOL, "worst radius difference {worst_r:e}");
}

#[test]
fn largest_thickness_is_t() {
    for fam in [
        Naca6Family::S63,
        Naca6Family::S64,
        Naca6Family::S65,
        Naca6Family::S66,
    ] {
        let xm: f64 = naca6_thickness_max(fam).unwrap();
        let (mut lo, mut hi) = (xm - 0.05, xm + 0.05);
        let g = 0.618_033_988_749_895;
        for _ in 0..80 {
            let c = hi - g * (hi - lo);
            let d = lo + g * (hi - lo);
            let yc = naca6_thickness(fam, 0.12_f64, c).unwrap()[0];
            let yd = naca6_thickness(fam, 0.12_f64, d).unwrap()[0];
            if yc > yd {
                hi = d;
            } else {
                lo = c;
            }
        }
        let y = naca6_thickness(fam, 0.12_f64, f64::midpoint(lo, hi)).unwrap()[0];
        assert!(
            (2.0 * y - 0.12).abs() < 1e-12,
            "{fam:?}: {}",
            2.0 * y - 0.12
        );
    }
}

#[test]
fn slope_matches_central_difference_and_ends_are_zero() {
    let fam = Naca6Family::S65;
    for &x in &[0.05, 0.2, 0.5, 0.8, 0.95] {
        let h = 1e-5;
        let [_, s] = naca6_thickness(fam, 0.15_f64, x).unwrap();
        let yp = naca6_thickness(fam, 0.15_f64, x + h).unwrap()[0];
        let ym = naca6_thickness(fam, 0.15_f64, x - h).unwrap()[0];
        assert!((s - (yp - ym) / (2.0 * h)).abs() < 1e-6, "x = {x}");
    }
    assert_eq!(naca6_thickness(fam, 0.15_f64, 0.0).unwrap()[0], 0.0);
    assert!(naca6_thickness(fam, 0.15_f64, 1.0).unwrap()[0].abs() < 1e-12);
}

#[test]
fn mean_line_a_one_and_limit() {
    let [yc, slope] = naca6_mean_line(1.0_f64, 0.4, 0.5).unwrap();
    let k = 0.4 / (4.0 * core::f64::consts::PI);
    assert!((yc - (-k * (2.0 * 0.5 * 0.5_f64.ln()))).abs() < 1e-15);
    assert!(slope.abs() < 1e-15);
    let [yn, sn] = naca6_mean_line(1.0 - 1e-6_f64, 0.4, 0.3).unwrap();
    let [y1, s1] = naca6_mean_line(1.0_f64, 0.4, 0.3).unwrap();
    assert!((yn - y1).abs() < 1e-5 && (sn - s1).abs() < 1e-4);
    assert!(naca6_mean_line(1.0001_f64, 0.4, 0.3).is_err());
}

#[test]
fn surface_and_invalid_inputs() {
    let fam = Naca6Family::S64;
    let [xu, yu, xl, yl] = naca6_surface(fam, 0.12_f64, 0.8, 0.2, 0.5).unwrap();
    assert!(yu > yl && xu < xl);
    assert!(naca6_thickness(fam, 0.05_f64, 0.5).is_err());
    assert!(naca6_thickness(fam, 0.22_f64, 0.5).is_err());
    assert!(naca6_thickness(fam, 0.12_f64, 1.5).is_err());
    assert!(naca6_thickness(fam, f64::NAN, 0.5).is_err());
    assert!(naca6_leading_edge_radius(fam, 0.3_f64).is_err());
    assert!(naca6_surface(fam, 0.12_f64, 1.5, 0.2, 0.5).is_err());
    assert!(naca6_surface(fam, 0.12_f64, 0.8, 0.0, 0.5).is_err());
}
