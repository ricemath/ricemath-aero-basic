//! Tests that kill the cargo-mutants survivors of the text copy and `error_code` in `capi/src/lib.rs`.
use core::ffi::c_char;
use ricemath_aero_basic::Error;
use ricemath_aero_basic_capi::{
    error_code, fault_of, RM_AEROBASIC_INVALID_INPUT, RM_AEROBASIC_NOT_FINITE,
};

fn bytes(buf: &[c_char]) -> Vec<u8> {
    buf.iter().map(|c| c.to_ne_bytes()[0]).collect()
}

/// Builds a `'static` text of `prefix` ASCII bytes, then `mid`, then a tail.
fn leaked(prefix: usize, mid: &str) -> &'static str {
    let mut s = "a".repeat(prefix);
    s.push_str(mid);
    s.push_str("bbbb");
    Box::leak(s.into_boxed_str())
}

/// A multibyte character that straddles the last free byte must be dropped whole, and the
/// copy must keep a nul terminator at the exact buffer length.
fn check_cut(field_prefix: usize, reason_prefix: usize, mid: &str) {
    let name = leaked(field_prefix, mid);
    let reason = leaked(reason_prefix, mid);
    let e = Error::InvalidInput { name, reason };
    let d = fault_of(&e, &[]).detail();
    let field = bytes(&d.field);
    let text = bytes(&d.reason);
    // The real code stops at the last char boundary at or before the final byte - 1.
    assert_eq!(&field[..field_prefix], name[..field_prefix].as_bytes());
    assert!(field[field_prefix..].iter().all(|&b| b == 0), "{field:?}");
    assert_eq!(&text[..reason_prefix], reason[..reason_prefix].as_bytes());
    assert!(text[reason_prefix..].iter().all(|&b| b == 0), "{text:?}");
    assert_eq!(field[31], 0);
    assert_eq!(text[127], 0);
    assert!(core::str::from_utf8(&field[..field_prefix]).is_ok());
    assert_eq!(d.code, error_code(&e, &[]));
    assert_eq!(d.code & 255, RM_AEROBASIC_INVALID_INPUT);
}

#[test]
fn text_drops_two_byte_char_at_the_last_byte() {
    // 'é' covers bytes 30..32 of the field (31 usable) and 126..128 of the reason (127 usable).
    check_cut(30, 126, "\u{e9}");
}

#[test]
fn text_drops_three_byte_char_at_the_last_byte() {
    // '€' covers bytes 29..32 and 125..128: the cut point is two bytes inside the character.
    check_cut(29, 125, "\u{20ac}");
    // And one byte inside the character.
    check_cut(30, 126, "\u{20ac}");
}

#[test]
fn text_keeps_a_char_that_ends_at_the_last_byte() {
    // 'é' covers bytes 29..31 and 125..127: it fits whole before the final nul.
    let name = leaked(29, "\u{e9}");
    let reason = leaked(125, "\u{e9}");
    let d = fault_of(&Error::InvalidInput { name, reason }, &[]).detail();
    assert_eq!(&bytes(&d.field)[..31], &name.as_bytes()[..31]);
    assert_eq!(d.field[31], 0);
    assert_eq!(&bytes(&d.reason)[..127], &reason.as_bytes()[..127]);
    assert_eq!(d.reason[127], 0);
}

#[test]
fn not_finite_has_its_own_code_and_text() {
    let e = Error::NotFinite;
    assert_eq!(error_code(&e, &[]), RM_AEROBASIC_NOT_FINITE);
    assert_eq!(error_code(&e, &[&["x"], &["y"]]), 2);
    let d = fault_of(&e, &[&["x"]]).detail();
    assert_eq!(d.code, RM_AEROBASIC_NOT_FINITE);
    assert_eq!(d.code & 255, 2);
    assert_eq!(d.set, 0);
    let text = bytes(&d.reason);
    let core_text = e.to_string();
    assert_eq!(&text[..core_text.len()], core_text.as_bytes());
    assert_eq!(text[core_text.len()], 0);
    assert!(bytes(&d.field).iter().all(|&b| b == 0));
}
