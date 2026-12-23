//! The uncertain forms of `naca4` camber, surface and `thickness_max`, `joukowski` point, lift and `cp`, and `naca5`
//! constants, camber, surface and reflex camber: value bits, exact inputs, gradients against central
//! differences of the plain call, corners with a fixed-seed Monte Carlo run, and no-slope cases.

use ricemath_aero_basic::TrailingEdge::Open;
use ricemath_aero_basic::joukowski::{
    joukowski_cp, joukowski_cp_propagate, joukowski_cp_u, joukowski_lift, joukowski_lift_propagate,
    joukowski_point, joukowski_point_propagate, joukowski_point_u,
};
use ricemath_aero_basic::naca4::{
    naca4_camber, naca4_camber_propagate, naca4_camber_u, naca4_surface, naca4_surface_propagate,
    naca4_surface_u, naca4_thickness_max, naca4_thickness_max_propagate, naca4_thickness_max_u,
};
use ricemath_aero_basic::naca5::{
    naca5_camber, naca5_camber_propagate, naca5_camber_u, naca5_constants,
    naca5_constants_propagate, naca5_constants_u, naca5_surface, naca5_surface_propagate,
};
use ricemath_aero_basic::naca5_reflexed::{
    naca5_reflex_camber, naca5_reflex_camber_propagate, naca5_reflex_camber_u,
};
use ricemath_aero_basic::uncertain::{Measured, UncertainError};

fn m(v: f64, s: f64) -> Measured<f64> {
    Measured::new(v, s).unwrap()
}

/// Central difference of output `k` of `f` in input `i`.
fn fd<const N: usize>(f: &dyn Fn(&[f64; N]) -> Vec<f64>, x: &[f64; N], i: usize, k: usize) -> f64 {
    let h = 1e-6;
    let (mut a, mut b) = (*x, *x);
    a[i] += h;
    b[i] -= h;
    (f(&a)[k] - f(&b)[k]) / (2.0 * h)
}

fn close(a: f64, b: f64, what: &str) {
    assert!(
        (a - b).abs() <= 2e-6 * (1.0 + b.abs()),
        "{what}: {a} vs {b}"
    );
}

fn check<const N: usize, const K: usize>(
    f: &dyn Fn(&[f64; N]) -> Vec<f64>,
    x: &[f64; N],
    p: &[ricemath_aero_basic::uncertain::Propagated<f64, N>; K],
    name: &str,
) {
    let su = [0.0; N];
    let _ = su;
    for (k, pk) in p.iter().enumerate() {
        assert_eq!(pk.output.value.to_bits(), f(x)[k].to_bits(), "{name} bits");
        for (i, g) in pk.gradient.iter().enumerate() {
            close(*g, fd(f, x, i, k), &format!("{name} out {k} in {i}"));
        }
    }
}

#[test]
fn gradients_agree_with_central_differences_and_values_are_plain_bits() {
    let s3 = [0.001, 0.002, 0.003];
    let x = [0.04, 0.4, 0.25];
    check(
        &|v: &[f64; 3]| naca4_camber(v[0], v[1], v[2]).unwrap().to_vec(),
        &x,
        &naca4_camber_propagate(&x, &s3, None).unwrap(),
        "camber a",
    );
    let x = [0.04, 0.4, 0.7];
    check(
        &|v: &[f64; 3]| naca4_camber(v[0], v[1], v[2]).unwrap().to_vec(),
        &x,
        &naca4_camber_propagate(&x, &s3, None).unwrap(),
        "camber b",
    );
    let x = [0.04, 0.4, 0.12, 0.3];
    let s4 = [0.001; 4];
    check(
        &|v: &[f64; 4]| {
            naca4_surface(v[0], v[1], v[2], v[3], Open)
                .unwrap()
                .to_vec()
        },
        &x,
        &naca4_surface_propagate(&x, &s4, None, Open).unwrap(),
        "surface",
    );
    let x = [0.12];
    check(
        &|v: &[f64; 1]| naca4_thickness_max(v[0], Open).unwrap().to_vec(),
        &x,
        &naca4_thickness_max_propagate(&x, &[0.001], Open).unwrap(),
        "max",
    );
}

