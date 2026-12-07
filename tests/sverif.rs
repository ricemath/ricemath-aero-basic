//! Independent SVERIF probes and retained fixture replay for both float types.
mod common;

use ricemath_aero_basic::{
    self as aero, Error, Float, TrailingEdge, naca4_camber, naca4_thickness, solve_dense,
};

/// Given existing oracle rows, when replayed, then both target types retain their bounds.
#[test]
fn retained_oracle_routes() {
    fn run<T: Float>(c: &common::Case) -> Result<Vec<T>, Error> {
        Ok(vec![naca4_thickness(
            c.arg(0),
            c.arg(1),
            c.trailing_edge().unwrap(),
        )?])
    }
    common::replay::<f64, _>("naca4_thickness", run);
    common::replay::<f32, _>("naca4_thickness", run);
}
/// Given boundary dimensions and empty buffers, when solving, then input is rejected without panic.
#[test]
fn dense_dimension_does_not_panic() {
    let square_boundary = 1_usize << (usize::BITS / 2);
    for n in [
        0,
        square_boundary - 1,
        square_boundary,
        square_boundary + 1,
        usize::MAX / 2,
        usize::MAX - 1,
        usize::MAX,
    ] {
        assert!(matches!(
            solve_dense::<f32>(&mut [], n),
            Err(Error::InvalidInput { .. })
        ));
        assert!(matches!(
            solve_dense::<f64>(&mut [], n),
            Err(Error::InvalidInput { .. })
        ));
    }
}
/// Given valid tiny p, when evaluating the nose, then camber and slope stay finite.
#[test]
#[ignore = "SVERIF F2: tiny positive p returns nonfinite Ok camber"]
fn tiny_camber_does_not_return_nonfinite_ok() {
    for result in [
        naca4_camber(0.1_f64, 1e-200, 0.0),
        naca4_camber(0.1_f32, f32::from_bits(1), 0.0).map(|a| a.map(f64::from)),
    ] {
        assert!(result.is_err() || result.unwrap().iter().all(|v| v.is_finite()));
    }
}
/// Given published decimal coefficients, when evaluating f32, then rounding occurs once.
#[test]
#[ignore = "SVERIF F3: published thickness coefficients evaluate in f32"]
fn thickness_f32_rounds_once() {
    let (t, x) = (0.17_f32, 0.43_f32);
    let t64 = f64::from(t);
    let x64 = f64::from(x);
    let y = 5.0
        * t64
        * (0.2969 * x64.sqrt() + x64 * (-0.1260 + x64 * (-0.3516 + x64 * (0.2843 - x64 * 0.1015))));
    assert_eq!(
        naca4_thickness(t, x, TrailingEdge::Open).unwrap().to_bits(),
        f32::from_f64(y).to_bits()
    );
}
/// Evaluate a fresh input tuple without using any oracle implementation.
fn evaluate<T: Float>(name: &str, args: &[T], method: &str) -> Result<Vec<T>, Error> {
    let a = |i| args[i];
    let edge = if method.starts_with("closed") {
        TrailingEdge::Closed
    } else {
        TrailingEdge::Open
    };
    let n = method
        .split_once(':')
        .and_then(|(_, v)| v.parse::<usize>().ok())
        .unwrap_or(0);
    match name {
        "naca4_thickness" => Ok(vec![naca4_thickness(a(0), a(1), edge)?]),
        "naca4_camber" => Ok(naca4_camber(a(0), a(1), a(2))?.to_vec()),
        "naca4_surface" => Ok(aero::naca4_surface(a(0), a(1), a(2), a(3), edge)?.to_vec()),
        "naca4_thickness_max" => Ok(aero::naca4_thickness_max(a(0), edge)?.to_vec()),
        "thin_naca4" => Ok(aero::thin_naca4(a(0), a(1), a(2))?.to_vec()),
        "thin_naca4_fourier" => Ok(vec![aero::thin_naca4_fourier(
            a(0),
            a(1),
            u32::try_from(n).unwrap(),
        )?]),
        "naca5_constants" => Ok(aero::naca5_constants(a(0), a(1))?.to_vec()),
        "naca5_camber" => Ok(aero::naca5_camber(a(0), a(1), a(2))?.to_vec()),
        "naca5_surface" => Ok(aero::naca5_surface(a(0), a(1), a(2), a(3), edge)?.to_vec()),
        "joukowski_point" => Ok(aero::joukowski_point(a(0), a(1), a(2))?.to_vec()),
        "joukowski_lift" => Ok(aero::joukowski_lift(a(0), a(1), a(2))?.to_vec()),
        "joukowski_cp" => Ok(vec![aero::joukowski_cp(a(0), a(1), a(2), a(3))?]),
        "elliptic_wing" => Ok(aero::elliptic_wing(a(0), a(1), a(2))?.to_vec()),
        "solve_dense" => {
            let n = (1..args.len()).find(|n| n * (n + 1) == args.len()).unwrap();
            let mut matrix = args.to_vec();
            solve_dense(&mut matrix, n)?;
            Ok(matrix.chunks_exact(n + 1).map(|r| r[n]).collect())
        }
        "naca4_nodes" => {
            let mut nodes = vec![[T::ZERO; 2]; n + 1];
            aero::naca4_nodes(a(0), a(1), a(2), edge, &mut nodes)?;
            Ok(nodes.into_iter().flatten().collect())
        }
        "hess_smith" => {
            let nodes: Vec<[T; 2]> = args[1..].chunks_exact(2).map(|r| [r[0], r[1]]).collect();
            let n = nodes.len() - 1;
            let mut cp = vec![T::ZERO; n];
            let mut result =
                aero::hess_smith(&nodes, a(0), &mut vec![T::ZERO; (n + 1) * (n + 2)], &mut cp)?
                    .to_vec();
            result.extend(cp);
            Ok(result)
        }
        "lifting_line" => Ok(aero::lifting_line(
            a(0),
            a(1),
            a(2),
            a(3),
            a(4),
            n,
            &mut vec![T::ZERO; n * (n + 1)],
        )?
        .to_vec()),
        "vlm" => {
            Ok(aero::vlm(a(0), a(1), a(2), a(3), n, &mut vec![T::ZERO; n * (n + 1)])?.to_vec())
        }
        _ => panic!("unknown fresh function {name}"),
    }
}
/// Given independent fresh rows, when evaluated, then O/X bounds and input novelty hold.
fn fresh<T: Float>(kind: &str, regression: bool) {
    let text = include_str!("sverif/generated/fresh_points.tsv");
    assert!(
        text.lines()
            .next()
            .unwrap()
            .starts_with("# generator: tools/sverif/fresh_points.py ")
    );
    let old = if kind == "f64" {
        include_str!("fixtures/cases.tsv")
    } else {
        include_str!("fixtures/cases_f32.tsv")
    };
    let mut covered = std::collections::BTreeSet::new();
    let mut checked = 0;
    for line in text.lines().filter(|l| !l.starts_with('#')) {
        let f: Vec<_> = line.split('\t').collect();
        assert_eq!(f.len(), 10);
        if f[0] != kind {
            continue;
        }
        let is_f7 =
            kind == "f64" && f[1] == "thin_naca4" && f[4].starts_with("0.01,0.06,") && f[5] == "0";
        if is_f7 != regression {
            continue;
        }
        checked += 1;
        let args: Vec<T> = f[4]
            .split(',')
            .map(|v| T::from_f64(v.parse().unwrap()))
            .collect();
        for row in old.lines().filter(|l| !l.starts_with('#')).skip(1) {
            let fields: Vec<_> = row.split('\t').collect();
            if fields[0] == f[1] {
                let prior: Vec<T> = fields[3]
                    .split(',')
                    .map(|v| T::from_f64(v.parse().unwrap()))
                    .collect();
                assert_ne!(args, prior, "duplicate fresh tuple {line}");
            }
        }
        let got = evaluate(f[1], &args, f[2]).unwrap();
        let index: usize = f[5].parse().unwrap();
        let [oracle, scale, k] = [f[6], f[7], f[8]].map(|v| v.parse::<f64>().unwrap());
        assert!(oracle.is_finite() && scale > 0.0 && k >= 16.0);
        let y = got[index].to_f64();
        let bound = k * T::EPSILON.to_f64() * scale;
        assert!(
            y.is_finite() && (y - oracle).abs() <= bound,
            "{line}: got {y}, bound {bound}"
        );
        if f[9] != "-" {
            let x: f64 = f[9].parse().unwrap();
            assert!(
                (y - x).abs() <= bound + (x - oracle).abs(),
                "X: {line}: got {y}"
            );
        }
        covered.insert(f[1]);
    }
    if regression {
        assert_eq!(checked, 2);
    } else {
        assert_eq!(covered, common::PLAN.into_iter().collect());
    }
}
#[test]
fn fresh_f64() {
    fresh::<f64>("f64", false);
}
#[test]
fn fresh_f32() {
    fresh::<f32>("f32", false);
}
/// Given fresh thin-airfoil references, when evaluated, then the unchanged O/X bounds hold.
#[test]
#[ignore = "SVERIF F7: thin-airfoil fresh f64 alpha_l0 exceeds oracle bound"]
fn thin_f64_fresh_bound() {
    fresh::<f64>("f64", true);
}

