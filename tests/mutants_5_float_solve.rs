//! Boundary tests for the mutation sites of `src/float.rs`, `src/joukowski.rs` and
//! `src/thin_airfoil.rs` (see `docs/mutants/5-float-solve.md`).
//!
//! The reference for the `f64` to `f32` narrowing is the exact decimal expansion of the `f64`
//! value parsed as `f32`: the standard parser rounds to nearest, ties to even.

use ricemath_aero_basic::{Float, joukowski_lift, thin_naca4};

/// Asserts that the crate narrowing gives the bits of the primitive cast.
fn same_as_cast(v: f64) {
    let ours = <f32 as Float>::from_f64(v);
    if v.is_nan() {
        assert!(ours.is_nan(), "{v:e}: NaN expected");
        assert_eq!(
            u64::from(ours.to_bits() >> 31),
            v.to_bits() >> 63,
            "sign of NaN"
        );
        // A NaN stays quiet after narrowing.
        assert_ne!(ours.to_bits() & 0x0040_0000, 0, "quiet bit");
    } else {
        // The exact decimal expansion of `v`, rounded once by the correctly rounded parser.
        let cast: f32 = format!("{v:.800e}").parse().unwrap();
        assert_eq!(ours.to_bits(), cast.to_bits(), "{v:e}");
    }
}

#[test]
fn narrowing_keeps_the_sign_bit_on_every_class() {
    // The sign bit and the magnitude bits never overlap: each class, both signs.
    let min_normal = f64::from(f32::MIN_POSITIVE);
    let max_sub = f64::from(f32::from_bits(0x007f_ffff));
    let values = [
        0.0,
        1.0,
        min_normal,
        max_sub,
        f64::from(f32::MAX),
        f64::INFINITY,
        1e300,
        1e-300,
    ];
    for v in values {
        same_as_cast(v);
        same_as_cast(-v);
    }
}

#[test]
fn narrowing_of_nan_and_infinity() {
    same_as_cast(f64::NAN);
    same_as_cast(-f64::NAN);
    // A NaN with only low payload bits is quiet after narrowing.
    same_as_cast(f64::from_bits(0x7ff0_0000_0000_0001));
    same_as_cast(f64::from_bits(0xfff0_0000_0000_0001));
    same_as_cast(f64::INFINITY);
    same_as_cast(f64::NEG_INFINITY);
}

#[test]
fn narrowing_at_the_normal_and_subnormal_boundary() {
    // Biased f64 exponent 897 is the smallest f32 normal binade; 896 is the subnormal side.
    let min_normal = f64::from(f32::MIN_POSITIVE);
    for k in 0..64_u64 {
        let up = f64::from_bits(min_normal.to_bits() + k * (1 << 26));
        let down = f64::from_bits(min_normal.to_bits() - k * (1 << 26));
        same_as_cast(up);
        same_as_cast(down);
    }
    // The largest subnormal rounds up into the smallest normal; halfway ties go to even.
    let max_sub = f64::from(f32::from_bits(0x007f_ffff));
    let half_ulp = f64::from(f32::from_bits(1)) / 2.0;
    same_as_cast(max_sub + half_ulp);
    same_as_cast(max_sub + half_ulp * 1.5);
    same_as_cast(f64::from(f32::from_bits(1)) / 2.0);
    same_as_cast(f64::from(f32::from_bits(1)) * 0.75);
    // The largest finite f32 rounds to infinity half an ulp above it.
    let max = f64::from(f32::MAX);
    let max_half_ulp = f64::from(f32::MAX) - f64::from(f32::from_bits(0x7f7f_fffe));
    same_as_cast(max + max_half_ulp / 2.0);
    same_as_cast(max + max_half_ulp / 4.0);
}

#[test]
fn joukowski_leading_edge_search_on_the_valid_square() {
    // The leading-edge search succeeds on the corners and the centre of the valid offsets,
    // and the chord is the flat-plate chord 4 for a circle centred at the origin.
    for (mux, muy) in [(0.0, 0.0), (0.5, 0.0), (0.0, 0.5), (0.5, 0.5), (0.25, 0.25)] {
        let [cl, chord, gamma] = joukowski_lift(mux, muy, 0.1_f64).unwrap();
        assert!(cl.is_finite() && chord > 0.0 && gamma.is_finite());
        let r32 = joukowski_lift(
            <f32 as Float>::from_f64(mux),
            <f32 as Float>::from_f64(muy),
            0.1_f32,
        );
        assert!(r32.is_ok());
    }
    let [_, chord, _] = joukowski_lift(0.0_f64, 0.0, 0.3).unwrap();
    assert_eq!(chord.to_bits(), 4.0_f64.to_bits());
}

#[test]
fn thin_airfoil_at_a_break_angle_of_exactly_one() {
    // Inputs whose break angle `atan2(2 sqrt(p (1 - p)), 1 - 2 p)` is exactly 1 rad: the
    // branch limit of the zero-lift angle. The result stays finite and close to its neighbours.
    let p0 = (1.0 - 1.0_f64.cos()) / 2.0;
    let mut hits = 0;
    for k in 0..400_u64 {
        let p = f64::from_bits(p0.to_bits() - 200 + k);
        let s = 2.0 * (p * (1.0 - p)).sqrt();
        if Float::atan2(s, 1.0 - (p + p)).to_bits() != 1.0_f64.to_bits() {
            continue;
        }
        hits += 1;
        let at = thin_naca4(0.02_f64, p, 0.0).unwrap();
        let below = thin_naca4(0.02_f64, p - 1e-12, 0.0).unwrap();
        for (a, b) in at.iter().zip(below.iter()) {
            assert!((a - b).abs() <= 1e-9 * b.abs().max(1e-3), "{a:e} {b:e}");
        }
    }
    assert!(hits > 0);
}
