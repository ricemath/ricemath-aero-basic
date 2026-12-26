//! Uncertain forms: bits of the value, exact inputs, `near_limit`, no slope, correlation checks.

use ricemath_aero_basic::lifting_line::{elliptic_wing_propagate, elliptic_wing_u};
use ricemath_aero_basic::naca4::{naca4_thickness_propagate, naca4_thickness_u};
use ricemath_aero_basic::uncertain::{Measured, UncertainError, WarningKind};
use ricemath_aero_basic::{TrailingEdge, elliptic_wing, naca4_thickness};

fn m(v: f64, s: f64) -> Measured<f64> {
    Measured::new(v, s).unwrap()
}

#[test]
fn value_has_the_bits_of_the_plain_result() {
    let r = naca4_thickness_u(m(0.12, 0.01), m(0.3, 0.02), TrailingEdge::Open).unwrap();
    let p = naca4_thickness(0.12_f64, 0.3, TrailingEdge::Open).unwrap();
    assert_eq!(r.value.to_bits(), p.to_bits());
    let w = elliptic_wing_u(m(8.0, 0.1), m(6.3, 0.1), m(0.1, 0.01)).unwrap();
    let [cl, cdi] = elliptic_wing(8.0_f64, 6.3, 0.1).unwrap();
    assert_eq!(w.cl.unwrap().value.to_bits(), cl.to_bits());
    assert_eq!(w.cdi.unwrap().value.to_bits(), cdi.to_bits());
}

#[test]
fn exact_inputs_give_zero_std_dev() {
    let r = naca4_thickness_u(m(0.12, 0.0), m(0.0, 0.0), TrailingEdge::Closed).unwrap();
    assert_eq!(r.std_dev, 0.0);
    let w = elliptic_wing_u(m(8.0, 0.0), m(6.3, 0.0), m(0.1, 0.0)).unwrap();
    assert_eq!(w.cl.unwrap().std_dev, 0.0);
}

#[test]
fn gradient_matches_central_difference() {
    let te = TrailingEdge::Open;
    let g = naca4_thickness_propagate(&[0.12_f64, 0.3], &[0.0, 0.0], None, te)
        .unwrap()
        .gradient;
    let h = 1e-6;
    let f = |t: f64, x: f64| naca4_thickness(t, x, te).unwrap();
    let dt = (f(0.12 + h, 0.3) - f(0.12 - h, 0.3)) / (2.0 * h);
    let dx = (f(0.12, 0.3 + h) - f(0.12, 0.3 - h)) / (2.0 * h);
    assert!((g[0] - dt).abs() < 1e-8 && (g[1] - dx).abs() < 1e-8);
    let [cl, cdi] = elliptic_wing_propagate(&[8.0_f64, 6.3, 0.1], &[0.0; 3], None).unwrap();
    let e = |a: f64, b: f64, c: f64| elliptic_wing(a, b, c).unwrap();
    let base = [8.0, 6.3, 0.1];
    for i in 0..3 {
        let (mut up, mut dn) = (base, base);
        up[i] += h;
        dn[i] -= h;
        let (u, d) = (e(up[0], up[1], up[2]), e(dn[0], dn[1], dn[2]));
        assert!((cl.gradient[i] - (u[0] - d[0]) / (2.0 * h)).abs() < 1e-7);
        assert!((cdi.gradient[i] - (u[1] - d[1]) / (2.0 * h)).abs() < 1e-7);
    }
}

#[test]
fn correlated_inputs_change_the_std_dev() {
    let c = [[1.0, 1.0], [1.0, 1.0]];
    let a = naca4_thickness_propagate(&[0.12_f64, 0.3], &[0.01, 0.01], None, TrailingEdge::Open);
    let b = naca4_thickness_propagate(
        &[0.12_f64, 0.3],
        &[0.01, 0.01],
        Some(&c),
        TrailingEdge::Open,
    );
    let (a, b) = (a.unwrap(), b.unwrap());
    let (g0, g1) = (a.gradient[0], a.gradient[1]);
    assert!((a.output.std_dev - 0.01 * (g0 * g0 + g1 * g1).sqrt()).abs() < 1e-15);
    assert!((b.output.std_dev - 0.01 * (g0 + g1).abs()).abs() < 1e-15);
}

