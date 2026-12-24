//! The examples on the guide page for numbers with an uncertainty give the output on the page.

const PAGE: &str = include_str!("../docs/guide/numbers-with-an-uncertainty.md");

/// The text between the first `open` marker and the next closing fence.
fn block<'a>(page: &'a str, open: &str) -> &'a str {
    let rest = page.split(open).nth(1).unwrap_or("");
    rest.split("```").next().unwrap_or("")
}

/// Run the code of the Rust block on the page; `println!` writes to `out`.
fn example() -> Result<String, Box<dyn core::error::Error>> {
    use core::fmt::Write;

    let mut out = String::new();
    use ricemath_aero_basic::naca4::naca4_thickness_u;
    use ricemath_aero_basic::uncertain::Measured;
    use ricemath_aero_basic::{TrailingEdge, naca4_thickness};
    let plain = naca4_thickness(0.12_f64, 0.3, TrailingEdge::Open)?;
    let t = Measured::new(0.12_f64, 0.01)?;
    let x = Measured::new(0.3, 0.0)?;
    let r = naca4_thickness_u(t, x, TrailingEdge::Open)?;
    writeln!(out, "plain: {plain}")?;
    writeln!(out, "uncertain: {r}")?;
    writeln!(out, "same bits: {}", r.value.to_bits() == plain.to_bits())?;
    Ok(out)
}

/// Given the page example, when it runs, then its output equals the output block on the page.
#[test]
fn guide_example_prints_documented_output() -> Result<(), Box<dyn core::error::Error>> {
    assert_eq!(example()?, block(PAGE, "```text\n"));
    Ok(())
}

/// Given the Rust block on the page, when compared with this test, then it is the same code.
#[test]
fn guide_rust_block_is_the_tested_code() {
    let tests: String = include_str!("doc_uncertainty.rs")
        .split_whitespace()
        .collect();
    let page = block(PAGE, "```rust\n")
        .replace("println!(", "writeln!(out,")
        .replace(");", ")?;");
    let body: String = page.split_whitespace().collect();
    assert!(!body.is_empty());
    assert!(tests.contains(&body));
}