// The domain table below is transcribed from spec ranges, not from validation helpers.
fn scalar_cases() -> Vec<(&'static str, &'static str, Vec<f64>, Vec<&'static str>)> {
    vec![
        ("naca4_thickness", "open", vec![0.12, 0.3], vec!["t", "x"]),
        ("naca4_camber", "-", vec![0.03, 0.4, 0.3], vec!["m", "p", "x"]),
        ("naca4_surface", "open", vec![0.03, 0.4, 0.12, 0.3], vec!["m", "p", "t", "x"]),
        ("naca4_thickness_max", "closed", vec![0.12], vec!["t"]),
        ("thin_naca4", "-", vec![0.03, 0.4, 0.1], vec!["m", "p", "alpha"]),
        ("thin_naca4_fourier", "n:7", vec![0.03, 0.4], vec!["m", "p"]),
        ("naca5_constants", "-", vec![0.3, 0.15], vec!["design_cl", "p"]),
        ("naca5_camber", "-", vec![0.3, 0.15, 0.3], vec!["design_cl", "p", "x"]),
        ("naca5_surface", "open", vec![0.3, 0.15, 0.12, 0.3], vec!["design_cl", "p", "t", "x"]),
        ("joukowski_point", "-", vec![0.1, 0.1, 0.7], vec!["mux", "muy", "theta"]),
        ("joukowski_lift", "-", vec![0.1, 0.1, 0.1], vec!["mux", "muy", "alpha"]),
        ("joukowski_cp", "-", vec![0.1, 0.1, 0.1, 0.7], vec!["mux", "muy", "alpha", "theta"]),
        ("naca4_nodes", "closed:4", vec![0.03, 0.4, 0.12], vec!["m", "p", "t"]),
        ("lifting_line", "n:2", vec![8.0, 0.4, 0.1, 0.01, 6.0], vec!["aspect_ratio", "taper", "alpha_root", "washout", "a0"]),
        ("elliptic_wing", "-", vec![8.0, 6.0, 0.1], vec!["aspect_ratio", "a0", "alpha"]),
        ("vlm", "n:2", vec![8.0, 0.4, 0.1, 0.1], vec!["aspect_ratio", "taper", "sweep", "alpha"]),
    ]
}

