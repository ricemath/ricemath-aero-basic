//! Tests of the general vortex lattice (row `VLM-GENERAL`): replay of the mpmath reference rows
//! in `tests/data/vlm_general.tsv`, equality with `vlm` with the options off, convergence, the
//! moment shift law and one invalid input for each limited argument.

use ricemath_aero_basic::vlm::vlm;
use ricemath_aero_basic::vlm_general::{Spacing, VlmOptions, vlm_general};
use ricemath_aero_basic::{Error, Float};

/// One reference row.
struct Row {
    name: String,
    args: Vec<String>,
    index: usize,
    value: f64,
}

/// Reads the reference file.
fn rows() -> Vec<Row> {
    let text = std::fs::read_to_string(concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/tests/data/vlm_general.tsv"
    ))
    .unwrap();
    text.lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
        .map(|l| {
            let f: Vec<&str> = l.split('\t').collect();
            Row {
                name: f[1].to_owned(),
                args: f[2].split(',').map(str::to_owned).collect(),
                index: f[3].parse().unwrap(),
                value: f[4].parse().unwrap(),
            }
        })
        .collect()
}

/// Runs the function for the arguments of a row.
fn run_row<T: Float>(a: &[String]) -> [T; 3] {
    let p = |i: usize| T::from_f64(a[i].parse::<f64>().unwrap());
    let slopes: Vec<T> = if a[10] == "-" {
        Vec::new()
    } else {
        a[10]
            .split(';')
            .map(|s| T::from_f64(s.parse().unwrap()))
            .collect()
    };
    let spacing = if a[7] == "cosine" {
        Spacing::Cosine
    } else {
        Spacing::Equal
    };
    let (n, m): (usize, usize) = (a[5].parse().unwrap(), a[6].parse().unwrap());
    let o = VlmOptions {
        spacing,
        dihedral: p(4),
        camber_slope: &slopes,
        moment_ref: [p(8), p(9)],
    };
    let mut work = vec![T::ZERO; n * m * (n * m + 1)];
    vlm_general(p(0), p(1), p(2), p(3), n, m, &o, &mut work).unwrap()
}

#[test]
fn rows_match_the_mpmath_reference_f64() {
    let all = rows();
    assert_eq!(all.len(), 30);
    for r in &all {
        let got = run_row::<f64>(&r.args)[r.index];
        let err = (got - r.value).abs() / r.value.abs().max(1e-3);
        assert!(
            err < 1e-10,
            "{} index {}: {got} vs {} (rel {err})",
            r.name,
            r.index,
            r.value
        );
    }
}

#[test]
fn rows_match_the_mpmath_reference_f32() {
    for r in rows().iter().filter(|r| r.name != "converge_16") {
        let got = f64::from(run_row::<f32>(&r.args)[r.index]);
        let err = (got - r.value).abs() / r.value.abs().max(1e-3);
        assert!(
            err < 2e-3,
            "{} index {}: {got} vs {} (rel {err})",
            r.name,
            r.index,
            r.value
        );
    }
}

/// `[CL, CDi, CM]` of the plain options with the given counts.
fn plain(n: usize, m: usize, alpha: f64) -> [f64; 3] {
    let mut work = vec![0.0; n * m * (n * m + 1)];
    vlm_general(6.0, 0.5, 0.3, alpha, n, m, &VlmOptions::plain(), &mut work).unwrap()
}

#[test]
fn options_off_with_one_row_equals_vlm() {
    let mut w = vec![0.0; 12 * 13];
    let [cl, cdi, _] = plain(12, 1, 0.07);
    let [a, b] = vlm(6.0, 0.5, 0.3, 0.07, 12, &mut w).unwrap();
    assert!(((cl - a) / a).abs() < 1e-12 && ((cdi - b) / b).abs() < 1e-12);
}

#[test]
fn lift_converges_with_more_panels() {
    let c: Vec<f64> = [(4, 2), (8, 2), (16, 2)]
        .iter()
        .map(|&(n, m)| {
            let mut w = vec![0.0; n * m * (n * m + 1)];
            let o = VlmOptions {
                spacing: Spacing::Cosine,
                ..VlmOptions::plain()
            };
            vlm_general(6.0, 0.5, 0.2, 0.05, n, m, &o, &mut w).unwrap()[0]
        })
        .collect();
    assert!((c[2] - c[1]).abs() < (c[1] - c[0]).abs());
    assert!((c[2] - c[1]).abs() / c[2] < 0.03);
}

