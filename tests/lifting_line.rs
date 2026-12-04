//! Replay of lifting-line and elliptic-wing fixtures and route P properties.

mod common;

use common::Case;
use ricemath_aero_basic::lifting_line::{elliptic_wing, lifting_line};
use ricemath_aero_basic::{Error, Float};

fn wing<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let n = c.count().unwrap_or(0);
    let mut work = vec![T::ZERO; (n * (n + 1)).max(1)];
    let values = lifting_line(
        c.arg(0),
        c.arg(1),
        c.arg(2),
        c.arg(3),
        c.arg(4),
        n,
        &mut work,
    )?;
    if c.arg::<T>(3).abs() <= T::ZERO {
        assert!(values[2] <= T::ONE);
    }
    Ok(values.to_vec())
}

fn elliptic<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(elliptic_wing(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

#[test]
fn lifting_line_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("lifting_line", wing);
    let b = common::replay::<f32, _>("lifting_line", wing);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (31, 7, 31, 7));
}

#[test]
fn elliptic_wing_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("elliptic_wing", elliptic);
    let b = common::replay::<f32, _>("elliptic_wing", elliptic);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (12, 3, 12, 3));
}

#[test]
fn induced_drag_identity_and_span_efficiency() {
    for ar in [2.0_f64, 8.0, 20.0] {
        for taper in [0.0, 0.4, 1.0, 10.0] {
            for washout in [0.0, 0.03] {
                let mut work = [0.0; 420];
                let [cl, cdi, e] =
                    lifting_line(ar, taper, 0.1, washout, 2.0 * f64::PI, 20, &mut work).unwrap();
                let drag = cl * cl / (f64::PI * ar * e);
                assert!((cdi - drag).abs() <= 1e-14 * drag.abs());
                assert!(e > 0.0 && e <= 1.0);
                if (ar - 8.0).abs() < f64::EPSILON
                    && (taper - 0.4).abs() < f64::EPSILON
                    && washout.abs() < f64::EPSILON
                {
                    assert!(e > 0.98);
                }
            }
        }
    }
}

#[test]
fn untwisted_lift_is_linear_in_angle() {
    let mut work = [0.0_f64; 420];
    let a = lifting_line(8.0, 0.4, 0.05, 0.0, 2.0 * f64::PI, 20, &mut work).unwrap();
    let b = lifting_line(8.0, 0.4, 0.1, 0.0, 2.0 * f64::PI, 20, &mut work).unwrap();
    assert!((b[0] - 2.0 * a[0]).abs() <= 8.0 * f64::EPSILON * b[0].abs());
}

#[test]
fn elliptic_drag_identity_including_zero_and_negative_lift() {
    for ar in [0.5_f64, 8.0, 100.0] {
        for alpha in [-0.1, 0.0, 0.1] {
            let [cl, cdi] = elliptic_wing(ar, 2.0 * f64::PI, alpha).unwrap();
            let drag = cl * cl / (f64::PI * ar);
            assert!((cdi - drag).abs() <= f64::EPSILON * drag.abs());
        }
    }
}

#[test]
fn invalid_inputs_are_checked_in_argument_order() {
    let mut work = [0.0_f64; 72];
    for (args, name) in [
        ([0.0, -0.1, f64::NAN, f64::NAN, 0.0], "aspect_ratio"),
        ([8.0, -0.1, f64::NAN, f64::NAN, 0.0], "taper"),
        ([8.0, 10.1, 0.1, 0.0, 6.0], "taper"),
        ([8.0, 0.4, f64::NAN, f64::NAN, 0.0], "alpha_root"),
        ([8.0, 0.4, 0.1, f64::INFINITY, 0.0], "washout"),
        ([8.0, 0.4, 0.1, 0.0, 0.0], "a0"),
    ] {
        let [ar, taper, alpha, washout, a0] = args;
        assert!(matches!(
            lifting_line(ar, taper, alpha, washout, a0, 8, &mut work),
            Err(Error::InvalidInput { name: got, .. }) if got == name
        ));
    }
    for n in [0, 501, usize::MAX] {
        assert!(matches!(
            lifting_line(8.0, 0.4, 0.1, 0.0, 6.0, n, &mut work),
            Err(Error::InvalidInput { name: "n", .. })
        ));
    }
    assert!(matches!(
        lifting_line(8.0, 0.4, 0.1, 0.0, 6.0, 8, &mut work[..71]),
        Err(Error::InvalidInput { name: "work", .. })
    ));
    assert_eq!(
        lifting_line(8.0, 0.4, 0.0, 0.0, 6.0, 8, &mut work),
        Err(Error::NotFinite)
    );
}

#[test]
fn single_term_and_extra_workspace() {
    let mut work = [123.0_f64; 4];
    let [cl, cdi, e] = lifting_line(8.0, 0.4, 0.1, 0.0, 6.0, 1, &mut work).unwrap();
    assert!(cl > 0.0 && cdi > 0.0 && (e - 1.0).abs() < f64::EPSILON);
    assert_eq!(work[2..], [123.0, 123.0]);
}
