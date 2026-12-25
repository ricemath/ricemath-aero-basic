//! Deterministic validation report from every fixture row for both float types.
mod common;

use common::{Case, Report};
use core::fmt::Write;
use ricemath_aero_basic::airspeed::{
    cas_from_mach, cas_from_tas, compressibility_ratio, dynamic_pressure,
    dynamic_pressure_from_tas, eas_from_cas, eas_from_mach, eas_from_tas, impact_pressure,
    mach_from_cas, mach_from_impact_pressure, mach_from_tas, tas_from_cas, tas_from_mach,
    total_temperature,
};
use ricemath_aero_basic::atmosphere::{
    density_altitude, geometric_altitude, geopotential_altitude, prandtl_glauert,
    pressure_altitude, standard_atmosphere,
};
use ricemath_aero_basic::lifting_line_general::{lifting_line_general, lifting_line_nonlinear};
use ricemath_aero_basic::naca5_reflexed::naca5_reflex_camber;
use ricemath_aero_basic::naca6::naca6_mean_line;
use ricemath_aero_basic::thwaites::ludwieg_tillmann_cf;
use ricemath_aero_basic::viscosity::{reynolds_per_length, sutherland_viscosity};
use ricemath_aero_basic::vlm_general::{Spacing, VlmOptions, vlm_general};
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

/// One reference row of a data file: arguments, the result index, the oracle value `o`, the
/// optional route X value and the bound factor `k` of the row (0 when the file has none).
struct Ref {
    function: String,
    case: String,
    args: Vec<String>,
    index: usize,
    o: f64,
    x: Option<f64>,
    k: f64,
}

/// The data rows of a file (comment lines and the column line are skipped).
fn data_rows(text: &str) -> impl Iterator<Item = Vec<&str>> {
    text.lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
        .map(|l| l.split('\t').collect())
}

/// Rows of `tests/fixtures/airspeed.tsv` and `atmosphere.tsv` (function, case, args, value).
fn simple_rows(text: &str) -> Vec<Ref> {
    data_rows(text)
        .map(|f| Ref {
            function: f[0].to_owned(),
            case: f[1].to_owned(),
            args: f[2].split(',').map(str::to_owned).collect(),
            index: 0,
            o: f[3].parse().unwrap_or(f64::NAN),
            x: None,
            k: 0.0,
        })
        .collect()
}

/// Rows of `tests/data/naca5_reflexed.tsv` and `naca6.tsv` (function, method, args, index, o, k).
fn index_rows(text: &str) -> Vec<Ref> {
    data_rows(text)
        .map(|f| Ref {
            function: f[0].to_owned(),
            case: f[1].to_owned(),
            args: f[2].split(',').map(str::to_owned).collect(),
            index: f[3].parse().unwrap_or(0),
            o: f[4].parse().unwrap_or(f64::NAN),
            x: None,
            k: f[5].parse().unwrap_or(0.0),
        })
        .collect()
}

/// Rows of `tests/data/lifting_line_general.tsv` (function, method, case, args, index, o, x, k).
fn lifting_rows() -> Vec<Ref> {
    data_rows(include_str!("data/lifting_line_general.tsv"))
        .map(|f| Ref {
            function: f[0].to_owned(),
            case: f[1].to_owned(),
            args: f[3].split(',').map(str::to_owned).collect(),
            index: f[4].parse().unwrap_or(0),
            o: f[5].parse().unwrap_or(f64::NAN),
            x: f[6].parse().ok(),
            k: f[7].parse().unwrap_or(0.0),
        })
        .collect()
}

/// Rows of `tests/data/vlm_general.tsv` (function, case, args, index, value).
fn vlm_rows() -> Vec<Ref> {
    data_rows(include_str!("data/vlm_general.tsv"))
        .map(|f| Ref {
            function: f[0].to_owned(),
            case: f[1].to_owned(),
            args: f[2].split(',').map(str::to_owned).collect(),
            index: f[3].parse().unwrap_or(0),
            o: f[4].parse().unwrap_or(f64::NAN),
            x: None,
            k: 0.0,
        })
        .collect()
}

/// Rows of `tests/fixtures/x38_boundary_layer.tsv` of `ludwieg_tillmann_cf`.
fn ludwieg_rows() -> Vec<Ref> {
    simple_rows(include_str!("fixtures/x38_boundary_layer.tsv"))
        .into_iter()
        .filter(|r| r.function == "ludwieg_tillmann_cf")
        .collect()
}

