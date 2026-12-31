//! Edge inputs: NaN, infinity, -0.0, the smallest and the largest numbers in each argument of each plain function,
//! and wrong lengths. The result is an error or a value without NaN, never a panic. The message names the function.

use core::fmt::Debug;
use core::panic::AssertUnwindSafe;
use ricemath_aero_basic::airspeed::*;
use ricemath_aero_basic::atmosphere::*;
use ricemath_aero_basic::lifting_line_general::*;
use ricemath_aero_basic::naca5_reflexed::*;
use ricemath_aero_basic::naca6::*;
use ricemath_aero_basic::naca6_thickness::{
    Naca6Family, naca6_leading_edge_radius, naca6_surface, naca6_thickness, naca6_thickness_max,
};
use ricemath_aero_basic::thwaites::*;
use ricemath_aero_basic::viscosity::*;
use ricemath_aero_basic::vlm_general::*;
use ricemath_aero_basic::*;
use std::panic::catch_unwind;

const SPECIAL: [f64; 12] = [
    f64::NAN,
    f64::INFINITY,
    f64::NEG_INFINITY,
    0.0,
    -0.0,
    5.0e-324,
    -5.0e-324,
    f64::MIN_POSITIVE,
    f64::MAX,
    f64::MIN,
    1.0,
    -1.0,
];

/// Runs the call; a panic gives the name of the function.
fn run<R: Debug, E: Debug>(name: &str, a: &[f64], call: impl FnOnce() -> Result<R, E>) {
    let result = catch_unwind(AssertUnwindSafe(call));
    let result = result.unwrap_or_else(|_| panic!("panic in {name}{a:?}"));
    if let Ok(value) = result {
        assert!(
            !a.iter().any(|x| x.is_nan()),
            "{name}{a:?}: NaN was accepted"
        );
        let text = format!("{value:?}");
        assert!(!text.contains("NaN"), "{name}{a:?} gave {text}");
    }
}

/// Puts each special value in each argument, alone and in two arguments at the same time.
fn sweep<const N: usize, R: Debug, E: Debug>(
    name: &str,
    good: [f64; N],
    call: impl Fn([f64; N]) -> Result<R, E>,
) {
    assert!(call(good).is_ok(), "{name}: the good input fails");
    for i in 0..N {
        for j in i..N {
            for x in SPECIAL {
                for y in SPECIAL {
                    let mut a = good;
                    a[j] = y;
                    a[i] = x;
                    run(name, &a, || call(a));
                }
            }
        }
    }
}

macro_rules! sweeps {
    ($($name:ident($($a:ident = $good:expr),+) => $call:expr;)+) => {
        $(sweep(stringify!($name), [$($good),+], |[$($a),+]| $call);)+
    };
}

const TE: TrailingEdge = TrailingEdge::Open;

