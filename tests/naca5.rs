//! Tests of the NACA 5-digit standard mean line: the replay of every fixture row with the
//! routes O and X, and route P properties.

mod common;

use common::Case;
use ricemath_aero_basic::naca5::{naca5_camber, naca5_constants, naca5_surface};
use ricemath_aero_basic::{Error, Float, TrailingEdge};

/// The trailing edge of the row (method `open` or `closed`).
fn te(c: &Case) -> TrailingEdge {
    c.trailing_edge().unwrap_or(TrailingEdge::Open)
}

/// One `naca5_constants` row: `args` = `design_cl,p`.
fn constants<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca5_constants(c.arg(0), c.arg(1))?.to_vec())
}

/// One `naca5_camber` row: `args` = `design_cl,p,x`.
fn camber<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca5_camber(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

/// One `naca5_surface` row: `args` = `design_cl,p,t,x`.
fn surface<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca5_surface(c.arg(0), c.arg(1), c.arg(2), c.arg(3), te(c))?.to_vec())
}

/// The name of an `InvalidInput` error.
fn input_name<T: core::fmt::Debug>(r: Result<T, Error>) -> &'static str {
    match r {
        Err(Error::InvalidInput { name, .. }) => name,
        other => panic!("expected InvalidInput, got {other:?}"),
    }
}

#[test]
fn naca5_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("naca5_constants", constants);
    let b = common::replay::<f32, _>("naca5_constants", constants);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (27, 5, 27, 5));
    let a = common::replay::<f64, _>("naca5_camber", camber);
    let b = common::replay::<f32, _>("naca5_camber", camber);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (74, 2, 74, 2));
    let a = common::replay::<f64, _>("naca5_surface", surface);
    let b = common::replay::<f32, _>("naca5_surface", surface);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (84, 4, 84, 4));
}

#[test]
fn slope_is_zero_at_the_largest_camber() {
    // The defining condition: dyc/dx = 0 at x = p.
    for p in [0.05_f64, 0.15, 0.25] {
        let [_, slope] = naca5_camber(0.3, p, p).unwrap();
        assert!(slope.abs() < 1e-13, "p={p} slope={slope:e}");
    }
}

#[test]
fn camber_scales_with_design_cl() {
    // yc is linear in design_cl. The floor design_cl/10 is the mean-line scale of the spec.
    for p in [0.05_f64, 0.15, 0.4] {
        for x in [0.0_f64, 1e-8, 0.1, p, 0.5, 1.0] {
            for (cl, cl2) in [(0.15_f64, 0.3_f64), (1.0, 2.0)] {
                let [y1, _] = naca5_camber(cl, p, x).unwrap();
                let [y2, _] = naca5_camber(cl2, p, x).unwrap();
                let scale = y2.abs().max(y1.abs()).max(cl2 / 10.0);
                let err = (y2 - 2.0 * y1).abs();
                assert!(
                    err <= 8.0 * f64::EPSILON * scale,
                    "p={p} x={x} cl={cl} err={err:e} scale={scale:e}"
                );
            }
        }
    }
}

#[test]
fn mean_line_is_continuous_at_m() {
    let design_cl = 0.3_f64;
    for p in [0.05_f64, 0.15, 0.25, 0.4] {
        let [m, k1] = naca5_constants(design_cl, p).unwrap();
        assert!(m > p && m < 1.0, "p={p} m={m}");
        let at = naca5_camber(design_cl, p, m).unwrap();
        // One bit below m takes the forward branch; x = m takes the rear branch.
        let below = naca5_camber(design_cl, p, f64::from_bits(m.to_bits() - 1)).unwrap();
        assert!(
            (at[0] - below[0]).abs() < 1e-15,
            "p={p} at={} below={}",
            at[0],
            below[0]
        );
        let c = k1 / 6.0;
        let d = m * m * (3.0 - m);
        let front = c * (m * (m * (m - 3.0 * m) + d));
        let back = (k1 * m * m * m / 6.0) * (1.0 - m);
        assert!(
            (front - back).abs() < 1e-15,
            "p={p} front={front} back={back}"
        );
        assert!((at[0] - back).abs() < 1e-15, "p={p}");
    }
}

