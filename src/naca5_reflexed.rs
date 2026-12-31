//! NACA 5-digit reflexed mean lines (designations 221, 231, 241, 251).
//!
//! ```text
//! pub fn naca5_reflex_constants<T: Float>(designation: u16) -> Result<[T; 3], Error>   // [m, k1, k2/k1]
//! pub fn naca5_reflex_camber<T: Float>(designation: u16, design_cl: T, x: T) -> Result<[T; 2], Error>
//! pub fn naca5_reflex_surface<T: Float>(designation: u16, design_cl: T, t: T, x: T, te: TrailingEdge)
//!     -> Result<[T; 4], Error>
//! ```
//!
//! Method (NACA Report 537, the reflexed mean line equations and Table I; `read: direct`; the
//! same constants are printed in NASA TM 4741, "3-digit reflex"). With the junction point `m`,
//! the ratio `K = k2/k1 = (3 (m - p)^2 - m^3) / (1 - m)^3` and the camber position `p`:
//!
//! ```text
//! yc = (k1/6) [ (x-m)^3   - K (1-m)^3 x - m^3 x + m^3 ]   for x < m
//! yc = (k1/6) [ K (x-m)^3 - K (1-m)^3 x - m^3 x + m^3 ]   for x >= m
//! ```
//!
//! `m` and `k1` for the ideal lift coefficient 0.3 are the printed constants of Table I; `k1`
//! scales linearly with the design lift coefficient (TM 4741, "3-digit"). Only the four printed
//! designations work; other designations return an error.

use crate::error::{Error, check_finite, check_in, check_positive, finite, invalid};
use crate::float::Float;
use crate::naca4::TrailingEdge;

/// Ideal lift coefficient of the printed constants (Report 537, Table I).
const CL_TABLE: f64 = 0.3;

/// `(p, m, k1)` of a designation (Report 537, Table I; `read: direct`).
fn table(designation: u16) -> Result<(f64, f64, f64), Error> {
    match designation {
        221 => Ok((0.10, 0.1300, 51.99)),
        231 => Ok((0.15, 0.2170, 15.793)),
        241 => Ok((0.20, 318.0 / 1000.0, 6.520)),
        251 => Ok((0.25, 0.4410, 3.191)),
        _ => Err(invalid("designation", "must be one of 221, 231, 241, 251")),
    }
}

/// `[m, k1, K]` for `k1` at the ideal lift coefficient 0.3.
fn constants_of<T: Float>(designation: u16) -> Result<[T; 3], Error> {
    let (p, m, k1) = table(designation)?;
    let ratio = (3.0 * (m - p) * (m - p) - m * m * m) / ((1.0 - m) * (1.0 - m) * (1.0 - m));
    Ok([T::from_f64(m), T::from_f64(k1), T::from_f64(ratio)])
}

/// The junction point `m`, the scale `k1` (ideal lift coefficient 0.3) and the ratio
/// `k2/k1` of a reflexed 5-digit mean line, as `[m, k1, k2/k1]`.
///
/// # Usage
///
/// `designation` is 221, 231, 241 or 251 (maximum camber at 0.10c, 0.15c, 0.20c, 0.25c; the last
/// two digits are the mean-line designation). `k1` is for the design lift coefficient 0.3.
///
/// # Errors
///
/// `InvalidInput` `"designation"` when it is not one of the four values.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca5_reflexed::naca5_reflex_constants;
/// let [m, k1, ratio] = naca5_reflex_constants::<f64>(221).unwrap();
/// assert!((m - 0.13).abs() < 1e-12 && (k1 - 51.99).abs() < 1e-12 && ratio < 1e-3);
/// ```
///
/// # See also
///
/// - [`naca5_reflex_camber`] — the mean line.
///
/// # References
///
/// Method: `docs/methods/naca5_reflexed.md#naca5_reflex_constants`.
///
/// Complete. Jacobs and others (1935), p. 522, the reflexed mean line equations, the ratio k2/k1 and Table I (m, k1); read: direct; Ladson and others (1996), p. 8, the 3-digit reflex equations and the table of m, r, k1, k2/k1; read: direct.
pub fn naca5_reflex_constants<T: Float>(designation: u16) -> Result<[T; 3], Error> {
    constants_of(designation)
}

/// `[yc, slope]`; the inputs are already checked.
fn mean_line<T: Float>(m: T, k1: T, ratio: T, x: T) -> [T; 2] {
    let six = T::from_f64(6.0);
    let three = T::from_f64(3.0);
    let a = x - m;
    let om = T::ONE - m;
    let common = ratio * om * om * om + m * m * m;
    let (cube, sq) = if x < m {
        (a * a * a, a * a)
    } else {
        (ratio * a * a * a, ratio * a * a)
    };
    let yc = k1 / six * (cube - common * x + m * m * m);
    let slope = k1 / six * (three * sq - common);
    [yc, slope]
}

/// Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or
/// 251) at one place on the chord.
///
/// The mean line `[yc, slope]` of a reflexed 5-digit section at the chordwise position `x`.
///
/// # Usage
///
/// `designation` as in [`naca5_reflex_constants`]; `design_cl` in `(0, 2]` (dimensionless);
/// `x` in `[0, 1]` (chord units). `yc` is in chord units, `slope` is `dyc/dx`.
///
/// # Errors
///
/// `InvalidInput` `"designation"`, `"design_cl"` (not finite or not in `(0, 2]`), `"x"` (not
/// finite or not in `[0, 1]`), checked in that order. `NotFinite` for a non-finite result.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca5_reflexed::naca5_reflex_camber;
/// let [yc, slope] = naca5_reflex_camber(221, 0.3_f64, 0.5).unwrap();
/// assert!(yc.abs() < 0.02 && slope < 0.0);
/// ```
///
/// # How it fits
///
/// [`naca5_camber`](crate::naca5_camber) is the standard (not reflexed) line. The same module has
/// `naca5_reflex_constants` and `naca5_reflex_surface`. Put the thickness on with
/// [`naca4_thickness`](crate::naca4_thickness).
///
/// # See also
///
/// - [`naca5_reflex_surface`] — surface points.
/// - [`crate::naca5_camber`] — the standard 5-digit mean line.
///
/// # References
///
/// Method: `docs/methods/naca5_reflexed.md#naca5_reflex_camber`.
///
/// Complete. Jacobs and others (1935), p. 522, the reflexed mean line equations, the ratio k2/k1 and Table I (m, k1); read: direct; Ladson and others (1996), p. 8, the 3-digit reflex equations and the table of m, r, k1, k2/k1; read: direct.
pub fn naca5_reflex_camber<T: Float>(
    designation: u16,
    design_cl: T,
    x: T,
) -> Result<[T; 2], Error> {
    let [m, k1, ratio] = constants_of::<T>(designation)?;
    check_finite("design_cl", design_cl)?;
    check_positive("design_cl", design_cl)?;
    if design_cl > T::TWO {
        return Err(invalid("design_cl", "must be in (0, 2]"));
    }
    check_in("x", x, T::ZERO, T::ONE)?;
    let scale = design_cl / T::from_f64(CL_TABLE);
    let [yc, slope] = mean_line(m, k1 * scale, ratio, x);
    Ok([finite(yc)?, finite(slope)?])
}

/// The surface points `[xu, yu, xl, yl]` of a reflexed 5-digit section: the NACA 4-digit
/// half thickness is laid off normal to the reflexed mean line.
///
/// # Usage
///
/// Arguments as in [`naca5_reflex_camber`], plus thickness/chord `t` in `(0, 1]` and the
/// trailing edge `te`. Coordinates are in chord units.
///
/// # Errors
///
/// As [`naca5_reflex_camber`], then `"t"` when `t` is not finite or not in `(0, 1]`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::TrailingEdge;
/// use ricemath_aero_basic::naca5_reflexed::naca5_reflex_surface;
/// let [_, yu, _, yl] = naca5_reflex_surface(221, 0.3_f64, 0.12, 0.3, TrailingEdge::Open).unwrap();
/// assert!(yu > 0.0 && yl < 0.0);
/// ```
///
/// # See also
///
/// - [`naca5_reflex_camber`] — mean line only.
///
/// # References
///
/// Method: `docs/methods/naca5_reflexed.md#naca5_reflex_surface`.
///
/// Not complete: depends on `naca4_thickness`, which is not complete.
pub fn naca5_reflex_surface<T: Float>(
    designation: u16,
    design_cl: T,
    t: T,
    x: T,
    te: TrailingEdge,
) -> Result<[T; 4], Error> {
    let [yc, slope] = naca5_reflex_camber(designation, design_cl, x)?;
    let yt = crate::naca4_thickness(t, x, te)?;
    let [xu, yu, xl, yl] = crate::naca4::surface_from(yt, yc, slope, x);
    Ok([finite(xu)?, finite(yu)?, finite(xl)?, finite(yl)?])
}

mod uncertain_forms;
pub use uncertain_forms::{
    Naca5ReflexCamberU, Naca5ReflexSurfaceU, naca5_reflex_camber_propagate, naca5_reflex_camber_u,
    naca5_reflex_surface_propagate, naca5_reflex_surface_u,
};

#[rustfmt::skip]
#[path = "generated/naca5_reflexed.rs"]
mod forms;
pub use forms::*;
