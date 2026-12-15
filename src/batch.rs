//! Slice APIs with independent scalar results and at most 64 lanes of stack storage.
mod kernel;

use crate::{Error, Float, TrailingEdge, elliptic_wing, naca4_camber, naca4_thickness};
use core::fmt;

/// An input length differs from the output length. No output has been written.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct BatchError {
    /// The input argument that has the wrong length (checked in argument order).
    pub name: &'static str,
    /// The output length required for every input.
    pub expected: usize,
    /// The length of the named input.
    pub actual: usize,
}

impl fmt::Display for BatchError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        let Self {
            name,
            expected,
            actual,
        } = self;
        write!(f, "{name} length: expected {expected}, got {actual}")
    }
}

impl core::error::Error for BatchError {}

fn length(name: &'static str, actual: usize, expected: usize) -> Result<(), BatchError> {
    (actual == expected).then_some(()).ok_or(BatchError {
        name,
        expected,
        actual,
    })
}

/// Returns the active batch kernel name.
/// # Usage
/// Use this to identify the implementation used by the batch APIs.
/// # Examples
/// ```
/// assert!(matches!(ricemath_aero_basic::batch_kernel(), "scalar" | "avx2"));
/// ```
/// # See also
/// [`naca4_thickness_batch`], [`naca4_camber_batch`], [`elliptic_wing_batch`].
#[must_use]
#[cfg(not(all(feature = "simd", any(target_arch = "x86_64", target_arch = "aarch64"))))]
pub const fn batch_kernel() -> &'static str {
    "scalar"
}

/// Returns the active batch kernel name: "avx2" or "scalar".
/// # Usage
/// Use this to identify the implementation used by the batch APIs.
/// # Examples
/// ```
/// assert!(matches!(ricemath_aero_basic::batch_kernel(), "scalar" | "avx2"));
/// ```
/// # See also
/// [`naca4_thickness_batch`], [`naca4_camber_batch`], [`elliptic_wing_batch`].
#[must_use]
#[cfg(all(feature = "simd", target_arch = "x86_64"))]
pub fn batch_kernel() -> &'static str {
    if crate::simd::x86_64::active() {
        "avx2"
    } else {
        "scalar"
    }
}

/// Returns the active batch kernel name: always "neon" on ARM64 with the feature `simd`.
/// # Usage
/// Use this to identify the implementation used by the batch APIs.
/// # Examples
/// ```
/// assert!(matches!(ricemath_aero_basic::batch_kernel(), "scalar" | "neon"));
/// ```
/// # See also
/// [`naca4_thickness_batch`], [`naca4_camber_batch`], [`elliptic_wing_batch`].
#[must_use]
#[cfg(all(feature = "simd", target_arch = "aarch64"))]
pub const fn batch_kernel() -> &'static str {
    "neon"
}

/// Test hook: `true` forces the scalar kernel, `false` restores the processor check.
#[cfg(all(feature = "simd", target_arch = "x86_64"))]
pub use crate::simd::x86_64::force_scalar_kernel;

/// Evaluates [`naca4_thickness`] independently for each lane.
/// # Usage
/// Equal slice lengths, including zero. The trailing edge is shared.
/// Each lane has the scalar bits or error.
/// # Errors
/// Returns [`BatchError`] before writing if `t` or `x` has the wrong length.
/// Scalar input errors are stored in the corresponding output lane; other lanes run.
/// # Examples
/// ```
/// use ricemath_aero_basic::{naca4_thickness_batch, TrailingEdge, Error};
/// let mut out = [Err(Error::Singular); 2];
/// naca4_thickness_batch(&[0.12_f64; 2], &[0.3, 0.5], TrailingEdge::Open, &mut out).unwrap();
/// ```
/// # See also
/// [`naca4_thickness`], [`batch_kernel`].
pub fn naca4_thickness_batch<T: Float>(
    t: &[T],
    x: &[T],
    te: TrailingEdge,
    out: &mut [Result<T, Error>],
) -> Result<(), BatchError> {
    length("t", t.len(), out.len())?;
    length("x", x.len(), out.len())?;
    #[cfg(all(feature = "simd", target_arch = "x86_64"))]
    if crate::simd::x86_64::naca4_thickness_batch(t, x, te, out) {
        return Ok(());
    }
    #[cfg(all(feature = "simd", target_arch = "aarch64"))]
    if crate::simd::aarch64::naca4_thickness_batch(t, x, te, out) {
        return Ok(());
    }
    kernel::run(t.iter().zip(x), out, |(&t, &x)| naca4_thickness(t, x, te));
    Ok(())
}

