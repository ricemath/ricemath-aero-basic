//! Exact inputs and existing native f32 forms preserve the plain aerodynamic API.

mod common;
mod number_forms_support;

use common::Case;
use ricemath_aero_basic::airspeed::{dynamic_pressure_from_tas_ratio, knots_to_ms_ratio};
use ricemath_aero_basic::viscosity::kinematic_viscosity_ratio;
use ricemath_aero_basic::{Error, Float, Fraction, TrailingEdge, naca4_nodes, naca4_nodes_ratio};

fn thickness<T: Float>(case: &Case) -> Result<Vec<T>, Error> {
    ricemath_aero_basic::naca4_thickness(case.arg(0), case.arg(1), case.trailing_edge().unwrap())
        .map(|value| vec![value])
}

#[test]
fn plain_thickness_keeps_all_fixture_routes() {
    common::replay("naca4_thickness", thickness::<f64>);
    common::replay("naca4_thickness", thickness::<f32>);
}

#[test]
fn integers_and_ratios_give_exact_results() {
    assert_eq!(knots_to_ms_ratio(3600_i32), Ok(Fraction::from_int(1852)));
    assert_eq!(
        dynamic_pressure_from_tas_ratio(10_u64, (6, 5)),
        Ok(Fraction::from_int(60))
    );
    assert_eq!(
        kinematic_viscosity_ratio((1, 50000), 2_i64),
        Ok(Fraction::new(1, 100_000).unwrap())
    );
    assert!(knots_to_ms_ratio((1, 0)).is_err());
    assert!(kinematic_viscosity_ratio(1_u32, 0_i32).is_err());
    assert!(dynamic_pressure_from_tas_ratio(-1_i64, 1_i32).is_err());
}

#[test]
fn node_output_matches_plain_bits_and_refuses_inexact_integers() {
    let mut exact = [[0.0; 2]; 9];
    let mut plain = exact;
    naca4_nodes_ratio((1, 50), (2, 5), (3, 25), TrailingEdge::Open, &mut exact).unwrap();
    naca4_nodes(0.02, 0.4, 0.12, TrailingEdge::Open, &mut plain).unwrap();
    for (actual, expected) in exact.into_iter().flatten().zip(plain.into_iter().flatten()) {
        assert_eq!(actual.to_bits(), expected.to_bits());
    }
    let before = exact;
    assert!(
        naca4_nodes_ratio(
            9_007_199_254_740_993_i64,
            0_i32,
            (3, 25),
            TrailingEdge::Open,
            &mut exact,
        )
        .is_err()
    );
    assert_eq!(exact, before);
}

#[test]
fn generated_names_do_not_hide_handwritten_forms() {
    let names = number_forms_support::generated_names();
    assert!(names.contains("naca4_nodes_ratio"));
    assert!(!names.contains("naca4_nodes"));
    assert!(!names.contains("naca4_thickness_u"));
}