/// Count one value row: the error is `|got - o|` in units of `eps * scale`; it must not pass `bound`.
fn score(r: &mut Report, what: &str, got: f64, o: f64, bound: f64, scale: f64, eps: f64) {
    let err = (got - o).abs();
    r.rows += 1;
    r.worst = r.worst.max(err / (eps * scale));
    assert!(
        err <= bound && !got.is_nan(),
        "{what}: got {got:e}, oracle {o:e}, bound {bound:e}"
    );
}

/// The argument `i` of a row in the float type.
fn arg<T: Float>(r: &Ref, i: usize) -> T {
    T::from_f64(
        r.args
            .get(i)
            .and_then(|s| s.parse().ok())
            .unwrap_or(f64::NAN),
    )
}

/// Replay the rows of one airspeed or viscosity function with its relative tolerance.
fn airspeed_report<T: Float>(function: &str) -> Report {
    // The f64 bound is the 1e-12 relative bound of `tests/airspeed.rs`; the f32 bound is 1e-4
    // relative (the rounding of the f32 inputs, which the f64 test does not have).
    let rel = if T::MANTISSA_DIGITS == 53 {
        1e-12
    } else {
        1e-4
    };
    let eps = T::EPSILON.to_f64();
    let mut report = Report::default();
    for r in simple_rows(include_str!("fixtures/airspeed.tsv"))
        .iter()
        .filter(|r| r.function == function)
    {
        let (a, b, c, d) = (
            arg::<T>(r, 0),
            arg::<T>(r, 1),
            arg::<T>(r, 2),
            arg::<T>(r, 3),
        );
        let got = match function {
            "impact_pressure" => impact_pressure(a, b),
            "mach_from_impact_pressure" => mach_from_impact_pressure(a, b),
            "cas_from_mach" => cas_from_mach(a, b),
            "mach_from_cas" => mach_from_cas(a, b),
            "tas_from_mach" => tas_from_mach(a, b),
            "mach_from_tas" => mach_from_tas(a, b),
            "cas_from_tas" => cas_from_tas(a, b, c),
            "tas_from_cas" => tas_from_cas(a, b, c),
            "eas_from_mach" => eas_from_mach(a, b),
            "eas_from_tas" => eas_from_tas(a, b),
            "eas_from_cas" => eas_from_cas(a, b),
            "dynamic_pressure" => dynamic_pressure(a, b),
            "dynamic_pressure_from_tas" => dynamic_pressure_from_tas(a, b),
            "total_temperature" => total_temperature(a, b, c),
            "sutherland_viscosity" => sutherland_viscosity(a, b, c, d),
            "reynolds_per_length" => reynolds_per_length(a, b, c, d),
            _ => compressibility_ratio(a),
        };
        let scale = r.o.abs().max(1e-300);
        let what = format!("{function} {:?}", r.args);
        score(
            &mut report,
            &what,
            got.map_or(f64::NAN, |v| v.to_f64()),
            r.o,
            rel * scale,
            scale,
            eps,
        );
    }
    assert!(report.rows > 0, "no rows of {function}");
    report
}

/// Replay the rows of one atmosphere function with the tolerance of `tests/atmosphere.rs`.
fn atmosphere_report<T: Float>(function: &str) -> Report {
    let f64_type = T::MANTISSA_DIGITS == 53;
    let eps = T::EPSILON.to_f64();
    let mut report = Report::default();
    for r in simple_rows(include_str!("fixtures/atmosphere.tsv"))
        .iter()
        .filter(|r| r.function == function)
    {
        let (a, b) = (arg::<T>(r, 0), arg::<T>(r, 1));
        let k = ["T", "P", "rho", "a"]
            .iter()
            .position(|n| *n == r.case)
            .unwrap_or(0);
        let (got, rel, abs) = match function {
            "standard_atmosphere" => (
                standard_atmosphere(a).map(|v| v[k]),
                if f64_type { 1e-12 } else { 1e-5 },
                0.0,
            ),
            "geopotential_altitude" => (geopotential_altitude(a, b), 1e-14, 1e-9),
            "geometric_altitude" => (geometric_altitude(a, b), 1e-14, 1e-9),
            "pressure_altitude" => (pressure_altitude(a), 0.0, 1e-7),
            "density_altitude" => (density_altitude(a), 0.0, 1e-7),
            _ => (prandtl_glauert(a, b), 1e-14, 0.0),
        };
        // The f32 rows of the altitude functions use 1e-4 relative or 0.1 m (no f64 bound can hold).
        let (rel, abs) =
            if f64_type || function == "standard_atmosphere" || function == "prandtl_glauert" {
                (rel, abs)
            } else {
                (1e-4, 0.1)
            };
        let (rel, abs) = if function == "prandtl_glauert" && !f64_type {
            (1e-5, 0.0)
        } else {
            (rel, abs)
        };
        if !f64_type && matches!(got, Err(Error::InvalidInput { .. })) {
            // The f32 rounding of an edge input of the range is outside the range: the error is right.
            report.rows += 1;
            report.error_rows += 1;
            continue;
        }
        let scale = if abs > 0.0 {
            r.o.abs().max(1.0)
        } else {
            r.o.abs().max(1e-300)
        };
        let bound = (rel * r.o.abs()).max(abs);
        let what = format!("{function} {} {:?}", r.case, r.args);
        score(
            &mut report,
            &what,
            got.map_or(f64::NAN, |v| v.to_f64()),
            r.o,
            bound,
            scale,
            eps,
        );
    }
    assert!(report.rows > 0, "no rows of {function}");
    report
}

