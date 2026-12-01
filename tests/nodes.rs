//! Panel-node fixture replays (routes O and X), geometry and input checks (route P).

mod common;

use common::Case;
use ricemath_aero_basic::nodes::naca4_nodes;
use ricemath_aero_basic::{Error, Float, TrailingEdge, naca4_surface};

/// Replay the complete node list, flattened in node order.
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
fn nodes_rows_f64_and_f32() {
    let a = common::replay::<f64, _>("naca4_nodes", nodes);
    let b = common::replay::<f32, _>("naca4_nodes", nodes);
    assert_eq!((a.rows, a.error_rows, b.rows, b.error_rows), (52, 3, 52, 3));
}

/// Check endpoints, exact symmetry and traversal for each supported float type.
fn geometry<T: Float>() {
    for n in [4, 16, 24] {
        for te in [TrailingEdge::Open, TrailingEdge::Closed] {
            let mut out = vec![[T::ZERO; 2]; n + 1];
            naca4_nodes(T::ZERO, T::ZERO, T::from_f64(0.12), te, &mut out).unwrap();
            assert_eq!(out[0][0], T::ONE);
            assert_eq!(out[n][0], T::ONE);
            assert_eq!(out[n / 2], [T::ZERO; 2]);
            for i in 0..=n {
                assert_eq!(out[i][0], out[n - i][0]);
                assert_eq!(out[i][1], -out[n - i][1]);
            }
            assert!(out[..=n / 2].windows(2).all(|w| w[0][0] > w[1][0]));
            assert!(out[n / 2..].windows(2).all(|w| w[0][0] < w[1][0]));
            if te == TrailingEdge::Closed {
                // The seed surface's closed thickness cancels to within roundoff.
                for (a, b) in out[0].iter().zip(out[n]) {
                    assert!((*a - b).abs() <= T::EPSILON);
                }
            }
        }
    }
}

#[test]
fn symmetric_geometry_f64_and_f32() {
    geometry::<f64>();
    geometry::<f32>();
}

#[test]
fn cambered_nodes_follow_lower_then_upper_surface() {
    let mut out = [[0.0_f64; 2]; 25];
    naca4_nodes(0.02, 0.4, 0.12, TrailingEdge::Open, &mut out).unwrap();
    for i in [0_usize, 3, 12, 21, 24] {
        let k = i.abs_diff(12_usize);
        let s = Float::sin(f64::PI * f64::from(u32::try_from(k).unwrap()) / 24.0);
        let [xu, yu, xl, yl] = naca4_surface(0.02, 0.4, 0.12, s * s, TrailingEdge::Open).unwrap();
        assert_eq!(out[i], if i <= 12 { [xl, yl] } else { [xu, yu] });
    }
}

#[test]
fn invalid_inputs_are_checked_in_argument_order_before_writing() {
    let cases = [
        (0.0, 0.0, 0.12, 0, "out"),
        (0.0, 0.0, 0.12, 1, "out"),
        (0.0, 0.0, 0.12, 3, "out"),
        (0.0, 0.0, 0.12, 8, "out"),
        (0.0, 0.0, 0.12, 100_003, "out"),
        (0.0, 0.0, -0.12, 5, "t"),
        (0.0, 0.0, 0.0, 0, "t"),
        (0.0, 0.0, 1.01, 0, "t"),
        (0.0, 0.0, f64::INFINITY, 0, "t"),
        (0.0, 0.0, f64::NAN, 0, "t"),
        (0.02, 0.0, -0.12, 0, "p"),
        (0.0, 1.0, 0.12, 0, "p"),
        (0.0, f64::NAN, 0.12, 0, "p"),
        (-0.01, 0.0, 0.12, 0, "m"),
        (0.51, 0.0, 0.12, 0, "m"),
        (f64::NAN, f64::NAN, f64::NAN, 8, "m"),
    ];
    for (m, p, t, len, want) in cases {
        let mut out = vec![[7.0; 2]; len];
        let result = naca4_nodes(m, p, t, TrailingEdge::Open, &mut out);
        assert!(matches!(result, Err(Error::InvalidInput { name, .. }) if name == want));
        for node in out {
            assert_eq!(node, [7.0; 2]);
        }
    }
}

#[test]
fn maximum_panel_count_is_accepted() {
    let mut out = vec![[0.0_f32; 2]; 100_001];
    naca4_nodes(0.0, 0.0, 0.12, TrailingEdge::Closed, &mut out).unwrap();
    assert_eq!(out[50_000], [0.0; 2]);
    assert!(out.iter().flatten().all(|x| x.is_finite()));
}
