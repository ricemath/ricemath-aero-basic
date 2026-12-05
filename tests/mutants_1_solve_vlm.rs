//! Mutation regressions for exact boundaries and observable solver buffer behavior.

mod common;

use common::Case;
use ricemath_aero_basic::{
    Error, Float, joukowski_lift, naca4_camber, naca5_camber, naca5_constants, solve_dense, vlm,
};

fn lift<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(joukowski_lift(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

#[test]
fn lift_reference_rows() {
    assert!(common::replay::<f64, _>("joukowski_lift", lift).rows > 0);
    assert!(common::replay::<f32, _>("joukowski_lift", lift).rows > 0);
}

#[test]
fn equal_pivot_magnitudes_keep_the_first_row() {
    // Given equal-magnitude candidates, when solved, then the first row stays first.
    // x = 1 and -x + y = 0 have the exact solution x = y = 1.
    let mut a = [1.0_f64, 0.0, 1.0, -1.0, 1.0, 0.0];
    solve_dense(&mut a, 2).unwrap();
    assert_eq!(a[0].to_bits(), 1.0_f64.to_bits());
    assert_eq!(a[2].to_bits(), 1.0_f64.to_bits());
    assert_eq!(a[5].to_bits(), 1.0_f64.to_bits());
}

#[test]
fn naca4_branch_point_uses_the_trailing_segment() {
    // Given a positive p whose square underflows, when x = p, then yc = m and slope = 0.
    let p = f64::MIN_POSITIVE;
    let [yc, slope] = naca4_camber(0.125, p, p).unwrap();
    assert_eq!(yc.to_bits(), 0.125_f64.to_bits());
    assert_eq!(slope.to_bits(), 0.0_f64.to_bits());
}

#[test]
fn naca5_branch_point_has_the_trailing_segment_slope() {
    // Given the computed join, when sampled there and at the trailing edge,
    // then the linear trailing segment has exactly the same slope at both points.
    for p in [0.05_f64, 0.15, 0.4] {
        let [m, _] = naca5_constants(0.3, p).unwrap();
        let [_, join] = naca5_camber(0.3, p, m).unwrap();
        let [_, trailing] = naca5_camber(0.3, p, 1.0).unwrap();
        assert_eq!(join.to_bits(), trailing.to_bits());
    }
}

#[test]
fn vlm_accepts_extra_workspace_without_touching_the_tail() {
    // Given an extra work element, when solving, then results match an exact-sized buffer.
    let mut exact = [0.0_f64; 6];
    let mut extra = [0.0_f64; 7];
    extra[6] = 123.0;
    let expected = vlm(6.0, 1.0, 0.0, 0.1, 2, &mut exact).unwrap();
    let actual = vlm(6.0, 1.0, 0.0, 0.1, 2, &mut extra).unwrap();
    assert_eq!(actual.map(f64::to_bits), expected.map(f64::to_bits));
    assert_eq!(extra[6].to_bits(), 123.0_f64.to_bits());
}