/// Replay the rows of `lifting_line_general` or `lifting_line_nonlinear`, with the bound of its row.
fn lifting_report<T: Float>(function: &str) -> Report {
    let eps = T::EPSILON.to_f64();
    let mut report = Report::default();
    for r in lifting_rows().iter().filter(|r| r.function == function) {
        let args: Vec<T> = (0..r.args.len()).map(|i| arg(r, i)).collect();
        let alpha = args.get(4..).unwrap_or(&[]);
        let mut work = vec![T::ZERO; alpha.len() * (alpha.len() + 1)];
        let got = if function == "lifting_line_general" {
            lifting_line_general(args[0], args[1], alpha, args[2], &mut work)
        } else {
            lifting_line_nonlinear(
                args[0],
                args[1],
                alpha,
                |_, a| args[2] * a / (T::ONE + args[3] * a * a),
                [T::from_f64(0.025), T::EPSILON * T::from_f64(0.5)],
                20000,
                &mut work,
            )
        };
        let scale = r.o.abs().max(0.01);
        let what = format!("{function} {} {:?} index {}", r.case, r.args, r.index);
        let value = got.map_or(f64::NAN, |v| v[r.index].to_f64());
        score(
            &mut report,
            &what,
            value,
            r.o,
            r.k * eps * scale,
            scale,
            eps,
        );
        if let Some(x) = r.x {
            report.x_rows += 1;
            assert!(
                (r.o - x).abs() <= 1e-10 * r.o.abs().max(1.0),
                "{what}: route X"
            );
        }
    }
    assert!(report.rows > 0, "no rows of {function}");
    report
}

/// Replay `naca5_reflex_camber` or `naca6_mean_line` with the bound `k * eps * max(0.01, |o|)`.
fn index_report<T: Float>(function: &str) -> Report {
    let eps = T::EPSILON.to_f64();
    let mut report = Report::default();
    let (text, name) = if function == "naca6_mean_line" {
        (include_str!("data/naca6.tsv"), "naca6_mean_line")
    } else {
        (
            include_str!("data/naca5_reflexed.tsv"),
            "naca5_reflex_camber",
        )
    };
    for r in index_rows(text).iter().filter(|r| r.function == name) {
        let got = if name == "naca6_mean_line" {
            naca6_mean_line(arg::<T>(r, 0), arg::<T>(r, 1), arg::<T>(r, 2))
        } else {
            let designation: u16 = r.args.first().and_then(|s| s.parse().ok()).unwrap_or(0);
            naca5_reflex_camber(designation, arg::<T>(r, 1), arg::<T>(r, 2))
        };
        let scale = r.o.abs().max(0.01);
        let what = format!("{name} {:?} index {}", r.args, r.index);
        let value = got.map_or(f64::NAN, |v| v[r.index].to_f64());
        score(
            &mut report,
            &what,
            value,
            r.o,
            r.k * eps * scale,
            scale,
            eps,
        );
    }
    assert!(report.rows > 0, "no rows of {name}");
    report
}

/// Replay `ludwieg_tillmann_cf` with the relative bound 1e-12 of `tests/thwaites_kph.rs` (f32: 1e-4).
fn ludwieg_report<T: Float>() -> Report {
    let rel = if T::MANTISSA_DIGITS == 53 {
        1e-12
    } else {
        1e-4
    };
    let eps = T::EPSILON.to_f64();
    let mut report = Report::default();
    for r in ludwieg_rows() {
        let got = ludwieg_tillmann_cf(arg::<T>(&r, 0), arg::<T>(&r, 1));
        let bound = rel * r.o.abs() + 1e-15;
        let what = format!("ludwieg_tillmann_cf {:?}", r.args);
        score(
            &mut report,
            &what,
            got.map_or(f64::NAN, |v| v.to_f64()),
            r.o,
            bound,
            r.o.abs(),
            eps,
        );
    }
    assert!(report.rows > 0, "no rows of ludwieg_tillmann_cf");
    report
}

