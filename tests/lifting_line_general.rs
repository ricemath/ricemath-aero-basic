//! Full-span linear and nonlinear lifting-line reference and property tests.

mod common;

use common::Case;
use ricemath_aero_basic::lifting_line_general::{lifting_line_general, lifting_line_nonlinear};
use ricemath_aero_basic::{Error, Float, lifting_line};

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

fn generated_references<T: Float>() {
    // Given independent O and X solutions, when either solver runs, then every component meets its bound.
    let data = include_str!("data/lifting_line_general.tsv");
    let mut rows = 0;
    for line in data.lines().filter(|line| !line.starts_with('#')).skip(1) {
        let fields: Vec<_> = line.split('\t').collect();
        let args: Vec<T> = fields[3]
            .split(',')
            .map(|s| T::from_f64(s.parse().unwrap()))
            .collect();
        let alpha = &args[4..];
        let mut work = vec![T::ZERO; alpha.len() * (alpha.len() + 1)];
        let actual = if fields[0] == "lifting_line_general" {
            lifting_line_general(args[0], args[1], alpha, args[2], &mut work).unwrap()
        } else {
            lifting_line_nonlinear(
                args[0],
                args[1],
                alpha,
                |_, a| args[2] * a / (T::ONE + args[3] * a * a),
                [T::from_f64(0.025), T::EPSILON * T::from_f64(0.5)],
                20000,
                &mut work,
            )
            .unwrap()
        };
        let index: usize = fields[4].parse().unwrap();
        let oracle: f64 = fields[5].parse().unwrap();
        let coarse: f64 = fields[6].parse().unwrap();
        let k: f64 = fields[7].parse().unwrap();
        let bound = k * T::EPSILON.to_f64() * oracle.abs().max(0.01);
        assert!(
            (actual[index].to_f64() - oracle).abs() <= bound,
            "{line}: got {:?}, bound {bound}",
            actual[index]
        );
        assert!((oracle - coarse).abs() <= 1e-10 * oracle.abs().max(1.0));
        rows += 1;
    }
    assert_eq!(rows, 63);
}

#[test]
fn independent_references_f64_and_f32() {
    generated_references::<f64>();
    generated_references::<f32>();
}

#[test]
fn bounded_arguments_and_nonfinite_curve() {
    // Given invalid bounded inputs, when called, then errors identify the first argument.
    let mut work = [0.0; 20];
    for (ar, taper, alpha, slope, name) in [
        (0.0, 0.4, vec![0.1], 6.0, "aspect_ratio"),
        (f64::INFINITY, 0.4, vec![0.1], 6.0, "aspect_ratio"),
        (8.0, -0.1, vec![0.1], 6.0, "taper"),
        (8.0, 10.1, vec![0.1], 6.0, "taper"),
        (8.0, f64::NAN, vec![0.1], 6.0, "taper"),
        (8.0, 0.4, vec![], 6.0, "alpha"),
        (8.0, 0.4, vec![0.1; 501], 6.0, "alpha"),
        (8.0, 0.4, vec![f64::NAN], 6.0, "alpha"),
        (8.0, 0.4, vec![0.1], 0.0, "a0"),
        (8.0, 0.4, vec![0.1], f64::NAN, "a0"),
    ] {
        assert!(
            matches!(lifting_line_general(ar, taper, &alpha, slope, &mut work),
            Err(Error::InvalidInput { name: got, .. }) if got == name)
        );
        if name != "a0" {
            assert!(
                matches!(lifting_line_nonlinear(ar, taper, &alpha, |_, a| a, [0.1, 1e-10], 100, &mut work),
                Err(Error::InvalidInput { name: got, .. }) if got == name)
            );
        }
    }
    for (iteration, steps, name) in [
        ([0.0, 1e-10], 100, "damping"),
        ([1.1, 1e-10], 100, "damping"),
        ([f64::NAN, 1e-10], 100, "damping"),
        ([0.1, 0.0], 100, "tolerance"),
        ([0.1, f64::INFINITY], 100, "tolerance"),
        ([0.1, 1e-10], 0, "max_steps"),
    ] {
        assert!(
            matches!(lifting_line_nonlinear(8.0, 0.4, &[0.1], |_, a| a, iteration, steps, &mut work),
            Err(Error::InvalidInput { name: got, .. }) if got == name)
        );
    }
    assert!(matches!(
        lifting_line_general(8.0, 0.4, &[0.1; 4], 6.0, &mut work[..19]),
        Err(Error::InvalidInput { name: "work", .. })
    ));
    assert!(matches!(
        lifting_line_nonlinear(
            8.0,
            0.4,
            &[0.1; 4],
            |_, a| a,
            [0.1, 1e-10],
            100,
            &mut work[..7]
        ),
        Err(Error::InvalidInput { name: "work", .. })
    ));
    assert_eq!(
        lifting_line_nonlinear(
            8.0,
            0.4,
            &[0.1],
            |_, _| f64::NAN,
            [0.1, 1e-10],
            100,
            &mut work
        ),
        Err(Error::NotFinite)
    );
    assert_eq!(
        lifting_line_nonlinear(8.0, 0.4, &[0.1], |_, a| 6.0 * a, [0.1, 1e-10], 1, &mut work),
        Err(Error::NotConverged { steps: 1 })
    );
    assert_eq!(
        lifting_line_general(f64::MIN_POSITIVE, 1.0, &[f64::MAX], f64::MAX, &mut work),
        Err(Error::InvalidInput {
            name: "a",
            reason: "must be finite"
        })
    );
}

#[test]
fn station_dependent_curve_and_undamped_residual() {
    // Given a station-dependent linear curve, when iterating, then it matches equivalent incidence offsets.
    let mut work = [456.0; 20];
    let a = lifting_line_nonlinear(
        8.0,
        0.4,
        &[0.1; 3],
        |j, angle| {
            let offset = f64::from(u32::try_from(j).unwrap()) * 0.01;
            6.0 * (angle + offset)
        },
        [0.1, 1e-13],
        3000,
        &mut work,
    )
    .unwrap();
    assert_eq!(&work[6..], &[456.0; 14]);
    let b = lifting_line_general(8.0, 0.4, &[0.1, 0.11, 0.12], 6.0, &mut work).unwrap();
    for (a, b) in a.into_iter().zip(b) {
        assert!((a - b).abs() < 1e-10);
    }
    // A tiny damped update must not masquerade as convergence while station residuals are large.
    assert_eq!(
        lifting_line_nonlinear(
            8.0,
            0.4,
            &[0.1],
            |_, a| 6.0 * a,
            [1e-30, 1e-12],
            2,
            &mut work
        ),
        Err(Error::NotConverged { steps: 2 })
    );
}