#[test]
fn gradients_agree_for_joukowski_and_naca5() {
    let s3 = [0.001, 0.002, 0.003];
    let s4 = [0.001; 4];
    let x = [0.1, 0.2, 0.7];
    check(
        &|v: &[f64; 3]| joukowski_point(v[0], v[1], v[2]).unwrap().to_vec(),
        &x,
        &joukowski_point_propagate(&x, &s3, None).unwrap(),
        "point",
    );
    let x = [0.1, 0.2, 0.05];
    check(
        &|v: &[f64; 3]| joukowski_lift(v[0], v[1], v[2]).unwrap().to_vec(),
        &x,
        &joukowski_lift_propagate(&x, &s3, None).unwrap(),
        "lift",
    );
    let x = [0.1, 0.2, 0.05, 1.3];
    let p = joukowski_cp_propagate(&x, &s4, None).unwrap();
    check(
        &|v: &[f64; 4]| vec![joukowski_cp(v[0], v[1], v[2], v[3]).unwrap()],
        &x,
        &[p],
        "cp",
    );
    let x = [0.3, 0.15];
    check(
        &|v: &[f64; 2]| naca5_constants(v[0], v[1]).unwrap().to_vec(),
        &x,
        &naca5_constants_propagate(&x, &[0.01, 0.002], None).unwrap(),
        "constants",
    );
    for xv in [0.1, 0.6] {
        let x = [0.3, 0.15, xv];
        check(
            &|v: &[f64; 3]| naca5_camber(v[0], v[1], v[2]).unwrap().to_vec(),
            &x,
            &naca5_camber_propagate(&x, &s3, None).unwrap(),
            "naca5 camber",
        );
    }
    let x = [0.3, 0.15, 0.12, 0.5];
    check(
        &|v: &[f64; 4]| {
            naca5_surface(v[0], v[1], v[2], v[3], Open)
                .unwrap()
                .to_vec()
        },
        &x,
        &naca5_surface_propagate(&x, &s4, None, Open).unwrap(),
        "naca5 surface",
    );
    for xv in [0.1, 0.8] {
        let x = [0.3, xv];
        check(
            &|v: &[f64; 2]| naca5_reflex_camber(231, v[0], v[1]).unwrap().to_vec(),
            &x,
            &naca5_reflex_camber_propagate(231, &x, &[0.01, 0.01], None).unwrap(),
            "reflex",
        );
    }
}

#[test]
fn exact_inputs_give_zero_std_dev() {
    let r = naca4_camber_u(m(0.04, 0.0), m(0.4, 0.0), m(0.4, 0.0)).unwrap();
    assert_eq!(r.yc.unwrap().std_dev, 0.0);
    let r = naca4_surface_u(m(0.04, 0.0), m(0.4, 0.0), m(0.12, 0.0), m(0.0, 0.0), Open).unwrap();
    assert_eq!(r.yu.unwrap().std_dev, 0.0);
    let r = naca5_constants_u(m(0.3, 0.0), m(0.15, 0.0)).unwrap();
    assert_eq!(r.k1.unwrap().std_dev, 0.0);
}

/// A tiny fixed-seed generator (xorshift) and Box-Muller normal draws.
struct Rng(u64);
impl Rng {
    fn unit(&mut self) -> f64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        (f64::from(u32::try_from(self.0 >> 32).unwrap_or(0)) + 0.5) / 4_294_967_296.0
    }
    fn normal(&mut self) -> f64 {
        let (a, b) = (self.unit(), self.unit());
        (-2.0 * a.ln()).sqrt() * (core::f64::consts::TAU * b).cos()
    }
}

fn mc_std(f: &dyn Fn(f64, f64) -> f64, mu: (f64, f64), sd: (f64, f64), rho: f64) -> f64 {
    let mut rng = Rng(0x9E37_79B9_7F4A_7C15);
    let n = 20_000;
    let (mut s, mut s2) = (0.0, 0.0);
    for _ in 0..n {
        let (a, b) = (rng.normal(), rng.normal());
        let b = rho * a + (1.0 - rho * rho).sqrt() * b;
        let y = f(mu.0 + sd.0 * a, mu.1 + sd.1 * b);
        s += y;
        s2 += y * y;
    }
    let mean = s / f64::from(n);
    (s2 / f64::from(n) - mean * mean).max(0.0).sqrt()
}