#[test]
fn airspeed_functions() {
    sweeps! {
        impact_pressure_gamma(m = 0.5, p = 101_325.0, g = 1.4) => impact_pressure_gamma(m, p, g);
        impact_pressure(m = 0.5, p = 101_325.0) => impact_pressure(m, p);
        mach_from_impact_pressure_gamma(q = 10000.0, p = 101_325.0, g = 1.4) => mach_from_impact_pressure_gamma(q, p, g);
        mach_from_impact_pressure(q = 10000.0, p = 101_325.0) => mach_from_impact_pressure(q, p);
        cas_from_mach(m = 0.5, p = 101_325.0) => cas_from_mach(m, p);
        mach_from_cas(c = 150.0, p = 101_325.0) => mach_from_cas(c, p);
        tas_from_mach(m = 0.5, t = 288.15) => tas_from_mach(m, t);
        mach_from_tas(v = 150.0, t = 288.15) => mach_from_tas(v, t);
        cas_from_tas(v = 150.0, p = 101_325.0, t = 288.15) => cas_from_tas(v, p, t);
        tas_from_cas(c = 150.0, p = 101_325.0, t = 288.15) => tas_from_cas(c, p, t);
        eas_from_mach(m = 0.5, p = 101_325.0) => eas_from_mach(m, p);
        eas_from_tas(v = 150.0, d = 1.2) => eas_from_tas(v, d);
        tas_from_eas(v = 150.0, d = 1.2) => tas_from_eas(v, d);
        eas_from_cas(c = 150.0, p = 101_325.0) => eas_from_cas(c, p);
        dynamic_pressure_gamma(m = 0.5, p = 101_325.0, g = 1.4) => dynamic_pressure_gamma(m, p, g);
        dynamic_pressure(m = 0.5, p = 101_325.0) => dynamic_pressure(m, p);
        dynamic_pressure_from_tas(v = 150.0, d = 1.2) => dynamic_pressure_from_tas(v, d);
        compressibility_ratio(m = 0.5) => compressibility_ratio(m);
        total_temperature(t = 288.15, m = 0.5, r = 0.9) => total_temperature(t, m, r);
        static_temperature(t = 288.15, m = 0.5, r = 0.9) => static_temperature(t, m, r);
        knots_to_ms(k = 100.0) => knots_to_ms(k);
        feet_to_m(f = 100.0) => feet_to_m(f);
        impact_pressure_at_altitude(m = 0.5, h = 3000.0) => impact_pressure_at_altitude(m, h);
        cas_from_mach_at_altitude(m = 0.5, h = 3000.0) => cas_from_mach_at_altitude(m, h);
        mach_from_cas_at_altitude(c = 150.0, h = 3000.0) => mach_from_cas_at_altitude(c, h);
        tas_from_mach_at_altitude(m = 0.5, h = 3000.0) => tas_from_mach_at_altitude(m, h);
        tas_from_cas_at_altitude(c = 150.0, h = 3000.0) => tas_from_cas_at_altitude(c, h);
        cas_from_tas_at_altitude(v = 150.0, h = 3000.0) => cas_from_tas_at_altitude(v, h);
        eas_from_cas_at_altitude(c = 150.0, h = 3000.0) => eas_from_cas_at_altitude(c, h);
        dynamic_pressure_at_altitude(m = 0.5, h = 3000.0) => dynamic_pressure_at_altitude(m, h);
    }
}

#[test]
fn atmosphere_and_viscosity_functions() {
    sweeps! {
        standard_atmosphere(h = 3000.0) => standard_atmosphere(h);
        geopotential_altitude(z = 3000.0, r = 6_356_766.0) => geopotential_altitude(z, r);
        geometric_altitude(h = 3000.0, r = 6_356_766.0) => geometric_altitude(h, r);
        pressure_altitude(p = 70000.0) => pressure_altitude(p);
        density_altitude(d = 0.9) => density_altitude(d);
        prandtl_glauert(v = 0.5, m = 0.5) => prandtl_glauert(v, m);
        sutherland_viscosity(t = 288.15, mu = 1.716e-5, tr = 273.15, s = 110.4) => sutherland_viscosity(t, mu, tr, s);
        kinematic_viscosity(mu = 1.8e-5, d = 1.2) => kinematic_viscosity(mu, d);
        reynolds_number(d = 1.2, v = 50.0, l = 1.0, mu = 1.8e-5) => reynolds_number(d, v, l, mu);
        reynolds_per_length(m = 0.5, p = 101_325.0, t = 288.15, mu = 1.8e-5) => reynolds_per_length(m, p, t, mu);
    }
}

#[test]
fn boundary_layer_functions() {
    sweeps! {
        thwaites_theta(x0 = 0.0, x1 = 0.1, x2 = 0.2, u0 = 1.0, u1 = 1.0, u2 = 1.0, nu = 1.5e-5)
            => thwaites_theta(&[x0, x1, x2], &[u0, u1, u2], nu);
        thwaites_lambda(th = 0.001, nu = 1.5e-5, du = 0.5) => thwaites_lambda(th, nu, du);
        thwaites_l_cb(l = 0.05) => thwaites_l_cb(l);
        thwaites_h_cb(l = 0.05) => thwaites_h_cb(l);
        kp_delta_star_ratio(l = 0.05) => kp_delta_star_ratio(l);
        kp_theta_ratio(l = 0.05) => kp_theta_ratio(l);
        kp_wall_shear_parameter(l = 0.05) => kp_wall_shear_parameter(l);
        head_h1_cb(h = 1.6) => head_h1_cb(h);
        head_entrainment_f_cb(h = 4.0) => head_entrainment_f_cb(h);
        ludwieg_tillmann_cf(h = 1.4, r = 5000.0) => ludwieg_tillmann_cf(h, r);
    }
}