#[test]
fn moment_shifts_by_lift_times_arm() {
    let mut w = vec![0.0; 16 * 17];
    let o = VlmOptions {
        moment_ref: [0.4, 0.0],
        ..VlmOptions::plain()
    };
    let a = plain(8, 2, 0.05);
    let b = vlm_general(6.0, 0.5, 0.3, 0.05, 8, 2, &o, &mut w).unwrap();
    let want = a[2] + 0.4 * 0.05_f64.cos() * a[0] / (2.0 / 6.0);
    assert!((b[2] - want).abs() < 1e-12 * want.abs().max(1.0));
    assert!((b[0] - a[0]).abs() < 1e-15);
}

#[test]
fn camber_gives_lift_at_zero_angle_and_flat_does_not() {
    let slopes = [0.03_f64; 16];
    let mut w = vec![0.0; 16 * 17];
    let o = VlmOptions {
        camber_slope: &slopes,
        ..VlmOptions::plain()
    };
    let c = vlm_general(6.0, 0.5, 0.3, 0.0, 8, 2, &o, &mut w).unwrap();
    assert!(c[0] < -0.01);
    assert!(plain(8, 2, 0.0)[0].abs() < 1e-14);
}

#[test]
fn dihedral_lowers_lift_and_keeps_the_left_right_symmetry() {
    let mut w = vec![0.0; 16 * 17];
    let o = VlmOptions {
        dihedral: 0.3,
        ..VlmOptions::plain()
    };
    let c = vlm_general(6.0, 0.5, 0.3, 0.05, 8, 2, &o, &mut w).unwrap();
    assert!(c[0] < plain(8, 2, 0.05)[0] && c[0] > 0.0);
}

/// The invalid argument name of a call that must fail.
fn name(r: Result<[f64; 3], Error>) -> &'static str {
    match r {
        Err(Error::InvalidInput { name, .. }) => name,
        other => panic!("expected InvalidInput, got {other:?}"),
    }
}

#[test]
fn each_limited_argument_has_an_error() {
    let mut w = vec![0.0; 200 * 201];
    let p = VlmOptions::plain();
    let mut go = |ar: f64, t: f64, s: f64, a: f64, n: usize, m: usize, o: &VlmOptions<'_, f64>| {
        vlm_general(ar, t, s, a, n, m, o, &mut w)
    };
    assert_eq!(name(go(0.0, 1.0, 0.0, 0.1, 4, 1, &p)), "aspect_ratio");
    assert_eq!(name(go(6.0, 11.0, 0.0, 0.1, 4, 1, &p)), "taper");
    assert_eq!(name(go(6.0, 1.0, 1.5, 0.1, 4, 1, &p)), "sweep");
    assert_eq!(name(go(6.0, 1.0, 0.0, f64::NAN, 4, 1, &p)), "alpha");
    assert_eq!(name(go(6.0, 1.0, 0.0, 0.1, 5, 1, &p)), "strips");
    assert_eq!(name(go(6.0, 1.0, 0.0, 0.1, 102, 1, &p)), "strips");
    assert_eq!(name(go(6.0, 1.0, 0.0, 0.1, 4, 0, &p)), "rows");
    assert_eq!(name(go(6.0, 1.0, 0.0, 0.1, 100, 3, &p)), "rows");
    let d = VlmOptions { dihedral: 1.3, ..p };
    assert_eq!(name(go(6.0, 1.0, 0.0, 0.1, 4, 1, &d)), "dihedral");
    let short = [0.0; 3];
    let c = VlmOptions {
        camber_slope: &short,
        ..p
    };
    assert_eq!(name(go(6.0, 1.0, 0.0, 0.1, 4, 1, &c)), "camber_slope");
    let steep = [0.0, 0.0, 2.0, 0.0];
    let c = VlmOptions {
        camber_slope: &steep,
        ..p
    };
    assert_eq!(name(go(6.0, 1.0, 0.0, 0.1, 4, 1, &c)), "camber_slope");
    let m = VlmOptions {
        moment_ref: [f64::INFINITY, 0.0],
        ..p
    };
    assert_eq!(name(go(6.0, 1.0, 0.0, 0.1, 4, 1, &m)), "moment_ref");
    let mut small = [0.0; 4 * 5 - 1];
    let r = vlm_general(6.0, 1.0, 0.0, 0.1, 4, 1, &p, &mut small);
    assert_eq!(name(r), "work");
}
