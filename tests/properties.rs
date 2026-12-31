//! Property tests with a fixed seed: laws, symmetry and round trips. A failure gives the seed case.
//! The tolerance of a round trip is 1e-9 (the iterative inverses stop near 1e-12 relative); the tolerance
//! of a scale law is 1e-12 (the functions are linear or exact in the scaled input).

use ricemath_aero_basic::airspeed::*;
use ricemath_aero_basic::atmosphere::*;
use ricemath_aero_basic::lifting_line_general::*;
use ricemath_aero_basic::naca5_reflexed::*;
use ricemath_aero_basic::naca6::*;
use ricemath_aero_basic::naca6_thickness::{Naca6Family, naca6_thickness};
use ricemath_aero_basic::thwaites::*;
use ricemath_aero_basic::viscosity::*;
use ricemath_aero_basic::vlm_general::*;
use ricemath_aero_basic::*;

const CASES: u32 = 2000;
/// Cases of a law that solves a large system (the test stays under one minute in a debug build).
const HEAVY: u32 = 300;
const TE: TrailingEdge = TrailingEdge::Open;

/// The xorshift64 generator. Each test has its own fixed seed.
struct Random(u64);

impl Random {
    /// A number in `low..high`.
    fn number(&mut self, low: f64, high: f64) -> f64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        let top = u32::try_from(self.0 >> 32).unwrap();
        low + (high - low) * f64::from(top) / 4_294_967_296.0
    }
}

/// Runs a law with `N` random numbers in the given limits.
fn law<const N: usize>(seed: u64, limits: [(f64, f64); N], check: impl Fn([f64; N])) {
    law_n(CASES, seed, limits, check);
}

/// Like `law` with a chosen number of cases, for the laws that solve a large system.
fn law_n<const N: usize>(cases: u32, seed: u64, limits: [(f64, f64); N], check: impl Fn([f64; N])) {
    let mut random = Random(seed);
    for _ in 0..cases {
        check(limits.map(|(low, high)| random.number(low, high)));
    }
}

fn close(what: &str, got: f64, want: f64, tolerance: f64) {
    assert!(
        (got - want).abs() <= tolerance * want.abs().max(1e-300),
        "{what}: {got:e}, not {want:e}"
    );
}

/// Like `close`, with an absolute floor for values near zero.
fn close_abs(what: &str, got: f64, want: f64, tolerance: f64, floor: f64) {
    assert!(
        (got - want).abs() <= tolerance * want.abs().max(floor),
        "{what}: {got:e}, not {want:e}"
    );
}

#[test]
fn airspeed_mach_and_impact_pressure_are_inverse_functions() {
    law(1, [(0.05, 0.95), (2.0e4, 1.0e5)], |[m, p]| {
        let q = impact_pressure(m, p).unwrap();
        close("mach", mach_from_impact_pressure(q, p).unwrap(), m, 1e-9);
    });
}

#[test]
fn airspeed_true_and_calibrated_are_inverse_functions() {
    law(
        2,
        [(30.0, 250.0), (2.0e4, 1.0e5), (216.0, 310.0)],
        |[c, p, t]| {
            let v = tas_from_cas(c, p, t).unwrap();
            close("cas", cas_from_tas(v, p, t).unwrap(), c, 1e-9);
        },
    );
}

#[test]
fn atmosphere_geopotential_and_geometric_are_inverse_functions() {
    law(3, [(0.0, 20000.0), (6.0e6, 6.5e6)], |[z, r]| {
        let h = geopotential_altitude(z, r).unwrap();
        close_abs("z", geometric_altitude(h, r).unwrap(), z, 1e-12, 1.0);
    });
}

#[test]
fn viscosity_reynolds_number_scales_with_speed() {
    law(
        4,
        [(0.1, 1.5), (1.0, 300.0), (0.1, 10.0), (1e-5, 3e-5)],
        |[d, v, l, mu]| {
            let one = reynolds_number(d, v, l, mu).unwrap();
            close(
                "re",
                reynolds_number(d, 2.0 * v, l, mu).unwrap(),
                2.0 * one,
                1e-12,
            );
        },
    );
}

#[test]
fn thwaites_lambda_scales_with_the_velocity_gradient() {
    law(
        5,
        [(1e-4, 1e-2), (1e-6, 1e-4), (0.1, 50.0)],
        |[th, nu, du]| {
            let one = thwaites_lambda(th, nu, du).unwrap();
            close(
                "lambda",
                thwaites_lambda(th, nu, 2.0 * du).unwrap(),
                2.0 * one,
                1e-12,
            );
        },
    );
}

