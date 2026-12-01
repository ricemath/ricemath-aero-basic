//! Tests of the vortex lattice (row `VORTEX-LATTICE`): the replay of every fixture row with the
//! routes O and X, and route P properties.

mod common;

use common::Case;
use ricemath_aero_basic::vlm::vlm;
use ricemath_aero_basic::{Error, Float};

/// One `vlm` row: `args` = `aspect_ratio,taper,sweep,alpha`, method `n:<n>`.
fn lattice<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let n = c.count().unwrap_or(0);
    let mut work = vec![T::ZERO; (n * (n + 1)).max(1)];
    Ok(vlm(c.arg(0), c.arg(1), c.arg(2), c.arg(3), n, &mut work)?.to_vec())
}

/// Runs the lattice with a fresh work vector.
fn run(ar: f64, taper: f64, sweep: f64, alpha: f64, n: usize) -> [f64; 2] {
    let mut work = vec![0.0_f64; n * (n + 1)];
    vlm(ar, taper, sweep, alpha, n, &mut work).unwrap()
}

#[test]
fn vlm_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("vlm", lattice);
    let b = common::replay::<f32, _>("vlm", lattice);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (17, 5, 17, 5));
}

#[test]
fn cl_is_linear_in_sin_alpha() {
    let a = run(6.0, 0.5, 0.3, 0.05, 10)[0] / 0.05_f64.sin();
    let b = run(6.0, 0.5, 0.3, 0.1, 10)[0] / 0.1_f64.sin();
    assert!(((a - b) / a).abs() < 1e-13);
}

#[test]
fn cdi_is_proportional_to_cl_squared() {
    let [c1, d1] = run(6.0, 0.5, 0.3, 0.05, 10);
    let [c2, d2] = run(6.0, 0.5, 0.3, 0.1, 10);
    let (r1, r2) = (d1 / (c1 * c1), d2 / (c2 * c2));
    assert!(((r1 - r2) / r1).abs() < 1e-12);
}

#[test]
fn rectangular_wing_near_lifting_line_slope() {
    let alpha = 0.05_f64;
    let [cl, _] = run(20.0, 1.0, 0.0, alpha, 40);
    let want = 2.0 * core::f64::consts::PI * 20.0 / 22.0;
    assert!(((cl / alpha.sin() - want) / want).abs() < 0.1);
}

#[test]
fn sweep_reduces_lift() {
    assert!(run(6.0, 0.5, 0.5, 0.05, 10)[0] < run(6.0, 0.5, 0.0, 0.05, 10)[0]);
}

/// The name of the invalid argument of an error.
fn name(r: Result<[f64; 2], Error>) -> &'static str {
    match r {
        Err(Error::InvalidInput { name, .. }) => name,
        _ => "none",
    }
}

#[test]
fn input_errors() {
    let mut w = vec![0.0_f64; 110];
    assert_eq!(name(vlm(0.0, 0.5, 0.1, 0.1, 10, &mut w)), "aspect_ratio");
    assert_eq!(name(vlm(6.0, -1.0, 0.1, 0.1, 10, &mut w)), "taper");
    assert_eq!(name(vlm(6.0, 0.5, 1.5, 0.1, 10, &mut w)), "sweep");
    assert_eq!(name(vlm(6.0, 0.5, 0.1, f64::INFINITY, 10, &mut w)), "alpha");
    assert_eq!(name(vlm(6.0, 0.5, 0.1, 0.1, 7, &mut w)), "n");
    let mut short = vec![0.0_f64; 109];
    assert_eq!(name(vlm(6.0, 0.5, 0.1, 0.1, 10, &mut short)), "work");
}
