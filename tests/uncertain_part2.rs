//! Uncertain forms of part 2 (`naca6`, `thin_airfoil`, `thwaites`): bits of the value, exact inputs,
//! gradients, `near_limit`, corner and jump at a seam, no slope, fixed-seed Monte Carlo.

use ricemath_aero_basic::naca6::{
    naca6_mean_line, naca6_mean_line_g_h, naca6_mean_line_g_h_propagate, naca6_mean_line_g_h_u,
    naca6_mean_line_propagate, naca6_mean_line_u,
};
use ricemath_aero_basic::thin_airfoil::{
    thin_naca4, thin_naca4_fourier, thin_naca4_fourier_propagate, thin_naca4_fourier_u,
    thin_naca4_propagate, thin_naca4_u,
};
use ricemath_aero_basic::thwaites::{
    head_entrainment_f_cb, head_entrainment_f_cb_u, head_h1_cb, head_h1_cb_propagate, head_h1_cb_u,
    kp_delta_star_ratio, kp_delta_star_ratio_u, kp_theta_ratio, kp_theta_ratio_u,
    kp_wall_shear_parameter, kp_wall_shear_parameter_u, ludwieg_tillmann_cf,
    ludwieg_tillmann_cf_propagate, ludwieg_tillmann_cf_u, thwaites_h_cb, thwaites_h_cb_u,
    thwaites_l_cb, thwaites_l_cb_propagate, thwaites_l_cb_u, thwaites_lambda, thwaites_lambda_u,
};
use ricemath_aero_basic::uncertain::{Measured, UncertainError, WarningKind};

fn m(v: f64, s: f64) -> Measured<f64> {
    Measured::new(v, s).unwrap()
}

#[test]
fn value_bits_equal_the_plain_result_and_exact_inputs_give_zero() {
    for s in [0.0, 0.001] {
        let r = thwaites_l_cb_u(m(0.05, s)).unwrap();
        assert_eq!(
            r.value.to_bits(),
            thwaites_l_cb(0.05_f64).unwrap().to_bits()
        );
        let r = thwaites_h_cb_u(m(0.05, s)).unwrap();
        assert_eq!(
            r.value.to_bits(),
            thwaites_h_cb(0.05_f64).unwrap().to_bits()
        );
        let r = kp_delta_star_ratio_u(m(3.0, s)).unwrap();
        assert_eq!(
            r.value.to_bits(),
            kp_delta_star_ratio(3.0_f64).unwrap().to_bits()
        );
        let r = kp_theta_ratio_u(m(3.0, s)).unwrap();
        assert_eq!(
            r.value.to_bits(),
            kp_theta_ratio(3.0_f64).unwrap().to_bits()
        );
        let r = kp_wall_shear_parameter_u(m(3.0, s)).unwrap();
        assert_eq!(
            r.value.to_bits(),
            kp_wall_shear_parameter(3.0_f64).unwrap().to_bits()
        );
        let r = head_h1_cb_u(m(2.0, s)).unwrap();
        assert_eq!(r.value.to_bits(), head_h1_cb(2.0_f64).unwrap().to_bits());
        let r = head_entrainment_f_cb_u(m(4.0, s)).unwrap();
        assert_eq!(
            r.value.to_bits(),
            head_entrainment_f_cb(4.0_f64).unwrap().to_bits()
        );
        bits_two(s);
    }
    bits_tail();
}

fn bits_two(s: f64) {
    {
        let r = ludwieg_tillmann_cf_u(m(1.4, s), m(3000.0, s)).unwrap();
        assert_eq!(
            r.value.to_bits(),
            ludwieg_tillmann_cf(1.4_f64, 3000.0).unwrap().to_bits()
        );
        let r = thwaites_lambda_u(m(1e-3, s * 1e-3), m(1e-5, 0.0), m(2.0, s)).unwrap();
        assert_eq!(
            r.value.to_bits(),
            thwaites_lambda(1e-3_f64, 1e-5, 2.0).unwrap().to_bits()
        );
        if s == 0.0 {
            assert_eq!(r.std_dev, 0.0);
        }
    }
}