#[test]
fn constants_of_the_230_mean_line() {
    // Computed values. The printed NACA table rounds them differently.
    let [m, k1] = naca5_constants(0.3_f64, 0.15).unwrap();
    assert!((m - 0.202_682).abs() < 1e-6, "m={m}");
    assert!((k1 - 15.919_65).abs() < 1e-4, "k1={k1}");
}

/// Rejected `f64` inputs name the argument, and the first failure wins.
fn rejected_f64_names() {
    assert_eq!(input_name(naca5_constants(0.3_f64, 0.049)), "p");
    assert_eq!(input_name(naca5_constants(0.3_f64, 0.41)), "p");
    assert_eq!(input_name(naca5_camber(0.0_f64, 0.15, 0.5)), "design_cl");
    assert_eq!(
        input_name(naca5_surface(0.3, 0.15, 0.0, 0.5, TrailingEdge::Open)),
        "t"
    );
    // The first failing argument, in order: design_cl, p, t, x.
    assert_eq!(
        input_name(naca5_surface(0.0, 0.01, 0.0, -1.0, TrailingEdge::Closed)),
        "design_cl"
    );
    assert_eq!(
        input_name(naca5_surface(0.3, 0.49, 0.0, -1.0, TrailingEdge::Open)),
        "p"
    );
}

/// The remaining `f64` order checks: `t` before `x`, then `x` alone.
fn rejected_f64_later_arguments() {
    assert_eq!(
        input_name(naca5_surface(0.3, 0.15, 0.0, -1.0, TrailingEdge::Open)),
        "t"
    );
    assert_eq!(
        input_name(naca5_surface(0.3, 0.15, 0.12, 1.5, TrailingEdge::Closed)),
        "x"
    );
}

/// The same rejected names for `f32`.
fn rejected_f32_names() {
    assert_eq!(
        input_name(naca5_constants(f32::from_f64(0.3), f32::from_f64(0.049))),
        "p"
    );
    assert_eq!(
        input_name(naca5_constants(f32::from_f64(0.3), f32::from_f64(0.41))),
        "p"
    );
    assert_eq!(
        input_name(naca5_camber(
            f32::from_f64(0.0),
            f32::from_f64(0.15),
            f32::from_f64(0.5)
        )),
        "design_cl"
    );
    assert_eq!(
        input_name(naca5_surface(
            f32::from_f64(0.3),
            f32::from_f64(0.15),
            f32::from_f64(0.0),
            f32::from_f64(0.5),
            TrailingEdge::Closed
        )),
        "t"
    );
}

/// The closed ends of each input interval are accepted.
fn accepted_interval_ends() {
    assert!(naca5_constants(2.0_f64, 0.05).is_ok());
    assert!(naca5_constants(0.001_f64, 0.4).is_ok());
    assert!(naca5_constants(f32::from_f64(0.3), f32::from_f64(0.05)).is_ok());
    assert!(naca5_constants(f32::from_f64(0.3), f32::from_f64(0.4)).is_ok());
}

/// `x` at 0 and 1, and `t` at both ends of `(0, 1]`, are accepted.
fn accepted_camber_and_surface_ends() {
    assert!(naca5_camber(0.3_f64, 0.05, 0.0).is_ok());
    assert!(naca5_camber(0.3_f64, 0.4, 1.0).is_ok());
    assert!(naca5_surface(0.3_f64, 0.15, 1.0, 1.0, TrailingEdge::Closed).is_ok());
    assert!(naca5_surface(0.3_f64, 0.15, 1e-6, 0.0, TrailingEdge::Open).is_ok());
}

#[test]
fn rejected_inputs_name_the_argument() {
    rejected_f64_names();
    rejected_f64_later_arguments();
    rejected_f32_names();
    accepted_interval_ends();
    accepted_camber_and_surface_ends();
}
