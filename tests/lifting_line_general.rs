//! Full-span linear and nonlinear lifting-line reference and property tests.

mod common;

use common::Case;
use ricemath_aero_basic::{
    Error, Float, lifting_line, lifting_line_general, lifting_line_nonlinear,
};

fn symmetric<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let n = c.count().unwrap_or(1);
    let mut work = vec![T::ZERO; n * (n + 1)];
    Ok(lifting_line(
        c.arg(0),
        c.arg(1),
        c.arg(2),
        c.arg(3),
        c.arg(4),
        n,
        &mut work,
    )?
    .to_vec())
}

#[test]
fn existing_symmetric_references_are_preserved() {
    common::replay::<f64, _>("lifting_line", symmetric);
    common::replay::<f32, _>("lifting_line", symmetric);
}

#[test]
fn symmetric_linear_matches_existing_collocation() {
    // Given identical symmetric stations, when solving all terms, then the old odd terms agree.
    for half in [1_u32, 3, 8] {
        let n = 2 * half - 1;
        let alpha: Vec<_> = (1..=n)
            .map(|j| {
                let theta = f64::PI * f64::from(j) / f64::from(n + 1);
                0.1 - 0.03 * theta.cos().abs()
            })
            .collect();
        let mut work = vec![0.0; alpha.len() * (alpha.len() + 1)];
        let got = lifting_line_general(8.0, 0.4, &alpha, 6.0, &mut work).unwrap();
        let mut old = vec![0.0; usize::try_from(half * (half + 1)).unwrap()];
        let want = lifting_line(
            8.0,
            0.4,
            0.1,
            0.03,
            6.0,
            usize::try_from(half).unwrap(),
            &mut old,
        )
        .unwrap();
        assert!((got[0] - want[0]).abs() < 1e-14);
        assert!((got[1] - want[1]).abs() < 1e-14);
        assert!(got[2].abs() < 1e-14);
        let nonlinear = lifting_line_nonlinear(
            8.0,
            0.4,
            &alpha,
            |_, a| 6.0 * a,
            [0.05, 1e-13],
            2000,
            &mut work,
        )
        .unwrap();
        for (a, b) in got.iter().zip(nonlinear) {
            assert!((a - b).abs() < 1e-10);
        }
    }
}

#[test]
fn reflection_zero_loading_and_workspace_tail() {
    let alpha = [0.03, 0.06, 0.1, 0.12];
    let mut work = [123.0; 24];
    let a = lifting_line_general(8.0, 0.4, &alpha, 6.0, &mut work).unwrap();
    let b = lifting_line_general(8.0, 0.4, &[0.12, 0.1, 0.06, 0.03], 6.0, &mut work).unwrap();
    assert!((a[0] - b[0]).abs() < 1e-14 && (a[1] - b[1]).abs() < 1e-14);
    assert!((a[2] + b[2]).abs() < 1e-14 && a[2] > 0.0);
    assert_eq!(&work[20..], &[123.0; 4]);
    assert_eq!(
        lifting_line_general(8.0, 0.0, &[0.0], 6.0, &mut work).unwrap(),
        [0.0; 3]
    );
    assert_eq!(
        lifting_line_nonlinear(8.0, 1.0, &[0.0], |_, a| a, [1.0, 1e-12], 1, &mut work).unwrap(),
        [0.0; 3]
    );
}
