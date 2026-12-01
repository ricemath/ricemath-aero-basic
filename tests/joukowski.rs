//! Joukowski fixture replays (routes O and X) and exact flow properties (route P).

mod common;

use common::Case;
use ricemath_aero_basic::joukowski::{joukowski_cp, joukowski_lift, joukowski_point};
use ricemath_aero_basic::{Error, Float};

fn point<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(joukowski_point(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

fn lift<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(joukowski_lift(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

fn cp<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(vec![joukowski_cp(c.arg(0), c.arg(1), c.arg(2), c.arg(3))?])
}

#[test]
fn point_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("joukowski_point", point);
    let b = common::replay::<f32, _>("joukowski_point", point);
    assert_eq!(
        (a.rows, a.error_rows, b.rows, b.error_rows),
        (101, 3, 101, 3)
    );
}

#[test]
fn lift_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("joukowski_lift", lift);
    let b = common::replay::<f32, _>("joukowski_lift", lift);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (82, 2, 82, 2));
}

#[test]
fn cp_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("joukowski_cp", cp);
    let b = common::replay::<f32, _>("joukowski_cp", cp);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (66, 2, 66, 2));
}

#[test]
fn trailing_edge_and_zero_circulation() {
    for (mux, muy) in [(0.0_f64, 0.0), (0.1, 0.2), (0.5, 0.5)] {
        let beta = libm::atan2(muy, 1.0 + mux);
        let [x, y] = joukowski_point(mux, muy, -beta).unwrap();
        assert!((x - 2.0).abs() <= 1e-15 && y.abs() <= 1e-15);
        let [_, _, gamma] = joukowski_lift(mux, muy, -beta).unwrap();
        assert!(gamma.abs() <= 1e-16);
    }
}

#[test]
fn flat_plate_chord_and_lift() {
    for alpha in [-0.4_f64, 0.0, 0.1, 0.7] {
        let [cl, chord, _] = joukowski_lift(0.0, 0.0, alpha).unwrap();
        assert!((chord - 4.0).abs() <= 1e-15);
        assert!((cl - 2.0 * core::f64::consts::PI * libm::sin(alpha)).abs() <= 1e-14);
    }
}

#[test]
fn symmetric_pressure_at_zero_incidence() {
    for theta in [0.5_f64, 1.5, 3.0] {
        let upper = joukowski_cp(0.1, 0.0, 0.0, theta).unwrap();
        let lower = joukowski_cp(0.1, 0.0, 0.0, -theta).unwrap();
        assert!((upper - lower).abs() <= 8.0 * f64::EPSILON);
    }
}

#[test]
fn input_errors_follow_argument_order() {
    for bad in [-0.1_f64, 0.6, f64::NAN, f64::INFINITY] {
        assert!(matches!(
            joukowski_point(bad, bad, f64::NAN),
            Err(Error::InvalidInput { name: "mux", .. })
        ));
        assert!(matches!(
            joukowski_lift(0.1, bad, f64::NAN),
            Err(Error::InvalidInput { name: "muy", .. })
        ));
        assert!(matches!(
            joukowski_cp(bad, bad, f64::NAN, f64::NAN),
            Err(Error::InvalidInput { name: "mux", .. })
        ));
        assert!(matches!(
            joukowski_cp(0.1, bad, f64::NAN, f64::NAN),
            Err(Error::InvalidInput { name: "muy", .. })
        ));
    }
    assert!(matches!(
        joukowski_point(0.1, 0.2, f64::INFINITY),
        Err(Error::InvalidInput { name: "theta", .. })
    ));
    assert!(matches!(
        joukowski_lift(0.1, 0.2, f64::NAN),
        Err(Error::InvalidInput { name: "alpha", .. })
    ));
    assert!(matches!(
        joukowski_cp(0.1, 0.2, f64::NAN, f64::INFINITY),
        Err(Error::InvalidInput { name: "alpha", .. })
    ));
    assert!(matches!(
        joukowski_cp(0.1, 0.2, 0.0, f64::INFINITY),
        Err(Error::InvalidInput { name: "theta", .. })
    ));
    assert_eq!(joukowski_cp(0.0_f64, 0.0, 0.0, 0.0), Err(Error::NotFinite));
}
