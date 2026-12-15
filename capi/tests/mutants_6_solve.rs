//! Tests for the cargo-mutants survivor at the length bound of `solve` in `capi/src/lib.rs`.
use core::ffi::c_char;
use ricemath_aero_basic_capi::{RmAerobasicErrorDetail, rm_aerobasic_solve_dense};

fn text(buf: &[c_char]) -> String {
    let b: Vec<u8> = buf
        .iter()
        .map(|c| c.to_ne_bytes()[0])
        .take_while(|&b| b != 0)
        .collect();
    String::from_utf8(b).unwrap_or_default()
}

/// A length exactly at the largest valid slice length is not an overflow: the core reports
/// the length mismatch for `a`, and the C layer must pass that through without touching memory.
#[test]
fn length_at_bound_reaches_core_check() {
    let mut a = [1.0_f64, 2.0];
    let mut out = [0.0_f64];
    let len = isize::MAX.unsigned_abs() / size_of::<f64>();
    let mut d = RmAerobasicErrorDetail::default();
    // SAFETY: pointers are valid and non-null; the core rejects the length before reading any element.
    let rc =
        unsafe { rm_aerobasic_solve_dense(a.as_mut_ptr(), len, 1, out.as_mut_ptr(), &raw mut d) };
    assert_ne!(rc, 0);
    assert_eq!(text(&d.field), "a");
    assert_eq!(text(&d.reason), "length must be n * (n + 1)");
    // One past the bound is the overflow fault on `n`.
    let mut d2 = RmAerobasicErrorDetail::default();
    // SAFETY: the C layer rejects this length before building a slice.
    let rc2 = unsafe {
        rm_aerobasic_solve_dense(a.as_mut_ptr(), len + 1, 1, out.as_mut_ptr(), &raw mut d2)
    };
    assert_eq!(rc2 & 255, rc & 255);
    assert_eq!(text(&d2.field), "n");
}
