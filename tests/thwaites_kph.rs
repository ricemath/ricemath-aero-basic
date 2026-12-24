//! Karman-Pohlhausen, Head and Ludwieg-Tillmann functions of the `thwaites` module.
use ricemath_aero_basic::thwaites::*;

#[test]
fn kp_zero_gradient_exact_ratios() {
    // Pohlhausen quartic at Lambda = 0: delta*/delta = 3/10, theta/delta = 37/315.
    assert!((kp_delta_star_ratio(0.0_f64).unwrap() - 3.0 / 10.0).abs() < 1e-12);
    assert!((kp_theta_ratio(0.0_f64).unwrap() - 37.0 / 315.0).abs() < 1e-12);
    assert!((kp_wall_shear_parameter(0.0_f64).unwrap() - 2.0).abs() < 1e-12);
}

#[test]
fn kp_flat_plate_theta() {
    // Flat plate: delta^2 = (1260/37) nu x / U, so theta sqrt(U/(nu x)) = sqrt(46620/99225).
    // This is 0.68545; the task text quotes 0.686, which is a rounded value (1e-6 is not met).
    let r = kp_theta_ratio(0.0_f64).unwrap() * (1260.0_f64 / 37.0).sqrt();
    assert!((r - (46620.0_f64 / 99225.0).sqrt()).abs() < 1e-12);
    assert!((r - 0.686).abs() < 1e-3);
}

#[test]
fn kp_range_errors() {
    for l in [12.5_f64, -12.5, f64::NAN] {
        assert!(kp_delta_star_ratio(l).is_err());
        assert!(kp_theta_ratio(l).is_err());
        assert!(kp_wall_shear_parameter(l).is_err());
    }
    assert!(kp_theta_ratio(12.0_f64).is_ok());
    assert!(kp_wall_shear_parameter(-12.0_f64).unwrap().abs() < 1e-12);
}

/// Reference rows of the oracle fixture `tests/fixtures/x38_boundary_layer.tsv` for one function:
/// (case, arguments, value). Sources are in `PROVENANCE.md`, section "x38 boundary-layer oracle".
fn fixture_rows(function: &str) -> Vec<(String, Vec<f64>, f64)> {
    let path = concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/tests/fixtures/x38_boundary_layer.tsv"
    );
    let text = std::fs::read_to_string(path).unwrap();
    let rows: Vec<_> = text
        .lines()
        .filter(|l| !l.starts_with('#'))
        .map(|l| l.split('\t').collect::<Vec<_>>())
        .filter(|c| c.len() == 4 && c[0] == function)
        .map(|c| {
            let args = c[2].split(',').map(|v| v.parse().unwrap()).collect();
            (c[1].to_owned(), args, c[3].parse().unwrap())
        })
        .collect();
    assert!(rows.len() >= 4, "fixture rows missing for {function}");
    rows
}

/// Relative tolerance 1e-12 (absolute 1e-15 near zero); the fixture values are 50-digit mpmath results.
fn close(got: f64, want: f64) -> bool {
    (got - want).abs() <= 1e-12 * want.abs() + 1e-15
}

#[test]
fn head_h1_matches_oracle_rows() {
    // Source: Cebeci and Bradshaw (1977), fit of Head (1958) H1(H) (PROVENANCE.md).
    for (case, a, want) in fixture_rows("head_h1_cb") {
        let got = head_h1_cb(a[0]).unwrap();
        assert!(
            close(got, want),
            "head_h1_cb {case}: {got} vs {want} (Cebeci and Bradshaw 1977)"
        );
    }
}

#[test]
fn head_entrainment_matches_oracle_rows() {
    // Source: Head (1958), ARC R&M 3152 (PROVENANCE.md).
    for (case, a, want) in fixture_rows("head_entrainment_f_cb") {
        let got = head_entrainment_f_cb(a[0]).unwrap();
        assert!(
            close(got, want),
            "head_entrainment_f_cb {case}: {got} vs {want} (Head 1958)"
        );
    }
}

#[test]
fn ludwieg_tillmann_matches_oracle_rows() {
    // Source: Ludwieg and Tillmann (1949), Ing.-Arch. 17 (PROVENANCE.md).
    for (case, a, want) in fixture_rows("ludwieg_tillmann_cf") {
        let got = ludwieg_tillmann_cf(a[0], a[1]).unwrap();
        assert!(
            close(got, want),
            "ludwieg_tillmann_cf {case}: {got} vs {want} (Ludwieg and Tillmann 1949)"
        );
    }
}

#[test]
fn thwaites_l_matches_oracle_rows() {
    // Source: Cebeci and Bradshaw (1977), fit of Thwaites (1949) l(lambda) (PROVENANCE.md).
    for (case, a, want) in fixture_rows("thwaites_l_cb") {
        let got = thwaites_l_cb(a[0]).unwrap();
        assert!(
            close(got, want),
            "thwaites_l_cb {case}: {got} vs {want} (Cebeci and Bradshaw 1977)"
        );
    }
}

#[test]
fn thwaites_l_range_errors() {
    for l in [-0.0901_f64, 0.1001, f64::NAN] {
        assert!(thwaites_l_cb(l).is_err());
    }
}

#[test]
fn shape_errors() {
    assert!(head_h1_cb(1.0_f64).is_err());
    assert!(head_h1_cb(0.5_f64).is_err());
    assert!(head_h1_cb(f64::NAN).is_err());
    assert!(head_entrainment_f_cb(3.0_f64).is_err());
    assert!(ludwieg_tillmann_cf(1.0_f64, 1000.0).is_err());
    assert!(ludwieg_tillmann_cf(1.4_f64, 0.0).is_err());
    assert!(head_h1_cb(2.0_f32).is_ok());
}