#[test]
fn bad_correlation_and_std_dev_are_refused() {
    let te = TrailingEdge::Open;
    let v = [0.12_f64, 0.3];
    let bad_diag = [[2.0, 0.0], [0.0, 1.0]];
    let asym = [[1.0, 0.5], [0.4, 1.0]];
    let not_psd = [[1.0, 2.0], [2.0, 1.0]];
    for c in [bad_diag, asym, not_psd] {
        let r = naca4_thickness_propagate(&v, &[0.1, 0.1], Some(&c), te);
        assert!(matches!(r, Err(UncertainError::BadCorrelation { .. })));
    }
    assert_eq!(
        Measured::new(1.0_f64, -1.0).map_err(UncertainError::from),
        Err(UncertainError::BadStdDev { input: "" })
    );
    assert!(Measured::new(1.0_f64, f64::NAN).is_err());
    assert!(Measured::new(1.0_f64, f64::INFINITY).is_err());
    let r = naca4_thickness_propagate(&v, &[0.1, -1.0], None, te);
    assert_eq!(r, Err(UncertainError::BadStdDev { input: "x" }));
    assert_eq!(
        UncertainError::BadStdDev { input: "x" }.to_string(),
        "std_dev of input `x` is negative, infinite or NaN"
    );
}

#[test]
fn near_limit_names_the_input() {
    let r = naca4_thickness_u(m(0.12, 0.0), m(0.98, 0.02), TrailingEdge::Open).unwrap();
    let w = r.warning.unwrap();
    assert_eq!((w.kind, w.input), (WarningKind::NearLimit, "x"));
    assert!(r.to_string().ends_with("(warning: near_limit: x)"));
    let r = naca4_thickness_u(m(0.03, 0.02), m(0.5, 0.0), TrailingEdge::Open).unwrap();
    assert_eq!(r.warning.unwrap().input, "t");
    let w = elliptic_wing_u(m(8.0, 0.0), m(0.5, 0.3), m(0.1, 0.0)).unwrap();
    assert_eq!(w.cl.unwrap().warning.unwrap().input, "a0");
    // A nominal value outside the range is an error, as in the plain call.
    assert!(naca4_thickness_u(m(0.12, 0.0), m(1.5, 0.1), TrailingEdge::Open).is_err());
}

#[test]
fn no_slope_at_the_square_root_edge() {
    let te = TrailingEdge::Open;
    // x exact at 0: `_u` gives the plain value with std_dev 0 (t uncertain only).
    let r = naca4_thickness_u(m(0.12, 0.01), m(0.0, 0.0), te).unwrap();
    assert_eq!(r.value, 0.0);
    // x uncertain at 0: no finite slope.
    let e = naca4_thickness_u(m(0.12, 0.0), m(0.0, 0.01), te).unwrap_err();
    assert!(matches!(e, UncertainError::Unavailable(u) if u.reason.contains('x')));
    // `_propagate` promises the full gradient, so it fails also when the inputs are exact.
    assert!(naca4_thickness_propagate(&[0.12_f64, 0.0], &[0.0, 0.0], None, te).is_err());
    // Inside the range near the edge the result is normal, with near_limit.
    let r = naca4_thickness_u(m(0.12, 0.0), m(0.001, 0.01), te).unwrap();
    assert!(r.std_dev.is_finite() && r.warning.is_some());
}

#[test]
fn f32_rounds_once() {
    let r = naca4_thickness_u(
        Measured::new(0.12_f32, 0.01).unwrap(),
        Measured::new(0.3_f32, 0.01).unwrap(),
        TrailingEdge::Open,
    )
    .unwrap();
    let d = naca4_thickness_u(
        m(f64::from(0.12_f32), 0.01),
        m(f64::from(0.3_f32), 0.01),
        TrailingEdge::Open,
    )
    .unwrap();
    assert!((f64::from(r.std_dev) - d.std_dev).abs() <= 1e-7 * d.std_dev);
}
