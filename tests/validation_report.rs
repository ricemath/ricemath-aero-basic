//! Deterministic validation report from every fixture row for both float types.
mod common;

use common::{Case, Report};
use core::fmt::Write;
use ricemath_aero_basic::{
    Error, Float, TrailingEdge, elliptic_wing, hess_smith, joukowski_cp, joukowski_lift,
    joukowski_point, lifting_line, naca4_camber, naca4_nodes, naca4_surface, naca4_thickness,
    naca4_thickness_max, naca5_camber, naca5_constants, naca5_surface, solve_dense, thin_naca4,
    thin_naca4_fourier, vlm,
};
use std::{fs, path::Path};

/// The trailing edge of a fixture row.
fn te(c: &Case) -> TrailingEdge {
    c.trailing_edge().unwrap_or(TrailingEdge::Open)
}

/// Replay one `naca4_thickness` fixture row.
fn replay_naca4_thickness<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(vec![naca4_thickness(c.arg(0), c.arg(1), te(c))?])
}

/// Replay one `naca4_camber` fixture row.
fn replay_naca4_camber<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca4_camber(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

/// Replay one `naca4_surface` fixture row.
fn replay_naca4_surface<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca4_surface(c.arg(0), c.arg(1), c.arg(2), c.arg(3), te(c))?.to_vec())
}

/// Replay one `naca4_thickness_max` fixture row.
fn replay_naca4_thickness_max<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca4_thickness_max(c.arg(0), te(c))?.to_vec())
}

/// Replay one `solve_dense` fixture row.
fn replay_solve_dense<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let len = c.arg_count();
    let n = (1..=len).find(|n| n * (n + 1) == len).unwrap_or(0);
    let mut a: Vec<T> = (0..len).map(|i| c.arg(i)).collect();
    solve_dense(&mut a, n)?;
    Ok(a.chunks_exact(n + 1).map(|r| r[n]).collect())
}

/// Replay one `thin_naca4` fixture row.
fn replay_thin_naca4<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(thin_naca4(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

/// Replay one `thin_naca4_fourier` fixture row.
fn replay_thin_naca4_fourier<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let n = u32::try_from(c.count().unwrap_or(0)).unwrap_or(0);
    Ok(vec![thin_naca4_fourier(c.arg(0), c.arg(1), n)?])
}

/// Replay one `naca5_constants` fixture row.
fn replay_naca5_constants<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca5_constants(c.arg(0), c.arg(1))?.to_vec())
}

/// Replay one `naca5_camber` fixture row.
fn replay_naca5_camber<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca5_camber(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

/// Replay one `naca5_surface` fixture row.
fn replay_naca5_surface<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca5_surface(c.arg(0), c.arg(1), c.arg(2), c.arg(3), te(c))?.to_vec())
}

/// Replay one `joukowski_point` fixture row.
fn replay_joukowski_point<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(joukowski_point(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

/// Replay one `joukowski_lift` fixture row.
fn replay_joukowski_lift<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(joukowski_lift(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

/// Replay one `joukowski_cp` fixture row.
fn replay_joukowski_cp<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(vec![joukowski_cp(c.arg(0), c.arg(1), c.arg(2), c.arg(3))?])
}

/// Replay one `hess_smith` fixture row.
fn replay_hess_smith<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let count = (c.arg_count() - 1) / 2;
    let nodes: Vec<[T; 2]> = (0..count)
        .map(|i| [c.arg(1 + 2 * i), c.arg(2 + 2 * i)])
        .collect();
    let n = count.saturating_sub(1);
    let mut work = vec![T::ZERO; (n + 1) * (n + 2)];
    let mut cp = vec![T::ZERO; n];
    let mut result = hess_smith(&nodes, c.arg(0), &mut work, &mut cp)?.to_vec();
    result.extend(cp);
    Ok(result)
}

/// Replay one `naca4_nodes` fixture row.
fn replay_naca4_nodes<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let mut out = vec![[T::ZERO; 2]; c.count().unwrap() + 1];
    naca4_nodes(
        c.arg(0),
        c.arg(1),
        c.arg(2),
        c.trailing_edge().unwrap(),
        &mut out,
    )?;
    Ok(out.into_iter().flatten().collect())
}

/// Replay one `lifting_line` fixture row.
fn replay_lifting_line<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let n = c.count().unwrap_or(0);
    let mut work = vec![T::ZERO; (n * (n + 1)).max(1)];
    let values = lifting_line(
        c.arg(0),
        c.arg(1),
        c.arg(2),
        c.arg(3),
        c.arg(4),
        n,
        &mut work,
    )?;
    if c.arg::<T>(3).abs() <= T::ZERO {
        assert!(values[2] <= T::ONE);
    }
    Ok(values.to_vec())
}

/// Replay one `elliptic_wing` fixture row.
fn replay_elliptic_wing<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(elliptic_wing(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

/// Replay one `vlm` fixture row.
fn replay_vlm<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let n = c.count().unwrap_or(0);
    let mut work = vec![T::ZERO; (n * (n + 1)).max(1)];
    Ok(vlm(c.arg(0), c.arg(1), c.arg(2), c.arg(3), n, &mut work)?.to_vec())
}

/// A fixture evaluator for one float type.
type Replay<T> = fn(&Case) -> Result<Vec<T>, Error>;

/// Replay the functions in plan order for one float type.
fn reports<T: Float>() -> Vec<Report> {
    let functions: [Replay<T>; 18] = [
        replay_naca4_thickness,
        replay_naca4_camber,
        replay_naca4_surface,
        replay_naca4_thickness_max,
        replay_solve_dense,
        replay_thin_naca4,
        replay_thin_naca4_fourier,
        replay_naca5_constants,
        replay_naca5_camber,
        replay_naca5_surface,
        replay_joukowski_point,
        replay_joukowski_lift,
        replay_joukowski_cp,
        replay_hess_smith,
        replay_naca4_nodes,
        replay_lifting_line,
        replay_elliptic_wing,
        replay_vlm,
    ];
    common::PLAN
        .into_iter()
        .zip(functions)
        .map(|(name, run)| common::replay(name, run))
        .collect()
}

/// Given all fixture rows, when replayed, then the 36 report lines match the saved report.
#[test]
fn validation_report_matches_committed_output() -> Result<(), Box<dyn core::error::Error>> {
    let f64_reports = reports::<f64>();
    let f32_reports = reports::<f32>();
    let mut report = String::new();
    for ((function, a), b) in common::PLAN.into_iter().zip(f64_reports).zip(f32_reports) {
        for (kind, r) in [("f64", a), ("f32", b)] {
            writeln!(
                report,
                "{{\"function\":\"{function}\",\"type\":\"{kind}\",\"rows\":{},\"error_rows\":{},\"x_rows\":{},\"worst\":{:.3e}}}",
                r.rows, r.error_rows, r.x_rows, r.worst
            )?;
        }
    }
    assert_eq!(report.lines().count(), common::PLAN.len() * 2);
    let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("docs/validation-report.json");
    if std::env::var("AERO_WRITE_REPORT").as_deref() == Ok("1") {
        fs::write(&path, &report)?;
    }
    assert_eq!(
        report,
        fs::read_to_string(path)?,
        "validation report changed"
    );
    Ok(())
}