#[test]
fn joukowski_circle_maps_to_the_flat_plate_line() {
    law(6, [(0.0, core::f64::consts::TAU)], |[theta]| {
        let [x, y] = joukowski_point(0.0, 0.0, theta).unwrap();
        close_abs("x", x, 2.0 * theta.cos(), 1e-12, 1.0);
        assert!(y.abs() <= 1e-12, "y: {y:e}");
    });
}

#[test]
fn lifting_line_elliptic_wing_lift_is_linear_and_drag_is_quadratic() {
    law(7, [(4.0, 12.0), (5.0, 6.5), (0.01, 0.2)], |[ar, a0, a]| {
        let [cl, cd] = elliptic_wing(ar, a0, a).unwrap();
        let [cl2, cd2] = elliptic_wing(ar, a0, 2.0 * a).unwrap();
        close("cl", cl2, 2.0 * cl, 1e-12);
        close("cdi", cd2, 4.0 * cd, 1e-12);
    });
}

#[test]
fn lifting_line_general_lift_is_linear_in_the_angle() {
    law_n(
        HEAVY,
        8,
        [(4.0, 12.0), (0.3, 1.0), (0.01, 0.1), (0.01, 0.1)],
        |[ar, tp, a1, a2]| {
            let mut work = vec![0.0; 400];
            let one =
                lifting_line_general(ar, tp, &[a1, a2], core::f64::consts::TAU, &mut work).unwrap();
            let two = lifting_line_general(
                ar,
                tp,
                &[2.0 * a1, 2.0 * a2],
                core::f64::consts::TAU,
                &mut work,
            )
            .unwrap();
            close("cl", two[0], 2.0 * one[0], 1e-9);
        },
    );
}

#[test]
fn linalg_solution_satisfies_the_equations() {
    law(
        9,
        [
            (1.0, 2.0),
            (-0.4, 0.4),
            (-0.4, 0.4),
            (1.0, 2.0),
            (-5.0, 5.0),
            (-5.0, 5.0),
        ],
        |[a, b, c, d, e, f]| {
            let mut m = [a, b, e, c, d, f];
            solve_dense(&mut m, 2).unwrap();
            let (x, y) = (m[2], m[5]);
            close_abs("row 1", a * x + b * y, e, 1e-9, 1.0);
            close_abs("row 2", c * x + d * y, f, 1e-9, 1.0);
        },
    );
}

#[test]
fn naca4_thickness_and_camber_scale_with_their_parameter() {
    law(
        10,
        [(0.04, 0.15), (0.01, 0.04), (0.2, 0.8), (0.05, 0.95)],
        |[t, m, p, x]| {
            let one = naca4_thickness(t, x, TE).unwrap();
            close(
                "thickness",
                naca4_thickness(2.0 * t, x, TE).unwrap(),
                2.0 * one,
                1e-12,
            );
            let [yc, slope] = naca4_camber(m, p, x).unwrap();
            let [yc2, slope2] = naca4_camber(2.0 * m, p, x).unwrap();
            close("camber", yc2, 2.0 * yc, 1e-12);
            close_abs("slope", slope2, 2.0 * slope, 1e-12, 1e-12);
        },
    );
}

#[test]
fn naca4_surface_is_symmetric_without_camber() {
    law(11, [(0.04, 0.15), (0.05, 0.95)], |[t, x]| {
        let [xu, yu, xl, yl] = naca4_surface(0.0, 0.4, t, x, TE).unwrap();
        close("x", xl, xu, 1e-12);
        close("y", yl, -yu, 1e-12);
    });
}

#[test]
fn naca5_camber_scales_with_the_design_lift() {
    law(12, [(0.1, 0.6), (0.05, 0.25), (0.05, 0.95)], |[c, p, x]| {
        let [y, s] = naca5_camber(c, p, x).unwrap();
        let [y2, s2] = naca5_camber(2.0 * c, p, x).unwrap();
        close_abs("y", y2, 2.0 * y, 1e-12, 1e-12);
        close_abs("slope", s2, 2.0 * s, 1e-12, 1e-12);
    });
}

