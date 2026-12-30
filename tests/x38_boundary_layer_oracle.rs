//! x38 boundary-layer oracle: fixture coverage, PROVENANCE entry, MANIFEST sha and reproducibility.
use std::fs;
use std::path::PathBuf;
use std::process::Command;

mod tool_present;
use tool_present::tool_present;

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn read(rel: &str) -> String {
    fs::read_to_string(root().join(rel)).unwrap_or_default()
}

/// A joined file, as `tools/parts.py` makes it from its parts (it is not in git).
fn joined(name: &str) -> String {
    let out = Command::new("python3")
        .args(["-I", "tools/parts.py", "--show", name])
        .current_dir(root())
        .output()
        .expect("python3 runs tools/parts.py");
    assert!(out.status.success(), "tools/parts.py --show {name} failed");
    String::from_utf8(out.stdout).unwrap()
}

const FUNCTIONS: [&str; 4] = [
    "head_h1_cb",
    "head_entrainment_f_cb",
    "ludwieg_tillmann_cf",
    "thwaites_l_cb",
];

fn rows(text: &str, function: &str) -> Vec<Vec<String>> {
    text.lines()
        .filter(|l| !l.starts_with('#') && l.starts_with(function))
        .map(|l| l.split('\t').map(str::to_owned).collect())
        .collect()
}

fn has_case(fixture: &str, function: &str, case: &str) -> bool {
    rows(fixture, function)
        .iter()
        .any(|r| r.get(1).map(String::as_str) == Some(case))
}

#[test]
fn oracle_writes_independent_rows_for_the_four_functions() {
    let generator = read("tools/oracle/x38_boundary_layer.py");
    assert_ne!(generator, "");
    assert!(!generator.contains("ricemath"));
    assert!(!generator.contains("cargo"));
    let fixture = read("tests/fixtures/x38_boundary_layer.tsv");
    for f in FUNCTIONS {
        assert!(!rows(&fixture, f).is_empty(), "no rows for {f}");
    }
}

#[test]
fn fixture_rows_cover_the_valid_range() {
    let fixture = read("tests/fixtures/x38_boundary_layer.tsv");
    for f in ["head_h1_cb", "head_entrainment_f_cb"] {
        assert!(has_case(&fixture, f, "edge_min"), "{f}: edge_min");
        assert!(has_case(&fixture, f, "edge_max"), "{f}: edge_max");
        assert!(has_case(&fixture, f, "interior"), "{f}: interior");
    }
    assert!(
        has_case(&fixture, "thwaites_l_cb", "edge_min")
            && has_case(&fixture, "thwaites_l_cb", "edge_max")
    );
    assert!(
        has_case(&fixture, "thwaites_l_cb", "interior_neg")
            && has_case(&fixture, "thwaites_l_cb", "interior_pos")
    );
    for c in [
        "edge_h_min_re_min",
        "edge_h_max_re_min",
        "edge_h_min_re_max",
        "edge_h_max_re_max",
        "interior",
    ] {
        assert!(has_case(&fixture, "ludwieg_tillmann_cf", c), "cf {c}");
    }
    for f in FUNCTIONS {
        for r in rows(&fixture, f) {
            assert_eq!(r.len(), 4);
            let ok = r
                .get(3)
                .and_then(|v| v.parse::<f64>().ok())
                .is_some_and(f64::is_finite);
            assert!(ok, "{f}: value not finite");
        }
    }
}

#[test]
fn provenance_names_the_method_source_for_each_function() {
    let p = joined("PROVENANCE.md");
    let entry = p.split("## x38 boundary-layer oracle").nth(1).unwrap_or("");
    assert!(entry.contains("PROPOSED for owner approval"));
    assert!(entry.contains("tools/oracle/x38_boundary_layer.py"));
    for f in FUNCTIONS {
        let pat = format!("| `{f}` |");
        let line = entry.lines().find(|l| l.starts_with(&pat)).unwrap_or("");
        assert!(line.contains("(19"), "{f}: no author and year");
        assert!(
            line.contains("Boundary")
                || line.contains("Reibungsschichten")
                || line.contains("Entrainment"),
            "{f}: no title"
        );
    }
    let m = read("tests/fixtures/MANIFEST");
    let sha = m
        .lines()
        .find(|l| l.ends_with("tests/fixtures/x38_boundary_layer.tsv"))
        .and_then(|l| l.split_whitespace().next())
        .unwrap_or("none");
    assert!(entry.contains(sha), "fixture sha256 not in PROVENANCE.md");
}

#[test]
fn manifest_carries_the_oracle_generator_sha() {
    let m = read("tests/fixtures/MANIFEST");
    let line = m
        .lines()
        .find(|l| l.ends_with("tools/oracle/x38_boundary_layer.py"))
        .unwrap_or("");
    let sha = line.split_whitespace().next().unwrap_or("");
    assert_eq!(sha.len(), 64);
    let out = Command::new("sha256sum")
        .arg(root().join("tools/oracle/x38_boundary_layer.py"))
        .output();
    if let Ok(o) = out {
        let s = String::from_utf8_lossy(&o.stdout).into_owned();
        assert_eq!(s.split_whitespace().next(), Some(sha));
    }
    // the three seed generator lines and the two seed fixture lines are still listed
    for name in ["formulas.py", "mirror.py", "gen_fixtures.py"] {
        assert!(
            m.lines()
                .any(|l| l.ends_with(&format!("tools/oracle/{name}")))
        );
    }
}

#[test]
fn oracle_output_is_reproducible() {
    if !tool_present("python3", "--version") {
        return;
    }
    let a = std::env::temp_dir().join("x38_oracle_a.tsv");
    let b = std::env::temp_dir().join("x38_oracle_b.tsv");
    for p in [&a, &b] {
        let run = Command::new("python3")
            .current_dir(root())
            .args([
                "-I",
                "tools/oracle/x38_boundary_layer.py",
                "--no-manifest",
                "--out",
            ])
            .arg(p)
            .output();
        match run {
            Ok(o) if o.status.success() => {}
            Ok(o) => {
                assert!(
                    String::from_utf8_lossy(&o.stderr).contains("No module named 'mpmath'"),
                    "oracle failed: {}",
                    String::from_utf8_lossy(&o.stderr)
                );
                let _ = std::io::Write::write_all(
                    &mut std::io::stderr(),
                    "SKIP: oracle replay needs Python with mpmath\n".as_bytes(),
                );
                return;
            }
            Err(error) => {
                let _ = std::io::Write::write_all(
                    &mut std::io::stderr(),
                    format!("SKIP: cannot start python3 for oracle replay: {error}\n").as_bytes(),
                );
                return;
            }
        }
    }
    let ta = fs::read(&a).unwrap_or_default();
    let tb = fs::read(&b).unwrap_or_default();
    assert!(ta.len() > 10);
    assert_eq!(ta, tb);
}
