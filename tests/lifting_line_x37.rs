//! Asymmetric, nonlinear and swept lifting-line items against mpmath values
//! (`tests/reference/lifting_line_x37.py`), and properties.

mod common;

use common::Case;
use ricemath_aero_basic::lifting_line::{
    lifting_line, lifting_line_asymmetric, lifting_line_nonlinear, swept_lift_slope,
};
use ricemath_aero_basic::{Error, Float};

const REFERENCE: &str = include_str!("reference/lifting_line_x37.tsv");
const ALPHA: [f64; 4] = [-0.5, 0.15, 0.25, 0.9];
const CL: [f64; 4] = [-3.0, 0.9, 1.2, 1.2];

fn rows(name: &str) -> Vec<Vec<f64>> {
    REFERENCE
        .lines()
        .map(|line| line.split('\t').collect::<Vec<_>>())
        .filter(|cells| cells[0] == name)
        .map(|cells| cells[1..].iter().map(|c| c.parse().unwrap()).collect())
        .collect()
}

fn close<T: Float>(got: &[T], want: &[f64], relative: f64) {
    for (g, w) in got.iter().zip(want) {
        let g = g.to_f64();
        assert!((g - w).abs() <= relative * w.abs(), "{g} != {w}");
    }
}

fn convert<T: Float, const N: usize>(values: &[f64]) -> [T; N] {
    core::array::from_fn(|i| T::from_f64(values[i]))
}

fn count(value: f64) -> usize {
    format!("{value}").parse().unwrap()
}

fn asymmetric<T: Float>(relative: f64) {
    let all = rows("asymmetric");
    assert_eq!(all.len(), 3);
    for r in all {
        let n = count(r[9]);
        let mut work = vec![T::ZERO; n * (n + 1)];
        let got = lifting_line_asymmetric(convert(&r[0..5]), convert(&r[5..9]), n, &mut work);
        close(&got.unwrap(), &r[10..], relative);
    }
}

fn nonlinear<T: Float>(relative: f64) {
    let all = rows("nonlinear");
    assert_eq!(all.len(), 2);
    let alpha: [T; 4] = convert(&ALPHA);
    let cl: [T; 4] = convert(&CL);
    for r in all {
        let n = count(r[4]);
        let mut work = vec![T::ZERO; 2 * n];
        let got = lifting_line_nonlinear(convert(&r[0..4]), &alpha, &cl, n, &mut work);
        close(&got.unwrap(), &r[5..], relative);
    }
}

fn sweep<T: Float>(relative: f64) {
    let all = rows("sweep");
    assert_eq!(all.len(), 3);
    for r in all {
        let [ar, angle, a0]: [T; 3] = convert(&r);
        close(
            &[swept_lift_slope(ar, angle, a0).unwrap()],
            &r[3..],
            relative,
        );
    }
}

fn wing<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let n = c.count().unwrap_or(0);
    let mut work = vec![T::ZERO; (n * (n + 1)).max(1)];
    let [ar, taper, root, washout, a0] = core::array::from_fn(|i| c.arg(i));
    Ok(lifting_line(ar, taper, root, washout, a0, n, &mut work)?.to_vec())
}

#[test]
fn symmetric_rows_still_replay() {
    let a = common::replay::<f64, _>("lifting_line", wing);
    assert_eq!(a.rows, 31);
}

#[test]
fn reference_values_f64_and_f32() {
    asymmetric::<f64>(1e-11);
    asymmetric::<f32>(2e-4);
    nonlinear::<f64>(1e-11);
    nonlinear::<f32>(2e-4);
    sweep::<f64>(1e-14);
    sweep::<f32>(1e-6);
}

#[test]
fn zero_control_equals_the_symmetric_wing_and_controls_are_antisymmetric() {
    let wing = [8.0, 0.5, 0.08, 0.02, 6.2];
    let mut work = [0.0_f64; 600];
    let [cl, cdi, _] = lifting_line(8.0, 0.5, 0.08, 0.02, 6.2, 10, &mut work).unwrap();
    let [cl2, cdi2, roll] = lifting_line_asymmetric(wing, [0.0; 4], 19, &mut work).unwrap();
    close(&[cl2, cdi2], &[cl, cdi], 1e-12);
    assert!(roll.abs() < 1e-15);
    let plus = lifting_line_asymmetric(wing, [0.1, 0.5, 1.0, 0.0], 19, &mut work).unwrap();
    let minus = lifting_line_asymmetric(wing, [-0.1, 0.5, 1.0, 0.0], 19, &mut work).unwrap();
    close(&plus, &[minus[0], minus[1], -minus[2]], 1e-12);
    assert!(plus[2] > 0.0);
}

#[test]
fn a_straight_section_curve_equals_the_linear_wing() {
    let mut work = [0.0_f64; 600];
    let [cl, cdi, _] = lifting_line(9.0, 0.3, 0.1, 0.03, 6.0, 8, &mut work).unwrap();
    let table = ([-1.0, 1.0], [-6.0, 6.0]);
    let got = lifting_line_nonlinear([9.0, 0.3, 0.1, 0.03], &table.0, &table.1, 15, &mut work);
    close(&got.unwrap(), &[cl, cdi], 1e-11);
    let zero = lifting_line_nonlinear([9.0, 0.3, 0.0, 0.0], &table.0, &table.1, 15, &mut work);
    assert!(zero.unwrap().iter().all(|v| v.abs() <= 0.0));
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
    for (control, n, len, want) in [
        ([f64::NAN, 0.0, 1.0, 0.0], 4, 60, "aileron"),
        ([0.1, -0.1, 1.0, 0.0], 4, 60, "eta_inner"),
        ([0.1, 0.5, 0.4, 0.0], 4, 60, "eta_outer"),
        ([0.1, 0.0, 1.0, f64::INFINITY], 4, 60, "roll_rate"),
        ([0.1, 0.0, 1.0, 0.0], 1, 60, "n"),
        ([0.1, 0.0, 1.0, 0.0], 4, 19, "work"),
    ] {
        let got = lifting_line_asymmetric(wing, control, n, &mut work[..len]);
        assert_eq!(name(got), want);
    }
    let wing = [8.0, 0.5, 0.1, 0.0];
    for (alpha, cl, n, len, want) in [
        (&[0.0][..], &[0.0][..], 4, 60, "alpha_table"),
        (&[0.0, 0.0], &[0.0, 1.0], 4, 60, "alpha_table"),
        (&[0.0, 1.0], &[0.0], 4, 60, "cl_table"),
        (&[0.0, 1.0], &[1.0, 0.0], 4, 60, "cl_table"),
        (&[0.0, 1.0], &[0.0, 1.0], 0, 60, "n"),
        (&[0.0, 1.0], &[0.0, 1.0], 4, 7, "work"),
        (&[0.5, 1.0], &[0.0, 1.0], 4, 60, "alpha_table"),
    ] {
        let got = lifting_line_nonlinear(wing, alpha, cl, n, &mut work[..len]);
        assert_eq!(name(got), want);
    }
    assert_eq!(name(swept_lift_slope(0.0, 0.0, 6.0)), "aspect_ratio");
    assert_eq!(name(swept_lift_slope(6.0, 1.5, 6.0)), "sweep");
    assert_eq!(name(swept_lift_slope(6.0, 0.0, 0.0)), "a0");
}