#[test]
fn naca5_reflexed_camber_scales_with_the_design_lift() {
    law(13, [(0.1, 0.6), (0.05, 0.95)], |[c, x]| {
        let [y, s] = naca5_reflex_camber(231, c, x).unwrap();
        let [y2, s2] = naca5_reflex_camber(231, 2.0 * c, x).unwrap();
        close_abs("y", y2, 2.0 * y, 1e-12, 1e-12);
        close_abs("slope", s2, 2.0 * s, 1e-12, 1e-12);
    });
}

#[test]
fn naca6_mean_line_scales_with_the_design_lift() {
    law(14, [(0.2, 0.9), (0.1, 0.6), (0.05, 0.95)], |[a, c, x]| {
        let [y, s] = naca6_mean_line(a, c, x).unwrap();
        let [y2, s2] = naca6_mean_line(a, 2.0 * c, x).unwrap();
        close_abs("y", y2, 2.0 * y, 1e-12, 1e-12);
        close_abs("slope", s2, 2.0 * s, 1e-12, 1e-12);
    });
}

#[test]
fn naca6_thickness_grows_with_the_thickness_ratio() {
    // The section is a conformal map, so the thickness is not linear in `t`; the order holds.
    law(15, [(0.06, 0.1), (0.05, 0.95)], |[t, x]| {
        let [y, _] = naca6_thickness(Naca6Family::S64, t, x).unwrap();
        let [y2, _] = naca6_thickness(Naca6Family::S64, 1.2 * t, x).unwrap();
        assert!(y > 0.0 && y2 > y, "t {t}, x {x}: {y:e}, {y2:e}");
    });
}

#[test]
fn nodes_of_a_symmetric_airfoil_mirror_about_the_chord() {
    law(16, [(0.04, 0.15)], |[t]| {
        let mut out = [[0.0; 2]; 21];
        naca4_nodes(0.0, 0.4, t, TE, &mut out).unwrap();
        for i in 0..out.len() {
            let j = out.len() - 1 - i;
            close_abs("x", out[i][0], out[j][0], 1e-12, 1.0);
            close_abs("y", out[i][1], -out[j][1], 1e-12, 1.0);
        }
    });
}

#[test]
fn panel_lift_of_a_symmetric_airfoil_is_odd_in_the_angle() {
    law_n(HEAVY, 17, [(0.06, 0.15), (0.01, 0.2)], |[t, a]| {
        let mut nodes = [[0.0; 2]; 31];
        naca4_nodes(0.0, 0.4, t, TE, &mut nodes).unwrap();
        let mut work = vec![0.0; 3000];
        let mut cp = [0.0; 30];
        let up = hess_smith(&nodes, a, &mut work, &mut cp).unwrap();
        let down = hess_smith(&nodes, -a, &mut work, &mut cp).unwrap();
        close_abs("cl", down[0], -up[0], 1e-9, 1e-9);
    });
}

#[test]
fn thin_airfoil_lift_slope_is_two_pi() {
    law(18, [(0.0, 0.06), (0.2, 0.8), (0.01, 0.15)], |[m, p, a]| {
        let zero = thin_naca4(m, p, 0.0).unwrap();
        let up = thin_naca4(m, p, a).unwrap();
        close(
            "slope",
            up[1] - zero[1],
            2.0 * core::f64::consts::PI * a,
            1e-9,
        );
    });
}

#[test]
fn vlm_lift_is_odd_in_the_angle_for_a_flat_wing() {
    law_n(
        HEAVY,
        19,
        [(4.0, 10.0), (0.4, 1.0), (0.0, 0.5), (0.01, 0.1)],
        |[ar, tp, sw, a]| {
            let mut work = vec![0.0; 4000];
            let up = vlm(ar, tp, sw, a, 4, &mut work).unwrap();
            let down = vlm(ar, tp, sw, -a, 4, &mut work).unwrap();
            close("cl", down[0], -up[0], 1e-9);
        },
    );
}

#[test]
fn vlm_general_lift_is_odd_in_the_angle_for_a_flat_wing() {
    law_n(
        HEAVY,
        20,
        [(4.0, 10.0), (0.4, 1.0), (0.0, 0.5), (0.01, 0.1)],
        |[ar, tp, sw, a]| {
            let mut work = vec![0.0; 8000];
            let options = VlmOptions::plain();
            let up = vlm_general(ar, tp, sw, a, 4, 2, &options, &mut work).unwrap();
            let down = vlm_general(ar, tp, sw, -a, 4, 2, &options, &mut work).unwrap();
            close("cl", down[0], -up[0], 1e-9);
        },
    );
}
