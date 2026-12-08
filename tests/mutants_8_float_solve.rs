//! Tests for the mutants of `joukowski_lift` that the other tests do not catch.

use ricemath_aero_basic::{joukowski_lift, joukowski_point};

/// The smallest surface `x` among `2 n + 1` angles around `centre`, and its angle.
fn smallest_x(mux: f64, muy: f64, centre: f64, step: f64, n: i32) -> (f64, f64) {
    (-n..=n)
        .map(|k| {
            let theta = centre + f64::from(k) * step;
            (joukowski_point(mux, muy, theta).unwrap()[0], theta)
        })
        .min_by(|a, b| a.0.total_cmp(&b.0))
        .unwrap()
}

#[test]
fn chord_reaches_the_smallest_surface_x_to_the_last_bit() {
    // Given a section, when the surface is sampled finely at the leading edge, then the
    // chord is the distance from the trailing edge x = 2 to the smallest x, bit for bit.
    let (mux, muy) = (2.043_406_001_757_830_4e-2, 4.864_880_685_927_346_3e-1);
    let (_, coarse) = smallest_x(mux, muy, core::f64::consts::PI, 1e-3, 1_500);
    let (_, fine) = smallest_x(mux, muy, coarse, 1e-6, 2_000);
    let (_, finer) = smallest_x(mux, muy, fine, 1e-8, 200);
    let (x, _) = smallest_x(mux, muy, finer, 1e-11, 5_000);
    let chord = joukowski_lift(mux, muy, 0.1).unwrap()[1];
    assert_eq!(chord.to_bits(), (2.0 - x).to_bits());
}
