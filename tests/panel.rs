//! Replay and physical-property tests of the Hess-Smith panel method.
mod common;

use common::Case;
use ricemath_aero_basic::panel::hess_smith;
use ricemath_aero_basic::{Error, Float, TrailingEdge, naca4_surface};

fn panel<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let count = (c.arg_count() - 1) / 2;
    let nodes: Vec<[T; 2]> = (0..count)
        .map(|i| [c.arg(1 + 2 * i), c.arg(2 + 2 * i)])
        .collect();
    let n = count.saturating_sub(1);
    let mut work = vec![T::ZERO; (n + 1) * (n + 2)];
    let mut cp = vec![T::ZERO; n];
    let mut result = hess_smith(&nodes, c.arg(0), &mut work, &mut cp)?.to_vec();
    result.extend(cp);
    Ok(result)
}

#[test]
fn panel_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("hess_smith", panel);
    let b = common::replay::<f32, _>("hess_smith", panel);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (56, 4, 56, 4));
}

fn nodes(m: f64, n: u32) -> Vec<[f64; 2]> {
    (0..=n)
        .map(|k| {
            let step = k.abs_diff(n / 2);
            let x = (core::f64::consts::PI * f64::from(step) / f64::from(n))
                .sin()
                .powi(2);
            let [xu, yu, xl, yl] = naca4_surface(m, 0.4, 0.12, x, TrailingEdge::Closed).unwrap();
            if k <= n / 2 { [xl, yl] } else { [xu, yu] }
        })
        .collect()
}

fn solution(nodes: &[[f64; 2]], alpha: f64) -> ([f64; 3], Vec<f64>) {
    let n = nodes.len() - 1;
    let mut work = vec![0.0; (n + 1) * (n + 2)];
    let mut cp = vec![0.0; n];
    let result = hess_smith(nodes, alpha, &mut work, &mut cp).unwrap();
    (result, cp)
}

#[test]
fn symmetric_lift_and_stagnation_pressure() {
    let nodes = nodes(0.0, 40);
    let (zero, cp) = solution(&nodes, 0.0);
    assert!(zero[0].abs() < 1e-12 && zero[1].abs() < 1e-12);
    let maximum = cp.into_iter().fold(f64::NEG_INFINITY, f64::max);
    assert!(maximum > 0.5 && maximum < 1.0, "{maximum}");
    let (middle, _) = solution(&nodes, 0.05);
    let (high, _) = solution(&nodes, 0.1);
    assert!(zero[0] < middle[0] && middle[0] < high[0]);
}

#[test]
fn pressure_and_circulation_lift_agree() {
    let (lift, _) = solution(&nodes(0.02, 80), 0.07);
    assert!((lift[0] - lift[1]).abs() < 0.03 * lift[0].abs());
}

#[test]
fn invalid_inputs_follow_argument_order() {
    let valid = nodes(0.0, 40);
    let mut work = vec![0.0; 41 * 42];
    let mut cp = vec![0.0; 40];
    let cases = [
        hess_smith(&valid[..3], f64::NAN, &mut [], &mut []),
        hess_smith(&[[0.0; 2]; 4], 0.0, &mut work, &mut cp),
        hess_smith(&valid, f64::NAN, &mut [], &mut []),
        hess_smith(&valid, 0.0, &mut [], &mut []),
        hess_smith(&valid, 0.0, &mut work, &mut []),
    ];
    for (result, expected) in cases
        .into_iter()
        .zip(["nodes", "nodes", "alpha", "work", "cp"])
    {
        assert!(matches!(result, Err(Error::InvalidInput { name, .. }) if name == expected));
    }
    let mut nonfinite = valid;
    nonfinite[1][0] = f64::INFINITY;
    assert!(matches!(
        hess_smith(&nonfinite, 0.0, &mut work, &mut cp),
        Err(Error::InvalidInput { name: "nodes", .. })
    ));
}

#[test]
fn assembly_overflow_is_not_finite() {
    let nodes = [
        [1e308, 0.0],
        [1e308, 1e292],
        [1e308 - 1e292, 0.0],
        [1e308, 0.0],
    ];
    assert_eq!(
        hess_smith(&nodes, 0.0, &mut [0.0; 20], &mut [0.0; 3]),
        Err(Error::NotFinite)
    );
}

#[test]
fn surplus_work_is_untouched() {
    let nodes = nodes(0.0, 40);
    let mut work = vec![0.0; 41 * 42 + 1];
    work[41 * 42] = f64::NAN;
    hess_smith(&nodes, 0.0, &mut work, &mut [0.0; 40]).unwrap();
    assert!(work[41 * 42].is_nan());
}