/// Replay `vlm_general` with the relative bound of `tests/vlm_general.rs`: 1e-10 (f32: 2e-3,
/// without the rows of the case `converge_16`), against `max(|o|, 1e-3)`.
fn vlm_general_report<T: Float>() -> Report {
    let f64_type = T::MANTISSA_DIGITS == 53;
    let eps = T::EPSILON.to_f64();
    let mut report = Report::default();
    for r in vlm_rows()
        .iter()
        .filter(|r| f64_type || r.case != "converge_16")
    {
        let p = |i: usize| arg::<T>(r, i);
        let slopes: Vec<T> = match r.args.get(10).map(String::as_str) {
            None | Some("-") => Vec::new(),
            Some(s) => s
                .split(';')
                .map(|v| T::from_f64(v.parse().unwrap_or(f64::NAN)))
                .collect(),
        };
        let spacing = if r.args.get(7).map(String::as_str) == Some("cosine") {
            Spacing::Cosine
        } else {
            Spacing::Equal
        };
        let n: usize = r.args.get(5).and_then(|s| s.parse().ok()).unwrap_or(1);
        let m: usize = r.args.get(6).and_then(|s| s.parse().ok()).unwrap_or(1);
        let options = VlmOptions {
            spacing,
            dihedral: p(4),
            camber_slope: &slopes,
            moment_ref: [p(8), p(9)],
        };
        let mut work = vec![T::ZERO; n * m * (n * m + 1)];
        let got = vlm_general(p(0), p(1), p(2), p(3), n, m, &options, &mut work);
        let scale = r.o.abs().max(1e-3);
        let rel = if f64_type { 1e-10 } else { 2e-3 };
        let what = format!("vlm_general {} {:?} index {}", r.case, r.args, r.index);
        let value = got.map_or(f64::NAN, |v| v[r.index].to_f64());
        score(&mut report, &what, value, r.o, rel * scale, scale, eps);
    }
    assert!(report.rows > 0, "no rows of vlm_general");
    report
}

/// The functions added after the first release, in report order.
const ADDED: [&str; 29] = [
    "cas_from_mach",
    "cas_from_tas",
    "compressibility_ratio",
    "dynamic_pressure",
    "dynamic_pressure_from_tas",
    "eas_from_cas",
    "eas_from_mach",
    "eas_from_tas",
    "impact_pressure",
    "mach_from_cas",
    "mach_from_impact_pressure",
    "mach_from_tas",
    "tas_from_cas",
    "tas_from_mach",
    "total_temperature",
    "density_altitude",
    "geometric_altitude",
    "geopotential_altitude",
    "prandtl_glauert",
    "pressure_altitude",
    "standard_atmosphere",
    "lifting_line_general",
    "lifting_line_nonlinear",
    "naca5_reflex_camber",
    "naca6_mean_line",
    "ludwieg_tillmann_cf",
    "sutherland_viscosity",
    "reynolds_per_length",
    "vlm_general",
];

/// The report of one added function for one float type.
fn added_report<T: Float>(function: &str) -> Report {
    match function {
        "density_altitude"
        | "geometric_altitude"
        | "geopotential_altitude"
        | "prandtl_glauert"
        | "pressure_altitude"
        | "standard_atmosphere" => atmosphere_report::<T>(function),
        "lifting_line_general" | "lifting_line_nonlinear" => lifting_report::<T>(function),
        "naca5_reflex_camber" | "naca6_mean_line" => index_report::<T>(function),
        "ludwieg_tillmann_cf" => ludwieg_report::<T>(),
        "vlm_general" => vlm_general_report::<T>(),
        _ => airspeed_report::<T>(function),
    }
}

/// Given all fixture rows, when replayed, then the report lines match the saved report.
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
    for function in ADDED {
        for (kind, r) in [
            ("f64", added_report::<f64>(function)),
            ("f32", added_report::<f32>(function)),
        ] {
            writeln!(
                report,
                "{{\"function\":\"{function}\",\"type\":\"{kind}\",\"rows\":{},\"error_rows\":{},\"x_rows\":{},\"worst\":{:.3e}}}",
                r.rows, r.error_rows, r.x_rows, r.worst
            )?;
        }
    }
    assert_eq!(
        report.lines().count(),
        (common::PLAN.len() + ADDED.len()) * 2
    );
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
