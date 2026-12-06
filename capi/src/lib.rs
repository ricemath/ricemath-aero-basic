//! Stateless C boundary for basic aerodynamics.
#![cfg_attr(not(feature = "std"), no_std)]
use core::ffi::c_char;
use ricemath_aero_basic::Error;
#[cfg(all(not(feature = "std"), target_os = "none"))]
#[panic_handler]
fn panic_handler(_: &core::panic::PanicInfo<'_>) -> ! {
    loop {
        core::hint::spin_loop();
    }
}
/// Success.
pub const RM_AEROBASIC_OK: i32 = 0;
/// Core `Error::InvalidInput`.
pub const RM_AEROBASIC_INVALID_INPUT: i32 = 1;
/// Core `Error::NotFinite`.
pub const RM_AEROBASIC_NOT_FINITE: i32 = 2;
/// Core `Error::NotConverged`.
pub const RM_AEROBASIC_NOT_CONVERGED: i32 = 3;
/// Core `Error::Singular`.
pub const RM_AEROBASIC_SINGULAR: i32 = 4;
/// A required pointer is null.
pub const RM_AEROBASIC_NULL_POINTER: i32 = 5;
/// An internal panic was caught.
pub const RM_AEROBASIC_PANIC: i32 = 6;
/// An unrecognized core error.
pub const RM_AEROBASIC_UNKNOWN_ERROR: i32 = 7;
/// The expected integer is present.
pub const RM_AEROBASIC_DETAIL_EXPECTED: u32 = 1;
/// The found integer is present.
pub const RM_AEROBASIC_DETAIL_FOUND: u32 = 2;
/// The index integer is present (iteration count for nonconvergence).
pub const RM_AEROBASIC_DETAIL_INDEX: u32 = 4;
/// The expected real value is present.
pub const RM_AEROBASIC_DETAIL_EXPECTED_VALUE: u32 = 8;
/// The found real value is present.
pub const RM_AEROBASIC_DETAIL_FOUND_VALUE: u32 = 16;
/// Caller-owned error details; unset fields and success are zero.
#[repr(C)]
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct RmAerobasicErrorDetail {
    /// Packed kind and argument position.
    pub code: i32,
    /// Bit mask of populated numeric fields.
    pub set: u32,
    /// Expected integer.
    pub expected: u64,
    /// Found integer.
    pub found: u64,
    /// Index or iteration count.
    pub index: u64,
    /// Expected real value.
    pub expected_value: f64,
    /// Found real value.
    pub found_value: f64,
    /// Zero-terminated UTF-8 argument name.
    pub field: [c_char; 32],
    /// Zero-terminated UTF-8 explanation.
    pub reason: [c_char; 128],
}
impl Default for RmAerobasicErrorDetail {
    fn default() -> Self {
        Self {
            code: 0,
            set: 0,
            expected: 0,
            found: 0,
            index: 0,
            expected_value: 0.0,
            found_value: 0.0,
            field: [0; 32],
            reason: [0; 128],
        }
    }
}
/// Stateless failure with static text and optional iteration count.
#[derive(Debug)]
pub struct Fault {
    code: i32,
    field: &'static str,
    reason: (&'static str, Option<u32>),
}
impl Fault {
    /// Returns caller-owned, zero-padded details without allocating.
    #[must_use]
    pub fn detail(&self) -> RmAerobasicErrorDetail {
        let mut d = RmAerobasicErrorDetail {
            code: self.code,
            ..Default::default()
        };
        text(self.field, &mut d.field);
        text(self.reason.0, &mut d.reason);
        if let Some(steps) = self.reason.1 {
            d.set = RM_AEROBASIC_DETAIL_INDEX;
            d.index = u64::from(steps);
        }
        d
    }
}
fn text(s: &str, out: &mut [c_char]) {
    let mut end = s.len().min(out.len().saturating_sub(1));
    while !s.is_char_boundary(end) {
        end -= 1;
    }
    for (dest, byte) in out.iter_mut().zip(s.bytes().take(end)) {
        *dest = c_char::from_ne_bytes([byte]);
    }
}
fn positioned(kind: i32, position: Option<usize>) -> i32 {
    position
        .and_then(|p| i32::try_from(p).ok())
        .and_then(|p| p.checked_add(1))
        .and_then(|p| p.checked_mul(256))
        .and_then(|p| p.checked_add(kind))
        .unwrap_or(kind)
}
/// Maps a core error to its kind and first matching C parameter position.
#[must_use]
pub fn error_code(e: &Error, params: &[&[&str]]) -> i32 {
    let (kind, name) = match e {
        Error::InvalidInput { name, .. } => (RM_AEROBASIC_INVALID_INPUT, Some(*name)),
        Error::NotFinite => (RM_AEROBASIC_NOT_FINITE, None),
        Error::NotConverged { .. } => (RM_AEROBASIC_NOT_CONVERGED, None),
        Error::Singular => (RM_AEROBASIC_SINGULAR, None),
        _ => (RM_AEROBASIC_UNKNOWN_ERROR, None),
    };
    positioned(
        kind,
        name.and_then(|name| params.iter().position(|p| p.contains(&name))),
    )
}
/// Makes a failure from core names; no caller data or state is retained.
#[must_use]
pub fn fault_of(e: &Error, params: &[&[&str]]) -> Fault {
    let (field, reason, steps) = match e {
        Error::InvalidInput { name, reason } => (*name, *reason, None),
        Error::NotFinite => ("", "the result is not finite in the type", None),
        Error::NotConverged { steps } => ("", "the root search did not converge", Some(*steps)),
        Error::Singular => ("", "the linear system is singular", None),
        _ => ("", "unknown error", None),
    };
    Fault {
        code: error_code(e, params),
        field,
        reason: (reason, steps),
    }
}
fn run(
    checks: &[(bool, &'static str)],
    call: impl FnOnce() -> Result<(), Fault>,
) -> Result<(), Fault> {
    if let Some((position, (_, field))) = checks.iter().enumerate().find(|(_, (null, _))| *null) {
        return Err(Fault {
            code: positioned(RM_AEROBASIC_NULL_POINTER, Some(position)),
            field,
            reason: ("the pointer is null", None),
        });
    }
    #[cfg(feature = "std")]
    {
        std::panic::catch_unwind(core::panic::AssertUnwindSafe(call)).unwrap_or({
            Err(Fault {
                code: RM_AEROBASIC_PANIC,
                field: "",
                reason: ("the library had an internal error", None),
            })
        })
    }
    #[cfg(not(feature = "std"))]
    {
        call()
    }
}
unsafe fn put<T>(out: *mut T, value: T) {
    // SAFETY: the export's caller supplies writable, aligned output storage.
    unsafe {
        out.write(value);
    }
}
unsafe fn finish(result: Result<(), Fault>, detail: *mut RmAerobasicErrorDetail) -> i32 {
    let d = result
        .err()
        .map_or_else(RmAerobasicErrorDetail::default, |f| f.detail());
    if !detail.is_null() {
        // SAFETY: the export's caller supplies writable, aligned detail storage or null.
        unsafe {
            detail.write(d);
        }
    }
    d.code
}
macro_rules! abi {
    (buffer, $t:ty) => { *mut $t };
    (output, $t:ty) => { *mut $t };
    (size, $t:ty) => { usize };
}
macro_rules! null {
    ($p:ident, buffer) => {
        $p.is_null()
    };
    ($p:ident, output) => {
        $p.is_null()
    };
    ($p:ident, size) => {
        false
    };
}
macro_rules! names {
    ($p:ident) => {
        &[stringify!($p)]
    };
}
macro_rules! export {
    ($doc:literal, $f:ident, $f32:ident, ($($p:ident: $kind:ident),*), $body:expr) => {
        #[doc = $doc]
        /// # Safety
        /// Non-null buffers must be aligned, valid for their stated lengths and disjoint.
        /// The matrix has `a_len` entries; output has `n` entries; detail is writable or null.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $f($($p: abi!($kind, f64),)* detail: *mut RmAerobasicErrorDetail) -> i32 {
            let result = run(&[$((null!($p, $kind), stringify!($p))),*], || $body($($p,)* &[$(names!($p)),*]));
            // SAFETY: the caller guarantees writable detail storage or null.
            unsafe { finish(result, detail) }
        }
        #[doc = $doc]
        /// # Safety
        /// Non-null buffers must be aligned, valid for their stated lengths and disjoint.
        /// The matrix has `a_len` entries; output has `n` entries; detail is writable or null.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $f32($($p: abi!($kind, f32),)* detail: *mut RmAerobasicErrorDetail) -> i32 {
            let result = run(&[$((null!($p, $kind), stringify!($p))),*], || $body($($p,)* &[$(names!($p)),*]));
            // SAFETY: the caller guarantees writable detail storage or null.
            unsafe { finish(result, detail) }
        }
    };
}
fn solve<T: ricemath_aero_basic::Float>(
    a: *mut T,
    a_len: usize,
    n: usize,
    out: *mut T,
    params: &[&[&str]],
) -> Result<(), Fault> {
    // Reject overflow before constructing a slice or entering the core's n + 1.
    if n.checked_add(1).and_then(|w| n.checked_mul(w)).is_none()
        || a_len > (isize::MAX.unsigned_abs() / size_of::<T>())
    {
        return Err(fault_of(
            &Error::InvalidInput {
                name: "n",
                reason: "matrix size overflows",
            },
            params,
        ));
    }
    // SAFETY: the export has checked null; caller guarantees the matrix's validity and exclusivity.
    let a = unsafe { core::slice::from_raw_parts_mut(a, a_len) };
    ricemath_aero_basic::solve_dense(a, n).map_err(|e| fault_of(&e, params))?;
    for (i, row) in a.chunks_exact(n + 1).enumerate() {
        if let Some(value) = row.last() {
            // SAFETY: output has n elements and i is less than n after a successful solve.
            let dest = unsafe { out.add(i) };
            // SAFETY: the caller guarantees writable output disjoint from matrix and detail.
            unsafe {
                put(dest, *value);
            }
        }
    }
    Ok(())
}
export!("Solves a dense system in caller equation units; overwrites a and writes n solution values to out.", rm_aerobasic_solve_dense, rm_aerobasic_solve_dense_f32, (a: buffer, a_len: size, n: size, out: output), solve);
/// Extracts the low-byte error kind from a packed code.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_error_kind(code: i32) -> i32 {
    code & 255
}
/// Returns a static, zero-terminated error kind name.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_error_kind_name(code: i32) -> *const c_char {
    match rm_aerobasic_error_kind(code) {
        0 => c"ok",
        1 => c"invalid_input",
        2 => c"not_finite",
        3 => c"not_converged",
        4 => c"singular",
        5 => c"null_pointer",
        6 => c"panic",
        _ => c"unknown",
    }
    .as_ptr()
}
static VERSION: &str = concat!(env!("CARGO_PKG_VERSION"), "\0");
/// Returns the static, zero-terminated crate version.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_version() -> *const c_char {
    VERSION.as_ptr().cast()
}
#[cfg(test)]
mod tests {
    use super::*;
    use core::{ffi::CStr, mem::offset_of, ptr};
    macro_rules! boundary_test {
        ($test:ident, $float:ty, $export:ident) => {
            #[test]
            fn $test() {
                let row = include_str!("../../tests/fixtures/cases.tsv")
                    .lines()
                    .find(|s| s.starts_with("solve_dense\t-\ta1\t"))
                    .unwrap();
                let mut a: [$float; 6] = [0.0; 6];
                for (v, s) in a.iter_mut().zip(row.split('\t').nth(3).unwrap().split(',')) {
                    *v = s.parse::<$float>().unwrap();
                }
                let mut expected = a;
                ricemath_aero_basic::solve_dense(&mut expected, 2).unwrap();
                let mut out: [$float; 2] = [99.0; 2];
                let mut detail = RmAerobasicErrorDetail::default();
                let (a_ptr, len, out_ptr, d) =
                    (a.as_mut_ptr(), a.len(), out.as_mut_ptr(), &raw mut detail);
                // SAFETY: all buffers are valid, aligned, sized and disjoint.
                assert_eq!(unsafe { $export(a_ptr, len, 2, out_ptr, d) }, 0);
                for (v, row) in out.iter().zip(expected.chunks_exact(3)) {
                    assert_eq!(v.to_bits(), row[2].to_bits());
                }
                assert_eq!(detail, RmAerobasicErrorDetail::default());
                let saved = out;
                // SAFETY: buffers remain valid; invalid n does not access output.
                let code = unsafe { $export(a_ptr, len, 0, out_ptr, d) };
                assert_eq!(code, 1 + 256 * 3);
                assert_eq!(detail.code, code);
                let expected = fault_of(
                    &Error::InvalidInput {
                        name: "n",
                        reason: "must be at least 1",
                    },
                    &[&["a"], &[], &["n"]],
                )
                .detail();
                assert_eq!(detail, expected);
                assert_eq!(out.map(<$float>::to_bits), saved.map(<$float>::to_bits));
                assert_eq!(
                    // SAFETY: null detail is permitted; other buffers are valid.
                    unsafe { $export(a_ptr, len, 0, out_ptr, ptr::null_mut()) },
                    code
                );
                assert_eq!(
                    // SAFETY: null output is detected before the invalid n.
                    unsafe { $export(a_ptr, len, 0, ptr::null_mut(), d) },
                    5 + 256 * 4
                );
                assert_eq!(
                    // SAFETY: null pointers are checked before any buffer access.
                    unsafe { $export(ptr::null_mut(), 0, 0, ptr::null_mut(), d) },
                    5 + 256
                );
            }
        };
    }
    boundary_test!(double_boundary, f64, rm_aerobasic_solve_dense);
    boundary_test!(single_boundary, f32, rm_aerobasic_solve_dense_f32);
    #[test]
    fn error_metadata() {
        for (error, kind) in [
            (Error::NotFinite, 2),
            (Error::Singular, 4),
            (Error::NotConverged { steps: 17 }, 3),
        ] {
            let d = fault_of(&error, &[]).detail();
            assert_eq!(d.code, kind);
            assert_eq!(rm_aerobasic_error_kind(kind + 256), kind);
        }
        let d = fault_of(&Error::NotConverged { steps: 17 }, &[]).detail();
        assert_eq!((d.set, d.index), (RM_AEROBASIC_DETAIL_INDEX, 17));
        // SAFETY: the fixed functions return static zero-terminated strings.
        assert_eq!(
            unsafe { CStr::from_ptr(rm_aerobasic_version()) }.to_bytes(),
            env!("CARGO_PKG_VERSION").as_bytes()
        );
        // SAFETY: every kind, including unknown, returns a static C string.
        assert_eq!(
            unsafe { CStr::from_ptr(rm_aerobasic_error_kind_name(255)) }.to_bytes(),
            b"unknown"
        );
        let mut bytes = [0; 4];
        text("éé", &mut bytes);
        assert_eq!(bytes.map(c_char::to_ne_bytes), [[0xc3], [0xa9], [0], [0]]);
    }
    #[test]
    fn detail_layout() {
        type D = RmAerobasicErrorDetail;
        assert_eq!(size_of::<D>(), 208);
        assert_eq!(
            [
                offset_of!(D, code),
                offset_of!(D, set),
                offset_of!(D, expected),
                offset_of!(D, found),
                offset_of!(D, index),
                offset_of!(D, expected_value),
                offset_of!(D, found_value),
                offset_of!(D, field),
                offset_of!(D, reason)
            ],
            [0, 4, 8, 16, 24, 32, 40, 48, 80]
        );
    }
}
