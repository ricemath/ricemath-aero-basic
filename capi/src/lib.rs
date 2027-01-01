//! Stateless C boundary for basic aerodynamics.
#![cfg_attr(not(feature = "std"), no_std)]
use core::ffi::{c_char, c_void};
use ricemath_aero_basic as aero;
use ricemath_aero_basic::{Error, Float, TrailingEdge};
pub mod uncertain;
pub mod number_forms;
type Outcome = Result<(), Fault>;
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
fn run(checks: &[(bool, &'static str)], call: impl FnOnce() -> Outcome) -> Outcome {
    if let Some((position, (_, field))) = checks.iter().enumerate().find(|(_, (null, _))| *null) {
        return Err(Fault {
            code: positioned(RM_AEROBASIC_NULL_POINTER, Some(position)),
            field,
            reason: ("the pointer is null", None),
        });
    }
    #[cfg(feature = "std")]
    {
        std::panic::catch_unwind(core::panic::AssertUnwindSafe(call)).unwrap_or(Err(Fault {
            code: RM_AEROBASIC_PANIC,
            field: "",
            reason: ("the library had an internal error", None),
        }))
    }
    #[cfg(not(feature = "std"))]
    {
        call()
    }
}
unsafe fn put<T>(out: *mut T, value: T) {
    // SAFETY: the export's caller supplies writable, aligned output storage.
    unsafe { out.write(value) }
}
unsafe fn finish(result: Outcome, detail: *mut RmAerobasicErrorDetail) -> i32 {
    let d = result
        .err()
        .map_or_else(RmAerobasicErrorDetail::default, |f| f.detail());
    if !detail.is_null() {
        // SAFETY: the export's caller supplies writable, aligned detail storage or null.
        unsafe { detail.write(d) }
    }
    d.code
}
/// C types of the argument kinds; the rules of every C function.
/// `f64` is `double`; the float type `T` gives an f64 function and an `_f32` twin with `float`.
/// Integers keep their width; `bool` is `int32_t` 0 or 1; an enum without data is an `int32_t`
/// code (`code`: trailing edge 0 open, 1 closed). A slice is a pointer and a `size_t` length;
/// an empty slice is a non-null pointer with length 0. A node slice is interleaved x, y pairs and
/// its length counts nodes. A result is written to `out` (fixed count, in the order of the core
/// array) and the `Vec`, `Option` and struct forms follow the same pointer-and-length rule. A
/// callback is a C function pointer with a `void *ctx`. The last argument is the error detail.
macro_rules! abi {
    (real, $t:ty) => { $t };
    (code, $t:ty) => { i32 };
    (count, $t:ty) => { u32 };
    (input, $t:ty) => { *const $t };
    (buffer, $t:ty) => { *mut $t };
    (output, $t:ty) => { *mut $t };
    (size, $t:ty) => { usize };
    (callback, $t:ty) => { Option<unsafe extern "C" fn(usize, $t, *mut c_void) -> $t> };
    (context, $t:ty) => { *mut c_void };
}
#[rustfmt::skip]
macro_rules! null {
    ($p:ident, input) => { $p.is_null() };
    ($p:ident, buffer) => { $p.is_null() };
    ($p:ident, output) => { $p.is_null() };
    ($p:ident, callback) => { $p.is_none() };
    ($p:ident, $kind:ident) => { false };
}
#[rustfmt::skip]
macro_rules! names {
    ($p:ident) => { &[stringify!($p)] };
}
macro_rules! export {
    ($doc:literal, $f:ident, $f32:ident, ($($p:ident: $kind:ident),*), $body:expr) => {
        #[doc = $doc]
        /// # Safety
        /// Non-null buffers must be aligned, valid for their stated lengths and disjoint.
        /// Each slice has its stated length; `out` has the documented count; detail is writable or null.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $f($($p: abi!($kind, f64),)* detail: *mut RmAerobasicErrorDetail) -> i32 {
            let result = run(&[$((null!($p, $kind), stringify!($p))),*], || $body($($p,)* &[$(names!($p)),*]));
            // SAFETY: the caller guarantees writable detail storage or null.
            unsafe { finish(result, detail) }
        }
        #[doc = $doc]
        /// # Safety
        /// Non-null buffers must be aligned, valid for their stated lengths and disjoint.
        /// Each slice has its stated length; `out` has the documented count; detail is writable or null.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $f32($($p: abi!($kind, f32),)* detail: *mut RmAerobasicErrorDetail) -> i32 {
            let result = run(&[$((null!($p, $kind), stringify!($p))),*], || $body($($p,)* &[$(names!($p)),*]));
            // SAFETY: the caller guarantees writable detail storage or null.
            unsafe { finish(result, detail) }
        }
    };
}
fn solve<T: Float>(a: *mut T, len: usize, n: usize, out: *mut T, p: &[&[&str]]) -> Outcome {
    // Reject overflow before constructing a slice or entering the core's n + 1.
    if n.checked_add(1).and_then(|w| n.checked_mul(w)).is_none()
        || len > (isize::MAX.unsigned_abs() / size_of::<T>())
    {
        return Err(fault_of(
            &Error::InvalidInput {
                name: "n",
                reason: "matrix size overflows",
            },
            p,
        ));
    }
    // SAFETY: the export has checked null; caller guarantees the matrix's validity and exclusivity.
    let a = unsafe { core::slice::from_raw_parts_mut(a, len) };
    ricemath_aero_basic::solve_dense(a, n).map_err(|e| fault_of(&e, p))?;
    for (i, row) in a.chunks_exact(n + 1).enumerate() {
        if let Some(value) = row.last() {
            // SAFETY: output has n elements and i is less than n after a successful solve.
            let dest = unsafe { out.add(i) };
            // SAFETY: the caller guarantees writable output disjoint from matrix and detail.
            unsafe { put(dest, *value) }
        }
    }
    Ok(())
}
export!("Solves a dense system in caller equation units; overwrites a and writes n solution values to out.", rm_aerobasic_solve_dense, rm_aerobasic_solve_dense_f32, (a: buffer, a_len: size, n: size, out: output), solve);
fn edge(code: i32) -> Result<TrailingEdge, Error> {
    match code {
        0 => Ok(TrailingEdge::Open),
        1 => Ok(TrailingEdge::Closed),
        _ => Err(Error::InvalidInput {
            name: "te",
            reason: "must be 0 (open) or 1 (closed)",
        }),
    }
}
fn ret<T: Float, const N: usize>(r: Result<[T; N], Error>, out: *mut T, p: &[&[&str]]) -> Outcome {
    for (i, v) in r.map_err(|e| fault_of(&e, p))?.iter().enumerate() {
        // SAFETY: the caller guarantees `out` holds the documented count of values.
        let dest = unsafe { out.add(i) };
        // SAFETY: the caller guarantees writable output disjoint from every input and detail.
        unsafe { put(dest, *v) }
    }
    Ok(())
}
fn pairs<T>(ptr: *const T) -> *const [T; 2] {
    ptr.cast()
}
fn pairs_mut<T>(ptr: *mut T) -> *mut [T; 2] {
    ptr.cast()
}
fn fits<T>(len: usize, name: &'static str, p: &[&[&str]]) -> Outcome {
    if len > isize::MAX.unsigned_abs() / size_of::<T>() {
        let reason = "length overflows";
        return Err(fault_of(&Error::InvalidInput { name, reason }, p));
    }
    Ok(())
}
fn view<'a, T>(
    ptr: *const T,
    len: usize,
    name: &'static str,
    p: &[&[&str]],
) -> Result<&'a [T], Fault> {
    fits::<T>(len, name, p)?;
    // SAFETY: the export has checked null; the caller guarantees `len` readable elements.
    Ok(unsafe { core::slice::from_raw_parts(ptr, len) })
}
fn view_mut<'a, T>(
    ptr: *mut T,
    len: usize,
    name: &'static str,
    p: &[&[&str]],
) -> Result<&'a mut [T], Fault> {
    fits::<T>(len, name, p)?;
    // SAFETY: the export has checked null; the caller guarantees `len` writable, exclusive elements.
    Ok(unsafe { core::slice::from_raw_parts_mut(ptr, len) })
}
export!("Writes the half thickness at x to out (1 value).", rm_aerobasic_naca4_thickness, rm_aerobasic_naca4_thickness_f32, (t: real, x: real, te: code, out: output), |t, x, te, out, ps| ret(edge(te).and_then(|e| aero::naca4_thickness(t, x, e)).map(|v| [v]), out, ps));
export!("Writes camber and slope at x to out (2 values).", rm_aerobasic_naca4_camber, rm_aerobasic_naca4_camber_f32, (m: real, p: real, x: real, out: output), |m, p, x, out, ps| ret(aero::naca4_camber(m, p, x), out, ps));
export!("Writes xu, yu, xl, yl at x to out (4 values).", rm_aerobasic_naca4_surface, rm_aerobasic_naca4_surface_f32, (m: real, p: real, t: real, x: real, te: code, out: output), |m, p, t, x, te, out, ps| ret(edge(te).and_then(|e| aero::naca4_surface(m, p, t, x, e)), out, ps));
export!("Writes the x and value of the maximum thickness to out (2 values).", rm_aerobasic_naca4_thickness_max, rm_aerobasic_naca4_thickness_max_f32, (t: real, te: code, out: output), |t, te, out, ps| ret(edge(te).and_then(|e| aero::naca4_thickness_max(t, e)), out, ps));
export!("Writes the x and y of the mapped point to out (2 values).", rm_aerobasic_joukowski_point, rm_aerobasic_joukowski_point_f32, (mux: real, muy: real, theta: real, out: output), |mux, muy, theta, out, ps| ret(aero::joukowski_point(mux, muy, theta), out, ps));
export!("Writes the lift values to out (3 values).", rm_aerobasic_joukowski_lift, rm_aerobasic_joukowski_lift_f32, (mux: real, muy: real, alpha: real, out: output), |mux, muy, alpha, out, ps| ret(aero::joukowski_lift(mux, muy, alpha), out, ps));
export!("Writes the pressure coefficient to out (1 value).", rm_aerobasic_joukowski_cp, rm_aerobasic_joukowski_cp_f32, (mux: real, muy: real, alpha: real, theta: real, out: output), |mux, muy, alpha, theta, out, ps| ret(aero::joukowski_cp(mux, muy, alpha, theta).map(|v| [v]), out, ps));
export!("Writes the three lifting-line results to out (3 values); work has `work_len` entries.", rm_aerobasic_lifting_line, rm_aerobasic_lifting_line_f32, (aspect_ratio: real, taper: real, alpha_root: real, washout: real, a0: real, n: size, work: buffer, work_len: size, out: output), |ar, taper, root, washout, a0, n, work, work_len, out, ps| -> Outcome { let w = view_mut(work, work_len, "work", ps)?; ret(aero::lifting_line(ar, taper, root, washout, a0, n, w), out, ps) });
export!("Writes the elliptic-wing results to out (2 values).", rm_aerobasic_elliptic_wing, rm_aerobasic_elliptic_wing_f32, (aspect_ratio: real, a0: real, alpha: real, out: output), |ar, a0, alpha, out, ps| ret(aero::elliptic_wing(ar, a0, alpha), out, ps));
export!("Writes the two NACA 5-digit constants to out (2 values).", rm_aerobasic_naca5_constants, rm_aerobasic_naca5_constants_f32, (design_cl: real, p: real, out: output), |cl, p, out, ps| ret(aero::naca5_constants(cl, p), out, ps));
export!("Writes camber and slope at x to out (2 values).", rm_aerobasic_naca5_camber, rm_aerobasic_naca5_camber_f32, (design_cl: real, p: real, x: real, out: output), |cl, p, x, out, ps| ret(aero::naca5_camber(cl, p, x), out, ps));
export!("Writes xu, yu, xl, yl at x to out (4 values).", rm_aerobasic_naca5_surface, rm_aerobasic_naca5_surface_f32, (design_cl: real, p: real, t: real, x: real, te: code, out: output), |cl, p, t, x, te, out, ps| ret(edge(te).and_then(|e| aero::naca5_surface(cl, p, t, x, e)), out, ps));
export!("Writes `out_len` nodes as x, y pairs (`2 * out_len` values) to out.", rm_aerobasic_naca4_nodes, rm_aerobasic_naca4_nodes_f32, (m: real, p: real, t: real, te: code, out: buffer, out_len: size), |m, p, t, te, out, out_len, ps| -> Outcome { let e = edge(te).map_err(|e| fault_of(&e, ps))?; let o = view_mut(pairs_mut(out), out_len, "out", ps)?; aero::naca4_nodes(m, p, t, e, o).map_err(|e| fault_of(&e, ps)) });
export!("Solves the panel flow; nodes are x, y pairs, cp has `nodes_len - 1` entries; writes 3 values to out.", rm_aerobasic_hess_smith, rm_aerobasic_hess_smith_f32, (nodes: input, nodes_len: size, alpha: real, work: buffer, work_len: size, cp: buffer, cp_len: size, out: output), |nodes, nodes_len, alpha, work, work_len, cp, cp_len, out, ps| -> Outcome { let nd = view(pairs(nodes), nodes_len, "nodes", ps)?; let w = view_mut(work, work_len, "work", ps)?; let c = view_mut(cp, cp_len, "cp", ps)?; ret(aero::hess_smith(nd, alpha, w, c), out, ps) });
fn designation(code: i32) -> Result<u16, Error> {
    u16::try_from(code).map_err(|_| Error::InvalidInput {
        name: "designation",
        reason: "must be 221, 231, 241 or 251",
    })
}
export!("Writes m, k1 and k2/k1 of a reflexed NACA 5-digit mean line to out (3 values).", rm_aerobasic_naca5_reflex_constants, rm_aerobasic_naca5_reflex_constants_f32, (designation: code, out: output), |designation, out, ps| ret(self::designation(designation).and_then(aero::naca5_reflexed::naca5_reflex_constants), out, ps));
export!("Writes camber and slope of a reflexed NACA 5-digit mean line at x to out (2 values).", rm_aerobasic_naca5_reflex_camber, rm_aerobasic_naca5_reflex_camber_f32, (designation: code, design_cl: real, x: real, out: output), |designation, cl, x, out, ps| ret(self::designation(designation).and_then(|d| aero::naca5_reflexed::naca5_reflex_camber(d, cl, x)), out, ps));
export!("Writes xu, yu, xl, yl of a reflexed NACA 5-digit section at x to out (4 values).", rm_aerobasic_naca5_reflex_surface, rm_aerobasic_naca5_reflex_surface_f32, (designation: code, design_cl: real, t: real, x: real, te: code, out: output), |designation, cl, t, x, te, out, ps| ret(self::designation(designation).and_then(|d| edge(te).and_then(|e| aero::naca5_reflexed::naca5_reflex_surface(d, cl, t, x, e))), out, ps));
export!("Writes yc and slope of a NACA 6-series mean line at x to out (2 values).", rm_aerobasic_naca6_mean_line, rm_aerobasic_naca6_mean_line_f32, (a: real, design_cl: real, x: real, out: output), |a, cl, x, out, ps| ret(aero::naca6::naca6_mean_line(a, cl, x), out, ps));
export!("Writes g and h of a NACA 6-series mean line to out (2 values).", rm_aerobasic_naca6_mean_line_g_h, rm_aerobasic_naca6_mean_line_g_h_f32, (a: real, out: output), |a, out, ps| ret(aero::naca6::naca6_mean_line_g_h(a), out, ps));
fn family_of(code: i32) -> Result<aero::naca6::Naca6Family, Error> {
    use aero::naca6::Naca6Family as F;
    match code {
        63 => Ok(F::S63),
        64 => Ok(F::S64),
        65 => Ok(F::S65),
        66 => Ok(F::S66),
        _ => Err(Error::InvalidInput {
            name: "family",
            reason: "must be 63, 64, 65 or 66",
        }),
    }
}
export!("Writes the half thickness and slope of a NACA 6-series section at x to out (2 values); family is 63, 64, 65 or 66.", rm_aerobasic_naca6_thickness, rm_aerobasic_naca6_thickness_f32, (family: code, t: real, x: real, out: output), |f, t, x, out, ps| ret(family_of(f).and_then(|f| aero::naca6::naca6_thickness(f, t, x)), out, ps));
export!("Writes x of the maximum thickness of a NACA 6-series family at t = 0.12 to out (1 value).", rm_aerobasic_naca6_thickness_max, rm_aerobasic_naca6_thickness_max_f32, (family: code, out: output), |f, out, ps| ret(family_of(f).and_then(aero::naca6::naca6_thickness_max).map(|v| [v]), out, ps));
export!("Writes the leading edge radius of a NACA 6-series section to out (1 value).", rm_aerobasic_naca6_leading_edge_radius, rm_aerobasic_naca6_leading_edge_radius_f32, (family: code, t: real, out: output), |f, t, out, ps| ret(family_of(f).and_then(|f| aero::naca6::naca6_leading_edge_radius(f, t)).map(|v| [v]), out, ps));
export!("Writes xu, yu, xl, yl of a NACA 6-series section at x to out (4 values).", rm_aerobasic_naca6_surface, rm_aerobasic_naca6_surface_f32, (family: code, t: real, a: real, design_cl: real, x: real, out: output), |f, t, a, cl, x, out, ps| ret(family_of(f).and_then(|f| aero::naca6::naca6_surface(f, t, a, cl, x)), out, ps));
export!("Writes the thin-airfoil results to out (4 values).", rm_aerobasic_thin_naca4, rm_aerobasic_thin_naca4_f32, (m: real, p: real, alpha: real, out: output), |m, p, alpha, out, ps| ret(aero::thin_naca4(m, p, alpha), out, ps));
export!("Writes Fourier coefficient n to out (1 value).", rm_aerobasic_thin_naca4_fourier, rm_aerobasic_thin_naca4_fourier_f32, (m: real, p: real, n: count, out: output), |m, p, n, out, ps| ret(aero::thin_naca4_fourier(m, p, n).map(|v| [v]), out, ps));
export!("Writes the vortex-lattice lift and induced drag to out (2 values); work has `work_len` entries.", rm_aerobasic_vlm, rm_aerobasic_vlm_f32, (aspect_ratio: real, taper: real, sweep: real, alpha: real, n: size, work: buffer, work_len: size, out: output), |ar, taper, sweep, alpha, n, work, work_len, out, ps| -> Outcome { let w = view_mut(work, work_len, "work", ps)?; ret(aero::vlm(ar, taper, sweep, alpha, n, w), out, ps) });
type Section<T> = Option<unsafe extern "C" fn(usize, T, *mut c_void) -> T>;
fn section_fn<T: Float>(
    section: Section<T>,
    context: *mut c_void,
    ps: &[&[&str]],
) -> Result<impl FnMut(usize, T) -> T, Fault> {
    let Some(cb) = section else {
        return Err(fault_of(
            &Error::InvalidInput {
                name: "section",
                reason: "the callback is null",
            },
            ps,
        ));
    };
    // SAFETY: the caller guarantees that the function pointer is valid and accepts the context.
    Ok(move |i: usize, angle: T| unsafe { cb(i, angle, context) })
}
export!("Writes the momentum thickness at the last station to out (1 value); x and u have `len` entries.", rm_aerobasic_thwaites_theta, rm_aerobasic_thwaites_theta_f32, (x: input, u: input, len: size, nu: real, out: output), |x, u, len, nu, out, ps| -> Outcome { let xs = view(x, len, "x", ps)?; let us = view(u, len, "u", ps)?; ret(aero::thwaites::thwaites_theta(xs, us, nu).map(|v| [v]), out, ps) });
export!("Writes the Thwaites pressure-gradient parameter to out (1 value).", rm_aerobasic_thwaites_lambda, rm_aerobasic_thwaites_lambda_f32, (theta: real, nu: real, dudx: real, out: output), |theta, nu, dudx, out, ps| ret(aero::thwaites::thwaites_lambda(theta, nu, dudx).map(|v| [v]), out, ps));
export!("Writes the Thwaites shear correlation l to out (1 value).", rm_aerobasic_thwaites_l_cb, rm_aerobasic_thwaites_l_cb_f32, (lambda: real, out: output), |lambda, out, ps| ret(aero::thwaites::thwaites_l_cb(lambda).map(|v| [v]), out, ps));
export!("Writes the shape factor H of the Thwaites method to out (1 value).", rm_aerobasic_thwaites_h_cb, rm_aerobasic_thwaites_h_cb_f32, (lambda: real, out: output), |lambda, out, ps| ret(aero::thwaites::thwaites_h_cb(lambda).map(|v| [v]), out, ps));
export!("Writes the displacement thickness ratio of the quartic profile to out (1 value).", rm_aerobasic_kp_delta_star_ratio, rm_aerobasic_kp_delta_star_ratio_f32, (lambda: real, out: output), |lambda, out, ps| ret(aero::thwaites::kp_delta_star_ratio(lambda).map(|v| [v]), out, ps));
export!("Writes the momentum thickness ratio of the quartic profile to out (1 value).", rm_aerobasic_kp_theta_ratio, rm_aerobasic_kp_theta_ratio_f32, (lambda: real, out: output), |lambda, out, ps| ret(aero::thwaites::kp_theta_ratio(lambda).map(|v| [v]), out, ps));
export!("Writes the wall shear parameter of the quartic profile to out (1 value).", rm_aerobasic_kp_wall_shear_parameter, rm_aerobasic_kp_wall_shear_parameter_f32, (lambda: real, out: output), |lambda, out, ps| ret(aero::thwaites::kp_wall_shear_parameter(lambda).map(|v| [v]), out, ps));
export!("Writes the Head entrainment shape parameter H1 to out (1 value).", rm_aerobasic_head_h1_cb, rm_aerobasic_head_h1_cb_f32, (h: real, out: output), |h, out, ps| ret(aero::thwaites::head_h1_cb(h).map(|v| [v]), out, ps));
export!("Writes the Head entrainment function F to out (1 value).", rm_aerobasic_head_entrainment_f_cb, rm_aerobasic_head_entrainment_f_cb_f32, (h1: real, out: output), |h1, out, ps| ret(aero::thwaites::head_entrainment_f_cb(h1).map(|v| [v]), out, ps));
export!("Writes the Ludwieg-Tillmann skin-friction coefficient to out (1 value).", rm_aerobasic_ludwieg_tillmann_cf, rm_aerobasic_ludwieg_tillmann_cf_f32, (h: real, re_theta: real, out: output), |h, re_theta, out, ps| ret(aero::thwaites::ludwieg_tillmann_cf(h, re_theta).map(|v| [v]), out, ps));
export!("Writes the vortex-lattice lift, induced drag and moment to out (3 values); spacing is 0 (equal) or 1 (cosine), `moment_ref` is x and z (2 values), `camber_slope` has `camber_slope_len` entries (0 for none); work has `work_len` entries.", rm_aerobasic_vlm_general, rm_aerobasic_vlm_general_f32, (aspect_ratio: real, taper: real, sweep: real, alpha: real, strips: size, rows: size, spacing: code, dihedral: real, camber_slope: input, camber_slope_len: size, moment_ref: input, work: buffer, work_len: size, out: output), |ar, taper, sweep, alpha, strips, rows, spacing, dihedral, camber, camber_len, mref, work, work_len, out, ps| -> Outcome { let spacing = match spacing { 0 => aero::vlm_general::Spacing::Equal, 1 => aero::vlm_general::Spacing::Cosine, _ => return Err(fault_of(&Error::InvalidInput { name: "spacing", reason: "must be 0 (equal) or 1 (cosine)" }, ps)) }; let c = view(camber, camber_len, "camber_slope", ps)?; let m = <[_; 2]>::try_from(view(mref, 2, "moment_ref", ps)?).map_err(|_| fault_of(&Error::InvalidInput { name: "moment_ref", reason: "must contain two values" }, ps))?; let w = view_mut(work, work_len, "work", ps)?; let o = aero::vlm_general::VlmOptions { spacing, dihedral, camber_slope: c, moment_ref: m }; ret(aero::vlm_general::vlm_general(ar, taper, sweep, alpha, strips, rows, &o, w), out, ps) });
export!("Writes lift, induced drag and rolling moment to out (3 values); alpha has `alpha_len` station angles; work has `work_len` entries.", rm_aerobasic_lifting_line_general, rm_aerobasic_lifting_line_general_f32, (aspect_ratio: real, taper: real, alpha: input, alpha_len: size, a0: real, work: buffer, work_len: size, out: output), |ar, taper, alpha, alpha_len, a0, work, work_len, out, ps| -> Outcome { let a = view(alpha, alpha_len, "alpha", ps)?; let w = view_mut(work, work_len, "work", ps)?; ret(aero::lifting_line_general::lifting_line_general(ar, taper, a, a0, w), out, ps) });
export!("Writes lift, induced drag and rolling moment to out (3 values); section is called as section(station, angle, context) and returns the section lift; work has `work_len` entries.", rm_aerobasic_lifting_line_nonlinear, rm_aerobasic_lifting_line_nonlinear_f32, (aspect_ratio: real, taper: real, alpha: input, alpha_len: size, section: callback, context: context, damping: real, tolerance: real, max_steps: count, work: buffer, work_len: size, out: output), |ar, taper, alpha, alpha_len, section, context, damping, tolerance, max_steps, work, work_len, out, ps| -> Outcome { let a = view(alpha, alpha_len, "alpha", ps)?; let w = view_mut(work, work_len, "work", ps)?; let f = section_fn(section, context, ps)?; ret(aero::lifting_line_general::lifting_line_nonlinear(ar, taper, a, f, [damping, tolerance], max_steps, w), out, ps) });
export!("Writes temperature K, pressure Pa, density kg/m^3 and speed of sound m/s at geopotential altitude h m to out (4 values).", rm_aerobasic_standard_atmosphere, rm_aerobasic_standard_atmosphere_f32, (h: real, out: output), |h, out, ps| ret(aero::atmosphere::standard_atmosphere(h), out, ps));
export!("Writes the geopotential altitude in m for geometric altitude z m and earth radius r0 m to out (1 value).", rm_aerobasic_geopotential_altitude, rm_aerobasic_geopotential_altitude_f32, (z: real, r0: real, out: output), |z, r0, out, ps| ret(aero::atmosphere::geopotential_altitude(z, r0).map(|v| [v]), out, ps));
export!("Writes the geometric altitude in m for geopotential altitude h m and earth radius r0 m to out (1 value).", rm_aerobasic_geometric_altitude, rm_aerobasic_geometric_altitude_f32, (h: real, r0: real, out: output), |h, r0, out, ps| ret(aero::atmosphere::geometric_altitude(h, r0).map(|v| [v]), out, ps));
export!("Writes the geopotential altitude in m of the standard pressure p Pa to out (1 value).", rm_aerobasic_pressure_altitude, rm_aerobasic_pressure_altitude_f32, (p: real, out: output), |p, out, ps| ret(aero::atmosphere::pressure_altitude(p).map(|v| [v]), out, ps));
export!("Writes the geopotential altitude in m of the standard density rho kg/m^3 to out (1 value).", rm_aerobasic_density_altitude, rm_aerobasic_density_altitude_f32, (rho: real, out: output), |rho, out, ps| ret(aero::atmosphere::density_altitude(rho).map(|v| [v]), out, ps));
export!("Writes the Prandtl-Glauert corrected value for an incompressible value and a Mach number to out (1 value).", rm_aerobasic_prandtl_glauert, rm_aerobasic_prandtl_glauert_f32, (value: real, mach: real, out: output), |value, mach, out, ps| ret(aero::atmosphere::prandtl_glauert(value, mach).map(|v| [v]), out, ps));
export!("Writes the result of `impact_pressure_gamma` (SI units) to out (1 value).", rm_aerobasic_impact_pressure_gamma, rm_aerobasic_impact_pressure_gamma_f32, (mach: real, static_pressure: real, gamma: real, out: output), |mach, static_pressure, gamma, out, ps| ret(aero::airspeed::impact_pressure_gamma(mach, static_pressure, gamma).map(|v| [v]), out, ps));
export!("Writes the result of `impact_pressure` (SI units) to out (1 value).", rm_aerobasic_impact_pressure, rm_aerobasic_impact_pressure_f32, (mach: real, static_pressure: real, out: output), |mach, static_pressure, out, ps| ret(aero::airspeed::impact_pressure(mach, static_pressure).map(|v| [v]), out, ps));
export!("Writes the result of `mach_from_impact_pressure_gamma` (SI units) to out (1 value).", rm_aerobasic_mach_from_impact_pressure_gamma, rm_aerobasic_mach_from_impact_pressure_gamma_f32, (qc: real, static_pressure: real, gamma: real, out: output), |qc, static_pressure, gamma, out, ps| ret(aero::airspeed::mach_from_impact_pressure_gamma(qc, static_pressure, gamma).map(|v| [v]), out, ps));
export!("Writes the result of `mach_from_impact_pressure` (SI units) to out (1 value).", rm_aerobasic_mach_from_impact_pressure, rm_aerobasic_mach_from_impact_pressure_f32, (qc: real, static_pressure: real, out: output), |qc, static_pressure, out, ps| ret(aero::airspeed::mach_from_impact_pressure(qc, static_pressure).map(|v| [v]), out, ps));
export!("Writes the result of `cas_from_mach` (SI units) to out (1 value).", rm_aerobasic_cas_from_mach, rm_aerobasic_cas_from_mach_f32, (mach: real, static_pressure: real, out: output), |mach, static_pressure, out, ps| ret(aero::airspeed::cas_from_mach(mach, static_pressure).map(|v| [v]), out, ps));
export!("Writes the result of `mach_from_cas` (SI units) to out (1 value).", rm_aerobasic_mach_from_cas, rm_aerobasic_mach_from_cas_f32, (cas: real, static_pressure: real, out: output), |cas, static_pressure, out, ps| ret(aero::airspeed::mach_from_cas(cas, static_pressure).map(|v| [v]), out, ps));
export!("Writes the result of `tas_from_mach` (SI units) to out (1 value).", rm_aerobasic_tas_from_mach, rm_aerobasic_tas_from_mach_f32, (mach: real, temperature: real, out: output), |mach, temperature, out, ps| ret(aero::airspeed::tas_from_mach(mach, temperature).map(|v| [v]), out, ps));
export!("Writes the result of `mach_from_tas` (SI units) to out (1 value).", rm_aerobasic_mach_from_tas, rm_aerobasic_mach_from_tas_f32, (tas: real, temperature: real, out: output), |tas, temperature, out, ps| ret(aero::airspeed::mach_from_tas(tas, temperature).map(|v| [v]), out, ps));
export!("Writes the result of `cas_from_tas` (SI units) to out (1 value).", rm_aerobasic_cas_from_tas, rm_aerobasic_cas_from_tas_f32, (tas: real, static_pressure: real, temperature: real, out: output), |tas, static_pressure, temperature, out, ps| ret(aero::airspeed::cas_from_tas(tas, static_pressure, temperature).map(|v| [v]), out, ps));
export!("Writes the result of `tas_from_cas` (SI units) to out (1 value).", rm_aerobasic_tas_from_cas, rm_aerobasic_tas_from_cas_f32, (cas: real, static_pressure: real, temperature: real, out: output), |cas, static_pressure, temperature, out, ps| ret(aero::airspeed::tas_from_cas(cas, static_pressure, temperature).map(|v| [v]), out, ps));
export!("Writes the result of `eas_from_mach` (SI units) to out (1 value).", rm_aerobasic_eas_from_mach, rm_aerobasic_eas_from_mach_f32, (mach: real, static_pressure: real, out: output), |mach, static_pressure, out, ps| ret(aero::airspeed::eas_from_mach(mach, static_pressure).map(|v| [v]), out, ps));
export!("Writes the result of `eas_from_tas` (SI units) to out (1 value).", rm_aerobasic_eas_from_tas, rm_aerobasic_eas_from_tas_f32, (tas: real, density: real, out: output), |tas, density, out, ps| ret(aero::airspeed::eas_from_tas(tas, density).map(|v| [v]), out, ps));
export!("Writes the result of `tas_from_eas` (SI units) to out (1 value).", rm_aerobasic_tas_from_eas, rm_aerobasic_tas_from_eas_f32, (eas: real, density: real, out: output), |eas, density, out, ps| ret(aero::airspeed::tas_from_eas(eas, density).map(|v| [v]), out, ps));
export!("Writes the result of `eas_from_cas` (SI units) to out (1 value).", rm_aerobasic_eas_from_cas, rm_aerobasic_eas_from_cas_f32, (cas: real, static_pressure: real, out: output), |cas, static_pressure, out, ps| ret(aero::airspeed::eas_from_cas(cas, static_pressure).map(|v| [v]), out, ps));
export!("Writes the result of `dynamic_pressure_gamma` (SI units) to out (1 value).", rm_aerobasic_dynamic_pressure_gamma, rm_aerobasic_dynamic_pressure_gamma_f32, (mach: real, static_pressure: real, gamma: real, out: output), |mach, static_pressure, gamma, out, ps| ret(aero::airspeed::dynamic_pressure_gamma(mach, static_pressure, gamma).map(|v| [v]), out, ps));
export!("Writes the result of `dynamic_pressure` (SI units) to out (1 value).", rm_aerobasic_dynamic_pressure, rm_aerobasic_dynamic_pressure_f32, (mach: real, static_pressure: real, out: output), |mach, static_pressure, out, ps| ret(aero::airspeed::dynamic_pressure(mach, static_pressure).map(|v| [v]), out, ps));
export!("Writes the result of `dynamic_pressure_from_tas` (SI units) to out (1 value).", rm_aerobasic_dynamic_pressure_from_tas, rm_aerobasic_dynamic_pressure_from_tas_f32, (tas: real, density: real, out: output), |tas, density, out, ps| ret(aero::airspeed::dynamic_pressure_from_tas(tas, density).map(|v| [v]), out, ps));
export!("Writes the result of `compressibility_ratio` (SI units) to out (1 value).", rm_aerobasic_compressibility_ratio, rm_aerobasic_compressibility_ratio_f32, (mach: real, out: output), |mach, out, ps| ret(aero::airspeed::compressibility_ratio(mach).map(|v| [v]), out, ps));
export!("Writes the result of `total_temperature` (SI units) to out (1 value).", rm_aerobasic_total_temperature, rm_aerobasic_total_temperature_f32, (static_temperature: real, mach: real, recovery_factor: real, out: output), |static_temperature, mach, recovery_factor, out, ps| ret(aero::airspeed::total_temperature(static_temperature, mach, recovery_factor).map(|v| [v]), out, ps));
export!("Writes the result of `static_temperature` (SI units) to out (1 value).", rm_aerobasic_static_temperature, rm_aerobasic_static_temperature_f32, (total_temperature: real, mach: real, recovery_factor: real, out: output), |total_temperature, mach, recovery_factor, out, ps| ret(aero::airspeed::static_temperature(total_temperature, mach, recovery_factor).map(|v| [v]), out, ps));
export!("Writes the result of `knots_to_ms` (SI units) to out (1 value).", rm_aerobasic_knots_to_ms, rm_aerobasic_knots_to_ms_f32, (knots: real, out: output), |knots, out, ps| ret(aero::airspeed::knots_to_ms(knots).map(|v| [v]), out, ps));
export!("Writes the result of `feet_to_m` (SI units) to out (1 value).", rm_aerobasic_feet_to_m, rm_aerobasic_feet_to_m_f32, (feet: real, out: output), |feet, out, ps| ret(aero::airspeed::feet_to_m(feet).map(|v| [v]), out, ps));
export!("Writes the result of `impact_pressure_at_altitude` (SI units) to out (1 value).", rm_aerobasic_impact_pressure_at_altitude, rm_aerobasic_impact_pressure_at_altitude_f32, (mach: real, altitude: real, out: output), |mach, altitude, out, ps| ret(aero::airspeed::impact_pressure_at_altitude(mach, altitude).map(|v| [v]), out, ps));
export!("Writes the result of `cas_from_mach_at_altitude` (SI units) to out (1 value).", rm_aerobasic_cas_from_mach_at_altitude, rm_aerobasic_cas_from_mach_at_altitude_f32, (mach: real, altitude: real, out: output), |mach, altitude, out, ps| ret(aero::airspeed::cas_from_mach_at_altitude(mach, altitude).map(|v| [v]), out, ps));
export!("Writes the result of `mach_from_cas_at_altitude` (SI units) to out (1 value).", rm_aerobasic_mach_from_cas_at_altitude, rm_aerobasic_mach_from_cas_at_altitude_f32, (cas: real, altitude: real, out: output), |cas, altitude, out, ps| ret(aero::airspeed::mach_from_cas_at_altitude(cas, altitude).map(|v| [v]), out, ps));
export!("Writes the result of `tas_from_mach_at_altitude` (SI units) to out (1 value).", rm_aerobasic_tas_from_mach_at_altitude, rm_aerobasic_tas_from_mach_at_altitude_f32, (mach: real, altitude: real, out: output), |mach, altitude, out, ps| ret(aero::airspeed::tas_from_mach_at_altitude(mach, altitude).map(|v| [v]), out, ps));
export!("Writes the result of `tas_from_cas_at_altitude` (SI units) to out (1 value).", rm_aerobasic_tas_from_cas_at_altitude, rm_aerobasic_tas_from_cas_at_altitude_f32, (cas: real, altitude: real, out: output), |cas, altitude, out, ps| ret(aero::airspeed::tas_from_cas_at_altitude(cas, altitude).map(|v| [v]), out, ps));
export!("Writes the result of `cas_from_tas_at_altitude` (SI units) to out (1 value).", rm_aerobasic_cas_from_tas_at_altitude, rm_aerobasic_cas_from_tas_at_altitude_f32, (tas: real, altitude: real, out: output), |tas, altitude, out, ps| ret(aero::airspeed::cas_from_tas_at_altitude(tas, altitude).map(|v| [v]), out, ps));
export!("Writes the result of `eas_from_cas_at_altitude` (SI units) to out (1 value).", rm_aerobasic_eas_from_cas_at_altitude, rm_aerobasic_eas_from_cas_at_altitude_f32, (cas: real, altitude: real, out: output), |cas, altitude, out, ps| ret(aero::airspeed::eas_from_cas_at_altitude(cas, altitude).map(|v| [v]), out, ps));
export!("Writes the result of `dynamic_pressure_at_altitude` (SI units) to out (1 value).", rm_aerobasic_dynamic_pressure_at_altitude, rm_aerobasic_dynamic_pressure_at_altitude_f32, (mach: real, altitude: real, out: output), |mach, altitude, out, ps| ret(aero::airspeed::dynamic_pressure_at_altitude(mach, altitude).map(|v| [v]), out, ps));
export!("Writes the result of `sutherland_viscosity` (SI units) to out (1 value).", rm_aerobasic_sutherland_viscosity, rm_aerobasic_sutherland_viscosity_f32, (t: real, mu_ref: real, t_ref: real, s: real, out: output), |t, mu_ref, t_ref, s, out, ps| ret(aero::viscosity::sutherland_viscosity(t, mu_ref, t_ref, s).map(|v| [v]), out, ps));
export!("Writes the result of `kinematic_viscosity` (SI units) to out (1 value).", rm_aerobasic_kinematic_viscosity, rm_aerobasic_kinematic_viscosity_f32, (mu: real, density: real, out: output), |mu, density, out, ps| ret(aero::viscosity::kinematic_viscosity(mu, density).map(|v| [v]), out, ps));
export!("Writes the result of `reynolds_number` (SI units) to out (1 value).", rm_aerobasic_reynolds_number, rm_aerobasic_reynolds_number_f32, (density: real, speed: real, length: real, mu: real, out: output), |density, speed, length, mu, out, ps| ret(aero::viscosity::reynolds_number(density, speed, length, mu).map(|v| [v]), out, ps));
export!("Writes the result of `reynolds_per_length` (SI units) to out (1 value).", rm_aerobasic_reynolds_per_length, rm_aerobasic_reynolds_per_length_f32, (mach: real, static_pressure: real, temperature: real, mu: real, out: output), |mach, static_pressure, temperature, mu, out, ps| ret(aero::viscosity::reynolds_per_length(mach, static_pressure, temperature, mu).map(|v| [v]), out, ps));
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
    fn cstr(s: &[c_char]) -> &CStr {
        // SAFETY: only complete zero-terminated detail fields are passed here.
        unsafe { CStr::from_ptr(s.as_ptr()) }
    }
    /// Given generated O/X rows, when C exports run, then bounds and component order hold.
    fn independent_routes<T: Float>(
        function: &str,
        mut call: impl FnMut(&str, &[T]) -> (i32, Vec<T>, RmAerobasicErrorDetail),
    ) {
        let text = if T::MANTISSA_DIGITS == 53 {
            include_str!("../../tests/fixtures/cases.tsv")
        } else {
            include_str!("../../tests/fixtures/cases_f32.tsv")
        };
        let mut checked = 0;
        let mut x_checked = 0;
        for line in text.lines().filter(|line| !line.starts_with('#')) {
            let f: Vec<_> = line.split('\t').collect();
            if f[0] != function || f[5] != "-" {
                continue;
            }
            let args: Vec<T> = f[3]
                .split(',')
                .map(|v| T::from_f64(v.parse().unwrap()))
                .collect();
            let (code, values, detail) = call(f[1], &args);
            assert_eq!(code, 0, "{line}");
            assert_eq!(detail, RmAerobasicErrorDetail::default(), "{line}");
            let index: usize = f[4].parse().unwrap();
            let y = values[index].to_f64();
            let [oracle, scale, k] = [f[6], f[7], f[8]].map(|v| v.parse::<f64>().unwrap());
            let bound = k * T::EPSILON.to_f64() * scale;
            assert!(
                y.is_finite() && (y - oracle).abs() <= bound,
                "route O: {line}: got {y}, bound {bound}"
            );
            if f[9] != "-" {
                let x: f64 = f[9].parse().unwrap();
                assert!(
                    (y - x).abs() <= bound + (x - oracle).abs(),
                    "route X: {line}: got {y}"
                );
                x_checked += 1;
            }
            checked += 1;
        }
        assert!(checked > 0, "missing O rows for {function}");
        // These generated functions have no X column; every available X row is checked above.
        let o_only = matches!(
            function,
            "thin_naca4_fourier" | "joukowski_lift" | "naca5_camber" | "naca5_surface"
        );
        assert_eq!(
            x_checked == 0,
            o_only,
            "unexpected X coverage for {function}"
        );
    }
    macro_rules! dense_routes {
        ($test:ident, $t:ty, $export:ident) => {
            #[test]
            fn $test() {
                independent_routes::<$t>("solve_dense", |_method, args| {
                    let n = (1..args.len()).find(|n| n * (n + 1) == args.len()).unwrap();
                    let mut matrix = args.to_vec();
                    let mut out = vec![99.0; n + 1];
                    let mut detail = dirty_detail();
                    // SAFETY: matrix, output and detail are sized, aligned and disjoint.
                    let code = unsafe {
                        $export(
                            matrix.as_mut_ptr(),
                            matrix.len(),
                            n,
                            out.as_mut_ptr(),
                            &raw mut detail,
                        )
                    };
                    assert_eq!(out[n].to_bits(), <$t>::from(99u8).to_bits());
                    out.truncate(n);
                    (code, out, detail)
                });
            }
        };
    }
    dense_routes!(dense_routes64, f64, rm_aerobasic_solve_dense);
    dense_routes!(dense_routes32, f32, rm_aerobasic_solve_dense_f32);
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
                let mut detail = dirty_detail();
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
                assert_eq!(cstr(&detail.field).to_bytes(), b"n");
                assert_eq!(cstr(&detail.reason).to_bytes(), b"must be at least 1");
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
                assert_eq!(cstr(&detail.field).to_bytes(), b"out");
                assert_eq!(cstr(&detail.reason).to_bytes(), b"the pointer is null");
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
    fn fixture<T: core::str::FromStr>(func: &str, bad: Option<&str>) -> (String, Vec<T>) {
        let want = bad.map_or_else(|| "-".to_string(), |n| format!("InvalidInput:{n}"));
        let text = include_str!("../../tests/fixtures/cases.tsv");
        let row = text.lines().map(|l| l.split('\t').collect::<Vec<_>>());
        let row = row
            .into_iter()
            .find(|f| f[0] == func && f[5] == want)
            .unwrap();
        (
            row[1].to_string(),
            row[3].split(',').map(|s| s.parse().ok().unwrap()).collect(),
        )
    }
    fn used<X>(_: X) {}
    fn te_of(m: &str) -> TrailingEdge {
        edge(i32::from(m.starts_with("closed"))).unwrap()
    }
    fn te_code(m: &str) -> i32 {
        i32::from(m.starts_with("closed"))
    }
    fn count(m: &str) -> usize {
        m.split(':').nth(1).and_then(|s| s.parse().ok()).unwrap()
    }
    fn unchanged_on_failure<T: Float>(code: i32, values: &[T]) -> i32 {
        if code != 0 {
            assert!(
                values.iter().all(|v| *v == T::from_f64(99.0)),
                "failure changed pressure output"
            );
        }
        code
    }
    fn output_len(function: &str, method: &str) -> usize {
        match function {
            "naca4_thickness" | "thin_naca4_fourier" | "joukowski_cp" => 1,
            "naca4_surface" | "naca5_surface" | "thin_naca4" => 4,
            "joukowski_lift" | "lifting_line" | "hess_smith" => 3,
            "naca4_nodes" => 2 * (count(method) + 1),
            _ => 2,
        }
    }
    macro_rules! case {
        ($name:ident, $t:ty, $e:ident, $func:literal, $bad:literal, $pos:literal, $outpos:literal,
         |$m:ident, $a:ident| $core:expr, |$f:ident, $o:ident, $d:ident, $w:ident, $c:ident| $call:expr) => {
            #[test]
            fn $name() {
                let run =
                    |$m: &str, $a: &[$t], $o: *mut $t, $d: *mut RmAerobasicErrorDetail| -> i32 {
                        let $f = $e;
                        let (mut wv, mut cv) =
                            (vec![<$t>::default(); 4096], vec![<$t>::from(99u8); 4096]);
                        let ($w, $c) = (wv.as_mut_ptr(), cv.as_mut_ptr());
                        used(($m, $w, $c));
                        // SAFETY: every pointer is valid for its stated length and the buffers are disjoint.
                        let code = unsafe { $call };
                        unchanged_on_failure(code, &cv)
                    };
                independent_routes::<$t>($func, |$m, $a| {
                    let $f = $e;
                    let mut wv = vec![<$t>::default(); 4096];
                    let mut cv = vec![<$t>::from(99u8); 4096];
                    let mut out = vec![<$t>::from(99u8); 4096];
                    let mut detail = dirty_detail();
                    let ($w, $c, $o, $d) = (
                        wv.as_mut_ptr(),
                        cv.as_mut_ptr(),
                        out.as_mut_ptr(),
                        &raw mut detail,
                    );
                    used(($m, $w, $c));
                    // SAFETY: generated cases fit all buffers, which are aligned and disjoint.
                    let code = unsafe { $call };
                    let len = output_len($func, $m);
                    assert!(
                        out[len..]
                            .iter()
                            .all(|v| v.to_bits() == <$t>::from(99u8).to_bits()),
                        "output overwrite: {}",
                        $func
                    );
                    out.truncate(len);
                    if $func == "hess_smith" {
                        let panels = ($a.len() - 1) / 2 - 1;
                        assert!(
                            cv[panels..]
                                .iter()
                                .all(|v| v.to_bits() == <$t>::from(99u8).to_bits())
                        );
                        out.extend_from_slice(&cv[..panels]);
                    }
                    (code, out, detail)
                });
                let core = |$m: &str, $a: &[$t]| -> Result<Vec<$t>, Error> {
                    used($m);
                    $core
                };
                let bits = |v: &[$t]| v.iter().map(|x| x.to_bits()).collect::<Vec<_>>();
                let (m, a) = fixture::<$t>($func, None);
                let want = core(&m, &a).unwrap();
                let mut out = vec![<$t>::from(99u8); 128];
                let mut detail = dirty_detail();
                assert_eq!(run(&m, &a, out.as_mut_ptr(), &raw mut detail), 0);
                assert_eq!(bits(out.get(..want.len()).unwrap()), bits(&want));
                assert_eq!(detail, RmAerobasicErrorDetail::default());
                let (bm, ba) = fixture::<$t>($func, Some($bad));
                let Err(Error::InvalidInput { name, reason }) = core(&bm, &ba) else {
                    panic!()
                };
                let mut out = vec![<$t>::from(99u8); 128];
                let code = run(&bm, &ba, out.as_mut_ptr(), &raw mut detail);
                assert_eq!(code, 1 + 256 * ($pos + 1));
                assert_detail(detail, code, name, reason, None);
                assert!(
                    out.iter()
                        .all(|v| v.to_bits() == <$t>::from(99u8).to_bits())
                );
                assert_eq!(run(&bm, &ba, out.as_mut_ptr(), ptr::null_mut()), code);
                assert_eq!(
                    run(&m, &a, ptr::null_mut(), &raw mut detail),
                    5 + 256 * ($outpos + 1)
                );
                assert_eq!(cstr(&detail.field).to_bytes(), b"out");
                assert_eq!(cstr(&detail.reason).to_bytes(), b"the pointer is null");
                assert_eq!(
                    run(&m, &a, ptr::null_mut(), ptr::null_mut()),
                    5 + 256 * ($outpos + 1)
                );
            }
        };
    }
    macro_rules! pair {
        ($n64:ident, $n32:ident, $e64:ident, $e32:ident, $($rest:tt)*) => {
            case!($n64, f64, $e64, $($rest)*);
            case!($n32, f32, $e32, $($rest)*);
        };
    }
    pair!(
        thickness64,
        thickness32,
        rm_aerobasic_naca4_thickness,
        rm_aerobasic_naca4_thickness_f32,
        "naca4_thickness",
        "t",
        0,
        3,
        |m, a| aero::naca4_thickness(a[0], a[1], te_of(m)).map(|v| vec![v]),
        |f, o, d, w, c| f(a[0], a[1], te_code(m), o, d)
    );
    pair!(
        camber64,
        camber32,
        rm_aerobasic_naca4_camber,
        rm_aerobasic_naca4_camber_f32,
        "naca4_camber",
        "x",
        2,
        3,
        |m, a| aero::naca4_camber(a[0], a[1], a[2]).map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], a[2], o, d)
    );
    pair!(
        surface64,
        surface32,
        rm_aerobasic_naca4_surface,
        rm_aerobasic_naca4_surface_f32,
        "naca4_surface",
        "x",
        3,
        5,
        |m, a| aero::naca4_surface(a[0], a[1], a[2], a[3], te_of(m)).map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], a[2], a[3], te_code(m), o, d)
    );
    pair!(
        max64,
        max32,
        rm_aerobasic_naca4_thickness_max,
        rm_aerobasic_naca4_thickness_max_f32,
        "naca4_thickness_max",
        "t",
        0,
        2,
        |m, a| aero::naca4_thickness_max(a[0], te_of(m)).map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], te_code(m), o, d)
    );
    pair!(
        jpoint64,
        jpoint32,
        rm_aerobasic_joukowski_point,
        rm_aerobasic_joukowski_point_f32,
        "joukowski_point",
        "theta",
        2,
        3,
        |m, a| aero::joukowski_point(a[0], a[1], a[2]).map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], a[2], o, d)
    );
    pair!(
        jlift64,
        jlift32,
        rm_aerobasic_joukowski_lift,
        rm_aerobasic_joukowski_lift_f32,
        "joukowski_lift",
        "alpha",
        2,
        3,
        |m, a| aero::joukowski_lift(a[0], a[1], a[2]).map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], a[2], o, d)
    );
    pair!(
        jcp64,
        jcp32,
        rm_aerobasic_joukowski_cp,
        rm_aerobasic_joukowski_cp_f32,
        "joukowski_cp",
        "theta",
        3,
        4,
        |m, a| aero::joukowski_cp(a[0], a[1], a[2], a[3]).map(|v| vec![v]),
        |f, o, d, w, c| f(a[0], a[1], a[2], a[3], o, d)
    );
    pair!(
        ll64,
        ll32,
        rm_aerobasic_lifting_line,
        rm_aerobasic_lifting_line_f32,
        "lifting_line",
        "aspect_ratio",
        0,
        8,
        |m, a| aero::lifting_line(
            a[0],
            a[1],
            a[2],
            a[3],
            a[4],
            count(m),
            &mut vec![Default::default(); 4096]
        )
        .map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], a[2], a[3], a[4], count(m), w, 4096, o, d)
    );
    pair!(
        ew64,
        ew32,
        rm_aerobasic_elliptic_wing,
        rm_aerobasic_elliptic_wing_f32,
        "elliptic_wing",
        "a0",
        1,
        3,
        |m, a| aero::elliptic_wing(a[0], a[1], a[2]).map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], a[2], o, d)
    );
    pair!(
        n5k64,
        n5k32,
        rm_aerobasic_naca5_constants,
        rm_aerobasic_naca5_constants_f32,
        "naca5_constants",
        "p",
        1,
        2,
        |m, a| aero::naca5_constants(a[0], a[1]).map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], o, d)
    );
    pair!(
        n5c64,
        n5c32,
        rm_aerobasic_naca5_camber,
        rm_aerobasic_naca5_camber_f32,
        "naca5_camber",
        "x",
        2,
        3,
        |m, a| aero::naca5_camber(a[0], a[1], a[2]).map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], a[2], o, d)
    );
    pair!(
        n5s64,
        n5s32,
        rm_aerobasic_naca5_surface,
        rm_aerobasic_naca5_surface_f32,
        "naca5_surface",
        "t",
        2,
        5,
        |m, a| aero::naca5_surface(a[0], a[1], a[2], a[3], te_of(m)).map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], a[2], a[3], te_code(m), o, d)
    );
    pair!(
        nodes64,
        nodes32,
        rm_aerobasic_naca4_nodes,
        rm_aerobasic_naca4_nodes_f32,
        "naca4_nodes",
        "t",
        2,
        4,
        |m, a| {
            let mut o = vec![[Default::default(); 2]; count(m) + 1];
            aero::naca4_nodes(a[0], a[1], a[2], te_of(m), &mut o).map(|()| o.concat())
        },
        |f, o, d, w, c| f(a[0], a[1], a[2], te_code(m), o, count(m) + 1, d)
    );
    pair!(
        hess64,
        hess32,
        rm_aerobasic_hess_smith,
        rm_aerobasic_hess_smith_f32,
        "hess_smith",
        "nodes",
        0,
        7,
        |m, a| {
            let n = a[1..]
                .chunks_exact(2)
                .map(|p| [p[0], p[1]])
                .collect::<Vec<_>>();
            aero::hess_smith(
                &n,
                a[0],
                &mut vec![Default::default(); 4096],
                &mut vec![Default::default(); n.len() - 1],
            )
            .map(|v| v.to_vec())
        },
        |f, o, d, w, c| f(
            a[1..].as_ptr(),
            (a.len() - 1) / 2,
            a[0],
            w,
            4096,
            c,
            (a.len() - 1) / 2 - 1,
            o,
            d
        )
    );
    pair!(
        thin64,
        thin32,
        rm_aerobasic_thin_naca4,
        rm_aerobasic_thin_naca4_f32,
        "thin_naca4",
        "alpha",
        2,
        3,
        |m, a| aero::thin_naca4(a[0], a[1], a[2]).map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], a[2], o, d)
    );
    pair!(
        four64,
        four32,
        rm_aerobasic_thin_naca4_fourier,
        rm_aerobasic_thin_naca4_fourier_f32,
        "thin_naca4_fourier",
        "n",
        2,
        3,
        |m, a| aero::thin_naca4_fourier(a[0], a[1], u32::try_from(count(m)).unwrap())
            .map(|v| vec![v]),
        |f, o, d, w, c| f(a[0], a[1], u32::try_from(count(m)).unwrap(), o, d)
    );
    pair!(
        vlm64,
        vlm32,
        rm_aerobasic_vlm,
        rm_aerobasic_vlm_f32,
        "vlm",
        "aspect_ratio",
        0,
        7,
        |m, a| aero::vlm(
            a[0],
            a[1],
            a[2],
            a[3],
            count(m),
            &mut vec![Default::default(); 4096]
        )
        .map(|v| v.to_vec()),
        |f, o, d, w, c| f(a[0], a[1], a[2], a[3], count(m), w, 4096, o, d)
    );
    /// Nonzero caller storage proves that a call replaces the complete detail.
    fn dirty_detail() -> RmAerobasicErrorDetail {
        RmAerobasicErrorDetail {
            code: -1,
            set: u32::MAX,
            expected: 99,
            found: 99,
            index: 99,
            expected_value: 99.0,
            found_value: 99.0,
            field: [1; 32],
            reason: [1; 128],
        }
    }
    /// Check complete details, including zeroed unused fields, against explicit ABI expectations.
    fn assert_detail(
        detail: RmAerobasicErrorDetail,
        code: i32,
        field: &str,
        reason: &str,
        steps: Option<u32>,
    ) {
        let mut expected = RmAerobasicErrorDetail {
            code,
            ..Default::default()
        };
        for (out, byte) in expected.field.iter_mut().zip(field.bytes()) {
            *out = c_char::from_ne_bytes([byte]);
        }
        for (out, byte) in expected.reason.iter_mut().zip(reason.bytes()) {
            *out = c_char::from_ne_bytes([byte]);
        }
        if let Some(steps) = steps {
            expected.set = RM_AEROBASIC_DETAIL_INDEX;
            expected.index = u64::from(steps);
        }
        assert_eq!(detail, expected);
    }
    macro_rules! error_witnesses {
        ($name:ident, $t:ty, $dense:ident, $ll:ident) => {
            /// Given core error witnesses, when C calls fail, then details map and outputs stay intact.
            #[test]
            fn $name() {
                let text = if <$t>::MANTISSA_DIGITS == 53 {
                    include_str!("../../tests/fixtures/cases.tsv")
                } else {
                    include_str!("../../tests/fixtures/cases_f32.tsv")
                };
                for row in text
                    .lines()
                    .map(|line| line.split('\t').collect::<Vec<_>>())
                    .filter(|f| f[0] == "solve_dense" && f[5] == "Singular")
                {
                    let a: Vec<$t> = row[3].split(',').map(|s| s.parse().unwrap()).collect();
                    let n = (1..a.len()).find(|n| n * (n + 1) == a.len()).unwrap();
                    assert_eq!(aero::solve_dense(&mut a.clone(), n), Err(Error::Singular));
                    let mut a = a;
                    let mut out = vec![99.0; n + 1];
                    let mut detail = dirty_detail();
                    // SAFETY: all buffers have sufficient lengths and are disjoint.
                    let code = unsafe {
                        $dense(
                            a.as_mut_ptr(),
                            a.len(),
                            n,
                            out.as_mut_ptr(),
                            &raw mut detail,
                        )
                    };
                    assert_eq!(code, RM_AEROBASIC_SINGULAR);
                    assert_detail(detail, code, "", "the linear system is singular", None);
                    assert!(
                        out.iter()
                            .all(|v| v.to_bits() == <$t>::from(99u8).to_bits())
                    );
                }
                let mut work = [0.0; 20];
                let mut out = [99.0; 3];
                assert_eq!(
                    aero::lifting_line(<$t>::from(6u8), 1.0, 0.0, 0.0, 6.0, 4, &mut work),
                    Err(Error::NotFinite)
                );
                let mut detail = dirty_detail();
                // SAFETY: the work, output and detail are sized, aligned and disjoint.
                let code = unsafe {
                    $ll(
                        6.0,
                        1.0,
                        0.0,
                        0.0,
                        6.0,
                        4,
                        work.as_mut_ptr(),
                        work.len(),
                        out.as_mut_ptr(),
                        &raw mut detail,
                    )
                };
                assert_eq!(code, RM_AEROBASIC_NOT_FINITE);
                assert_detail(
                    detail,
                    code,
                    "",
                    "the result is not finite in the type",
                    None,
                );
                assert_eq!(out.map(<$t>::to_bits), [<$t>::from(99u8).to_bits(); 3]);
            }
        };
    }
    error_witnesses!(
        error_witnesses64,
        f64,
        rm_aerobasic_solve_dense,
        rm_aerobasic_lifting_line
    );
    error_witnesses!(
        error_witnesses32,
        f32,
        rm_aerobasic_solve_dense_f32,
        rm_aerobasic_lifting_line_f32
    );

    /// Given a root-search failure, when finishing its fault, then steps survive the ABI mapping.
    #[test]
    fn nonconvergence_mapping() {
        // Public root searches have fixed valid brackets; no generated export witness exists.
        // Inject at the shared mapping boundary instead of claiming a reachable numerical failure.
        for steps in [0, 17, 2200, u32::MAX] {
            let error = Error::NotConverged { steps };
            let mut detail = dirty_detail();
            let result = run(&[], || Err(fault_of(&error, &[])));
            assert_eq!(error_code(&error, &[]), RM_AEROBASIC_NOT_CONVERGED);
            // SAFETY: detail is writable, aligned caller-owned storage.
            let code = unsafe { finish(result, &raw mut detail) };
            assert_eq!(code, RM_AEROBASIC_NOT_CONVERGED);
            assert_detail(
                detail,
                code,
                "",
                "the root search did not converge",
                Some(steps),
            );
            assert_eq!(
                // SAFETY: null detail storage is explicitly supported by finish.
                unsafe { finish(Err(fault_of(&error, &[])), ptr::null_mut()) },
                code
            );
        }
    }
    /// Given fixed exports, when queried with packed kinds, then names and version are static C strings.
    #[test]
    fn fixed_exports() {
        for (kind, name) in [
            (RM_AEROBASIC_OK, c"ok"),
            (RM_AEROBASIC_INVALID_INPUT, c"invalid_input"),
            (RM_AEROBASIC_NOT_FINITE, c"not_finite"),
            (RM_AEROBASIC_NOT_CONVERGED, c"not_converged"),
            (RM_AEROBASIC_SINGULAR, c"singular"),
            (RM_AEROBASIC_NULL_POINTER, c"null_pointer"),
            (RM_AEROBASIC_PANIC, c"panic"),
            (RM_AEROBASIC_UNKNOWN_ERROR, c"unknown"),
            (255, c"unknown"),
        ] {
            for code in [kind, kind + 256, kind + 256 * 19] {
                assert_eq!(rm_aerobasic_error_kind(code), kind);
                let ptr = rm_aerobasic_error_kind_name(code);
                // SAFETY: the fixed export returns a static zero-terminated string.
                assert_eq!(unsafe { CStr::from_ptr(ptr) }, name);
                assert_eq!(ptr, rm_aerobasic_error_kind_name(code));
            }
        }
        // SAFETY: version returns a static zero-terminated string.
        let version = unsafe { CStr::from_ptr(rm_aerobasic_version()) };
        assert_eq!(version.to_bytes(), env!("CARGO_PKG_VERSION").as_bytes());
        assert_eq!(rm_aerobasic_version(), rm_aerobasic_version());
    }
    #[test]
    fn detail_layout() {
        type D = RmAerobasicErrorDetail;
        assert_eq!(size_of::<D>(), 208);
        macro_rules! offsets {
            ($($field:ident: $offset:literal),*) => { $(assert_eq!(offset_of!(D, $field), $offset);)* };
        }
        offsets!(code: 0, set: 4, expected: 8, found: 16, index: 24, expected_value: 32, found_value: 40, field: 48, reason: 80);
    }
    /// Given a length exactly at the byte limit of `isize`, when `fits` checks it, then it is accepted;
    /// one more element is rejected with the invalid-input code of the named parameter.
    /// No slice is made here, so the boundary length needs no real buffer.
    fn fits_boundary<T>() {
        let bound = isize::MAX.unsigned_abs() / size_of::<T>();
        let ps: &[&[&str]] = &[&["nodes"], &["work"]];
        assert!(fits::<T>(bound, "work", ps).is_ok());
        assert!(fits::<T>(0, "work", ps).is_ok());
        let d = fits::<T>(bound + 1, "work", ps).unwrap_err().detail();
        assert_eq!(d.code, 2 * 256 + RM_AEROBASIC_INVALID_INPUT);
        assert_eq!(rm_aerobasic_error_kind(d.code), RM_AEROBASIC_INVALID_INPUT);
        assert_eq!(cstr(&d.field), c"work");
        assert_eq!(cstr(&d.reason), c"length overflows");
    }
    #[test]
    fn fits_accepts_the_exact_byte_limit() {
        fits_boundary::<f64>();
        fits_boundary::<f32>();
        fits_boundary::<[f64; 2]>();
        fits_boundary::<[f32; 2]>();
    }
}