/// Evaluates [`naca4_camber`] independently for each lane.
/// # Usage
/// Equal slice lengths, including zero. Each lane has the scalar bits or error.
/// # Errors
/// Returns [`BatchError`] before writing if `m`, `p` or `x` has the wrong length.
/// Scalar input errors are stored in the corresponding output lane; other lanes run.
/// # Examples
/// ```
/// use ricemath_aero_basic::{naca4_camber_batch, Error};
/// let mut out = [Err(Error::Singular)];
/// naca4_camber_batch(&[0.02_f32], &[0.4], &[0.3], &mut out).unwrap();
/// ```
/// # See also
/// [`naca4_camber`], [`batch_kernel`].
pub fn naca4_camber_batch<T: Float>(
    m: &[T],
    p: &[T],
    x: &[T],
    out: &mut [Result<[T; 2], Error>],
) -> Result<(), BatchError> {
    length("m", m.len(), out.len())?;
    length("p", p.len(), out.len())?;
    length("x", x.len(), out.len())?;
    #[cfg(all(feature = "simd", target_arch = "x86_64"))]
    if crate::simd::x86_64::naca4_camber_batch(m, p, x, out) {
        return Ok(());
    }
    #[cfg(all(feature = "simd", target_arch = "aarch64"))]
    if crate::simd::aarch64::naca4_camber_batch(m, p, x, out) {
        return Ok(());
    }
    kernel::run(m.iter().zip(p).zip(x), out, |((&m, &p), &x)| {
        naca4_camber(m, p, x)
    });
    Ok(())
}

/// Evaluates [`elliptic_wing`] independently for each lane.
/// # Usage
/// Equal slice lengths, including zero. Each lane has the scalar bits or error.
/// # Errors
/// Returns [`BatchError`] before writing if any input has the wrong length.
/// Inputs are checked in argument order. Scalar errors stay in their output lane.
/// # Examples
/// ```
/// use ricemath_aero_basic::{elliptic_wing_batch, Error};
/// let mut out = [Err(Error::Singular)];
/// elliptic_wing_batch(&[8.0_f64], &[6.0], &[0.1], &mut out).unwrap();
/// ```
/// # See also
/// [`elliptic_wing`], [`batch_kernel`].
pub fn elliptic_wing_batch<T: Float>(
    aspect_ratio: &[T],
    a0: &[T],
    alpha: &[T],
    out: &mut [Result<[T; 2], Error>],
) -> Result<(), BatchError> {
    length("aspect_ratio", aspect_ratio.len(), out.len())?;
    length("a0", a0.len(), out.len())?;
    length("alpha", alpha.len(), out.len())?;
    #[cfg(all(feature = "simd", target_arch = "x86_64"))]
    if crate::simd::x86_64::elliptic_wing_batch(aspect_ratio, a0, alpha, out) {
        return Ok(());
    }
    #[cfg(all(feature = "simd", target_arch = "aarch64"))]
    if crate::simd::aarch64::elliptic_wing_batch(aspect_ratio, a0, alpha, out) {
        return Ok(());
    }
    kernel::run(
        aspect_ratio.iter().zip(a0).zip(alpha),
        out,
        |((&ar, &a0), &alpha)| elliptic_wing(ar, a0, alpha),
    );
    Ok(())
}
