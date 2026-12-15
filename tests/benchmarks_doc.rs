//! Checks that docs/benchmarks.md keeps its table format and that the README explains the feature `simd`.

const DOC: &str = include_str!("../docs/benchmarks.md");
const README: &str = include_str!("../README.md");
const FUNCTIONS: [&str; 3] = ["naca4_thickness", "naca4_camber", "elliptic_wing"];
const SIZES: [&str; 3] = ["64", "1000", "100000"];

/// Given the document, when the table rows are read, then each function has the three sizes and three numbers.
#[test]
fn table_has_three_measurements_per_function() {
    let rows: Vec<Vec<&str>> = DOC
        .lines()
        .filter(|l| l.starts_with("| `") && l.matches('|').count() == 6)
        .map(|l| l.trim_matches('|').split('|').map(str::trim).collect())
        .collect();
    assert_eq!(rows.len(), 9);
    for f in FUNCTIONS {
        let name = format!("`{f}`");
        for s in SIZES {
            let row = rows
                .iter()
                .find(|r| r.first() == Some(&name.as_str()) && r.get(1) == Some(&s))
                .expect("row");
            for v in row.iter().skip(2) {
                assert!(
                    v == &"n/a" || v.parse::<f64>().is_ok_and(|x| x > 0.0),
                    "{v}"
                );
            }
        }
    }
}

/// Given the document, when it is read, then it has the command, the compiler and the processor family.
#[test]
fn document_has_command_compiler_and_family() {
    assert!(DOC.contains("cargo bench --features simd --bench batch"));
    assert!(DOC.contains("Compiler: rustc"));
    assert!(DOC.contains("Processor family:"));
}

/// Given the README, when it is read, then it shows the feature and says that results have the same bits.
#[test]
fn readme_explains_the_feature() {
    assert!(README.contains("features = [\"simd\"]"));
    assert!(README.contains("same bits"));
}