#[test]
fn airfoil_functions() {
    sweeps! {
        joukowski_point(x = 0.1, y = 0.05, t = 1.0) => joukowski_point(x, y, t);
        joukowski_lift(x = 0.1, y = 0.05, a = 0.1) => joukowski_lift(x, y, a);
        joukowski_cp(x = 0.1, y = 0.05, a = 0.1, t = 1.0) => joukowski_cp(x, y, a, t);
        naca4_thickness(t = 0.12, x = 0.3) => naca4_thickness(t, x, TE);
        naca4_camber(m = 0.02, p = 0.4, x = 0.3) => naca4_camber(m, p, x);
        naca4_surface(m = 0.02, p = 0.4, t = 0.12, x = 0.3) => naca4_surface(m, p, t, x, TE);
        naca4_thickness_max(t = 0.12) => naca4_thickness_max(t, TE);
        naca5_constants(c = 0.3, p = 0.15) => naca5_constants(c, p);
        naca5_camber(c = 0.3, p = 0.15, x = 0.3) => naca5_camber(c, p, x);
        naca5_surface(c = 0.3, p = 0.15, t = 0.12, x = 0.3) => naca5_surface(c, p, t, x, TE);
        naca5_reflex_constants(d = 231.0) => naca5_reflex_constants::<f64>(if (d - 231.0).abs() < 0.5 { 231 } else { 0 });
        naca5_reflex_camber(c = 0.3, x = 0.3) => naca5_reflex_camber(231, c, x);
        naca5_reflex_surface(c = 0.3, t = 0.12, x = 0.3) => naca5_reflex_surface(231, c, t, x, TE);
        naca6_mean_line_g_h(a = 0.5) => naca6_mean_line_g_h(a);
        naca6_mean_line(a = 0.5, c = 0.3, x = 0.3) => naca6_mean_line(a, c, x);
        naca6_thickness(t = 0.12, x = 0.3) => naca6_thickness(Naca6Family::S63, t, x);
        naca6_leading_edge_radius(t = 0.12) => naca6_leading_edge_radius(Naca6Family::S65, t);
        naca6_surface(t = 0.12, a = 0.5, c = 0.3, x = 0.3) => naca6_surface(Naca6Family::S66, t, a, c, x);
        thin_naca4(m = 0.02, p = 0.4, a = 0.1) => thin_naca4(m, p, a);
        thin_naca4_fourier(m = 0.02, p = 0.4) => thin_naca4_fourier(m, p, 3);
    }
}

#[test]
fn solver_and_wing_functions() {
    sweeps! {
        solve_dense(a = 2.0, b = 1.0, c = 1.0, d = 3.0, e = 1.0, f = 2.0) => {
            let mut m = [a, b, c, d, e, f];
            solve_dense(&mut m, 2).map(|()| m)
        };
        naca4_nodes(m = 0.02, p = 0.4, t = 0.12) => {
            let mut out = [[0.0; 2]; 21];
            naca4_nodes(m, p, t, TE, &mut out).map(|()| out)
        };
        hess_smith(m = 0.0, p = 0.4, t = 0.12, a = 0.1) => {
            let mut nodes = [[0.0; 2]; 21];
            naca4_nodes(m, p, t, TE, &mut nodes)?;
            let mut work = [0.0; 2000];
            let mut cp = [0.0; 20];
            hess_smith(&nodes, a, &mut work, &mut cp).map(|r| (r, cp))
        };
        lifting_line(ar = 8.0, tp = 0.5, ar0 = 0.05, w = 0.02, a0 = 6.0) => {
            let mut work = [0.0; 400];
            lifting_line(ar, tp, ar0, w, a0, 8, &mut work)
        };
        elliptic_wing(ar = 8.0, a0 = 6.0, a = 0.05) => elliptic_wing(ar, a0, a);
        lifting_line_general(ar = 8.0, tp = 0.5, a1 = 0.05, a2 = 0.06, a0 = 6.0) => {
            let mut work = [0.0; 400];
            lifting_line_general(ar, tp, &[a1, a2], a0, &mut work)
        };
        lifting_line_nonlinear(ar = 8.0, tp = 0.5, a1 = 0.05, a2 = 0.06, k = 6.0) => {
            let mut work = [0.0; 400];
            lifting_line_nonlinear(ar, tp, &[a1, a2], |_, a| k * a, [1e-8, 0.5], 50, &mut work)
        };
        vlm(ar = 8.0, tp = 0.5, sw = 0.2, a = 0.05) => {
            let mut work = vec![0.0; 4000];
            vlm(ar, tp, sw, a, 4, &mut work)
        };
        vlm_general(ar = 8.0, tp = 0.5, sw = 0.2, a = 0.05, dih = 0.0, mx = 0.0) => {
            let mut work = vec![0.0; 8000];
            let options = VlmOptions { dihedral: dih, moment_ref: [mx, 0.0], ..VlmOptions::plain() };
            vlm_general(ar, tp, sw, a, 4, 2, &options, &mut work)
        };
    }
}