fn bits_tail() {
    let g = naca6_mean_line_g_h_u(m(0.8, 0.0)).unwrap();
    let [pg, ph] = naca6_mean_line_g_h(0.8_f64).unwrap();
    assert_eq!(g.g.unwrap().value.to_bits(), pg.to_bits());
    assert_eq!(g.h.unwrap().value.to_bits(), ph.to_bits());
    assert_eq!(g.g.unwrap().std_dev, 0.0);
    let l = naca6_mean_line_u(m(0.8, 0.0), m(0.4, 0.01), m(0.5, 0.01)).unwrap();
    let [yc, slope] = naca6_mean_line(0.8_f64, 0.4, 0.5).unwrap();
    assert_eq!(l.yc.unwrap().value.to_bits(), yc.to_bits());
    assert_eq!(l.slope.unwrap().value.to_bits(), slope.to_bits());
    let t = thin_naca4_u(m(0.02, 0.0), m(0.4, 0.0), m(0.05, 0.0)).unwrap();
    let [a, cl, cm_le, cm_c4] = thin_naca4(0.02_f64, 0.4, 0.05).unwrap();
    assert_eq!(t.alpha_l0.unwrap().value.to_bits(), a.to_bits());
    assert_eq!(t.cl.unwrap().value.to_bits(), cl.to_bits());
    assert_eq!(t.cm_le.unwrap().value.to_bits(), cm_le.to_bits());
    assert_eq!(t.cm_c4.unwrap().std_dev, 0.0);
    assert_eq!(cm_c4.to_bits(), t.cm_c4.unwrap().value.to_bits());
    let f = thin_naca4_fourier_u(m(0.02, 0.001), m(0.4, 0.01), 3).unwrap();
    assert_eq!(
        f.value.to_bits(),
        thin_naca4_fourier(0.02_f64, 0.4, 3).unwrap().to_bits()
    );
}

/// Central difference of `f` at `x` in the input `k`.
fn cd(f: &dyn Fn(&[f64]) -> f64, x: &[f64], k: usize) -> f64 {
    let h = 1e-6 * x[k].abs().max(1e-3);
    let (mut up, mut dn) = (x.to_vec(), x.to_vec());
    up[k] += h;
    dn[k] -= h;
    (f(&up) - f(&dn)) / (2.0 * h)
}

fn close(a: f64, b: f64) {
    assert!((a - b).abs() <= 1e-6 * b.abs().max(1e-3), "{a} vs {b}");
}

#[test]
fn gradients_match_central_differences() {
    let g = thin_naca4_propagate(&[0.02_f64, 0.4, 0.05], &[0.0; 3], None).unwrap();
    for (o, out) in g.iter().enumerate() {
        let f = |x: &[f64]| thin_naca4(x[0], x[1], x[2]).unwrap()[o];
        for (k, gk) in out.gradient.iter().enumerate().take(3) {
            close(*gk, cd(&f, &[0.02, 0.4, 0.05], k));
        }
    }
    // The break angle is below 1 here (series branch) and above 1 (direct branch).
    for (mv, pv) in [(0.04_f64, 0.05_f64), (0.04, 0.9), (0.0, 0.4)] {
        let g = thin_naca4_propagate(&[mv, pv, 0.02], &[0.0; 3], None).unwrap();
        for (o, out) in g.iter().enumerate() {
            let f = |x: &[f64]| thin_naca4(x[0].max(0.0), x[1], x[2]).unwrap()[o];
            let x = [mv, pv, 0.02];
            close(out.gradient[1], cd(&f, &x, 1));
            close(out.gradient[2], cd(&f, &x, 2));
            if mv > 0.0 {
                close(out.gradient[0], cd(&f, &x, 0));
            }
        }
    }
    for n in [1_u32, 2, 5] {
        let g = thin_naca4_fourier_propagate(&[0.03_f64, 0.3], &[0.0; 2], None, n).unwrap();
        let f = |x: &[f64]| thin_naca4_fourier(x[0], x[1], n).unwrap();
        for (k, gk) in g.gradient.iter().enumerate().take(2) {
            close(*gk, cd(&f, &[0.03, 0.3], k));
        }
    }
    let [yc, sl] = naca6_mean_line_propagate(&[0.8_f64, 0.4, 0.3], &[0.0; 3], None).unwrap();
    for (o, out) in [yc, sl].iter().enumerate() {
        let f = |x: &[f64]| naca6_mean_line(x[0], x[1], x[2]).unwrap()[o];
        for (k, gk) in out.gradient.iter().enumerate().take(3) {
            close(*gk, cd(&f, &[0.8, 0.4, 0.3], k));
        }
    }
    let [g_, h_] = naca6_mean_line_g_h_propagate(&[0.6_f64], &[0.0], None).unwrap();
    for (o, out) in [g_, h_].iter().enumerate() {
        let f = |x: &[f64]| naca6_mean_line_g_h(x[0]).unwrap()[o];
        close(out.gradient[0], cd(&f, &[0.6], 0));
    }
    let r = ludwieg_tillmann_cf_propagate(&[1.4_f64, 3000.0], &[0.0; 2], None).unwrap();
    let f = |x: &[f64]| ludwieg_tillmann_cf(x[0], x[1]).unwrap();
    for (k, gk) in r.gradient.iter().enumerate().take(2) {
        close(*gk, cd(&f, &[1.4, 3000.0], k));
    }
    for (lam, up) in [(0.05_f64, true), (-0.05, false)] {
        let r = thwaites_l_cb_propagate(&[lam], &[0.0], None).unwrap();
        let f = |x: &[f64]| thwaites_l_cb(x[0]).unwrap();
        close(r.gradient[0], cd(&f, &[lam], 0));
        assert_eq!(up, lam > 0.0);
    }
    for h in [1.3_f64, 2.0] {
        let r = head_h1_cb_propagate(&[h], &[0.0], None).unwrap();
        let f = |x: &[f64]| head_h1_cb(x[0]).unwrap();
        close(r.gradient[0], cd(&f, &[h], 0));
    }
}