fn domain(name: &str, field: &str) -> (f64, f64, bool, bool) {
    match field {
        "t" => (0.0, 1.0, false, true),
        "m" | "mux" | "muy" => (0.0, 0.5, true, true),
        "p" if name.starts_with("naca5") => (0.05, 0.4, true, true),
        "p" => (0.0, 1.0, false, false),
        "x" => (0.0, 1.0, true, true),
        "design_cl" => (0.0, 2.0, false, true),
        "taper" => (0.0, 10.0, true, true),
        "sweep" => (-1.4, 1.4, true, true),
        "aspect_ratio" | "a0" => (0.0, f64::INFINITY, false, false),
        _ => (f64::NEG_INFINITY, f64::INFINITY, false, false),
    }
}

fn invalid_name<R: core::fmt::Debug>(r: Result<R, Error>, expected: &str) {
    assert!(matches!(r, Err(Error::InvalidInput { name, .. }) if name == expected), "{expected}: {r:?}");
}

/// Given every scalar position, when invalid specials and every invalid pair run,
/// then the independently declared domain and argument order determine the error.
fn scalar_validation<T: Float>(tiny: f64, big: f64) {
    for (name, method, base, fields) in scalar_cases() {
        let baseline: Vec<T> = base.into_iter().map(T::from_f64).collect();
        for (i, field) in fields.iter().enumerate() {
            let (lo, hi, closed_lo, closed_hi) = domain(name, field);
            for value in [0.0, -0.0, -1.0, f64::NAN, f64::INFINITY, f64::NEG_INFINITY, tiny, big] {
                let value = T::from_f64(value);
                let v = value.to_f64();
                let lower = T::from_f64(lo).to_f64();
                let upper = T::from_f64(hi).to_f64();
                let valid = v.is_finite() && (v > lower || closed_lo && v == lower)
                    && (v < upper || closed_hi && v == upper);
                let mut args = baseline.clone();
                args[i] = value;
                let result = evaluate(name, &args, method);
                if !valid {
                    invalid_name(result, field);
                } else {
                    // Extreme valid arithmetic may fail after validation (D3.18/F2).
                    assert!(!matches!(result, Err(Error::InvalidInput { name, .. }) if name != "a"), "{name} {field} {v}: {result:?}");
                }
            }
            for j in i + 1..fields.len() {
                let mut args = baseline.clone();
                args[i] = T::NAN;
                args[j] = T::NAN;
                invalid_name(evaluate(name, &args, method), field);
            }
        }
    }
}

