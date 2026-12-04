//! Replay of the thin-airfoil fixture rows (routes O and X) and route P properties.

mod common;

use common::Case;
use ricemath_aero_basic::thin_airfoil::{thin_naca4, thin_naca4_fourier};
use ricemath_aero_basic::{Error, Float};

/// One `thin_naca4` row: `args` = `m,p,alpha`, result `[alpha_l0, cl, cm_le, cm_c4]`.
fn coefficients<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(thin_naca4(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

/// One `thin_naca4_fourier` row: `args` = `m,p`, `n` from the method `n:<n>`.
fn fourier<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let n = u32::try_from(c.count().unwrap_or(0)).unwrap_or(0);
    Ok(vec![thin_naca4_fourier(c.arg(0), c.arg(1), n)?])
}

#[test]
fn thin_naca4_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("thin_naca4", coefficients);
    let b = common::replay::<f32, _>("thin_naca4", coefficients);
    assert_eq!(
        (a.rows, a.error_rows, b.rows, b.error_rows),
        (107, 3, 107, 3)
    );
}

#[test]
fn thin_naca4_fourier_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("thin_naca4_fourier", fourier);
    let b = common::replay::<f32, _>("thin_naca4_fourier", fourier);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (29, 1, 29, 1));
}

#[test]
fn fourier_f32_preserves_accuracy_at_high_orders() {
    for (m, p) in [(0.06_f32, 0.1_f32), (0.09, 0.9), (0.02, 0.4)] {
        for n in [37, 200, 100_000] {
            let reference = thin_naca4_fourier(f64::from(m), f64::from(p), n).unwrap();
            let actual = f64::from(thin_naca4_fourier(m, p, n).unwrap());
            let bound = 64.0 * f64::from(f32::EPSILON) * reference.abs();
            assert!(
                (actual - reference).abs() <= bound,
                "m={m} p={p} n={n}: {actual} versus {reference}, bound={bound}"
            );
        }
    }
}

#[test]
fn flat_plate_has_no_camber_loading() {
    for p in [0.0_f64, 0.4, 0.95] {
        for alpha in [0.0_f64, 0.05, -0.1, 0.4] {
            let [alpha_l0, cl, _, cm_c4] = thin_naca4(0.0, p, alpha).unwrap();
            let from_alpha = (core::f64::consts::PI + core::f64::consts::PI) * alpha;
            assert_eq!(alpha_l0.to_bits(), 0, "{p} {alpha}");
            assert_eq!(cm_c4.to_bits(), 0, "{p} {alpha}");
            assert!(
                (cl - from_alpha).abs() <= 8.0 * f64::EPSILON,
                "{p} {alpha} {cl} {from_alpha}"
            );
        }
        for n in 1_u32..=64 {
            assert_eq!(thin_naca4_fourier(0.0, p, n).unwrap().to_bits(), 0, "{n}");
        }
        for n in [200_u32, 100_000] {
            assert_eq!(thin_naca4_fourier(0.0, p, n).unwrap().to_bits(), 0, "{n}");
        }
    }
}

#[test]
fn lift_is_linear_in_alpha_and_quarter_chord_moment_is_fixed() {
    let zero = thin_naca4(0.02_f64, 0.4, 0.0).unwrap();
    let mid = thin_naca4(0.02_f64, 0.4, 0.05).unwrap();
    let high = thin_naca4(0.02_f64, 0.4, 0.1).unwrap();
    let tol = 8.0 * f64::EPSILON;
    assert!((zero[3] - mid[3]).abs() <= tol);
    assert!((zero[3] - high[3]).abs() <= tol);
    let first = mid[1] - zero[1];
    let second = high[1] - mid[1];
    let slope = (core::f64::consts::PI + core::f64::consts::PI) * 0.05;
    assert!((second - first).abs() <= tol);
    assert!((first - slope).abs() <= tol);
}

#[test]
fn leading_edge_moment_is_quarter_chord_minus_lift_over_four() {
    let samples = [
        (0.0_f64, 0.0, 0.1),
        (0.02, 0.4, 0.0),
        (0.02, 0.4, 0.05),
        (0.02, 0.4, 0.1),
        (0.05, 0.05, -0.1),
        (0.05, 0.95, 0.05),
    ];
    for (m, p, alpha) in samples {
        let [_, cl, cm_le, cm_c4] = thin_naca4(m, p, alpha).unwrap();
        let moved = cm_c4 - cl / 4.0;
        assert!((cm_le - moved).abs() <= 1e-14, "{m} {p} {alpha}");
    }
}

#[test]
fn naca_2412_zero_lift_angle_is_about_minus_2_degrees() {
    let [alpha_l0, _, _, _] = thin_naca4(0.02_f64, 0.4, 0.0).unwrap();
    let degrees = alpha_l0 * 180.0 / core::f64::consts::PI;
    assert!((degrees - (-2.077)).abs() <= 1e-3, "{degrees}");
}

#[test]
fn input_errors_name_the_first_bad_argument() {
    assert!(matches!(
        thin_naca4(0.02_f64, 0.0, 0.1),
        Err(Error::InvalidInput { name: "p", .. })
    ));
    assert!(matches!(
        thin_naca4(0.02_f64, 0.4, f64::NAN),
        Err(Error::InvalidInput { name: "alpha", .. })
    ));
    assert!(matches!(
        thin_naca4_fourier(0.02_f64, 0.4, 0),
        Err(Error::InvalidInput { name: "n", .. })
    ));
    assert!(matches!(
        thin_naca4(f64::NAN, 0.0, f64::NAN),
        Err(Error::InvalidInput { name: "m", .. })
    ));
    assert!(matches!(
        thin_naca4_fourier(0.02, 0.4, 100_001),
        Err(Error::InvalidInput { name: "n", .. })
    ));
    assert!(thin_naca4_fourier(0.02_f64, 0.4, 100_000).is_ok());
}
