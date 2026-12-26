//! Optional C uncertainty ABI: measured types, notes and the `_propagate` exports.
use crate::{Fault, Outcome, positioned, put};
use core::ffi::c_char;
use ricemath_aero_basic::Float;
use ricemath_aero_basic::uncertain::{
    Field, Measured, Propagated, Unavailable, Uncertain, UncertainError, Warning,
};

/// A standard deviation is negative, infinite or not a number.
pub const RM_AERO_BASIC_BAD_STD_DEV: i32 = 8;
/// The correlation matrix is not symmetric, unit-diagonal and positive semidefinite.
pub const RM_AERO_BASIC_BAD_CORRELATION: i32 = 9;
/// No output has a standard deviation (a jump or a missing slope).
pub const RM_AERO_BASIC_UNAVAILABLE: i32 = 10;
/// Note kind: no note.
pub const RM_AERO_BASIC_NOTE_NONE: u32 = 0;
/// Note kind: an input lies within two standard deviations of a limit or a seam (bits 8 to 15: input, one-based).
pub const RM_AERO_BASIC_NOTE_NEAR_LIMIT: u32 = 1;
/// Note kind: the output has no standard deviation (bits 8 to 15: reason, bits 16 to 23: input).
pub const RM_AERO_BASIC_NOTE_UNAVAILABLE: u32 = 2;

/// A measured number (`rm_measured`).
#[repr(C)]
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct RmMeasured {
    /// Nominal value.
    pub value: f64,
    /// Standard deviation, zero for an exact input.
    pub std_dev: f64,
}
/// A measured number in single precision (`rm_measured_f32`).
#[repr(C)]
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct RmMeasuredF32 {
    /// Nominal value.
    pub value: f32,
    /// Standard deviation, zero for an exact input.
    pub std_dev: f32,
}
/// A measured result with a note (`rm_measured_out`, `rm_measured_out_f32`).
#[repr(C)]
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Out<T> {
    /// Nominal value, NaN when unavailable.
    pub value: T,
    /// Standard deviation, NaN when unavailable.
    pub std_dev: T,
    /// Encoded note.
    pub note: u32,
    /// Reserved, zero.
    pub reserved: u32,
}

fn reason_code(u: &Unavailable, names: &[&str]) -> u32 {
    let r = u.reason;
    let (code, input) = if r.starts_with("no finite slope") {
        let word = r
            .find("input ")
            .and_then(|i| r.get(i + 6..))
            .and_then(|rest| rest.split(' ').next());
        let at = names.iter().position(|n| Some(*n) == word);
        (1, at.map_or(0, |i| i + 1))
    } else if r.starts_with("jump at the seam") {
        (2, 0)
    } else if r.starts_with("no single slope") {
        (3, 0)
    } else if r.starts_with("jump in the output") {
        (4, 0)
    } else if r.starts_with("standard deviation is not finite") {
        (5, 0)
    } else {
        (0, 0)
    };
    RM_AERO_BASIC_NOTE_UNAVAILABLE | (code << 8) | (u32::try_from(input).unwrap_or(0) << 16)
}

fn warning_code(w: Option<Warning>, names: &[&str]) -> u32 {
    w.map_or(RM_AERO_BASIC_NOTE_NONE, |w| {
        let at = names
            .iter()
            .position(|n| *n == w.input)
            .map_or(0, |i| i + 1);
        RM_AERO_BASIC_NOTE_NEAR_LIMIT | (u32::try_from(at).unwrap_or(0) << 8)
    })
}

const NEAR: [&[u8]; 5] = [
    b"an input is within 2 standard deviations of a limit or a seam\0",
    b"input 1 is within 2 standard deviations of a limit or a seam\0",
    b"input 2 is within 2 standard deviations of a limit or a seam\0",
    b"input 3 is within 2 standard deviations of a limit or a seam\0",
    b"input 4 is within 2 standard deviations of a limit or a seam\0",
];
const NOTHING: &[u8] = b"no note\0";
const UNKNOWN: &[u8] = b"unknown note\0";
const GONE: [&[u8]; 6] = [
    b"no standard deviation is available\0",
    b"no standard deviation: no finite slope for an input\0",
    b"no standard deviation: jump at a seam\0",
    b"no standard deviation: no single slope near the trailing edge\0",
    b"no standard deviation: jump in the output\0",
    b"no standard deviation: it is not finite\0",
];