#[test]
fn every_scalar_special_and_invalid_pair() {
    scalar_validation::<f32>(f64::from(f32::from_bits(1)), f64::from(f32::MAX));
    scalar_validation::<f64>(f64::from_bits(1), f64::MAX);
}

fn neighbor(value: f64, up: bool, single: bool) -> f64 {
    if single {
        let v = f32::from_f64(value);
        let bits = v.to_bits();
        f64::from(f32::from_bits(if up == v.is_sign_positive() { bits + 1 } else { bits - 1 }))
    } else {
        let bits = value.to_bits();
        f64::from_bits(if up == value.is_sign_positive() { bits + 1 } else { bits - 1 })
    }
}

/// Given range endpoints, when their adjacent target floats run, then domain errors
/// are determined by the spec table, including signed-zero open lower bounds.
fn adjacent_domains<T: Float>(single: bool) {
    for (name, method, base, fields) in scalar_cases() {
        for (i, field) in fields.iter().enumerate() {
            let (lo, hi, closed_lo, closed_hi) = domain(name, field);
            for (endpoint, closed, lower) in [(lo, closed_lo, true), (hi, closed_hi, false)] {
                if !endpoint.is_finite() { continue; }
                let end = T::from_f64(endpoint).to_f64();
                let tiny = if single { f64::from(f32::from_bits(1)) } else { f64::from_bits(1) };
                let values = if end == 0.0 { [-tiny, 0.0, tiny] }
                    else { [neighbor(end, false, single), end, neighbor(end, true, single)] };
                for value in values {
                    let valid = if lower { value > end || closed && value == end }
                        else { value < end || closed && value == end };
                    let mut args: Vec<T> = base.iter().copied().map(T::from_f64).collect();
                    args[i] = T::from_f64(value);
                    let result = evaluate(name, &args, method);
                    if valid {
                        assert!(!matches!(result, Err(Error::InvalidInput { name, .. }) if name != "a"), "{name} {field} {value}: {result:?}");
                    } else { invalid_name(result, field); }
                }
            }
        }
    }
}

#[test]
fn every_scalar_adjacent_domain() {
    adjacent_domains::<f32>(true);
    adjacent_domains::<f64>(false);
}