#[test]
fn near_limit_warns_and_names_the_input() {
    let r = thwaites_l_cb_u(m(0.095, 0.004)).unwrap();
    let w = r.warning.unwrap();
    assert_eq!(w.kind, WarningKind::NearLimit);
    assert_eq!(w.input, "lambda");
    assert_eq!(
        kp_theta_ratio_u(m(11.0, 0.6))
            .unwrap()
            .warning
            .unwrap()
            .input,
        "lambda"
    );
    assert_eq!(
        head_entrainment_f_cb_u(m(3.001, 0.01))
            .unwrap()
            .warning
            .unwrap()
            .input,
        "h1"
    );
    assert_eq!(
        head_h1_cb_u(m(1.15, 0.05)).unwrap().warning.unwrap().input,
        "h"
    );
    assert_eq!(
        naca6_mean_line_g_h_u(m(0.99, 0.01))
            .unwrap()
            .g
            .unwrap()
            .warning
            .unwrap()
            .input,
        "a"
    );
    assert_eq!(
        thin_naca4_fourier_u(m(0.02, 0.02), m(0.4, 0.01), 2)
            .unwrap()
            .warning
            .unwrap()
            .input,
        "m"
    );
    assert_eq!(
        ludwieg_tillmann_cf_u(m(1.4, 0.0), m(100.0, 60.0))
            .unwrap()
            .warning
            .unwrap()
            .input,
        "re_theta"
    );
    // A nominal value outside the range is an error, as in the plain call.
    assert!(thwaites_l_cb_u(m(0.2, 0.01)).is_err());
}

/// A fixed-seed generator of standard normal numbers (xorshift and Box-Muller).
struct Normal(u64);

impl Normal {
    fn uniform(&mut self) -> f64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        (f64::from((self.0 >> 32) as u32) + 0.5) / 4_294_967_296.0
    }
    fn z(&mut self) -> f64 {
        let (a, b) = (self.uniform(), self.uniform());
        (-2.0 * a.ln()).sqrt() * (2.0 * core::f64::consts::PI * b).cos()
    }
}

/// The standard deviation of `f` over 40000 samples of a correlated pair of inputs.
fn mc_std(f: &dyn Fn(f64, f64) -> f64, mean: [f64; 2], sd: [f64; 2], rho: f64) -> f64 {
    let mut rng = Normal(0x9E37_79B9_7F4A_7C15);
    let n = 40000;
    let (mut s, mut s2) = (0.0, 0.0);
    for _ in 0..n {
        let (z1, z2) = (rng.z(), rng.z());
        let a = mean[0] + sd[0] * z1;
        let b = mean[1] + sd[1] * (rho * z1 + (1.0 - rho * rho).sqrt() * z2);
        let y = f(a, b);
        s += y;
        s2 += y * y;
    }
    let mu = s / f64::from(n);
    (s2 / f64::from(n) - mu * mu).sqrt()
}

#[test]
fn corner_std_dev_is_not_below_the_monte_carlo_value() {
    // thwaites_l_cb at the corner lambda = 0: the slope changes from 1.57 to 1.5702.
    let r = thwaites_l_cb_u(m(0.001, 0.01)).unwrap();
    assert_eq!(r.warning.unwrap().kind, WarningKind::NearLimit);
    let mc = mc_std(
        &|a, _| thwaites_l_cb(a).unwrap(),
        [0.001, 0.0],
        [0.01, 0.0],
        0.0,
    );
    assert!(r.std_dev >= 0.99 * mc, "{} < {mc}", r.std_dev);
    // On the other side of the corner, with a linked second input unused by the formula.
    let r = thwaites_l_cb_u(m(-0.015, 0.01)).unwrap();
    let mc = mc_std(
        &|a, _| thwaites_l_cb(a).unwrap(),
        [-0.015, 0.0],
        [0.01, 0.0],
        0.0,
    );
    assert!(r.std_dev >= 0.99 * mc);
}

