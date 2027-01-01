//! Number-form coverage and integer input contract.
use ricemath_aero_basic_capi as c;

#[test]
fn rounded_integer_is_rejected_without_writing_output() {
    let mut out = 42.0;
    let mut detail = c::RmAerobasicErrorDetail::default();
    // SAFETY: output and detail are writable and disjoint.
    let code = unsafe {
        c::number_forms::rm_aerobasic_total_temperature_i64(
            9_007_199_254_740_993,
            1,
            1,
            &raw mut out,
            &raw mut detail,
        )
    };
    assert_ne!(code, 0);
    assert_eq!(out, 42.0);
    assert_eq!(detail.code, code);
}

#[test]
fn ratios_validate_and_preserve_outputs_on_failure() {
    use c::number_forms::{RmRatio, rm_aerobasic_knots_to_ms_ratio};
    let sentinel = RmRatio { num: 7, den: 3 };
    let mut out = sentinel;
    let mut detail = c::RmAerobasicErrorDetail::default();
    for input in [
        RmRatio { num: 1, den: 0 },
        RmRatio {
            num: i64::MAX,
            den: 1,
        },
    ] {
        // SAFETY: output and detail are writable and disjoint.
        let code = unsafe { rm_aerobasic_knots_to_ms_ratio(input, &raw mut out, &raw mut detail) };
        assert_ne!(code, 0);
        assert_eq!(out, sentinel);
        assert_eq!(detail.code, code);
    }
    // SAFETY: output and detail are writable and disjoint.
    assert_eq!(
        // SAFETY: output and detail storage are valid and disjoint.
        unsafe {
            rm_aerobasic_knots_to_ms_ratio(
                RmRatio { num: -900, den: -1 },
                &raw mut out,
                &raw mut detail,
            )
        },
        0
    );
    assert_eq!(out, RmRatio { num: 463, den: 1 });
    assert_eq!(detail.code, 0);
}

#[test]
fn exact_integers_are_not_rounded() {
    use c::number_forms::{RmRatio, rm_aerobasic_kinematic_viscosity_i64};
    let mut out = RmRatio { num: 0, den: 1 };
    // SAFETY: output is writable and detail is null.
    assert_eq!(
        // SAFETY: output and detail storage are valid and disjoint.
        unsafe {
            rm_aerobasic_kinematic_viscosity_i64(
                9_007_199_254_740_993,
                1,
                &raw mut out,
                core::ptr::null_mut(),
            )
        },
        0
    );
    assert_eq!(
        out,
        RmRatio {
            num: 9_007_199_254_740_993,
            den: 1
        }
    );
}

#[test]
fn integral_ratios_cannot_bypass_the_rounded_integer_check() {
    use c::number_forms::{RmRatio, rm_aerobasic_total_temperature_ratio};
    let mut out = 17.0;
    // SAFETY: output is writable and detail is null.
    let code = unsafe {
        rm_aerobasic_total_temperature_ratio(
            RmRatio {
                num: 9_007_199_254_740_993,
                den: 1,
            },
            RmRatio { num: 1, den: 1 },
            RmRatio { num: 1, den: 1 },
            &raw mut out,
            core::ptr::null_mut(),
        )
    };
    assert_ne!(code, 0);
    assert_eq!(out, 17.0);
}

#[test]
fn single_precision_overflow_is_an_error() {
    let mut out = 17.0_f32;
    // SAFETY: output is writable and detail is null.
    let code = unsafe {
        c::rm_aerobasic_dynamic_pressure_from_tas_f32(
            f32::MAX,
            1.0,
            &raw mut out,
            core::ptr::null_mut(),
        )
    };
    assert_ne!(code, 0);
    assert_eq!(out, 17.0);
}

#[test]
fn null_output_is_rejected_before_evaluation() {
    let mut detail = c::RmAerobasicErrorDetail::default();
    // SAFETY: null output is explicitly permitted for reporting a null-pointer error.
    let code = unsafe {
        c::number_forms::rm_aerobasic_knots_to_ms_i64(1, core::ptr::null_mut(), &raw mut detail)
    };
    assert_eq!(
        c::rm_aerobasic_error_kind(code),
        c::RM_AEROBASIC_NULL_POINTER
    );
    assert_eq!(detail.code, code);
}

#[test]
fn every_index_form_has_a_binding_or_a_documented_reason() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("..");
    let index = std::fs::read_to_string(root.join("docs/number-forms.tsv")).unwrap();
    let header = std::fs::read_to_string(root.join("capi/include/ricemath_aerobasic.h")).unwrap();
    let gaps = std::fs::read_to_string(root.join("docs/c-number-form-exclusions.md")).unwrap();
    for line in index.lines().skip(1) {
        let fields: Vec<_> = line.split('\t').collect();
        let name = fields[1];
        for (column, suffix) in [(3, "_f32"), (5, "_ratio"), (6, "_i64")] {
            if fields[column] == "-" {
                continue;
            }
            let export = format!(" rm_aerobasic_{name}{suffix}(");
            assert!(
                header.contains(&export) || gaps.contains(&format!("`{name}`")),
                "no C form or reason: {export}"
            );
        }
    }
}

#[test]
fn ratio_normalization_can_produce_an_exact_double_above_i64() {
    use c::number_forms::{RmRatio, rm_aerobasic_total_temperature_ratio};
    let mut out = 0.0;
    // SAFETY: output is writable and detail is null.
    let code = unsafe {
        rm_aerobasic_total_temperature_ratio(
            RmRatio {
                num: i64::MIN,
                den: -1,
            },
            RmRatio { num: 0, den: 1 },
            RmRatio { num: 1, den: 1 },
            &raw mut out,
            core::ptr::null_mut(),
        )
    };
    assert_eq!(code, 0);
    assert_eq!(out, f64::from_bits((1023 + 63) << 52));
}
