//! Number-form coverage and integer input contract.
use ricemath_aero_basic_capi as c;

#[test]
fn rounded_integer_is_rejected_without_writing_output() {
    let mut out = 42.0;
    let mut detail = c::RmAerobasicErrorDetail::default();
    // SAFETY: output and detail are writable and disjoint.
    let code = unsafe {
        c::number_forms::rm_aerobasic_total_temperature_i64(
            9_007_199_254_740_993, 1, 2, &mut out, &mut detail,
        )
    };
    assert_ne!(code, 0);
    assert_eq!(out, 42.0);
    assert_eq!(detail.code, code);
}
