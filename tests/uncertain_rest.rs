// Written by tools/gen_uncertain_rest.py from tools/uncertain_rest.tsv. Do not edit.
//! Fixed-seed Monte Carlo and bit-preservation checks of generated measured forms.
use ricemath_aero_basic::uncertain::Measured;
struct Random(u64);
impl Random {
    fn unit(&mut self) -> f64 {
        self.0 = self.0.wrapping_add(0x9E37_79B9_7F4A_7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
        f64::from(u32::try_from((z ^ (z >> 31)) >> 32).unwrap()) / 4_294_967_296.0
    }
    fn normal(&mut self) -> f64 {
        let (a, b) = (1.0 - self.unit(), self.unit());
        libm::sqrt(-2.0 * libm::log(a)) * libm::cos(core::f64::consts::TAU * b)
    }
}
/// Compare 4000 samples; five percent exceeds four sampling errors.
fn check<const N: usize, const M: usize>(
    name: &str,
    x: [f64; N],
    u: [f64; N],
    f: impl Fn(&[f64; N]) -> [f64; M],
    got: [(f64, f64); M],
) {
    let mut random = Random(20_261_226);
    let centre = f(&x);
    let (mut sum, mut square) = ([0.0; M], [0.0; M]);
    let n = 4000.0;
    for _ in 0..4000 {
        let mut y = x;
        for (a, s) in y.iter_mut().zip(&u) {
            *a += s * random.normal();
        }
        for (j, v) in f(&y).iter().enumerate() {
            let d = v - centre[j];
            sum[j] += d;
            square[j] += d * d;
        }
    }
    for j in 0..M {
        let spread = libm::sqrt((square[j] - sum[j] * sum[j] / n) / (n - 1.0));
        assert_eq!(got[j].0.to_bits(), centre[j].to_bits(), "{name}: value {j}");
        assert!(
            (got[j].1 - spread).abs() <= 0.05 * spread + 1e-300,
            "{name}: result {j}: {} and {spread}",
            got[j].1
        );
    }
}
fn m(v: f64, s: f64) -> Measured<f64> {
    Measured::new(v, s).unwrap()
}

#[test]
fn impact_pressure_gamma_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::impact_pressure_gamma_u(
        m(0.8, 0.0008),
        m(26_436.0, 26.436),
        m(1.4, 0.0014),
    )
    .unwrap();
    let f = |[a0, a1, a2]: &[f64; 3]| {
        [ricemath_aero_basic::airspeed::impact_pressure_gamma(*a0, *a1, *a2).unwrap()]
    };
    check(
        "impact_pressure_gamma",
        [0.8, 26_436.0, 1.4],
        [0.0008, 26.436, 0.0014],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn impact_pressure_u_agrees_with_monte_carlo() {
    let r =
        ricemath_aero_basic::uncertain_rest::impact_pressure_u(m(0.8, 0.0008), m(26_436.0, 26.436))
            .unwrap();
    let f =
        |[a0, a1]: &[f64; 2]| [ricemath_aero_basic::airspeed::impact_pressure(*a0, *a1).unwrap()];
    check(
        "impact_pressure",
        [0.8, 26_436.0],
        [0.0008, 26.436],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn mach_from_impact_pressure_gamma_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::mach_from_impact_pressure_gamma_u(
        m(13_861.452492692433, 13.861452492692434),
        m(26_436.0, 26.436),
        m(1.4, 0.0014),
    )
    .unwrap();
    let f = |[a0, a1, a2]: &[f64; 3]| {
        [ricemath_aero_basic::airspeed::mach_from_impact_pressure_gamma(*a0, *a1, *a2).unwrap()]
    };
    check(
        "mach_from_impact_pressure_gamma",
        [13_861.452492692433, 26_436.0, 1.4],
        [13.861452492692434, 26.436, 0.0014],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn mach_from_cas_u_agrees_with_monte_carlo() {
    let r =
        ricemath_aero_basic::uncertain_rest::mach_from_cas_u(m(150.0, 0.15), m(26_436.0, 26.436))
            .unwrap();
    let f = |[a0, a1]: &[f64; 2]| [ricemath_aero_basic::airspeed::mach_from_cas(*a0, *a1).unwrap()];
    check(
        "mach_from_cas",
        [150.0, 26_436.0],
        [0.15, 26.436],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn tas_from_mach_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::tas_from_mach_u(m(0.7, 0.0007), m(260.0, 0.26))
        .unwrap();
    let f = |[a0, a1]: &[f64; 2]| [ricemath_aero_basic::airspeed::tas_from_mach(*a0, *a1).unwrap()];
    check(
        "tas_from_mach",
        [0.7, 260.0],
        [0.0007, 0.26],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn mach_from_tas_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::mach_from_tas_u(
        m(100.0, 0.1),
        m(288.15, 0.28814999999999996),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| [ricemath_aero_basic::airspeed::mach_from_tas(*a0, *a1).unwrap()];
    check(
        "mach_from_tas",
        [100.0, 288.15],
        [0.1, 0.28814999999999996],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn cas_from_tas_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::cas_from_tas_u(
        m(150.0, 0.15),
        m(26_436.0, 26.436),
        m(223.15, 0.22315000000000002),
    )
    .unwrap();
    let f = |[a0, a1, a2]: &[f64; 3]| {
        [ricemath_aero_basic::airspeed::cas_from_tas(*a0, *a1, *a2).unwrap()]
    };
    check(
        "cas_from_tas",
        [150.0, 26_436.0, 223.15],
        [0.15, 26.436, 0.22315000000000002],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn eas_from_mach_u_agrees_with_monte_carlo() {
    let r =
        ricemath_aero_basic::uncertain_rest::eas_from_mach_u(m(0.8, 0.0008), m(26_436.0, 26.436))
            .unwrap();
    let f = |[a0, a1]: &[f64; 2]| [ricemath_aero_basic::airspeed::eas_from_mach(*a0, *a1).unwrap()];
    check(
        "eas_from_mach",
        [0.8, 26_436.0],
        [0.0008, 26.436],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn eas_from_tas_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::eas_from_tas_u(
        m(100.0, 0.1),
        m(1.225 / 4.0, 0.00030625000000000004),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| [ricemath_aero_basic::airspeed::eas_from_tas(*a0, *a1).unwrap()];
    check(
        "eas_from_tas",
        [100.0, 1.225 / 4.0],
        [0.1, 0.00030625000000000004],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn tas_from_eas_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::tas_from_eas_u(
        m(100.0, 0.1),
        m(1.225, 0.0012250000000000002),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| [ricemath_aero_basic::airspeed::tas_from_eas(*a0, *a1).unwrap()];
    check(
        "tas_from_eas",
        [100.0, 1.225],
        [0.1, 0.0012250000000000002],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn eas_from_cas_u_agrees_with_monte_carlo() {
    let r =
        ricemath_aero_basic::uncertain_rest::eas_from_cas_u(m(100.0, 0.1), m(101_325.0, 101.325))
            .unwrap();
    let f = |[a0, a1]: &[f64; 2]| [ricemath_aero_basic::airspeed::eas_from_cas(*a0, *a1).unwrap()];
    check(
        "eas_from_cas",
        [100.0, 101_325.0],
        [0.1, 101.325],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn dynamic_pressure_gamma_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::dynamic_pressure_gamma_u(
        m(0.8, 0.0008),
        m(26_436.0, 26.436),
        m(1.4, 0.0014),
    )
    .unwrap();
    let f = |[a0, a1, a2]: &[f64; 3]| {
        [ricemath_aero_basic::airspeed::dynamic_pressure_gamma(*a0, *a1, *a2).unwrap()]
    };
    check(
        "dynamic_pressure_gamma",
        [0.8, 26_436.0, 1.4],
        [0.0008, 26.436, 0.0014],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn dynamic_pressure_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::dynamic_pressure_u(
        m(0.8, 0.0008),
        m(26_436.0, 26.436),
    )
    .unwrap();
    let f =
        |[a0, a1]: &[f64; 2]| [ricemath_aero_basic::airspeed::dynamic_pressure(*a0, *a1).unwrap()];
    check(
        "dynamic_pressure",
        [0.8, 26_436.0],
        [0.0008, 26.436],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn dynamic_pressure_from_tas_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::dynamic_pressure_from_tas_u(
        m(10.0, 0.01),
        m(1.2, 0.0012),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::airspeed::dynamic_pressure_from_tas(*a0, *a1).unwrap()]
    };
    check(
        "dynamic_pressure_from_tas",
        [10.0, 1.2],
        [0.01, 0.0012],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn compressibility_ratio_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::compressibility_ratio_u(m(0.8, 0.0008)).unwrap();
    let f = |[a0]: &[f64; 1]| [ricemath_aero_basic::airspeed::compressibility_ratio(*a0).unwrap()];
    check(
        "compressibility_ratio",
        [0.8],
        [0.0008],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn static_temperature_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::static_temperature_u(
        m(251.7132, 0.2517132),
        m(0.8, 0.0008),
        m(1.0, 0.001),
    )
    .unwrap();
    let f = |[a0, a1, a2]: &[f64; 3]| {
        [ricemath_aero_basic::airspeed::static_temperature(*a0, *a1, *a2).unwrap()]
    };
    check(
        "static_temperature",
        [251.7132, 0.8, 1.0],
        [0.2517132, 0.0008, 0.001],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn knots_to_ms_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::knots_to_ms_u(m(3600.0, 3.6)).unwrap();
    let f = |[a0]: &[f64; 1]| [ricemath_aero_basic::airspeed::knots_to_ms(*a0).unwrap()];
    check("knots_to_ms", [3600.0], [3.6], f, [(r.value, r.std_dev)]);
}

#[test]
fn feet_to_m_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::feet_to_m_u(m(1000.0, 1.0)).unwrap();
    let f = |[a0]: &[f64; 1]| [ricemath_aero_basic::airspeed::feet_to_m(*a0).unwrap()];
    check("feet_to_m", [1000.0], [1.0], f, [(r.value, r.std_dev)]);
}

#[test]
fn impact_pressure_at_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::impact_pressure_at_altitude_u(
        m(0.7, 0.0007),
        m(5000.0, 5.0),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::airspeed::impact_pressure_at_altitude(*a0, *a1).unwrap()]
    };
    check(
        "impact_pressure_at_altitude",
        [0.7, 5000.0],
        [0.0007, 5.0],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn cas_from_mach_at_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::cas_from_mach_at_altitude_u(
        m(0.7, 0.0007),
        m(5000.0, 5.0),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::airspeed::cas_from_mach_at_altitude(*a0, *a1).unwrap()]
    };
    check(
        "cas_from_mach_at_altitude",
        [0.7, 5000.0],
        [0.0007, 5.0],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn mach_from_cas_at_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::mach_from_cas_at_altitude_u(
        m(150.0, 0.15),
        m(5000.0, 5.0),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::airspeed::mach_from_cas_at_altitude(*a0, *a1).unwrap()]
    };
    check(
        "mach_from_cas_at_altitude",
        [150.0, 5000.0],
        [0.15, 5.0],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn tas_from_mach_at_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::tas_from_mach_at_altitude_u(
        m(0.7, 0.0007),
        m(5000.0, 5.0),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::airspeed::tas_from_mach_at_altitude(*a0, *a1).unwrap()]
    };
    check(
        "tas_from_mach_at_altitude",
        [0.7, 5000.0],
        [0.0007, 5.0],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn tas_from_cas_at_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::tas_from_cas_at_altitude_u(
        m(150.0, 0.15),
        m(5000.0, 5.0),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::airspeed::tas_from_cas_at_altitude(*a0, *a1).unwrap()]
    };
    check(
        "tas_from_cas_at_altitude",
        [150.0, 5000.0],
        [0.15, 5.0],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn cas_from_tas_at_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::cas_from_tas_at_altitude_u(
        m(150.0, 0.15),
        m(5000.0, 5.0),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::airspeed::cas_from_tas_at_altitude(*a0, *a1).unwrap()]
    };
    check(
        "cas_from_tas_at_altitude",
        [150.0, 5000.0],
        [0.15, 5.0],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn eas_from_cas_at_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::eas_from_cas_at_altitude_u(
        m(150.0, 0.15),
        m(5000.0, 5.0),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::airspeed::eas_from_cas_at_altitude(*a0, *a1).unwrap()]
    };
    check(
        "eas_from_cas_at_altitude",
        [150.0, 5000.0],
        [0.15, 5.0],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn dynamic_pressure_at_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::dynamic_pressure_at_altitude_u(
        m(0.7, 0.0007),
        m(5000.0, 5.0),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::airspeed::dynamic_pressure_at_altitude(*a0, *a1).unwrap()]
    };
    check(
        "dynamic_pressure_at_altitude",
        [0.7, 5000.0],
        [0.0007, 5.0],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn standard_atmosphere_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::standard_atmosphere_u(m(5000.0, 5.0)).unwrap();
    let f = |[a0]: &[f64; 1]| ricemath_aero_basic::atmosphere::standard_atmosphere(*a0).unwrap();
    check(
        "standard_atmosphere",
        [5000.0],
        [5.0],
        f,
        r.map(|r| (r.value, r.std_dev)),
    );
}

#[test]
fn geopotential_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::geopotential_altitude_u(
        m(10_000.0, 10.0),
        m(6_356_766.0, 6356.7660000000005),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::atmosphere::geopotential_altitude(*a0, *a1).unwrap()]
    };
    check(
        "geopotential_altitude",
        [10_000.0, 6_356_766.0],
        [10.0, 6356.7660000000005],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn geometric_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::geometric_altitude_u(
        m(10_000.0, 10.0),
        m(6_356_766.0, 6356.7660000000005),
    )
    .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::atmosphere::geometric_altitude(*a0, *a1).unwrap()]
    };
    check(
        "geometric_altitude",
        [10_000.0, 6_356_766.0],
        [10.0, 6356.7660000000005],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn pressure_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::pressure_altitude_u(m(54_000.0, 54.0)).unwrap();
    let f = |[a0]: &[f64; 1]| [ricemath_aero_basic::atmosphere::pressure_altitude(*a0).unwrap()];
    check(
        "pressure_altitude",
        [54_000.0],
        [54.0],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn density_altitude_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::density_altitude_u(m(0.7, 0.0007)).unwrap();
    let f = |[a0]: &[f64; 1]| [ricemath_aero_basic::atmosphere::density_altitude(*a0).unwrap()];
    check(
        "density_altitude",
        [0.7],
        [0.0007],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn prandtl_glauert_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::prandtl_glauert_u(m(-0.6, 0.0006), m(0.6, 0.0006))
        .unwrap();
    let f =
        |[a0, a1]: &[f64; 2]| [ricemath_aero_basic::atmosphere::prandtl_glauert(*a0, *a1).unwrap()];
    check(
        "prandtl_glauert",
        [-0.6, 0.6],
        [0.0006, 0.0006],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn naca6_thickness_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::naca6_thickness_u(
        ricemath_aero_basic::naca6_thickness::Naca6Family::S64,
        m(0.12, 0.00012),
        m(0.4, 0.0004),
    )
    .unwrap();
    let f = |[a1, a2]: &[f64; 2]| {
        ricemath_aero_basic::naca6_thickness::naca6_thickness(
            ricemath_aero_basic::naca6_thickness::Naca6Family::S64,
            *a1,
            *a2,
        )
        .unwrap()
    };
    check(
        "naca6_thickness",
        [0.12, 0.4],
        [0.00012, 0.0004],
        f,
        r.map(|r| (r.value, r.std_dev)),
    );
}

#[test]
fn naca6_leading_edge_radius_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::naca6_leading_edge_radius_u(
        ricemath_aero_basic::naca6_thickness::Naca6Family::S63,
        m(0.09, 8.999999999999999e-05),
    )
    .unwrap();
    let f = |[a1]: &[f64; 1]| {
        [
            ricemath_aero_basic::naca6_thickness::naca6_leading_edge_radius(
                ricemath_aero_basic::naca6_thickness::Naca6Family::S63,
                *a1,
            )
            .unwrap(),
        ]
    };
    check(
        "naca6_leading_edge_radius",
        [0.09],
        [8.999999999999999e-05],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn naca6_surface_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::naca6_surface_u(
        ricemath_aero_basic::naca6_thickness::Naca6Family::S64,
        m(0.12, 0.00012),
        m(0.8, 0.0008),
        m(0.4, 0.0004),
        m(0.3, 0.0003),
    )
    .unwrap();
    let f = |[a1, a2, a3, a4]: &[f64; 4]| {
        ricemath_aero_basic::naca6_thickness::naca6_surface(
            ricemath_aero_basic::naca6_thickness::Naca6Family::S64,
            *a1,
            *a2,
            *a3,
            *a4,
        )
        .unwrap()
    };
    check(
        "naca6_surface",
        [0.12, 0.8, 0.4, 0.3],
        [0.00012, 0.0008, 0.0004, 0.0003],
        f,
        r.map(|r| (r.value, r.std_dev)),
    );
}

#[test]
fn sutherland_viscosity_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::sutherland_viscosity_u(
        m(300.0, 0.3),
        m(1.716e-5, 1.716e-08),
        m(273.15, 0.27315),
        m(110.4, 0.11040000000000001),
    )
    .unwrap();
    let f = |[a0, a1, a2, a3]: &[f64; 4]| {
        [ricemath_aero_basic::viscosity::sutherland_viscosity(*a0, *a1, *a2, *a3).unwrap()]
    };
    check(
        "sutherland_viscosity",
        [300.0, 1.716e-5, 273.15, 110.4],
        [0.3, 1.716e-08, 0.27315, 0.11040000000000001],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn kinematic_viscosity_u_agrees_with_monte_carlo() {
    let r =
        ricemath_aero_basic::uncertain_rest::kinematic_viscosity_u(m(2.0e-5, 2e-08), m(2.0, 0.002))
            .unwrap();
    let f = |[a0, a1]: &[f64; 2]| {
        [ricemath_aero_basic::viscosity::kinematic_viscosity(*a0, *a1).unwrap()]
    };
    check(
        "kinematic_viscosity",
        [2.0e-5, 2.0],
        [2e-08, 0.002],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn reynolds_number_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::reynolds_number_u(
        m(1.225, 0.0012250000000000002),
        m(50.0, 0.05),
        m(1.0, 0.001),
        m(1.8e-5, 1.8000000000000002e-08),
    )
    .unwrap();
    let f = |[a0, a1, a2, a3]: &[f64; 4]| {
        [ricemath_aero_basic::viscosity::reynolds_number(*a0, *a1, *a2, *a3).unwrap()]
    };
    check(
        "reynolds_number",
        [1.225, 50.0, 1.0, 1.8e-5],
        [0.0012250000000000002, 0.05, 0.001, 1.8000000000000002e-08],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn reynolds_per_length_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::uncertain_rest::reynolds_per_length_u(
        m(0.7, 0.0007),
        m(54_000.0, 54.0),
        m(260.0, 0.26),
        m(1.8e-5, 1.8000000000000002e-08),
    )
    .unwrap();
    let f = |[a0, a1, a2, a3]: &[f64; 4]| {
        [ricemath_aero_basic::viscosity::reynolds_per_length(*a0, *a1, *a2, *a3).unwrap()]
    };
    check(
        "reynolds_per_length",
        [0.7, 54_000.0, 260.0, 1.8e-5],
        [0.0007, 54.0, 0.26, 1.8000000000000002e-08],
        f,
        [(r.value, r.std_dev)],
    );
}

#[test]
fn lifting_line_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::lifting_line::lifting_line_u(
        m(8.0, 0.008),
        m(0.4, 0.0004),
        m(0.1, 0.0001),
        m(0.01, 1e-05),
        m(6.0, 0.006),
        4,
        &mut [0.0; 20],
        &mut [0.0; 20],
    )
    .unwrap();
    let f = |[a0, a1, a2, a3, a4]: &[f64; 5]| {
        ricemath_aero_basic::lifting_line::lifting_line(*a0, *a1, *a2, *a3, *a4, 4, &mut [0.0; 20])
            .unwrap()
    };
    check(
        "lifting_line",
        [8.0, 0.4, 0.1, 0.01, 6.0],
        [0.008, 0.0004, 0.0001, 1e-05, 0.006],
        f,
        r.map(|r| (r.value, r.std_dev)),
    );
}

#[test]
fn vlm_u_agrees_with_monte_carlo() {
    let r = ricemath_aero_basic::vlm::vlm_u(
        m(8.0, 0.008),
        m(0.4, 0.0004),
        m(0.2, 0.0002),
        m(0.1, 0.0001),
        4,
        &mut [0.0; 20],
        &mut [0.0; 20],
    )
    .unwrap();
    let f = |[a0, a1, a2, a3]: &[f64; 4]| {
        ricemath_aero_basic::vlm::vlm(*a0, *a1, *a2, *a3, 4, &mut [0.0; 20]).unwrap()
    };
    check(
        "vlm",
        [8.0, 0.4, 0.2, 0.1],
        [0.008, 0.0004, 0.0002, 0.0001],
        f,
        r.map(|r| (r.value, r.std_dev)),
    );
}