#[test]
fn empty_and_wrong_length_lists() {
    assert!(naca6_thickness_max::<f64>(Naca6Family::S64).is_ok());
    let mut empty: [f64; 0] = [];
    run("solve_dense", &[], || solve_dense(&mut empty, 0));
    let mut m = [1.0_f64; 3];
    run("solve_dense", &[], || solve_dense(&mut m, 2));
    run("solve_dense", &[], || solve_dense(&mut m, usize::MAX));
    run("thwaites_theta", &[], || {
        thwaites_theta::<f64>(&[], &[], 1e-5)
    });
    run("thwaites_theta", &[], || {
        thwaites_theta(&[0.0, 1.0], &[1.0], 1e-5)
    });
    let mut out: [[f64; 2]; 0] = [];
    run("naca4_nodes", &[], || {
        naca4_nodes(0.0, 0.0, 0.12, TE, &mut out)
    });
    let mut one = [[0.0_f64; 2]; 1];
    run("naca4_nodes", &[], || {
        naca4_nodes(0.0, 0.0, 0.12, TE, &mut one)
    });
    let mut work: [f64; 0] = [];
    let mut cp: [f64; 0] = [];
    run("hess_smith", &[], || {
        hess_smith(&[], 0.1, &mut work, &mut cp)
    });
    run("hess_smith", &[], || {
        hess_smith(&[[0.0, 0.0]], 0.1, &mut work, &mut cp)
    });
    run("lifting_line", &[], || {
        lifting_line(8.0, 0.5, 0.0, 0.0, 6.0, 8, &mut work)
    });
    run("lifting_line", &[], || {
        lifting_line(8.0, 0.5, 0.0, 0.0, 6.0, usize::MAX, &mut work)
    });
    run("lifting_line_general", &[], || {
        lifting_line_general(8.0, 0.5, &[], 6.0, &mut work)
    });
    run("lifting_line_nonlinear", &[], || {
        lifting_line_nonlinear(8.0, 0.5, &[], |_, a: f64| a, [1e-8, 0.5], 5, &mut work)
    });
    run("vlm", &[], || vlm(8.0, 0.5, 0.0, 0.1, 4, &mut work));
    run("vlm", &[], || {
        vlm(8.0, 0.5, 0.0, 0.1, usize::MAX, &mut work)
    });
    run("vlm_general", &[], || {
        vlm_general(8.0, 0.5, 0.0, 0.1, 0, 0, &VlmOptions::plain(), &mut work)
    });
    let slopes = [0.0; 3];
    let options = VlmOptions {
        camber_slope: &slopes,
        ..VlmOptions::plain()
    };
    run("vlm_general", &[], || {
        vlm_general(8.0, 0.5, 0.0, 0.1, 4, 2, &options, &mut work)
    });
}

// not here: batch_kernel: reports the name of a kernel; no numbers to test
// not here: force_scalar_kernel: switches a kernel for tests; no numbers to test
// not here: plain: VlmOptions::plain has no inputs
// not here: error_kind: C function that maps an error code to a number; no float input
// not here: error_kind_name: C function that gives a text; no float input
// not here: version: C function that gives a text; no float input
