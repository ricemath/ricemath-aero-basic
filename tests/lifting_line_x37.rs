//! X37 lifting-line items against `tests/reference/lifting_line_x37.py`, and properties.

use ricemath_aero_basic::lifting_line::{
    lifting_line, lifting_line_asymmetric, lifting_line_nonlinear, swept_lift_slope,
};
use ricemath_aero_basic::{Error, Float};

fn close<T: Float>(got: &[T], want: &[f64], relative: f64) {
    for (g, w) in got.iter().zip(want) {
        let g = g.to_f64();
        assert!((g - w).abs() <= relative * w.abs(), "{g} != {w}");
    }
}

fn convert<T: Float, const N: usize>(values: &[f64]) -> [T; N] {
    core::array::from_fn(|i| T::from_f64(values[i]))
}

fn replay<T: Float>(relative: f64, exact: f64) {
    let alpha: [T; 4] = convert(&[-0.5, 0.15, 0.25, 0.9]);
    let cl: [T; 4] = convert(&[-3.0, 0.9, 1.2, 1.2]);
    let mut work = vec![T::ZERO; 1000];
    let rows = include_str!("reference/lifting_line_x37.tsv").lines();
    for line in rows.filter(|line| !line.starts_with('#')) {
        let (name, rest) = line.split_once('\t').unwrap();
        let r: Vec<f64> = rest.split('\t').map(|c| c.parse().unwrap()).collect();
        let n = |i: usize| format!("{}", r[i]).parse::<usize>().unwrap();
        if name == "asymmetric" {
            let (wing, control) = (convert(&r[0..5]), convert(&r[5..9]));
            let got = lifting_line_asymmetric(wing, control, n(9), &mut work);
            close(&got.unwrap(), &r[10..], relative);
        } else if name == "nonlinear" {
            let got = lifting_line_nonlinear(convert(&r[0..4]), &alpha, &cl, n(4), &mut work);
            close(&got.unwrap(), &r[5..], relative);
        } else {
            let [ar, angle, a0]: [T; 3] = convert(&r);
            close(&[swept_lift_slope(ar, angle, a0).unwrap()], &r[3..], exact);
        }
    }
}

#[test]
fn reference_values_f64_and_f32() {
    replay::<f64>(1e-11, 1e-14);
    replay::<f32>(2e-4, 1e-6);
}

#[test]
fn zero_control_and_a_straight_curve_equal_the_linear_symmetric_wing() {
    let wing = [8.0, 0.5, 0.08, 0.02, 6.2];
    let mut work = [0.0_f64; 600];
    let [cl, cdi, _] = lifting_line(8.0, 0.5, 0.08, 0.02, 6.2, 10, &mut work).unwrap();
    let [cl2, cdi2, roll] = lifting_line_asymmetric(wing, [0.0; 4], 19, &mut work).unwrap();
    close(&[cl2, cdi2], &[cl, cdi], 1e-12);
    assert!(roll.abs() < 1e-15);
    let straight = [8.0, 0.5, 0.08, 0.02];
    let got = lifting_line_nonlinear(straight, &[-1.0, 1.0], &[-6.2, 6.2], 19, &mut work);
    close(&got.unwrap(), &[cl, cdi], 1e-11);
}

fn name<R: core::fmt::Debug>(result: Result<R, Error>) -> &'static str {
    match result.unwrap_err() {
        Error::InvalidInput { name, .. } => name,
        other => panic!("{other}"),
    }
}

#[test]
fn input_errors_name_the_argument() {
    let mut work = [0.0_f64; 60];
    let wing = [8.0, 0.5, 0.1, 0.0, 6.0];
    let mut bad = |c, n, len| name(lifting_line_asymmetric(wing, c, n, &mut work[..len]));
    assert_eq!(bad([f64::NAN, 0.0, 1.0, 0.0], 4, 60), "aileron");
    assert_eq!(bad([0.1, -0.1, 1.0, 0.0], 4, 60), "eta_inner");
    assert_eq!(bad([0.1, 0.5, 0.4, 0.0], 4, 60), "eta_outer");
    assert_eq!(bad([0.1, 0.0, 1.0, f64::INFINITY], 4, 60), "roll_rate");
    assert_eq!(bad([0.1, 0.0, 1.0, 0.0], 1, 60), "n");
    assert_eq!(bad([0.1, 0.0, 1.0, 0.0], 4, 23), "work");
    let mut bad = |a, c| {
        name(lifting_line_nonlinear(
            [8.0, 0.5, 0.1, 0.0],
            a,
            c,
            4,
            &mut work,
        ))
    };
    assert_eq!(bad(&[0.0], &[0.0]), "alpha_table");
    assert_eq!(bad(&[0.0, 0.0], &[0.0, 1.0]), "alpha_table");
    assert_eq!(bad(&[0.0, 1.0], &[0.0]), "cl_table");
    assert_eq!(bad(&[0.0, 1.0], &[1.0, 0.0]), "cl_table");
    assert_eq!(bad(&[0.5, 1.0], &[0.0, 1.0]), "alpha_table");
    assert_eq!(name(swept_lift_slope(0.0, 0.0, 6.0)), "aspect_ratio");
    assert_eq!(name(swept_lift_slope(6.0, 1.5, 6.0)), "sweep");
    assert_eq!(name(swept_lift_slope(6.0, 0.0, 0.0)), "a0");
}