/// Static zero-terminated text for a note; never null, never freed.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aero_basic_note_text(note: u32) -> *const c_char {
    let kind = note & 0xff;
    let arg = usize::try_from((note >> 8) & 0xff).unwrap_or(usize::MAX);
    let text = match kind {
        0 => NOTHING,
        1 => NEAR.get(arg).copied().unwrap_or(UNKNOWN),
        2 => GONE.get(arg).copied().unwrap_or(UNKNOWN),
        _ => UNKNOWN,
    };
    text.as_ptr().cast()
}

fn fault_of(e: UncertainError, ps: &[&[&str]], pos: (usize, usize)) -> Fault {
    match e {
        UncertainError::BadStdDev { input } => Fault {
            code: positioned(RM_AERO_BASIC_BAD_STD_DEV, Some(pos.0)),
            field: if input.is_empty() { "std_devs" } else { input },
            reason: ("the standard deviation is negative or not finite", None),
        },
        UncertainError::BadCorrelation { reason } => Fault {
            code: positioned(RM_AERO_BASIC_BAD_CORRELATION, Some(pos.1)),
            field: "corr",
            reason: (reason, None),
        },
        UncertainError::Unavailable(u) => Fault {
            code: RM_AERO_BASIC_UNAVAILABLE,
            field: "",
            reason: (u.reason, None),
        },
        UncertainError::Plain(e) => crate::fault_of(&e, ps),
        _ => Fault {
            code: crate::RM_AEROBASIC_UNKNOWN_ERROR,
            field: "",
            reason: ("unknown error", None),
        },
    }
}

/// Raw pointers of one propagate call (the export checks the required ones for null).
#[derive(Debug)]
pub(super) struct Args<T> {
    values: *const T,
    std_devs: *const T,
    corr: *const T,
    out: *mut Out<T>,
    out_grad: *mut T,
}
impl<T> Args<T> {
    /// Collects the pointers.
    pub(super) fn new(
        values: *const T,
        std_devs: *const T,
        corr: *const T,
        out: *mut Out<T>,
        out_grad: *mut T,
    ) -> Self {
        Self {
            values,
            std_devs,
            corr,
            out,
            out_grad,
        }
    }
}

const NO_PARTIAL: UncertainError = UncertainError::Unavailable(Unavailable {
    reason: "no output",
});

