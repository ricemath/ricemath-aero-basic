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
fn thin_f64_fresh_bound() {
    fresh::<f64>("f64", true);
}

// The domain table below is transcribed from spec ranges, not from validation helpers.
type ScalarCase = (&'static str, &'static str, Vec<f64>, Vec<&'static str>);
fn scalar_cases() -> Vec<ScalarCase> {
    macro_rules! cases {
        ($(($name:literal, $method:literal, [$($value:expr),*], [$($field:literal),*])),* $(,)?) => {
            vec![$(($name, $method, vec![$($value),*], vec![$($field),*])),*]
        };
    }
    cases![
        ("naca4_thickness", "open", [0.12, 0.3], ["t", "x"]),
        ("naca4_camber", "-", [0.03, 0.4, 0.3], ["m", "p", "x"]),
        (
            "naca4_surface",
            "open",
            [0.03, 0.4, 0.12, 0.3],
            ["m", "p", "t", "x"]
        ),
        ("naca4_thickness_max", "closed", [0.12], ["t"]),
        ("thin_naca4", "-", [0.03, 0.4, 0.1], ["m", "p", "alpha"]),
        ("thin_naca4_fourier", "n:7", [0.03, 0.4], ["m", "p"]),
        ("naca5_constants", "-", [0.3, 0.15], ["design_cl", "p"]),
        (
            "naca5_camber",
            "-",
            [0.3, 0.15, 0.3],
            ["design_cl", "p", "x"]
        ),
        (
            "naca5_surface",
            "open",
            [0.3, 0.15, 0.12, 0.3],
            ["design_cl", "p", "t", "x"]
        ),
        (
            "joukowski_point",
            "-",
            [0.1, 0.1, 0.7],
            ["mux", "muy", "theta"]
        ),
        (
            "joukowski_lift",
            "-",
            [0.1, 0.1, 0.1],
            ["mux", "muy", "alpha"]
        ),
        (
            "joukowski_cp",
            "-",
            [0.1, 0.1, 0.1, 0.7],
            ["mux", "muy", "alpha", "theta"]
        ),
        (
            "naca4_nodes",
            "closed:4",
            [0.03, 0.4, 0.12],
            ["m", "p", "t"]
        ),
        (
            "lifting_line",
            "n:2",
            [8.0, 0.4, 0.1, 0.01, 6.0],
            ["aspect_ratio", "taper", "alpha_root", "washout", "a0"]
        ),
        (
            "elliptic_wing",
            "-",
            [8.0, 6.0, 0.1],
            ["aspect_ratio", "a0", "alpha"]
        ),
        (
            "vlm",
            "n:2",
            [8.0, 0.4, 0.1, 0.1],
            ["aspect_ratio", "taper", "sweep", "alpha"]
        ),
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

fn invalid_name<R: core::fmt::Debug>(r: &Result<R, Error>, expected: &str) {
    assert!(
        matches!(r, Err(Error::InvalidInput { name, .. }) if *name == expected),
        "{expected}: {r:?}"
    );
}

/// Given every scalar position, when invalid specials and every invalid pair run,
/// then the independently declared domain and argument order determine the error.
fn scalar_validation<T: Float>(tiny: f64, big: f64) {
    let f = T::from_f64;
    for (name, method, base, fields) in scalar_cases() {
        let baseline: Vec<T> = base.into_iter().map(f).collect();
        for (i, field) in fields.iter().enumerate() {
            let (lo, hi, closed_lo, closed_hi) = domain(name, field);
            for value in [
                0.0,
                -0.0,
                -1.0,
                f64::NAN,
                f64::INFINITY,
                f64::NEG_INFINITY,
                tiny,
                big,
            ] {
                let value = f(value);
                let v = value.to_f64();
                let lower = f(lo).to_f64();
                let upper = f(hi).to_f64();
                let valid = v.is_finite()
                    && (if closed_lo { v >= lower } else { v > lower })
                    && (if closed_hi { v <= upper } else { v < upper });
                let mut args = baseline.clone();
                args[i] = value;
                let result = evaluate(name, &args, method);
                if valid {
                    // Extreme valid arithmetic may fail after validation (D3.18/F2).
                    assert!(
                        !matches!(result, Err(Error::InvalidInput { name, .. }) if name != "a"),
                        "{name} {field} {v}: {result:?}"
                    );
                } else {
                    invalid_name(&result, field);
                }
            }
            for j in i + 1..fields.len() {
                let mut args = baseline.clone();
                args[i] = T::NAN;
                args[j] = T::NAN;
                invalid_name(&evaluate(name, &args, method), field);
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
        f64::from(f32::from_bits(if up == v.is_sign_positive() {
            bits + 1
        } else {
            bits - 1
        }))
    } else {
        let bits = value.to_bits();
        f64::from_bits(if up == value.is_sign_positive() {
            bits + 1
        } else {
            bits - 1
        })
    }
}

/// Given range endpoints, when their adjacent target floats run, then domain errors
/// are determined by the spec table, including signed-zero open lower bounds.
fn adjacent_domains<T: Float>(single: bool) {
    let f = T::from_f64;
    for (name, method, base, fields) in scalar_cases() {
        for (i, field) in fields.iter().enumerate() {
            let (lo, hi, closed_lo, closed_hi) = domain(name, field);
            for (endpoint, closed, lower) in [(lo, closed_lo, true), (hi, closed_hi, false)] {
                if !endpoint.is_finite() {
                    continue;
                }
                let end = f(endpoint).to_f64();
                let tiny = if single {
                    f64::from(f32::from_bits(1))
                } else {
                    f64::from_bits(1)
                };
                let values = if end == 0.0 {
                    [-tiny, 0.0, tiny]
                } else {
                    [
                        neighbor(end, false, single),
                        end,
                        neighbor(end, true, single),
                    ]
                };
                for value in values {
                    let valid = if lower {
                        if closed { value >= end } else { value > end }
                    } else {
                        if closed { value <= end } else { value < end }
                    };
                    let mut args: Vec<T> = base.iter().copied().map(f).collect();
                    args[i] = f(value);
                    let result = evaluate(name, &args, method);
                    if valid {
                        assert!(
                            !matches!(result, Err(Error::InvalidInput { name, .. }) if name != "a"),
                            "{name} {field} {value}: {result:?}"
                        );
                    } else {
                        invalid_name(&result, field);
                    }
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
    let shape = [
        [T::ONE, T::ZERO],
        [T::ZERO, -T::ONE],
        [-T::ONE, T::ZERO],
        [T::ONE, T::ZERO],
    ];
    for v in [
        T::ZERO,
        -T::ZERO,
        -T::ONE,
        T::NAN,
        T::INFINITY,
        -T::INFINITY,
        tiny,
        big,
    ] {
        for i in 0..6 {
            let mut matrix = [T::TWO, T::ONE, T::ONE, T::ONE, T::TWO, T::ONE];
            matrix[i] = v;
            let result = solve_dense(&mut matrix, 2);
            if v.is_finite() {
                assert!(!matches!(result, Err(Error::InvalidInput { .. })));
            } else {
                invalid_name(&result, "a");
            }
        }
        for i in 0..shape.len() * 2 {
            let mut nodes = shape;
            nodes[i / 2][i % 2] = v;
            let result = aero::hess_smith(&nodes, T::NAN, &mut [], &mut []);
            invalid_name(
                &result,
                if v.is_finite() && nodes.windows(2).all(|p| p[0] != p[1]) {
                    "alpha"
                } else {
                    "nodes"
                },
            );
        }
    }
    invalid_name(&solve_dense(&mut [T::NAN], 0), "n"); // Count precedes contents by the dense API contract.
    assert_eq!(solve_dense(&mut [T::ZERO, T::ONE], 1), Err(Error::Singular));
    assert_eq!(aero::elliptic_wing(T::ONE, big, big), Err(Error::NotFinite));
}

#[test]
fn every_slice_special_and_error_witnesses() {
    slice_validation(f32::from_bits(1), f32::MAX);
    slice_validation(f64::from_bits(1), f64::MAX);
}

fn buffer_checks<T: Float>() {
    let f = T::from_f64;
    let sentinel = f(987.0);
    let mut nodes = [[sentinel; 2]; 9];
    aero::naca4_nodes(
        T::ZERO,
        T::ZERO,
        f(0.12),
        TrailingEdge::Closed,
        &mut nodes[2..7],
    )
    .unwrap();
    assert_eq!(nodes[..2], [[sentinel; 2]; 2]);
    assert_eq!(nodes[7..], [[sentinel; 2]; 2]);
    for length in [0, 1, 4, 6, 100_002] {
        let mut out = vec![[sentinel; 2]; length];
        invalid_name(
            &aero::naca4_nodes(T::ZERO, T::ZERO, T::ONE, TrailingEdge::Open, &mut out),
            "out",
        );
        assert!(out.iter().all(|v| *v == [sentinel; 2]));
    }
    let shape = &nodes[2..7];
    let mut exact = vec![T::ZERO; 30];
    let mut cp = vec![T::ZERO; 4];
    let result = aero::hess_smith(shape, f(0.1), &mut exact, &mut cp).unwrap();
    let mut work = [sentinel; 36];
    let mut pressure = [sentinel; 8];
    let padded = aero::hess_smith(shape, f(0.1), &mut work[2..34], &mut pressure[2..6]).unwrap();
    assert_eq!(result, padded);
    assert_eq!(cp, pressure[2..6]);
    assert!(work[..2].iter().chain(&work[32..]).all(|v| *v == sentinel));
    assert!(
        pressure[..2]
            .iter()
            .chain(&pressure[6..])
            .all(|v| *v == sentinel)
    );
    invalid_name(&aero::hess_smith(shape, T::ZERO, &mut [], &mut []), "work");
    invalid_name(&aero::hess_smith(shape, T::ZERO, &mut exact, &mut []), "cp");
    for name in ["lifting_line", "vlm"] {
        let mut minimum = vec![T::ZERO; 6];
        let mut padded = [sentinel; 12];
        let call = |w: &mut [T]| {
            if name == "vlm" {
                aero::vlm(f(8.0), T::ONE, T::ZERO, f(0.1), 2, w).map(|v| v.to_vec())
            } else {
                aero::lifting_line(f(8.0), T::ONE, f(0.1), T::ZERO, f(6.0), 2, w)
                    .map(|v| v.to_vec())
            }
        };
        invalid_name(&call(&mut minimum[..5]), "work");
        assert_eq!(call(&mut minimum), call(&mut padded[2..10]));
        assert!(
            padded[..2]
                .iter()
                .chain(&padded[8..])
                .all(|v| *v == sentinel)
        );
    }
}

#[test]
fn caller_buffers_and_subslices() {
    buffer_checks::<f32>();
    buffer_checks::<f64>();
}

fn close<T: Float>(got: T, want: f64, scale: f64, k: f64) {
    let bound = k * T::EPSILON.to_f64() * scale;
    assert!(
        (got.to_f64() - want).abs() <= bound,
        "{got:?} expected {want} bound {bound}"
    );
}

/// Given count endpoints and adjacent rejected counts, when called in both types,
/// then each public count/buffer contract is enforced before assembly.
fn counts<T: Float>() {
    let f = T::from_f64;
    for n in [0, 501, usize::MAX] {
        invalid_name(
            &aero::lifting_line(T::ONE, T::ONE, T::ONE, T::ZERO, T::ONE, n, &mut []),
            "n",
        );
        invalid_name(&aero::vlm(T::ONE, T::ONE, T::ZERO, T::ONE, n, &mut []), "n");
    }
    for n in [1, 3, 499] {
        invalid_name(&aero::vlm(T::ONE, T::ONE, T::ZERO, T::ONE, n, &mut []), "n");
    }
    for n in [0, 100_001, u32::MAX] {
        invalid_name(&aero::thin_naca4_fourier(T::ZERO, T::ZERO, n), "n");
    }
    for n in [1, 100_000] {
        close(
            aero::thin_naca4_fourier(T::ZERO, T::ZERO, n).unwrap(),
            0.0,
            1.0,
            1.0,
        );
    }
    let mut maximum = vec![[T::ZERO; 2]; 100_001];
    aero::naca4_nodes(T::ZERO, T::ZERO, f(0.12), TrailingEdge::Open, &mut maximum).unwrap();
    assert!(maximum.iter().flatten().all(|v| v.is_finite()));
    for n in [1, 500] {
        let mut work = vec![T::ZERO; n * (n + 1)];
        assert!(
            aero::lifting_line(f(8.0), f(0.4), f(0.1), T::ZERO, f(6.0), n, &mut work)
                .unwrap()
                .iter()
                .all(|v| v.is_finite())
        );
    }
    for n in [2, 500] {
        let mut work = vec![T::ZERO; n * (n + 1)];
        assert!(
            aero::vlm(f(8.0), T::ZERO, f(-1.4), f(0.1), n, &mut work)
                .unwrap()
                .iter()
                .all(|v| v.is_finite())
        );
    }
}

#[test]
fn counts_f32() {
    counts::<f32>();
}
#[test]
fn counts_f64() {
    counts::<f64>();
}

/// Given fresh four/five-digit shapes, when branches, maxima and scaling run,
/// then analytic identities and independent split quadrature hold.
fn geometry_properties<T: Float>(single: bool) {
    let f = T::from_f64;
    for p in [0.05, 0.23, 0.71, 0.95] {
        let p = f(p);
        let m = f(0.037);
        for x in [
            neighbor(p.to_f64(), false, single),
            p.to_f64(),
            neighbor(p.to_f64(), true, single),
        ] {
            let [y, slope] = naca4_camber(m, p, f(x)).unwrap();
            close(y, m.to_f64(), 1.0, 16.0);
            close(slope, 0.0, 1.0, 128.0);
        }
        for x in [T::ZERO, f(0.19), T::ONE] {
            let low = naca4_camber(m, p, x).unwrap();
            let high = naca4_camber(m + m, p, x).unwrap();
            for i in 0..2 {
                close(high[i], 2.0 * low[i].to_f64(), 1.0, 16.0);
            }
        }
    }
    for edge in [TrailingEdge::Open, TrailingEdge::Closed] {
        let [x, y] = aero::naca4_thickness_max(f(0.13), edge).unwrap();
        let coefficient = if edge == TrailingEdge::Open {
            -0.1015
        } else {
            -0.1036
        };
        let xx = x.to_f64();
        let derivative = 0.2969 / (2.0 * xx.sqrt()) - 0.1260 - 0.7032 * xx
            + 0.8529 * xx * xx
            + 4.0 * coefficient * xx.powi(3);
        assert!(derivative.abs() <= 32.0 * T::EPSILON.to_f64());
        let high = aero::naca4_thickness_max(f(0.26), edge).unwrap();
        close(high[0], xx, 1.0, 4.0);
        close(high[1], 2.0 * y.to_f64(), 1.0, 8.0);
        for offset in [-0.01, 0.01] {
            assert!(naca4_thickness(f(0.13), f(xx + offset), edge).unwrap() < y);
        }
    }
}

fn geometry5_properties<T: Float>(single: bool) {
    let f = T::from_f64;
    for raw in [0.05, 0.17, 0.4] {
        let p = f(raw);
        // Independent monotone root solve in f64, not the public constants solver.
        let (mut lo, mut hi) = (p.to_f64(), 1.0);
        for _ in 0..60 {
            let mid = lo.midpoint(hi);
            if mid * (1.0 - (mid / 3.0).sqrt()) < p.to_f64() {
                lo = mid;
            } else {
                hi = mid;
            }
        }
        let branch = f(lo.midpoint(hi)).to_f64();
        let c = f(0.37);
        let at = aero::naca5_camber(c, p, f(branch)).unwrap();
        for x in [
            neighbor(branch, false, single),
            neighbor(branch, true, single),
        ] {
            let v = aero::naca5_camber(c, p, f(x)).unwrap();
            for i in 0..2 {
                close(v[i], at[i].to_f64(), 1.0, 256.0);
            }
        }
        close(aero::naca5_camber(c, p, p).unwrap()[1], 0.0, 1.0, 256.0);
        for x in [T::ZERO, f(0.31), T::ONE] {
            let low = aero::naca5_camber(c, p, x).unwrap();
            let high = aero::naca5_camber(c + c, p, x).unwrap();
            for i in 0..2 {
                close(high[i], 2.0 * low[i].to_f64(), 1.0, 256.0);
            }
            if x == T::ZERO || x == T::ONE {
                close(low[0], 0.0, 1.0, 32.0);
            }
        }
        let [_, k] = aero::naca5_constants(c, p).unwrap().map(Float::to_f64);
        let theta = (1.0 - 2.0 * branch).acos();
        let integral = |steps| {
            simpson(
                |th| {
                    let x = (1.0 - th.cos()) / 2.0;
                    let slope = if x < branch {
                        k / 6.0
                            * (3.0 * x * x - 6.0 * branch * x + branch * branch * (3.0 - branch))
                    } else {
                        -k * branch.powi(3) / 6.0
                    };
                    2.0 * slope * th.cos()
                },
                0.0,
                theta,
                steps,
            ) + simpson(
                |th| -k * branch.powi(3) / 3.0 * th.cos(),
                theta,
                core::f64::consts::PI,
                steps,
            )
        };
        let (coarse, fine) = (integral(128), integral(256));
        let bound = 2.0 * (fine - coarse).abs() / 15.0 + 2048.0 * T::EPSILON.to_f64();
        assert!((fine - c.to_f64()).abs() <= bound);
    }
}

fn simpson(f: impl Fn(f64) -> f64, a: f64, b: f64, n: u32) -> f64 {
    let h = (b - a) / f64::from(n);
    let sum: f64 = (1..n)
        .map(|i| f(a + h * f64::from(i)) * if i % 2 == 0 { 2.0 } else { 4.0 })
        .sum();
    (f(a) + f(b) + sum) * h / 3.0
}

#[test]
fn independent_geometry_properties() {
    geometry_properties::<f32>(true);
    geometry_properties::<f64>(false);
    geometry5_properties::<f32>(true);
    geometry5_properties::<f64>(false);
}

/// Given a diagonally dominant system (infinity condition bound <= 3), when row
/// permutation/scaling changes, then known solution and independent residual hold.
#[test]
fn dense_residual_and_equation_invariance() {
    fn run<T: Float>() {
        let f = T::from_f64;
        for permutation in [[0, 1, 2], [2, 0, 1], [1, 2, 0]] {
            let rows = [
                [4.0, 1.0, -1.0, 0.0],
                [1.0, 5.0, 1.0, -1.0],
                [-1.0, 1.0, 6.0, 16.0],
            ];
            let mut matrix: Vec<T> = permutation
                .into_iter()
                .zip([0.5, -2.0, 4.0])
                .flat_map(|(i, scale)| rows[i].map(|v| f(v * scale)))
                .collect();
            solve_dense(&mut matrix, 3).unwrap();
            let x = [matrix[3], matrix[7], matrix[11]].map(Float::to_f64);
            for (got, want) in x.into_iter().zip([1.0, -1.0, 3.0]) {
                assert!((got - want).abs() <= 32.0 * T::EPSILON.to_f64());
            }
            for row in rows {
                let residual = row[..3].iter().zip(x).map(|(a, b)| a * b).sum::<f64>() - row[3];
                assert!(residual.abs() <= 128.0 * T::EPSILON.to_f64());
            }
        }
    }
    run::<f32>();
    run::<f64>();
}

/// Exact real form of the map, independent of the crate's geometry functions.
fn mapped(theta: f64) -> ([f64; 2], [f64; 2]) {
    let (s, c) = theta.sin_cos();
    let (x, y) = (1.13 * c - 0.13, 1.13 * s);
    let (dx, dy) = (-1.13 * s, 1.13 * c);
    let d = x * x + y * y;
    let dd = 2.0 * (x * dx + y * dy);
    (
        [x + x / d, y - y / d],
        [
            dx + dx / d - x * dd / (d * d),
            dy - dy / d + y * dd / (d * d),
        ],
    )
}

fn mapped_nodes<T: Float>(n: u32) -> Vec<[T; 2]> {
    let f = T::from_f64;
    (0..=n)
        .map(|i| {
            mapped(-core::f64::consts::TAU * f64::from(i) / f64::from(n))
                .0
                .map(f)
        })
        .collect()
}

/// Given exact mapped geometry, when midpoint pressure integration is doubled
/// twice, then it recovers Kutta-Joukowski lift without a crate geometry call.
#[test]
fn joukowski_pressure_integration() {
    fn run<T: Float>() {
        let f = T::from_f64;
        let alpha = f(0.083).to_f64();
        let chord = 2.0 + 1.26 + 1.0 / 1.26;
        let analytic = 8.0 * core::f64::consts::PI * 1.13 * alpha.sin() / chord;
        let mut errors = Vec::new();
        for n in [128, 256, 512] {
            let h = core::f64::consts::TAU / f64::from(n);
            let mut force = [0.0; 2];
            for i in 0..n {
                let th = -(f64::from(i) + 0.5) * h;
                let (_, derivative) = mapped(th);
                let cp = aero::joukowski_cp(f(0.13), T::ZERO, f(alpha), f(th))
                    .unwrap()
                    .to_f64();
                assert!(cp <= 1.0 + 16.0 * T::EPSILON.to_f64());
                // Stable analytic speed using sin(th-alpha)+sin(alpha) factored at cusp.
                let z = 2.0 * (th / 2.0).sin() * (th / 2.0 - alpha).cos();
                let (_, d) = mapped(th);
                let speed = 2.0 * z * 1.13 / d[0].hypot(d[1]);
                assert!((cp - (1.0 - speed * speed)).abs() <= 4096.0 * T::EPSILON.to_f64());
                force[0] -= cp * derivative[1] * h;
                force[1] += cp * derivative[0] * h;
            }
            let lift = (alpha.cos() * force[1] - alpha.sin() * force[0]) / chord;
            errors.push((lift - analytic).abs());
        }
        // Midpoint O(h^2); 0.01/n^2 is a conservative resolved-envelope floor,
        // with summed target cp roundoff explicitly added.
        assert!(errors[2] <= 2.0 * errors[1] + 8192.0 * T::EPSILON.to_f64());
        assert!(
            errors[2] <= 0.01 / 512.0_f64.powi(2) + 8192.0 * T::EPSILON.to_f64(),
            "{errors:?}"
        );
    }
    run::<f32>();
    run::<f64>();
}

fn pressure_force(nodes: &[[f64; 2]], cp: &[f64]) -> [f64; 3] {
    let (mut fx, mut fy, mut moment) = (0.0, 0.0, 0.0);
    for (ends, &pressure) in nodes.windows(2).zip(cp) {
        let dx = ends[1][0] - ends[0][0];
        let dy = ends[1][1] - ends[0][1];
        let (px, py) = (pressure * dy, -pressure * dx);
        fx += px;
        fy += py;
        moment += ends[0][0].midpoint(ends[1][0]) * py - ends[0][1].midpoint(ends[1][1]) * px;
    }
    [fx, fy, moment]
}

/// Numeric line-source velocity integral, with analytic self jump; no panel
/// logarithm, atan2 influence formula or crate matrix assembly is used here.
fn panel_velocity(nodes: &[[f64; 2]], q: &[f64], i: usize, steps: u32) -> [f64; 2] {
    let mid = [
        nodes[i][0].midpoint(nodes[i + 1][0]),
        nodes[i][1].midpoint(nodes[i + 1][1]),
    ];
    let mut velocity = [0.083_f64.cos(), 0.083_f64.sin()];
    let gamma = q[nodes.len() - 1];
    for (j, ends) in nodes.windows(2).enumerate() {
        let delta = [ends[1][0] - ends[0][0], ends[1][1] - ends[0][1]];
        let length = delta[0].hypot(delta[1]);
        let source = if i == j {
            [-delta[1] / (2.0 * length), delta[0] / (2.0 * length)]
        } else {
            [0, 1].map(|axis| {
                simpson(
                    |t| {
                        let rx = mid[0] - ends[0][0] - t * delta[0];
                        let ry = mid[1] - ends[0][1] - t * delta[1];
                        [rx, ry][axis] * length / (core::f64::consts::TAU * (rx * rx + ry * ry))
                    },
                    0.0,
                    1.0,
                    steps,
                )
            })
        };
        velocity[0] += q[j] * source[0] + gamma * source[1];
        velocity[1] += q[j] * source[1] - gamma * source[0];
    }
    velocity
}

/// Given the solved unknowns, when independent line integrals reconstruct flow,
/// then impermeability, Kutta, pressure, lift and origin moment all agree.
#[test]
fn panel_independent_residual_and_force() {
    fn run<T: Float>() {
        let f = T::from_f64;
        let nodes = mapped_nodes::<T>(12);
        let real: Vec<_> = nodes.iter().map(|v| v.map(Float::to_f64)).collect();
        let mut work = vec![T::ZERO; 13 * 14];
        let mut cp = [T::ZERO; 12];
        let result = aero::hess_smith(&nodes, f(0.083), &mut work, &mut cp).unwrap();
        let q: Vec<_> = work.chunks_exact(14).map(|r| r[13].to_f64()).collect();
        let mut tangents = Vec::new();
        for i in 0..12 {
            let coarse = panel_velocity(&real, &q, i, 128);
            let fine = panel_velocity(&real, &q, i, 256);
            let dx = real[i + 1][0] - real[i][0];
            let dy = real[i + 1][1] - real[i][1];
            let length = dx.hypot(dy);
            let discretization = 2.0 * (fine[0] - coarse[0]).hypot(fine[1] - coarse[1]) / 15.0;
            let bound = discretization + 8192.0 * T::EPSILON.to_f64();
            assert!((-dy * fine[0] + dx * fine[1]).abs() / length <= bound);
            let vt = (dx * fine[0] + dy * fine[1]) / length;
            assert!((cp[i].to_f64() - (1.0 - vt * vt)).abs() <= bound * (1.0 + 2.0 * vt.abs()));
            tangents.push(vt);
        }
        assert!((tangents[0] + tangents[11]).abs() <= 16384.0 * T::EPSILON.to_f64() + 1e-9);
        let pressures: Vec<_> = cp.map(Float::to_f64).to_vec();
        let [fx, fy, moment] = pressure_force(&real, &pressures);
        let chord = real
            .iter()
            .map(|p| (p[0] - real[0][0]).hypot(p[1] - real[0][1]))
            .fold(0.0, f64::max);
        close(
            result[1],
            (0.083_f64.cos() * fy - 0.083_f64.sin() * fx) / chord,
            1.0,
            256.0,
        );
        close(result[2], -moment / chord.powi(2), 1.0, 256.0);
    }
    run::<f32>();
    run::<f64>();
}

/// Given a smooth symmetric mapped section, when 24/48/96-panel meshes run,
/// then both lift errors shrink inside independently generated O envelopes.
#[test]
fn panel_three_level_convergence() {
    fn run<T: Float>() {
        let f = T::from_f64;
        let alpha = f(0.083).to_f64();
        let chord = 2.0 + 1.26 + 1.0 / 1.26;
        let exact = 8.0 * core::f64::consts::PI * 1.13 * alpha.sin() / chord;
        let mut previous = [f64::INFINITY; 2];
        for n in [24, 48, 96] {
            let nodes = mesh_nodes::<T>(usize::try_from(n).unwrap());
            let n = usize::try_from(n).unwrap();
            let mut cp = vec![T::ZERO; n];
            let result = aero::hess_smith(
                &nodes,
                f(alpha),
                &mut vec![T::ZERO; (n + 1) * (n + 2)],
                &mut cp,
            )
            .unwrap();
            if n == 24 {
                let mut w = vec![T::ZERO; (n + 1) * (n + 2)];
                let zero = aero::hess_smith(&nodes, T::ZERO, &mut w, &mut cp).unwrap();
                let higher = aero::hess_smith(&nodes, f(0.12), &mut w, &mut cp).unwrap();
                for i in 0..2 {
                    close(zero[i], 0.0, 1.0, 4096.0);
                    assert!(zero[i] < result[i] && result[i] < higher[i]);
                }
            }
            let errors = [
                (result[0].to_f64() - exact).abs(),
                (result[1] - result[0]).abs().to_f64(),
            ];
            for ((error, old), bound) in errors
                .into_iter()
                .zip(previous)
                .zip(mesh_envelope::<T>(n, exact))
            {
                assert!(
                    error < old && error <= bound,
                    "n={n} errors={errors:?} previous={previous:?} bound={bound}"
                );
            }
            previous = errors;
        }
    }
    run::<f32>();
    run::<f64>();
}

/// Given independent circulation modes, when force and drag are integrated,
/// then symmetry, angle parity, normalization and the high-AR limit agree.
#[test]
fn wing_modes_force_and_limits() {
    fn run<T: Float>() {
        let f = T::from_f64;
        for ar in [8.0, 32.0, 128.0] {
            let aspect = f(ar);
            let mut work = [T::ZERO; 12 * 13];
            let ll = aero::lifting_line(aspect, f(0.4), f(0.01), T::ZERO, f(6.0), 12, &mut work)
                .unwrap();
            let modes: Vec<_> = work.chunks_exact(13).map(|r| r[12].to_f64()).collect();
            let energy: f64 = modes
                .iter()
                .zip((1..24).step_by(2))
                .map(|(a, k)| f64::from(k) * a * a)
                .sum();
            close(ll[0], core::f64::consts::PI * ar * modes[0], 1.0, 64.0);
            close(ll[1], core::f64::consts::PI * ar * energy, 1.0, 64.0);
            close(ll[2], modes[0].powi(2) / energy, 1.0, 128.0);
            assert!(ll[2] > T::ZERO && ll[2].to_f64() <= 1.0 + 64.0 * T::EPSILON.to_f64());
            if ar < 10.0 {
                assert!(ll[2].to_f64() > 0.98);
            }
            let elliptic = aero::elliptic_wing(aspect, f(6.0), f(0.01)).unwrap();
            let slope = elliptic[0].to_f64() / f(0.01).to_f64();
            assert!(slope < 6.0 && slope > 6.0 * (1.0 - 6.0 / (core::f64::consts::PI * ar)));
            close(
                elliptic[1],
                elliptic[0].to_f64().powi(2) / (core::f64::consts::PI * ar),
                1.0,
                32.0,
            );
            wing_force::<T>(aspect, ar);
        }
    }
    run::<f32>();
    run::<f64>();
}

fn wing_force<T: Float>(aspect: T, ar: f64) {
    let f = T::from_f64;
    for alpha in [0.01, -0.01, 0.02] {
        let mut gamma = [T::ZERO; 12 * 13];
        let vlm = aero::vlm(aspect, f(0.4), T::ZERO, f(alpha), 12, &mut gamma).unwrap();
        let g: Vec<_> = gamma.chunks_exact(13).map(|r| r[12].to_f64()).collect();
        for (a, b) in g.iter().zip(g.iter().rev()) {
            assert!((a - b).abs() <= 256.0 * T::EPSILON.to_f64());
        }
        let force = ar * g.iter().sum::<f64>() / 12.0;
        close(vlm[0], force, 1.0, 64.0);
        let drag: f64 = g
            .iter()
            .enumerate()
            .map(|(i, gi)| {
                let y = -1.0 + (2.0 * f64::from(u32::try_from(i).unwrap()) + 1.0) / 12.0;
                let w: f64 = g
                    .iter()
                    .enumerate()
                    .map(|(j, gj)| {
                        let left = -1.0 + 2.0 * f64::from(u32::try_from(j).unwrap()) / 12.0;
                        gj * (1.0 / (y - left - 2.0 / 12.0) - 1.0 / (y - left))
                            / core::f64::consts::TAU
                    })
                    .sum();
                -gi * w * ar / 24.0
            })
            .sum();
        close(vlm[1], drag, 1.0, 128.0);
        let base = aero::vlm(aspect, f(0.4), T::ZERO, f(0.01), 12, &mut gamma).unwrap();
        let ratio = f(alpha).to_f64().sin() / f(0.01).to_f64().sin();
        close(vlm[0], base[0].to_f64() * ratio, 1.0, 256.0);
        close(vlm[1], base[1].to_f64() * ratio * ratio, 1.0, 256.0);
        let paired = aero::vlm(aspect, f(0.4), T::ZERO, -f(alpha), 12, &mut gamma).unwrap();
        close(paired[0], -vlm[0].to_f64(), 1.0, 64.0);
        close(paired[1], vlm[1].to_f64(), 1.0, 64.0);
    }
}

fn mesh_envelope<T: Float>(n: usize, exact: f64) -> [f64; 2] {
    let kind = if T::EPSILON.to_f64() > 1e-10 {
        "f32"
    } else {
        "f64"
    };
    let case = format!("convergence{n}");
    let mut oracle = [0.0; 2];
    let mut bound = [0.0; 2];
    for line in include_str!("sverif/generated/fresh_points.tsv")
        .lines()
        .filter(|l| !l.starts_with('#'))
    {
        let row: Vec<_> = line.split('\t').collect();
        if row[0] == kind && row[3] == case {
            let i: usize = row[5].parse().unwrap();
            if i < 2 {
                oracle[i] = row[6].parse().unwrap();
                bound[i] = row[7].parse::<f64>().unwrap()
                    * row[8].parse::<f64>().unwrap()
                    * T::EPSILON.to_f64();
            }
        }
    }
    assert!(bound.iter().all(|b| *b > 0.0));
    [
        (oracle[0] - exact).abs() + bound[0],
        (oracle[1] - oracle[0]).abs() + bound[0] + bound[1],
    ]
}

/// Given a small-angle unswept rectangular wing, when mesh and aspect ratio
/// grow through three levels, then the VLM/LL difference decreases within the
/// shared-model O(1/AR + 1/n) envelope (plus the sin(alpha)-alpha remainder).
#[test]
fn wing_three_level_common_limit() {
    fn run<T: Float>() {
        let f = T::from_f64;
        let mut previous = f64::INFINITY;
        for (ar, n) in [(32.0, 12), (64.0, 24), (128.0, 48)] {
            let mut work = vec![T::ZERO; n * (n + 1)];
            let a = f(0.007);
            let ll = aero::lifting_line(
                f(ar),
                T::ONE,
                a,
                T::ZERO,
                f(core::f64::consts::TAU),
                n,
                &mut work,
            )
            .unwrap();
            let vlm = aero::vlm(f(ar), T::ONE, T::ZERO, a, n, &mut work).unwrap();
            let difference = (ll[0] - vlm[0]).abs().to_f64() / a.to_f64();
            let envelope = core::f64::consts::TAU
                * (1.0 / ar
                    + 1.0 / f64::from(u32::try_from(n).unwrap())
                    + a.to_f64().powi(2) / 6.0);
            assert!(
                difference < previous && difference <= envelope,
                "AR={ar} difference={difference} bound={envelope}"
            );
            previous = difference;
        }
    }
    run::<f32>();
    run::<f64>();
}

/// Given a target-subnormal x/t, when thickness and symmetric surfaces run,
/// then independent polynomial and normal geometry agree with roundoff plus
/// an explicit absolute output-quantization allowance.
#[test]
fn subnormal_thickness_and_surfaces() {
    fn run<T: Float>(tiny: f64) {
        let f = T::from_f64;
        for (t, x) in [
            (0.13, tiny),
            (tiny, 0.19),
            (tiny, tiny),
            (0.13, 0.0),
            (0.13, 1.0),
        ] {
            let (t, x) = (f(t), f(x));
            for edge in [TrailingEdge::Open, TrailingEdge::Closed] {
                let xx = x.to_f64();
                let coefficient = if edge == TrailingEdge::Open {
                    0.1015
                } else {
                    0.1036
                };
                let want = t.to_f64()
                    * 5.0
                    * (0.2969 * xx.sqrt() - 0.1260 * xx - 0.3516 * xx.powi(2)
                        + 0.2843 * xx.powi(3)
                        - coefficient * xx.powi(4));
                let y = naca4_thickness(t, x, edge).unwrap().to_f64();
                let scale = if xx > 0.99 { t.to_f64() } else { want.abs() };
                let bound = 32.0 * T::EPSILON.to_f64() * scale + 4.0 * tiny;
                assert!((y - want).abs() <= bound);
                let surface = aero::naca4_surface(T::ZERO, T::ZERO, t, x, edge)
                    .unwrap()
                    .map(Float::to_f64);
                assert_eq!(surface[0].to_bits(), xx.to_bits());
                assert_eq!(surface[2].to_bits(), xx.to_bits());
                assert!((surface[1] - want).abs() <= bound && (surface[3] + want).abs() <= bound);
            }
        }
    }
    run::<f32>(f64::from(f32::from_bits(1)));
    run::<f64>(f64::from_bits(1));
}

/// Given scaled and translated node coordinates, when solved, then pressure and
/// lift stay invariant and origin moment follows the independently summed force.
#[test]
fn panel_units_and_origin_translation() {
    fn run<T: Float>() {
        let f = T::from_f64;
        let base = mapped_nodes::<T>(12);
        let shifted: Vec<_> = base
            .iter()
            .map(|p| [T::TWO * p[0] + f(0.3), T::TWO * p[1] - f(0.2)])
            .collect();
        let mut cp = [T::ZERO; 12];
        let mut work = [T::ZERO; 182];
        let result = aero::hess_smith(&base, f(0.083), &mut work, &mut cp).unwrap();
        let real: Vec<_> = base.iter().map(|p| p.map(Float::to_f64)).collect();
        let pressures: Vec<_> = cp.map(Float::to_f64).to_vec();
        let [fx, fy, moment] = pressure_force(&real, &pressures);
        let chord = real
            .iter()
            .map(|p| (p[0] - real[0][0]).hypot(p[1] - real[0][1]))
            .fold(0.0, f64::max);
        let moved = aero::hess_smith(&shifted, f(0.083), &mut work, &mut cp).unwrap();
        for i in 0..2 {
            close(moved[i], result[i].to_f64(), 1.0, 4096.0);
        }
        for (value, expected) in cp.into_iter().zip(pressures) {
            close(value, expected, 1.0, 4096.0);
        }
        close(
            moved[2],
            -(4.0 * moment + 0.6 * fy + 0.4 * fx) / (4.0 * chord * chord),
            1.0,
            4096.0,
        );
    }
    run::<f32>();
    run::<f64>();
}

fn mesh_nodes<T: Float>(n: usize) -> Vec<[T; 2]> {
    let f = T::from_f64;
    let kind = if T::EPSILON.to_f64() > 1e-10 {
        "f32"
    } else {
        "f64"
    };
    let case = format!("convergence{n}");
    for line in include_str!("sverif/generated/fresh_points.tsv")
        .lines()
        .filter(|l| !l.starts_with('#'))
    {
        let row: Vec<_> = line.split('\t').collect();
        if row[0] == kind && row[3] == case {
            let args: Vec<T> = row[4]
                .split(',')
                .skip(1)
                .map(|v| f(v.parse().unwrap()))
                .collect();
            return args.chunks_exact(2).map(|p| [p[0], p[1]]).collect();
        }
    }
    panic!("missing independent mesh {kind} {n}");
}

/// Given functions whose bodies evaluate with `f64` intermediates (`src/naca4.rs` private
/// `thickness`, `src/thin_airfoil.rs` `integral`), when their rustdoc is read, then the
/// `# Precision` section does not claim `f32` evaluation with no promotion to `f64` (F8).
#[test]
#[ignore = "F8: Precision docs contradict f64 intermediates"]
fn precision_docs_match_f64_intermediates() {
    let naca4 = include_str!("../src/naca4.rs");
    let thin = include_str!("../src/thin_airfoil.rs");
    let mut wrong = Vec::new();
    for (source, item) in [
        (naca4, "\npub fn naca4_thickness<"),
        (naca4, "\npub fn naca4_surface<"),
        (naca4, "\npub fn naca4_thickness_max<"),
        (thin, "\npub fn thin_naca4_fourier<"),
    ] {
        let (head, _) = source.split_once(item).expect("item is present");
        let doc = head
            .lines()
            .rev()
            .take_while(|line| line.starts_with("///") || line.starts_with("#["))
            .collect::<String>();
        assert!(doc.contains("# Precision"), "{item}");
        if doc.contains("with no promotion to `f64`") {
            wrong.push(item);
        }
    }
    assert!(
        wrong.is_empty(),
        "precision docs deny f64 intermediates: {wrong:?}"
    );
}