/// Given every matrix/node component, when special values replace it, then finite
/// data pass validation and nonfinite data report the slice before later inputs.
fn slice_validation<T: Float>(tiny: T, big: T) {
    let shape = [[T::ONE, T::ZERO], [T::ZERO, -T::ONE], [-T::ONE, T::ZERO], [T::ONE, T::ZERO]];
    for v in [T::ZERO, -T::ZERO, -T::ONE, T::NAN, T::INFINITY, -T::INFINITY, tiny, big] {
        for i in 0..6 {
            let mut matrix = [T::TWO, T::ONE, T::ONE, T::ONE, T::TWO, T::ONE];
            matrix[i] = v;
            let result = solve_dense(&mut matrix, 2);
            if v.is_finite() { assert!(!matches!(result, Err(Error::InvalidInput { .. }))); }
            else { invalid_name(result, "a"); }
        }
        for i in 0..shape.len() * 2 {
            let mut nodes = shape;
            nodes[i / 2][i % 2] = v;
            let result = aero::hess_smith(&nodes, T::NAN, &mut [], &mut []);
            invalid_name(result, if v.is_finite() && nodes.windows(2).all(|p| p[0] != p[1]) { "alpha" } else { "nodes" });
        }
    }
    invalid_name(solve_dense(&mut [T::NAN], 0), "n"); // Count precedes contents by the dense API contract.
    assert_eq!(solve_dense(&mut [T::ZERO, T::ONE], 1), Err(Error::Singular));
    assert_eq!(aero::elliptic_wing(T::ONE, big, big), Err(Error::NotFinite));
}

#[test]
fn every_slice_special_and_error_witnesses() {
    slice_validation(f32::from_bits(1), f32::MAX);
    slice_validation(f64::from_bits(1), f64::MAX);
}

fn buffer_checks<T: Float>() {
    let sentinel = T::from_f64(987.0);
    let mut nodes = vec![[sentinel; 2]; 9];
    aero::naca4_nodes(T::ZERO, T::ZERO, T::from_f64(0.12), TrailingEdge::Closed, &mut nodes[2..7]).unwrap();
    assert_eq!(nodes[..2], [[sentinel; 2]; 2]);
    assert_eq!(nodes[7..], [[sentinel; 2]; 2]);
    for length in [0, 1, 4, 6, 100_002] {
        let mut out = vec![[sentinel; 2]; length];
        invalid_name(aero::naca4_nodes(T::ZERO, T::ZERO, T::ONE, TrailingEdge::Open, &mut out), "out");
        assert!(out.iter().all(|v| *v == [sentinel; 2]));
    }
    let shape = &nodes[2..7];
    let mut exact = vec![T::ZERO; 30];
    let mut cp = vec![T::ZERO; 4];
    let result = aero::hess_smith(shape, T::from_f64(0.1), &mut exact, &mut cp).unwrap();
    let mut work = vec![sentinel; 36];
    let mut pressure = vec![sentinel; 8];
    let padded = aero::hess_smith(shape, T::from_f64(0.1), &mut work[2..34], &mut pressure[2..6]).unwrap();
    assert_eq!(result, padded);
    assert_eq!(cp, pressure[2..6]);
    assert!(work[..2].iter().chain(&work[32..]).all(|v| *v == sentinel));
    assert!(pressure[..2].iter().chain(&pressure[6..]).all(|v| *v == sentinel));
    invalid_name(aero::hess_smith(shape, T::ZERO, &mut [], &mut []), "work");
    invalid_name(aero::hess_smith(shape, T::ZERO, &mut exact, &mut []), "cp");
    for name in ["lifting_line", "vlm"] {
        let mut minimum = vec![T::ZERO; 6];
        let mut padded = vec![sentinel; 12];
        let call = |w: &mut [T]| if name == "vlm" {
            aero::vlm(T::from_f64(8.0), T::ONE, T::ZERO, T::from_f64(0.1), 2, w).map(|v| v.to_vec())
        } else {
            aero::lifting_line(T::from_f64(8.0), T::ONE, T::from_f64(0.1), T::ZERO, T::from_f64(6.0), 2, w).map(|v| v.to_vec())
        };
        invalid_name(call(&mut minimum[..5]), "work");
        assert_eq!(call(&mut minimum), call(&mut padded[2..10]));
        assert!(padded[..2].iter().chain(&padded[8..]).all(|v| *v == sentinel));
    }
}

#[test]
fn caller_buffers_and_subslices() {
    buffer_checks::<f32>();
    buffer_checks::<f64>();
}
