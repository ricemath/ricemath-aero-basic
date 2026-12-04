//! Executable README and guide examples, checked against their published Rust blocks.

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

/// Given the five task guides, when Rust blocks are read, then each body runs below.
#[test]
fn guide_rust_blocks_match_tests() {
    let guides = [
        include_str!("../docs/guide/naca-airfoil-coordinates.md"),
        include_str!("../docs/guide/thin-airfoil-lift-and-moment.md"),
        include_str!("../docs/guide/joukowski-airfoil-lift-and-pressure.md"),
        include_str!("../docs/guide/hess-smith-airfoil-pressure.md"),
        include_str!("../docs/guide/wing-lift-and-induced-drag.md"),
    ];
    let tests = include_str!("doc_examples.rs")
        .split_whitespace()
        .collect::<String>();
    for guide in guides {
        let mut count = 0;
        for block in guide.split("```rust\n").skip(1) {
            let closed = block.split_once("```");
            assert!(closed.is_some(), "Rust block must close");
            let (body, _) = closed.unwrap_or_default();
            assert!(tests.contains(&body.split_whitespace().collect::<String>()));
            count += 1;
        }
        assert_eq!(count, 1, "each guide has one executable example");
    }
}

/// Given valid naca airfoil coordinates inputs, when called, then results satisfy the model checks.
#[test]
fn naca_airfoil_coordinates_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, TrailingEdge, naca4_nodes, naca4_surface, naca5_surface};
    use std::io::Write;

    let (m, p, t, x) = (0.02_f64, 0.4, 0.12, 0.3); // Chord fractions: NACA 2412.
    let four = naca4_surface(m, p, t, x, TrailingEdge::Closed)?;
    let five = naca5_surface(0.3, 0.15, t, x, TrailingEdge::Closed)?;
    let mut nodes = [[0.0; 2]; 25]; // 24 panels; coordinates in chord units.
    naca4_nodes(m, p, t, TrailingEdge::Closed, &mut nodes)?;
    assert!(four[1] > four[3] && five[1] > five[3]);
    assert!(nodes.iter().flatten().all(|value| value.is_finite()));
    assert!(
        writeln!(
            std::io::stdout(),
            "4-digit {four:?}; 5-digit {five:?}; nodes {nodes:?}"
        )
        .is_ok()
    );
    Ok::<(), Error>(())
}

/// Given valid thin airfoil lift and moment inputs, when called, then results satisfy the model checks.
#[test]
fn thin_airfoil_lift_and_moment_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, thin_naca4, thin_naca4_fourier};
    use std::io::Write;

    let (m, p, alpha) = (0.02_f64, 0.4, 0.1); // Camber fractions; incidence in rad.
    let [alpha_l0, cl, cm_le, cm_c4] = thin_naca4(m, p, alpha)?;
    let a1 = thin_naca4_fourier(m, p, 1)?;
    assert!(cl > 0.0 && alpha_l0 < 0.0);
    assert!((cm_le - (cm_c4 - cl / 4.0)).abs() <= f64::EPSILON);
    assert!(
        writeln!(
            std::io::stdout(),
            "alpha_l0={alpha_l0} rad; cl={cl}; cm_le={cm_le}; cm_c4={cm_c4}; A1={a1}"
        )
        .is_ok()
    );
    Ok::<(), Error>(())
}

/// Given valid joukowski airfoil lift and pressure inputs, when called, then results satisfy the model checks.
#[test]
fn joukowski_airfoil_lift_and_pressure_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, joukowski_cp, joukowski_lift, joukowski_point};
    use std::io::Write;

    let (mux, muy) = (0.1_f64, 0.05); // Offsets in map length units.
    let (alpha, theta) = (0.1, core::f64::consts::FRAC_PI_2); // Radians.
    let point = joukowski_point(mux, muy, theta)?;
    let [cl, chord, gamma] = joukowski_lift(mux, muy, alpha)?;
    let cp = joukowski_cp(mux, muy, alpha, theta)?;
    assert!(cl > 0.0 && chord > 0.0 && cp.is_finite());
    assert!((cl - 2.0 * gamma / chord).abs() <= f64::EPSILON);
    assert!(
        writeln!(
            std::io::stdout(),
            "point={point:?}; cl={cl}; chord={chord}; gamma={gamma}; cp={cp}"
        )
        .is_ok()
    );
    Ok::<(), Error>(())
}

