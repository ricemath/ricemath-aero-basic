//! Exact inputs and existing native f32 forms preserve the plain aerodynamic API.

mod common;
mod number_forms_support;
#[path = "tool_present/mod.rs"]
mod tool_present;

use common::Case;
use ricemath_aero_basic::ExactNumber;
use ricemath_aero_basic::airspeed::{dynamic_pressure_from_tas_ratio, knots_to_ms_ratio};
use ricemath_aero_basic::viscosity::kinematic_viscosity_ratio;
use ricemath_aero_basic::{Error, Float, Fraction, TrailingEdge, naca4_nodes, naca4_nodes_ratio};
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

fn tool(root: &Path, args: &[&str]) -> (bool, String) {
    let path = root.join("tools/gen_number_forms.py");
    let run = Command::new("python3")
        .arg("-I")
        .arg(path)
        .args(args)
        .output()
        .unwrap();
    let text = [run.stdout, run.stderr].concat();
    (run.status.success(), String::from_utf8(text).unwrap())
}

#[test]
fn an_integer_that_f64_cannot_hold_is_refused() {
    let limit = 9_007_199_254_740_992_i64;
    assert_eq!(limit.to_f64(), Some(9_007_199_254_740_992.0));
    assert_eq!(9_007_199_254_740_993_i64.to_f64(), None);
    assert_eq!(u64::MAX.to_f64(), None);
    assert_eq!(i32::MIN.to_f64(), Some(-2_147_483_648.0));
    assert_eq!(7_u32.to_f64(), Some(7.0));
    assert_eq!(
        (1, 3).to_f64(),
        Fraction::new(1, 3).and_then(Fraction::to_float)
    );
    assert_eq!((1, 0).to_f64(), None);
}

#[test]
fn the_check_finds_a_new_function_and_an_open_cell() {
    let here = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !here.join("tools").is_dir() {
        eprintln!("SKIP: repository tools are not present in the packaged crate");
        return;
    }
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let root = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("number-forms");
    let _ = fs::remove_dir_all(&root);
    for folder in ["src", "tools"] {
        fs::create_dir_all(root.join(folder)).unwrap();
    }
    for script in [
        "tools/gen_number_forms.py",
        "tools/gen_capi_number_forms.py",
    ] {
        fs::copy(here.join(script), root.join(script)).unwrap();
    }
    let source = root.join("src/a.rs");
    let one =
        "/// `half(1.0)`\npub fn half(x: f64) -> Result<f64, Error> {}\n\npub fn half_u() {}\n";
    fs::write(&source, one).unwrap();
    let (ok, message) = tool(&root, &["--write", "a"]);
    assert!(ok, "{message}");
    assert_eq!(
        tool(&root, &["--check"]),
        (
            true,
            "number forms: ok, 1 modules; without a list: none\n".into()
        )
    );

    let text = fs::read_to_string(&source).unwrap();
    fs::write(
        &source,
        format!("{text}\npub fn twice(x: f64) -> f64 {{}}\n"),
    )
    .unwrap();
    let (ok, message) = tool(&root, &["--check"]);
    assert!(!ok && message.contains("a.tsv: is old"), "{message}");
    let (ok, message) = tool(&root, &["--write", "a"]);
    assert!(ok, "{message}");
    let (ok, message) = tool(&root, &["--check"]);
    assert!(
        !ok && message.contains("twice: replace the `?`"),
        "{message}"
    );
    fs::remove_dir_all(&root).unwrap();
}

fn thickness<T: Float>(case: &Case) -> Result<Vec<T>, Error> {
    ricemath_aero_basic::naca4_thickness(case.arg(0), case.arg(1), case.trailing_edge().unwrap())
        .map(|value| vec![value])
}

#[test]
fn plain_thickness_keeps_all_fixture_routes() {
    common::replay("naca4_thickness", thickness::<f64>);
    common::replay("naca4_thickness", thickness::<f32>);
}

#[test]
fn integers_and_ratios_give_exact_results() {
    assert_eq!(knots_to_ms_ratio(3600_i32), Ok(Fraction::from_int(1852)));
    assert_eq!(
        dynamic_pressure_from_tas_ratio(10_u64, (6, 5)),
        Ok(Fraction::from_int(60))
    );
    assert_eq!(
        kinematic_viscosity_ratio((1, 50000), 2_i64),
        Ok(Fraction::new(1, 100_000).unwrap())
    );
    assert!(knots_to_ms_ratio((1, 0)).is_err());
    assert!(kinematic_viscosity_ratio(1_u32, 0_i32).is_err());
    assert!(dynamic_pressure_from_tas_ratio(-1_i64, 1_i32).is_err());
}

#[test]
fn node_output_matches_plain_bits_and_refuses_inexact_integers() {
    let mut exact = [[0.0; 2]; 9];
    let mut plain = exact;
    naca4_nodes_ratio((1, 50), (2, 5), (3, 25), TrailingEdge::Open, &mut exact).unwrap();
    naca4_nodes(0.02, 0.4, 0.12, TrailingEdge::Open, &mut plain).unwrap();
    for (actual, expected) in exact.into_iter().flatten().zip(plain.into_iter().flatten()) {
        assert_eq!(actual.to_bits(), expected.to_bits());
    }
    let before = exact;
    assert!(
        naca4_nodes_ratio(
            9_007_199_254_740_993_i64,
            0_i32,
            (3, 25),
            TrailingEdge::Open,
            &mut exact,
        )
        .is_err()
    );
    assert_eq!(exact, before);
}

#[test]
fn generated_names_do_not_hide_handwritten_forms() {
    let names = number_forms_support::generated_names();
    assert!(names.contains("naca4_nodes_ratio"));
    assert!(!names.contains("naca4_nodes"));
    assert!(!names.contains("naca4_thickness_u"));
}
