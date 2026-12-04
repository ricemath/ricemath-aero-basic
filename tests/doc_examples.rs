//! Executable README examples and checks that documentation covers the crate root.

mod common;

use common::Case;
use ricemath_aero_basic::{Error, Float, TrailingEdge, naca4_surface};

/// Given the crate root exports, when reading the index, then each function has one row.
#[test]
fn readme_indexes_every_root_function() {
    let readme = include_str!("../README.md");
    let root = include_str!("../src/lib.rs");
    let mut count = 0;
    for line in root.lines().filter(|line| line.starts_with("pub use ")) {
        let Some((_, names)) = line.split_once("::") else {
            continue;
        };
        for name in names
            .trim_matches(['{', '}', ';'])
            .split(',')
            .map(str::trim)
            .filter(|name| name.starts_with(char::is_lowercase))
        {
            assert_eq!(readme.matches(&format!("| `{name}` | ")).count(), 1);
            count += 1;
        }
    }
    assert_eq!(
        readme
            .lines()
            .filter(|line| line.starts_with("| `"))
            .count(),
        count
    );
}

/// Given README Rust blocks, when examples change, then their bodies still match these tests.
#[test]
fn readme_rust_blocks_match_tests() {
    let readme = include_str!("../README.md");
    let tests = include_str!("doc_examples.rs")
        .split_whitespace()
        .collect::<String>();
    let mut count = 0;
    for block in readme.split("```rust\n").skip(1) {
        let closed = block.split_once("```");
        assert!(closed.is_some(), "Rust block must close");
        let (body, _) = closed.unwrap_or_default();
        assert!(tests.contains(&body.split_whitespace().collect::<String>()));
        count += 1;
    }
    assert_eq!(count, 1);
}

/// Given NACA 2412 parameters, when computing surface points, then upper lies above lower.
#[test]
fn readme_quick_start_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, TrailingEdge, naca4_surface};

    // NACA 2412: camber, camber position, thickness and sample position in chord units.
    let m = 0.02_f64;
    let p = 0.4;
    let t = 0.12;
    let x = 0.3;
    let [xu, yu, xl, yl] = naca4_surface(m, p, t, x, TrailingEdge::Open)?;
    assert!(xu < xl && yu > yl);
    Ok::<(), Error>(())
}

/// Replay all surface fixture methods for the API used in the quick start.
fn surface<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca4_surface(
        c.arg(0),
        c.arg(1),
        c.arg(2),
        c.arg(3),
        c.trailing_edge().unwrap_or(TrailingEdge::Open),
    )?
    .to_vec())
}

/// Given both float types, when replaying the example API, then O and X bounds hold.
#[test]
fn readme_surface_fixture_routes() {
    common::replay::<f64, _>("naca4_surface", surface);
    common::replay::<f32, _>("naca4_surface", surface);
}
