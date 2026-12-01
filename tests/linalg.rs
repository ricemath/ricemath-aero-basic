//! Tests of the dense solve (seed): the replay of every fixture row with the routes O and X,
//! and route P properties.

mod common;

use common::Case;
use ricemath_aero_basic::{Error, Float, solve_dense};

/// One `solve_dense` row: `args` = the augmented matrix row by row (`n (n + 1)` values).
fn solve<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let len = c.arg_count();
    let n = (1..=len).find(|n| n * (n + 1) == len).unwrap_or(0);
    let mut a: Vec<T> = (0..len).map(|i| c.arg(i)).collect();
    solve_dense(&mut a, n)?;
    Ok(a.chunks_exact(n + 1).map(|r| r[n]).collect())
}

#[test]
fn solve_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("solve_dense", solve);
    let b = common::replay::<f32, _>("solve_dense", solve);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (31, 4, 31, 4));
}

#[test]
fn residual_is_small() {
    let m = [[4.0_f64, -1.0, 0.5], [1.0, 3.0, -2.0], [0.25, 2.0, 5.0]];
    let b = [1.0_f64, -2.0, 3.0];
    let mut a: Vec<f64> = m
        .iter()
        .zip(b)
        .flat_map(|(r, v)| r.iter().copied().chain([v]))
        .collect();
    solve_dense(&mut a, 3).unwrap();
    let x: Vec<f64> = a.chunks_exact(4).map(|r| r[3]).collect();
    for (r, v) in m.iter().zip(b) {
        let s: f64 = r.iter().zip(&x).map(|(p, q)| p * q).sum();
        assert!((s - v).abs() < 1e-14);
    }
}
