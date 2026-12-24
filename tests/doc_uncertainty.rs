//! The examples on the guide page for numbers with an uncertainty give the output on the page.

const PAGE: &str = include_str!("../docs/guide/numbers-with-an-uncertainty.md");

/// The text between the first `open` marker and the next closing fence.
fn block<'a>(page: &'a str, open: &str) -> &'a str {
    let rest = page.split(open).nth(1).unwrap_or("");
    rest.split("```").next().unwrap_or("")
}

/// Given the page example, when it runs, then its output equals the output block on the page.
#[test]
fn guide_example_prints_documented_output() {
    use core::fmt::Write;
    use ricemath_aero_basic::naca4::naca4_thickness_u;
    use ricemath_aero_basic::uncertain::Measured;
    use ricemath_aero_basic::{TrailingEdge, naca4_thickness};

    let mut out = String::new();
    let plain = naca4_thickness(0.12_f64, 0.3, TrailingEdge::Open).unwrap();
    let t = Measured::new(0.12_f64, 0.01).unwrap();
    let x = Measured::new(0.3, 0.0).unwrap();
    let r = naca4_thickness_u(t, x, TrailingEdge::Open).unwrap();
    writeln!(out, "plain: {plain}").unwrap();
    writeln!(out, "uncertain: {r}").unwrap();
    writeln!(out, "same bits: {}", r.value.to_bits() == plain.to_bits()).unwrap();
    let edge = Measured::new(0.995, 0.004).unwrap();
    let near = naca4_thickness_u(t, edge, TrailingEdge::Open).unwrap();
    writeln!(out, "near the end: {near}").unwrap();
    assert_eq!(out, block(PAGE, "```text\n"));
}

/// Given the Rust block on the page, when compared with this test, then it is the same code.
#[test]
fn guide_rust_block_is_the_tested_code() {
    let tests: String = include_str!("doc_uncertainty.rs")
        .lines()
        .filter(|line| !line.trim_start().starts_with("use "))
        .collect::<String>()
        .split_whitespace()
        .collect();
    let page: String = block(PAGE, "```rust\n")
        .lines()
        .filter(|line| !line.starts_with("use "))
        .map(|line| match line.strip_prefix("println!(") {
            Some(rest) => format!("writeln!(out, {}.unwrap();", rest.trim_end_matches(';')),
            None => line.to_string(),
        })
        .collect();
    let body: String = page.split_whitespace().collect();
    assert_ne!(body, "");
    assert!(tests.contains(&body));
}
