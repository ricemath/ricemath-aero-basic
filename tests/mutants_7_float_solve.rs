//! Property tests near the mutation sites of `src/joukowski.rs` (see
//! `docs/mutants/7-float-solve.md`).
//!
//! The chord of `joukowski_lift` is `2 - x` at the leading edge, and the leading edge is the
//! point of smallest mapped `x`. So no surface point of `joukowski_point` may lie ahead of it,
//! and the leading-edge search must find that minimum for every valid offset.

use ricemath_aero_basic::{Float, joukowski_lift, joukowski_point};

/// Checks that the chord is `2 - min x` over a scan of the circle angle, for type `T`.
fn chord_is_the_largest_extent<T: Float>(tol_eps: f64) {
    let eps = T::EPSILON.to_f64();
    for i in 0..=10_u32 {
        for j in 0..=10_u32 {
            let mux = T::from_f64(f64::from(i) * 0.05);
            let muy = T::from_f64(f64::from(j) * 0.05);
            let [_, chord, _] = joukowski_lift(mux, muy, T::from_f64(0.1)).unwrap();
            let chord = chord.to_f64();
            let mut min_x = f64::INFINITY;
            for k in 0..=720_u32 {
                let theta = T::from_f64(f64::from(k) * core::f64::consts::PI / 360.0);
                let [x, _] = joukowski_point(mux, muy, theta).unwrap();
                min_x = min_x.min(x.to_f64());
            }
            // No surface point lies ahead of the leading edge found by the search.
            assert!(
                chord >= 2.0 - min_x - tol_eps * eps * chord,
                "mux {mux} muy {muy}: chord {chord} below scan extent {}",
                2.0 - min_x
            );
            // The scan step is pi/360, so the true minimum is near a scanned angle: the
            // chord exceeds the scan extent only by a small second-order amount.
            assert!(
                chord <= 2.0 - min_x + 1e-3,
                "mux {mux} muy {muy}: chord {chord} far above scan extent {}",
                2.0 - min_x
            );
        }
    }
}

#[test]
fn lift_chord_is_the_largest_surface_extent_f64() {
    // Given every valid offset pair on a grid of step 0.05, when the lift is evaluated in f64,
    // then the chord equals 2 minus the smallest x of the surface, to rounding.
    chord_is_the_largest_extent::<f64>(8.0);
}

#[test]
fn lift_chord_is_the_largest_surface_extent_f32() {
    // Given the same grid in f32, then the same holds in f32 arithmetic.
    chord_is_the_largest_extent::<f32>(8.0);
}