#[test]
fn jump_gives_an_error_for_a_one_output_function() {
    let e = head_h1_cb_u(m(1.6, 0.05)).unwrap_err();
    assert!(matches!(e, UncertainError::Unavailable(_)));
    let e = head_h1_cb_u(m(1.62, 0.05)).unwrap_err();
    assert!(matches!(e, UncertainError::Unavailable(_)));
    // Away from the seam, and with an exact input, the result is normal.
    assert!(head_h1_cb_u(m(1.9, 0.05)).unwrap().warning.is_none());
    assert_eq!(head_h1_cb_u(m(1.6, 0.0)).unwrap().std_dev, 0.0);
}

#[test]
fn slope_of_the_mean_line_is_unavailable_near_x_equal_a() {
    let r = naca6_mean_line_u(m(0.8, 0.0), m(0.4, 0.01), m(0.8, 0.01)).unwrap();
    assert!(r.yc.is_ok());
    assert!(r.slope.unwrap_err().reason.contains('x'));
    let r = naca6_mean_line_u(m(0.8, 0.0), m(0.4, 0.01), m(0.79, 0.01)).unwrap();
    assert!(r.slope.is_err() && r.yc.is_ok());
    // A propagate form promises the full gradient and gives an error.
    assert!(naca6_mean_line_propagate(&[0.8_f64, 0.4, 0.8], &[0.0; 3], None).is_err());
    // At x = 1 with an uncertain x the slope has no finite derivative.
    let r = naca6_mean_line_u(m(0.8, 0.0), m(0.4, 0.0), m(1.0, 0.01)).unwrap();
    assert!(r.slope.is_err() && r.yc.is_ok());
    // An exact x at x = a: the derivative of an exact input is not used.
    let r = naca6_mean_line_u(m(0.8, 0.0), m(0.4, 0.01), m(0.8, 0.0)).unwrap();
    assert!(r.slope.is_ok());
}

#[test]
fn bad_inputs_are_errors() {
    assert!(Measured::new(1.0_f64, -1.0).is_err());
    let e = thwaites_l_cb_propagate(&[0.0_f64], &[f64::NAN], None).unwrap_err();
    assert!(matches!(e, UncertainError::BadStdDev { input: "lambda" }));
    let c = [[1.0, 2.0], [2.0, 1.0]];
    let e = thin_naca4_fourier_propagate(&[0.02_f64, 0.4], &[0.1, 0.1], Some(&c), 2).unwrap_err();
    assert!(matches!(e, UncertainError::BadCorrelation { .. }));
}

#[test]
fn monte_carlo_agrees_for_five_functions_one_with_correlated_inputs() {
    let near = |a: f64, b: f64| assert!((a / b - 1.0).abs() < 0.03, "{a} vs {b}");
    let r = ludwieg_tillmann_cf_u(m(1.4, 0.02), m(3000.0, 100.0)).unwrap();
    near(
        r.std_dev,
        mc_std(
            &|h, re| ludwieg_tillmann_cf(h, re).unwrap(),
            [1.4, 3000.0],
            [0.02, 100.0],
            0.0,
        ),
    );
    let r = head_entrainment_f_cb_u(m(4.0, 0.05)).unwrap();
    near(
        r.std_dev,
        mc_std(
            &|h, _| head_entrainment_f_cb(h).unwrap(),
            [4.0, 0.0],
            [0.05, 0.0],
            0.0,
        ),
    );
    let r = thwaites_h_cb_u(m(0.03, 0.005)).unwrap();
    near(
        r.std_dev,
        mc_std(
            &|l, _| thwaites_h_cb(l).unwrap(),
            [0.03, 0.0],
            [0.005, 0.0],
            0.0,
        ),
    );
    let r = naca6_mean_line_u(m(0.8, 0.0), m(0.4, 0.01), m(0.3, 0.005)).unwrap();
    near(
        r.yc.unwrap().std_dev,
        mc_std(
            &|c, x| naca6_mean_line(0.8_f64, c, x).unwrap()[0],
            [0.4, 0.3],
            [0.01, 0.005],
            0.0,
        ),
    );
    let c = [[1.0, 0.8], [0.8, 1.0]];
    let p = thin_naca4_fourier_propagate(&[0.03_f64, 0.4], &[0.002, 0.02], Some(&c), 3).unwrap();
    near(
        p.output.std_dev,
        mc_std(
            &|a, b| thin_naca4_fourier(a, b, 3).unwrap(),
            [0.03, 0.4],
            [0.002, 0.02],
            0.8,
        ),
    );
    let q = thin_naca4_fourier_propagate(&[0.03_f64, 0.4], &[0.002, 0.02], None, 3).unwrap();
    assert!((p.output.std_dev - q.output.std_dev).abs() > 1e-9);
}
