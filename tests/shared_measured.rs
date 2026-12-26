//! The measured-value types are those of the shared number crate.

use num_core::measured::Measured;
use num_core::Fraction;
use ricemath_aero_basic::naca4::{TrailingEdge, naca4_thickness_max_u};
use ricemath_aero_basic::uncertain::UncertainError;

#[test]
fn shared_measured_goes_into_u_function() {
    let m: Measured<f64> = Measured::new(0.12, 0.01).unwrap();
    let r = naca4_thickness_max_u(m, TrailingEdge::Open).unwrap();
    assert!(r.x.unwrap().std_dev >= 0.0);
}

#[test]
fn from_fraction_has_no_uncertainty() {
    let m = Measured::<f64>::from_fraction(Fraction::new(1, 8).unwrap()).unwrap();
    assert_eq!((m.value(), m.std_dev()), (0.125, 0.0));
    let r = naca4_thickness_max_u(m, TrailingEdge::Open).unwrap();
    assert_eq!(r.x.unwrap().std_dev, 0.0);
}

#[test]
fn shared_error_text_is_unchanged() {
    fn build() -> Result<Measured<f64>, UncertainError> {
        Ok(Measured::new(1.0, -1.0)?)
    }
    let e = build().unwrap_err();
    assert_eq!(e.to_string(), "std_dev is negative, infinite or NaN");
}