/// Propagates, validates everything, then writes the outputs.
pub(super) fn prop<T: Float, const N: usize, const K: usize>(
    a: &Args<T>,
    names: &[&'static str; N],
    ps: &[&[&str]],
    pos: (usize, usize),
    full: impl FnOnce(
        &[T; N],
        &[T; N],
        Option<&[[T; N]; N]>,
    ) -> Result<[Propagated<T, N>; K], UncertainError>,
    part: impl FnOnce(&[T; N], &[T; N]) -> Result<[Field<T>; K], UncertainError>,
) -> Outcome {
    // SAFETY: the export checked null; the caller guarantees N readable values.
    let v = unsafe { &*a.values.cast::<[T; N]>() };
    // SAFETY: the export checked null; the caller guarantees N readable deviations.
    let s = unsafe { &*a.std_devs.cast::<[T; N]>() };
    let c = if a.corr.is_null() {
        None
    } else {
        // SAFETY: the caller guarantees an N by N row-major matrix when corr is not null.
        Some(unsafe { &*a.corr.cast::<[[T; N]; N]>() })
    };
    let mut rows = [[T::ZERO; N]; K];
    let blank = Out {
        value: T::ZERO,
        std_dev: T::ZERO,
        note: 0,
        reserved: 0,
    };
    let mut outs = [blank; K];
    match full(v, s, c) {
        Ok(r) => {
            for ((o, g), p) in outs.iter_mut().zip(rows.iter_mut()).zip(&r) {
                o.value = p.output.value;
                o.std_dev = p.output.std_dev;
                o.note = warning_code(p.output.warning, names);
                *g = p.gradient;
            }
        }
        Err(UncertainError::Unavailable(u)) if c.is_none() => {
            let fields =
                part(v, s).map_err(|_| fault_of(UncertainError::Unavailable(u), ps, pos))?;
            let nan = T::from_f64(f64::NAN);
            for ((o, g), f) in outs.iter_mut().zip(rows.iter_mut()).zip(&fields) {
                *g = [nan; N];
                match f {
                    Ok(x) => {
                        o.value = x.value;
                        o.std_dev = x.std_dev;
                        o.note = warning_code(x.warning, names);
                    }
                    Err(u) => {
                        o.value = nan;
                        o.std_dev = nan;
                        o.note = reason_code(u, names);
                    }
                }
            }
        }
        Err(e) => return Err(fault_of(e, ps, pos)),
    }
    for (k, o) in outs.iter().enumerate() {
        // SAFETY: the caller guarantees K writable outputs.
        let dest = unsafe { a.out.add(k) };
        // SAFETY: the destination is writable and aligned, disjoint from the inputs.
        unsafe { put(dest, *o) };
    }
    if !a.out_grad.is_null() {
        for (k, row) in rows.iter().enumerate() {
            for (j, g) in row.iter().enumerate() {
                // SAFETY: the caller guarantees K by N writable gradient entries.
                let dest = unsafe { a.out_grad.add(k * N + j) };
                // SAFETY: the destination is writable and aligned, disjoint from the inputs.
                unsafe { put(dest, *g) };
            }
        }
    }
    Ok(())
}

/// One-output form of [`prop`].
pub(super) fn prop1<T: Float, const N: usize>(
    a: &Args<T>,
    names: &[&'static str; N],
    ps: &[&[&str]],
    pos: (usize, usize),
    full: impl FnOnce(
        &[T; N],
        &[T; N],
        Option<&[[T; N]; N]>,
    ) -> Result<Propagated<T, N>, UncertainError>,
) -> Outcome {
    prop::<T, N, 1>(
        a,
        names,
        ps,
        pos,
        |v, s, c| full(v, s, c).map(|p| [p]),
        |_, _| Err(NO_PARTIAL),
    )
}

/// One-output measured-only form calling a Rust `*_u` function directly.
pub(super) fn u1<T: Float, const N: usize>(
    a: &Args<T>,
    names: &[&'static str; N],
    ps: &[&[&str]],
    pos: (usize, usize),
    call: impl FnOnce(&[T; N], &[T; N]) -> Result<Uncertain<T>, UncertainError>,
) -> Outcome {
    // SAFETY: the export checked null; the caller guarantees N readable values.
    let v = unsafe { &*a.values.cast::<[T; N]>() };
    // SAFETY: the export checked null; the caller guarantees N readable deviations.
    let s = unsafe { &*a.std_devs.cast::<[T; N]>() };
    let u = call(v, s).map_err(|e| fault_of(e, ps, pos))?;
    let out = Out {
        value: u.value,
        std_dev: u.std_dev,
        note: warning_code(u.warning, names),
        reserved: 0,
    };
    // SAFETY: the export checked null; the caller guarantees one writable output.
    unsafe { put(a.out, out) };
    Ok(())
}

/// Builds the measured pair of input `i` (the propagate call validated the inputs).
pub(super) fn m<T: Float>(v: &[T], s: &[T], i: usize) -> Result<Measured<T>, UncertainError> {
    match (v.get(i), s.get(i)) {
        (Some(v), Some(s)) => Ok(Measured::new(*v, *s)?),
        _ => Err(NO_PARTIAL),
    }
}

macro_rules! pexport {
    ($doc:literal, $f:ident, $f32:ident, ($($lead:ident: $lt:ty),*), $names:expr, ($($tail:ident: $tt:ty),*), $body:expr) => {
        pexport!(@one $doc, $f, f64, ($($lead: $lt),*), $names, ($($tail: $tt),*), $body);
        pexport!(@one $doc, $f32, f32, ($($lead: $lt),*), $names, ($($tail: $tt),*), $body);
    };
    (@one $doc:literal, $f:ident, $t:ty, ($($lead:ident: $lt:ty),*), $names:expr, ($($tail:ident: $tt:ty),*), $body:expr) => {
        #[doc = $doc]
        /// # Safety
        /// `values`, `std_devs` and `out` are required; `corr` (row-major, N by N) and `out_grad`
        /// (row-major, outputs by N) may be null; the detail pointer is writable or null.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $f(
            $($lead: $lt,)*
            values: *const $t,
            std_devs: *const $t,
            corr: *const $t,
            $($tail: $tt,)*
            out: *mut Out<$t>,
            out_grad: *mut $t,
            detail: *mut RmAerobasicErrorDetail,
        ) -> i32 {
            let ps: &[&[&str]] = &[
                $(&[stringify!($lead)][..],)*
                &$names[..],
                &["std_devs"][..],
                &["corr"][..],
                $(&[stringify!($tail)][..],)*
                &["out"][..],
                &["out_grad"][..],
            ];
            let leads = <[&str]>::len(&[$(stringify!($lead)),*]);
            let pos = (leads + 1, leads + 2);
            let a = Args::new(values, std_devs, corr, out, out_grad);
            let result = run(
                &[
                    $((false, stringify!($lead)),)*
                    (values.is_null(), "values"),
                    (std_devs.is_null(), "std_devs"),
                    (false, "corr"),
                    $((false, stringify!($tail)),)*
                    (out.is_null(), "out"),
                    (false, "out_grad"),
                ],
                || $body($($lead,)* &a, &$names, ps, pos, $($tail),*),
            );
            // SAFETY: the caller guarantees writable detail storage or null.
            unsafe { finish(result, detail) }
        }
    };
}

/// Checks the standard deviations of a measured call; `first` is the position of input 0.
pub(super) fn check_sds<T: Float>(sds: &[T], first: usize) -> Outcome {
    for (i, s) in sds.iter().enumerate() {
        if !(s.is_finite() && *s >= T::ZERO) {
            return Err(Fault {
                code: positioned(RM_AERO_BASIC_BAD_STD_DEV, Some(first + i)),
                field: "std_dev",
                reason: ("the std_dev is negative or not finite", None),
            });
        }
    }
    Ok(())
}

macro_rules! uexport {
    ($doc:literal, $f:ident, $f32:ident, ($($lead:ident: $lt:ty),*), [$($n:ident),*], ($($tail:ident: $tt:ty),*), $body:expr) => {
        uexport!(@one $doc, $f, f64, RmMeasured, ($($lead: $lt),*), [$($n),*], ($($tail: $tt),*), $body);
        uexport!(@one $doc, $f32, f32, RmMeasuredF32, ($($lead: $lt),*), [$($n),*], ($($tail: $tt),*), $body);
    };
    (@one $doc:literal, $f:ident, $t:ty, $mt:ty, ($($lead:ident: $lt:ty),*), [$($n:ident),*], ($($tail:ident: $tt:ty),*), $body:expr) => {
        #[doc = $doc]
        /// # Safety
        /// `out` is required and has room for every output; the detail pointer is writable or null.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $f(
            $($lead: $lt,)*
            $($n: $mt,)*
            $($tail: $tt,)*
            out: *mut Out<$t>,
            detail: *mut RmAerobasicErrorDetail,
        ) -> i32 {
            let ps: &[&[&str]] = &[
                $(&[stringify!($lead)][..],)*
                $(&[stringify!($n)][..],)*
                $(&[stringify!($tail)][..],)*
                &["out"][..],
            ];
            let leads = <[&str]>::len(&[$(stringify!($lead)),*]);
            let names = [$(stringify!($n)),*];
            let values = [$($n.value),*];
            let sds = [$($n.std_dev),*];
            let args = Args::new(
                values.as_ptr(),
                sds.as_ptr(),
                core::ptr::null(),
                out,
                core::ptr::null_mut(),
            );
            let result = run(
                &[
                    $((false, stringify!($lead)),)*
                    $((false, stringify!($n)),)*
                    $((false, stringify!($tail)),)*
                    (out.is_null(), "out"),
                ],
                || {
                    check_sds(&sds, leads)?;
                    $body($($lead,)* &args, &names, ps, (0, 0), $($tail),*)
                },
            );
            // SAFETY: the caller guarantees writable detail storage or null.
            unsafe { finish(result, detail) }
        }
    };
}

mod airspeed;
pub mod exports;
pub mod measured;
