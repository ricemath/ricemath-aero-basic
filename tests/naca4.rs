//! Tests of the NACA 4-digit geometry (seed): the replay of every fixture row with the routes
//! O and X, and route P properties.

mod common;

use common::Case;
use ricemath_aero_basic::{
    Error, Float, TrailingEdge, naca4_camber, naca4_surface, naca4_thickness, naca4_thickness_max,
};

/// The trailing edge of the row (method `open` or `closed`).
fn te(c: &Case) -> TrailingEdge {
    c.trailing_edge().unwrap_or(TrailingEdge::Open)
}

/// One `naca4_thickness` row: `args` = `t,x`.
fn thickness<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(vec![naca4_thickness(c.arg(0), c.arg(1), te(c))?])
}

/// One `naca4_camber` row: `args` = `m,p,x`.
fn camber<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca4_camber(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

/// One `naca4_surface` row: `args` = `m,p,t,x`.
fn surface<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca4_surface(c.arg(0), c.arg(1), c.arg(2), c.arg(3), te(c))?.to_vec())
}

/// One `naca4_thickness_max` row: `args` = `t`.
fn thickness_max<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca4_thickness_max(c.arg(0), te(c))?.to_vec())
}

#[test]
fn naca4_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("naca4_thickness", thickness);
    let b = common::replay::<f32, _>("naca4_thickness", thickness);
    assert_eq!(
        (a.rows, a.error_rows, b.rows, b.error_rows),
        (114, 12, 114, 12)
    );
    let a = common::replay::<f64, _>("naca4_camber", camber);
    let b = common::replay::<f32, _>("naca4_camber", camber);
    assert_eq!(
        (a.rows, a.error_rows, b.rows, b.error_rows),
        (245, 7, 245, 7)
    );
    let a = common::replay::<f64, _>("naca4_surface", surface);
    let b = common::replay::<f32, _>("naca4_surface", surface);
    assert_eq!(
        (a.rows, a.error_rows, b.rows, b.error_rows),
        (296, 8, 296, 8)
    );
    let a = common::replay::<f64, _>("naca4_thickness_max", thickness_max);
    let b = common::replay::<f32, _>("naca4_thickness_max", thickness_max);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (24, 4, 24, 4));
}

#[test]
fn thickness_scales_with_t_and_the_mean_line_is_continuous() {
    for x in [0.01_f64, 0.3, 0.77] {
        let a = naca4_thickness(0.06, x, TrailingEdge::Open).unwrap();
        let b = naca4_thickness(0.12, x, TrailingEdge::Open).unwrap();
        assert!((b - 2.0 * a).abs() <= 2.0 * f64::EPSILON * b, "{x}");
    }
    // At x = p both branches give m and slope 0; just below and above p they agree.
    let p = 0.4_f64;
    let below = naca4_camber(0.04, p, p - 1e-9).unwrap();
    let above = naca4_camber(0.04, p, p).unwrap();
    assert!((below[0] - above[0]).abs() < 1e-15 && below[1].abs() < 1e-9);
    // The surface points lie at the distance yt from the mean line point.
    let s = naca4_surface(0.04_f64, 0.4, 0.15, 0.2, TrailingEdge::Closed).unwrap();
    let yt = naca4_thickness(0.15, 0.2, TrailingEdge::Closed).unwrap();
    let mid = naca4_camber(0.04, 0.4, 0.2).unwrap();
    let d = (s[0] - 0.2).hypot(s[1] - mid[0]);
    assert!((d - yt).abs() < 1e-15);
    assert!(((s[2] - 0.2) - (0.2 - s[0])).abs() < 1e-16);
}

#[test]
fn largest_thickness_is_a_maximum() {
    let [x, yt] = naca4_thickness_max(0.12_f64, TrailingEdge::Open).unwrap();
    for dx in [-1e-3, 1e-3] {
        let y = naca4_thickness(0.12, x + dx, TrailingEdge::Open).unwrap();
        assert!(y < yt);
    }
}
