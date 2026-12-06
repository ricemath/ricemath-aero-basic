//! Independent SVERIF probes and retained fixture replay for both float types.
mod common;

use ricemath_aero_basic::{Error, Float, TrailingEdge, naca4_camber, naca4_thickness, solve_dense};

/// Given existing oracle rows, when replayed, then both target types retain their bounds.
#[test]
fn retained_oracle_routes() {
    fn run<T: Float>(c: &common::Case) -> Result<Vec<T>, Error> {
        Ok(vec![naca4_thickness(c.arg(0), c.arg(1), c.trailing_edge().unwrap())?])
    }
    common::replay::<f64, _>("naca4_thickness", run);
    common::replay::<f32, _>("naca4_thickness", run);
}

/// Given an unrepresentable dimension, when solving, then validation returns an error.
#[test]
#[ignore = "SVERIF F1: dense dimension addition can panic"]
fn dense_dimension_does_not_panic() {
    assert!(solve_dense::<f64>(&mut [], usize::MAX).is_err());
}

/// Given valid tiny p, when evaluating the nose, then camber and slope stay finite.
#[test]
#[ignore = "SVERIF F2: tiny positive p returns nonfinite Ok camber"]
fn tiny_camber_does_not_return_nonfinite_ok() {
    for result in [naca4_camber(0.1_f64, 1e-200, 0.0),
        naca4_camber(0.1_f32, f32::from_bits(1), 0.0).map(|a| a.map(f64::from))] {
        assert!(result.is_err() || result.unwrap().iter().all(|v| v.is_finite()));
    }
}

/// Given published decimal coefficients, when evaluating f32, then rounding occurs once.
#[test]
#[ignore = "SVERIF F3: published thickness coefficients evaluate in f32"]
fn thickness_f32_rounds_once() {
    let (t, x) = (0.17_f32, 0.43_f32);
    let t64 = f64::from(t);
    let x64 = f64::from(x);
    let y = 5.0 * t64 * (0.2969 * x64.sqrt() + x64 *
        (-0.1260 + x64 * (-0.3516 + x64 * (0.2843 - x64 * 0.1015))));
    assert_eq!(naca4_thickness(t, x, TrailingEdge::Open).unwrap().to_bits(),
        f32::from_f64(y).to_bits());
}