/// Given valid hess smith airfoil pressure inputs, when called, then results satisfy the model checks.
#[test]
fn hess_smith_airfoil_pressure_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, TrailingEdge, hess_smith, naca4_nodes};
    use std::io::Write;

    let mut nodes = [[0.0_f64; 2]; 25]; // 24 panels in chord units.
    naca4_nodes(0.02, 0.4, 0.12, TrailingEdge::Closed, &mut nodes)?;
    let mut work = [0.0; 25 * 26];
    let mut cp = [0.0; 24];
    let alpha = 0.0698; // Radians.
    let [cl_circulation, cl_pressure, cm_origin] = hess_smith(&nodes, alpha, &mut work, &mut cp)?;
    assert!(cl_circulation > 0.5 && cl_circulation < 1.2);
    assert!(cp.iter().all(|value| value.is_finite()));
    assert!(writeln!(std::io::stdout(), "cl_circulation={cl_circulation}; cl_pressure={cl_pressure}; cm_origin={cm_origin}; cp={cp:?}").is_ok());
    Ok::<(), Error>(())
}

/// Given valid wing lift and induced drag inputs, when called, then results satisfy the model checks.
#[test]
fn wing_lift_and_induced_drag_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, elliptic_wing, lifting_line, vlm};
    use std::io::Write;

    let (aspect_ratio, taper, alpha) = (8.0_f64, 0.4, 0.1); // Ratios; incidence in rad.
    let a0 = 2.0 * core::f64::consts::PI; // Section lift slope per radian.
    let elliptic = elliptic_wing(aspect_ratio, a0, alpha)?;
    let mut work = [0.0; 8 * 9]; // n = 8 for both solvers; overwritten on each call.
    let [cl, cdi, e] = lifting_line(aspect_ratio, taper, alpha, 0.0, a0, 8, &mut work)?;
    let swept = vlm(aspect_ratio, taper, 0.2, alpha, 8, &mut work)?; // Sweep in rad.
    assert!(cl > 0.0 && cdi > 0.0 && e > 0.0 && e <= 1.0);
    assert!(elliptic[0] > 0.0 && swept[0] > 0.0);
    assert!(
        writeln!(
            std::io::stdout(),
            "elliptic={elliptic:?}; lifting_line CL={cl}, CDi={cdi}, e={e}; vlm={swept:?}"
        )
        .is_ok()
    );
    Ok::<(), Error>(())
}

/// Given documented edge inputs, when evaluated, then invalid inputs and undefined results are reported.
#[test]
fn guide_edge_inputs_return_documented_results() -> Result<(), Error> {
    use ricemath_aero_basic::{
        elliptic_wing, hess_smith, joukowski_cp, lifting_line, naca4_nodes, naca5_surface,
        thin_naca4, thin_naca4_fourier, vlm,
    };

    let symmetric = thin_naca4(0.0_f32, 0.0, 0.1)?;
    assert!((symmetric[1] - 2.0 * core::f32::consts::PI * 0.1).abs() <= f32::EPSILON);
    assert!(matches!(
        thin_naca4_fourier(0.02_f64, 0.4, 0),
        Err(Error::InvalidInput { name: "n", .. })
    ));
    assert!(matches!(
        naca5_surface(0.3_f64, 0.0, 0.12, 0.3, TrailingEdge::Closed),
        Err(Error::InvalidInput { name: "p", .. })
    ));
    assert!(matches!(
        joukowski_cp(0.0_f64, 0.0, 0.0, 0.0),
        Err(Error::NotFinite)
    ));
    let mut nodes = [[0.0_f64; 2]; 5];
    naca4_nodes(0.0, 0.0, 0.12, TrailingEdge::Closed, &mut nodes)?;
    assert!(matches!(
        hess_smith(&nodes, 0.1, &mut [], &mut [0.0; 4]),
        Err(Error::InvalidInput { name: "work", .. })
    ));
    let mut work = [0.0_f64; 6];
    let a0 = 2.0 * core::f64::consts::PI;
    assert!(matches!(
        lifting_line(8.0, 0.4, 0.0, 0.0, a0, 2, &mut work),
        Err(Error::NotFinite)
    ));
    assert!(
        elliptic_wing(8.0, a0, 0.0)?
            .iter()
            .all(|value| value.abs() <= f64::EPSILON)
    );
    assert!(matches!(
        vlm(8.0, 0.4, 0.0, 0.1, 3, &mut work),
        Err(Error::InvalidInput { name: "n", .. })
    ));
    Ok(())
}
