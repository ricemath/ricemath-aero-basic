//! Boundary checks for the integer narrowing of `f64` to `f32` (mutation row 4).
//!
//! The reference is the exact decimal expansion of the `f64` input parsed as `f32`: the standard
//! library parser rounds to nearest with ties to even, as IEEE 754 binary narrowing requires.
//! No value here is a fixture value: each input is a bit neighbour of an exact binary boundary
//! of the `f32` format.

use ricemath_aero_basic::Float;

/// The input and its neighbours, up to `reach` steps of one `f64` unit in the last place.
fn neighbours(v: f64, reach: u64) -> Vec<f64> {
    let bits = v.to_bits();
    let mut out = Vec::new();
    for k in 0..=reach {
        out.push(f64::from_bits(bits + k));
        if bits & 0x7fff_ffff_ffff_ffff >= k {
            out.push(f64::from_bits(bits - k));
        }
    }
    out
}

fn check(v: f64) {
    let ours = <f32 as Float>::from_f64(v).to_bits();
    // 1100 fraction digits hold every binary64 value exactly (at most 767 significant digits).
    let exact = format!("{v:.1100e}");
    let reference = exact.parse::<f32>().expect("decimal text parses").to_bits();
    assert_eq!(ours, reference, "input bits {:#018x}", v.to_bits());
}

#[test]
fn narrowing_rounds_to_nearest_even_at_format_boundaries() {
    // Given exact binary boundaries of binary32 and their binary64 neighbours, when narrowed,
    // then the bits equal the IEEE round-to-nearest-even narrowing, for both signs.
    let smallest_subnormal = f64::from(f32::from_bits(1));
    let largest_subnormal = f64::from(f32::from_bits(0x007f_ffff));
    let bases = [
        0.0,
        smallest_subnormal,
        smallest_subnormal / 2.0, // the tie to zero (f64 exponent 873)
        smallest_subnormal / 4.0, // below the tie (f64 exponent 872)
        largest_subnormal,
        // The midpoint between the largest subnormal and the smallest normal.
        f64::midpoint(largest_subnormal, f64::from(f32::MIN_POSITIVE)),
        f64::from(f32::MIN_POSITIVE), // f64 exponent 897: the first normal binade
        f64::from(f32::MIN_POSITIVE) * 2.0,
        1.0,
        f64::from(f32::MAX),
        // The midpoint between f32::MAX and 2^128: the tie that rounds to infinity.
        f64::from(f32::MAX) + f64::from_bits((1023 + 103) << 52),
        f64::MAX,
        f64::MIN_POSITIVE,
        f64::from_bits(1),
    ];
    for base in bases {
        for v in neighbours(base, 3).into_iter().filter(|v| !v.is_nan()) {
            check(v);
            check(-v);
        }
    }
    check(f64::INFINITY);
    check(f64::NEG_INFINITY);
}

#[test]
fn narrowing_keeps_the_sign_of_zero_and_infinity() {
    // Given signed zeros and infinities, when narrowed, then the sign bit is the only
    // difference between the two results of each pair.
    for v in [0.0_f64, f64::INFINITY, f64::from(f32::MIN_POSITIVE)] {
        let pos = <f32 as Float>::from_f64(v).to_bits();
        let neg = <f32 as Float>::from_f64(-v).to_bits();
        assert_eq!(pos ^ neg, 0x8000_0000);
    }
}
