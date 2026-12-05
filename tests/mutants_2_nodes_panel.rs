//! Boundary and translation regressions for the nodes and panel mutations.

mod common;

use common::Case;
use ricemath_aero_basic::{Error, Float, TrailingEdge, hess_smith, naca4_nodes};

fn nodes<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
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

#[test]
fn existing_node_references() {
    common::replay::<f64, _>("naca4_nodes", nodes);
    common::replay::<f32, _>("naca4_nodes", nodes);
}

fn thickness_boundary<T: Float>() {
    for te in [TrailingEdge::Open, TrailingEdge::Closed] {
        for t in [T::ONE - T::EPSILON, T::ONE] {
            // Given an allowed thickness at or below the inclusive upper limit,
            // when generating the minimum panel count, then the geometry is returned.
            let mut out = [[T::NAN; 2]; 5];
            naca4_nodes(T::ZERO, T::ZERO, t, te, &mut out).unwrap();
            assert!(out.iter().flatten().all(|v| v.is_finite()));
            assert_eq!(out[2], [T::ZERO; 2]);
            assert_eq!(out[0][0], T::ONE);
            assert_eq!(out[4][0], T::ONE);
            assert!(out[1][1] < T::ZERO);
            assert!(out[3][1] > T::ZERO);
        }
        // Given the next representable thickness above one, when generating nodes,
        // then validation rejects t before writing the caller's buffer.
        let mut out = [[T::ONE; 2]; 5];
        let result = naca4_nodes(T::ZERO, T::ZERO, T::ONE + T::EPSILON, te, &mut out);
        assert!(matches!(result, Err(Error::InvalidInput { name: "t", .. })));
        assert_eq!(out, [[T::ONE; 2]; 5]);
    }
}

#[test]
fn thickness_upper_limit_is_inclusive_f64_and_f32() {
    thickness_boundary::<f64>();
    thickness_boundary::<f32>();
}

fn vertical_translation<T: Float>() {
    // Dyadic coordinates keep all panel differences and midpoints exact after shifting.
    let nodes = [
        [T::ONE, T::ZERO],
        [T::HALF, -T::from_f64(0.25)],
        [T::ZERO, T::ZERO],
        [T::HALF, T::from_f64(0.25)],
        [T::ONE, T::ZERO],
    ];
    let mut work = [T::ZERO; 30];
    let mut cp = [T::ZERO; 4];
    let reference = hess_smith(&nodes, T::from_f64(0.2), &mut work, &mut cp).unwrap();
    assert!(reference[0].abs() > T::from_f64(0.1));
    assert!(reference[1].abs() > T::from_f64(0.1));
    for offset in [-2.0, 2.0] {
        // Given a rigid vertical translation, when solving the same flow,
        // then both lift coefficients and all pressures retain their exact values.
        let translated = nodes.map(|[x, y]| [x, y + T::from_f64(offset)]);
        let mut translated_cp = [T::ZERO; 4];
        let result = hess_smith(
            &translated,
            T::from_f64(0.2),
            &mut work,
            &mut translated_cp,
        )
        .unwrap();
        assert_eq!(translated_cp, cp);
        assert_eq!(result[0], reference[0]);
        assert_eq!(result[1], reference[1]);
    }
}

#[test]
fn vertical_translation_preserves_lift_and_pressure_f64_and_f32() {
    vertical_translation::<f64>();
    vertical_translation::<f32>();
}