#[test]
fn camber_corner_has_a_warning_and_covers_the_monte_carlo_std_dev() {
    // x and p linked (rho = 0.9) around the corner x = p.
    let (p0, x0, sp, sx, rho) = (0.4, 0.4005, 0.01, 0.01, 0.9);
    let corr = [[1.0, 0.0, 0.0], [0.0, 1.0, rho], [0.0, rho, 1.0]];
    let r = naca4_camber_propagate(&[0.04, p0, x0], &[0.0, sp, sx], Some(&corr)).unwrap();
    assert!(r[0].output.warning.is_some());
    // The height has a zero first derivative at the corner (a second-order effect that no
    // gradient sees), so the Monte Carlo check is made on the slope.
    let mc = mc_std(
        &|p, x| naca4_camber(0.04, p, x.clamp(0.0, 1.0)).unwrap()[1],
        (p0, x0),
        (sp, sx),
        rho,
    );
    assert!(
        r[1].output.std_dev >= 0.99 * mc,
        "{} vs {mc}",
        r[1].output.std_dev
    );
    let corr2 = [[1.0, rho], [rho, 1.0]];
    let r = naca5_camber_propagate(&[0.3, 0.15, 0.2027], &[0.0, 0.0, 0.01], None).unwrap();
    assert!(r[0].output.warning.is_some());
    let _ = corr2;
    let r = naca5_reflex_camber_u(231, m(0.3, 0.0), m(0.217, 0.01)).unwrap();
    assert!(r.yc.unwrap().warning.is_some());
    let mc = mc_std(
        &|_, x| naca5_reflex_camber(231, 0.3, x.clamp(0.0, 1.0)).unwrap()[0],
        (0.0, 0.217),
        (0.0, 0.01),
        0.0,
    );
    assert!(r.yc.unwrap().std_dev >= 0.99 * mc);
    let mc = mc_std(
        &|_, x| naca5_camber(0.3, 0.15, x.clamp(0.0, 1.0)).unwrap()[0],
        (0.0, 0.2027),
        (0.0, 0.01),
        0.0,
    );
    assert!(r_slope5() >= 0.99 * mc);
}

fn r_slope5() -> f64 {
    naca5_camber_u(m(0.3, 0.0), m(0.15, 0.0), m(0.2027, 0.01))
        .unwrap()
        .yc
        .unwrap()
        .std_dev
}

#[test]
fn no_slope_points_are_unavailable_and_the_rest_is_normal() {
    // x = 0 with an uncertain x: the half thickness has an infinite slope; xu and xl are
    // finite when the camber is flat, yu and yl are unavailable.
    let r = naca4_surface_u(m(0.0, 0.0), m(0.4, 0.0), m(0.12, 0.0), m(0.0, 0.01), Open).unwrap();
    assert!(r.xu.is_ok() && r.xl.is_ok());
    assert!(r.yu.is_err() && r.yl.is_err());
    // The trailing edge of the pressure: one output, so an error.
    let beta = 0.2_f64.atan2(1.1);
    let e = joukowski_cp_u(
        m(0.1, 0.0),
        m(0.2, 0.0),
        m(0.05, 0.0),
        m(-beta + 0.001, 0.01),
    );
    assert!(matches!(e, Err(UncertainError::Unavailable(_))));
    // Far from it the result is normal.
    assert!(joukowski_cp_u(m(0.1, 0.0), m(0.2, 0.0), m(0.05, 0.0), m(1.0, 0.01)).is_ok());
    // A negative standard deviation is refused by the constructor.
    assert!(Measured::new(0.1_f64, -1.0).is_err());
}

#[test]
fn limits_give_near_limit_and_f32_works() {
    let r = naca5_constants_u(m(0.3, 0.0), m(0.06, 0.01)).unwrap();
    assert!(r.m.unwrap().warning.is_some());
    let r = naca4_thickness_max_u(m(0.99, 0.01), Open).unwrap();
    assert!(r.y.unwrap().warning.is_some());
    let r = joukowski_point_u(m(0.49, 0.01), m(0.1, 0.0), m(1.0, 0.0)).unwrap();
    assert!(r.x.unwrap().warning.is_some());
    let f = |v: f32, s: f32| Measured::new(v, s).unwrap();
    let r = naca4_camber_u(f(0.04, 0.001), f(0.4, 0.0), f(0.2, 0.0)).unwrap();
    assert_eq!(
        r.yc.unwrap().value.to_bits(),
        naca4_camber(0.04_f32, 0.4, 0.2).unwrap()[0].to_bits()
    );
}
