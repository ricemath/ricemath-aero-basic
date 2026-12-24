//! Checks that docs/expansion/x38-boundary-layers-thwaites-int.md matches `src/thwaites.rs`.

const DOC: &str = include_str!("../docs/expansion/x38-boundary-layers-thwaites-int.md");
const SRC: &str = include_str!("../src/thwaites.rs");
const ABBREVIATIONS: [&str; 6] = ["cb", "l", "h", "h1", "f", "cf"];

fn public_signatures() -> Vec<String> {
    SRC.lines()
        .filter(|l| l.starts_with("pub fn "))
        .map(|l| l.trim_end_matches(" {").to_string())
        .collect()
}

/// Given the doc, when read, then each function has a status of built, already present or left out.
#[test]
fn every_function_has_a_status() {
    let names = [
        "thwaites_theta",
        "thwaites_lambda",
        "thwaites_l_cb",
        "thwaites_h_cb",
        "kp_delta_star_ratio",
        "kp_theta_ratio",
        "kp_wall_shear_parameter",
        "head_h1_cb",
        "head_entrainment_f_cb",
        "ludwieg_tillmann_cf",
        "thwaites_tabulated_l",
        "second_published_fit",
        "viscous_coupling",
    ];
    for n in names {
        let head = format!("### {n}\n\n- Status: ");
        let at = DOC.find(&head).expect(n);
        let rest = DOC.get(at + head.len()..).expect("tail");
        assert!(
            rest.starts_with("built")
                || rest.starts_with("left out")
                || rest.starts_with("already present"),
            "{n}"
        );
    }
}

/// Given the doc and the source, when compared, then each public function has its signature in the doc.
#[test]
fn signatures_match_the_crate() {
    let sigs = public_signatures();
    assert_eq!(sigs.len(), 10);
    for s in sigs {
        assert!(DOC.contains(&format!("`{s}`")), "{s}");
    }
}

/// Given the doc, when each built function is read, then it has units, range and citation lines.
#[test]
fn each_function_shows_units_range_and_citation() {
    for line in ["- Units: ", "- Valid range: ", "- Citation: "] {
        assert!(DOC.matches(line).count() >= 13, "{line}");
    }
    assert!(DOC.matches("- Test reference: ").count() >= 10);
}

/// Given the doc, when the abbreviation table is read, then each abbreviation of a function name is defined.
#[test]
fn abbreviations_are_named() {
    for a in ABBREVIATIONS {
        assert!(DOC.contains(&format!("| `{a}` |")), "{a}");
    }
}
