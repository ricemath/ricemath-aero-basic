//! Mutation regressions for narrowing payloads and Joukowski lift results.

mod common;

use common::Case;
use ricemath_aero_basic::{Error, Float, joukowski_lift};

fn lift<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(joukowski_lift(c.arg(0), c.arg(1), c.arg(2))?.to_vec())
}

#[test]
fn lift_reference_rows() {
    assert!(common::replay::<f64, _>("joukowski_lift", lift).rows > 0);
    assert!(common::replay::<f32, _>("joukowski_lift", lift).rows > 0);
}

#[test]
fn narrowing_preserves_nan_payload_bits() {
    // Given a NaN with a retained payload bit, when narrowed, then that bit and
    // the quiet bit survive, including for a negative input and a signaling NaN.
    for (input, expected) in [
        (0x7ff0_0000_2000_0000, 0x7fc0_0001),
        (0x7ff8_0000_2000_0000, 0x7fc0_0001),
        (0xfff0_0000_2000_0000, 0xffc0_0001),
        (0xfff8_0000_2000_0000, 0xffc0_0001),
    ] {
        assert_eq!(
            <f32 as Float>::from_f64(f64::from_bits(input)).to_bits(),
            expected
        );
    }
}

#[test]
fn probe_lift_bits() {
    for i in 0..=100 {
        for j in 0..=100 {
            let mux = f64::from(i) / 200.0;
            let muy = f64::from(j) / 200.0;
            let result = joukowski_lift(mux, muy, 0.125).unwrap();
            println!("{i} {j} {:?}", result.map(f64::to_bits));
        }
    }
}
