//! The NACA 5-digit standard (not reflexed) mean line: its constants `m` and `k1` from the
//! design lift coefficient and the position of the largest camber, the mean line and its
//! slope, and the surface points with the NACA 4-digit thickness.
//!
//! Status: implemented by row `NACA5-MEAN-LINE` (`tests/naca5.rs`, `spec/naca5.yaml`).
//!
//! Signatures (kept exactly; the spec file holds the formula, the input rules, the citations
//! and the routes):
//!
//! ```text
//! pub fn naca5_constants<T: Float>(design_cl: T, p: T) -> Result<[T; 2], Error>   // [m, k1]
//! pub fn naca5_camber<T: Float>(design_cl: T, p: T, x: T) -> Result<[T; 2], Error> // [yc, slope]
//! pub fn naca5_surface<T: Float>(design_cl: T, p: T, t: T, x: T, te: TrailingEdge)
//!     -> Result<[T; 4], Error>                                                    // [xu, yu, xl, yl]
//! ```
//!
//! The airfoil `NACA LPQXX` (Q = 0) has `design_cl = 0.15 L` and `p = 0.05 P`. The mean line
//! is `yc = (k1 / 6) (x^3 - 3 m x^2 + m^2 (3 - m) x)` for `x < m` and
//! `yc = (k1 m^3 / 6) (1 - x)` for `x >= m`. The crate computes `m` and `k1` from their
//! defining conditions, not from a printed table: `m` is the root of `m (1 - sqrt(m / 3)) = p`
//! (the slope is 0 at `x = p`), and `k1` gives the ideal lift coefficient `design_cl` of thin
//! airfoil theory, `k1 = design_cl / (2 I_1)` with `I_1 = int_0^pi s(th) cos(th) dth` of the
//! mean line with `k1 = 1`. Operation order (the fixtures were measured with it):
//!
//! ```text
//! m = crate::solve::bisect(|mm| mm * (1 - sqrt(mm / 3)) - p, p, 4 / 3)       (3 = from_f64(3.0))
//! s1 = 2 * sqrt(m * (1 - m)); cm = 1 - (m + m); tm = atan2(s1, cm)
//! s2 = tm * 0.5 + s1 * cm * 0.5; s3 = s1 - s1 * s1 * s1 / 3
//! i1 = (((0.75 - 3 * m) + m * m * (3 - m)) * s1 + (3 * m - 1.5) * s2 + 0.75 * s3) / 6
//!      + m * m * m * s1 / 6
//! k1 = design_cl / (i1 + i1)
//! camber, x < m:  c = k1 / 6; d = m * m * (3 - m);
//!                 yc = c * (x * (x * (x - 3 * m) + d)); slope = c * ((3 * x) * (x - (m + m)) + d)
//! camber, x >= m: e = k1 * m * m * m / 6; yc = e * (1 - x); slope = -e
//! surface: crate::naca4::surface_from(naca4 thickness yt, yc, slope, x)
//! ```
//!
//! The computed constants differ from the rounded values of the printed NACA table in their
//! last printed digits (for `p = 0.15`: `m = 0.20268`, `k1 = 15.920`). Inputs, in this order:
//! `design_cl` finite in `(0, 2]` (`InvalidInput` `"design_cl"`); `p` finite in `[0.05, 0.4]`
//! (`"p"`; below 0.05 the closed form of `I_1` loses digits); `t` as `naca4_thickness`
//! (`"t"`, in `(0, 1]`); `x` in `[0, 1]` (`"x"`).
//!
//! Fixture rows: `naca5_constants` (`args` = `design_cl,p`, `index` 0 and 1), `naca5_camber`
//! (`args` = `design_cl,p,x`), `naca5_surface` (`args` = `design_cl,p,t,x`, `method` =
//! `open` or `closed`; read it with `Case::trailing_edge`).
//!
//! Use the crate-internal helpers `crate::error::{invalid, check_finite, check_positive,
//! check_in, finite}` for the input checks and the result check, and `crate::solve::bisect`
//! for a root search. The thickness: `crate::naca4_thickness` (public). No slice indexing in
//! `src/` (the lint `indexing_slicing` is an error).

use crate::error::{Error, check_finite, check_in, check_positive, finite, invalid};
use crate::float::Float;
use crate::naca4::TrailingEdge;
use crate::solve::bisect;

/// Checks `design_cl` finite and in `(0, 2]`.
fn check_design_cl<T: Float>(design_cl: T) -> Result<(), Error> {
    check_finite("design_cl", design_cl)?;
    check_positive("design_cl", design_cl)?;
    if design_cl > T::TWO {
        return Err(invalid("design_cl", "must be in (0, 2]"));
    }
    Ok(())
}

/// Checks `p` finite and in `[0.05, 0.4]`.
fn check_p<T: Float>(p: T) -> Result<(), Error> {
    check_in("p", p, T::from_f64(0.05), T::from_f64(0.4))
}

/// `m` on `[p, 4/3]` from `m (1 - sqrt(m / 3)) = p`.
fn mean_m<T: Float>(p: T) -> Result<T, Error> {
    let three = T::from_f64(3.0);
    bisect(
        |mm| mm * (T::ONE - (mm / three).sqrt()) - p,
        p,
        T::from_f64(4.0) / three,
    )
}

/// Closed form of `I_1` for the mean line with `k1 = 1` (module-doc order).
fn lift_i1<T: Float>(m: T) -> T {
    let three = T::from_f64(3.0);
    let six = T::from_f64(6.0);
    let q75 = T::from_f64(0.75);
    let s1 = T::TWO * (m * (T::ONE - m)).sqrt();
    let cm = T::ONE - (m + m);
    let tm = s1.atan2(cm);
    let s2 = tm * T::HALF + s1 * cm * T::HALF;
    let s3 = s1 - s1 * s1 * s1 / three;
    (((q75 - three * m) + m * m * (three - m)) * s1
        + (three * m - T::from_f64(1.5)) * s2
        + q75 * s3)
        / six
        + m * m * m * s1 / six
}

/// `[m, k1]` with `k1 = design_cl / (2 I_1)`. The inputs are already checked.
fn constants_of<T: Float>(design_cl: T, p: T) -> Result<[T; 2], Error> {
    let m = mean_m(p)?;
    let i1 = lift_i1(m);
    Ok([m, design_cl / (i1 + i1)])
}

/// `[yc, slope]` of the two branches. The inputs are already checked.
fn mean_line<T: Float>(m: T, k1: T, x: T) -> [T; 2] {
    let three = T::from_f64(3.0);
    let six = T::from_f64(6.0);
    if x < m {
        let c = k1 / six;
        let d = m * m * (three - m);
        [
            c * (x * (x * (x - three * m) + d)),
            c * ((three * x) * (x - (m + m)) + d),
        ]
    } else {
        let e = k1 * m * m * m / six;
        [e * (T::ONE - x), -e]
    }
}

/// The constants `[m, k1]` of the NACA 5-digit standard mean line.
///
/// `design_cl` is the ideal lift coefficient of thin-airfoil theory and `p` is the chord
/// position of the largest camber. `m` is the root of `m (1 - sqrt(m / 3)) = p` (the slope
/// is 0 at `x = p`), and `k1 = design_cl / (2 I_1)` with
/// `I_1 = int_0^pi (dyc/dx) cos(theta) d theta` of the mean line for `k1 = 1`.
///
/// # Errors
///
/// `InvalidInput` `"design_cl"` when `design_cl` is not finite or not in `(0, 2]`; `"p"`
/// when `p` is not finite or not in `[0.05, 0.4]`. `NotFinite` when a result is not finite.
/// `NotConverged` cannot happen for a valid `p` (the bracket is `[p, 4/3]`).
///
/// # Example
///
/// ```
/// use ricemath_aero_basic::naca5::naca5_constants;
/// let [m, k1] = naca5_constants(0.3_f64, 0.15).unwrap();
/// assert!((m - 0.202_682).abs() < 1e-6);
/// assert!((k1 - 15.919_65).abs() < 1e-4);
/// ```
pub fn naca5_constants<T: Float>(design_cl: T, p: T) -> Result<[T; 2], Error> {
    check_design_cl(design_cl)?;
    check_p(p)?;
    let [m, k1] = constants_of(design_cl, p)?;
    Ok([finite(m)?, finite(k1)?])
}

/// The mean line `[yc, dyc/dx]` of the NACA 5-digit standard section at `x` (chord units).
///
/// For `x < m`, `yc = (k1 / 6) (x^3 - 3 m x^2 + m^2 (3 - m) x)` and the slope is the
/// derivative of that polynomial. For `x >= m`, `yc = (k1 m^3 / 6) (1 - x)` and the slope
/// is `-k1 m^3 / 6`. `m` and `k1` are [`naca5_constants`].
///
/// # Errors
///
/// `InvalidInput` `"design_cl"` and `"p"` as in [`naca5_constants`]; `"x"` when `x` is not
/// finite or not in `[0, 1]`. Checked in the order of the arguments. `NotFinite` when a
/// result is not finite. `NotConverged` cannot happen for a valid `p`.
///
/// # Example
///
/// ```
/// use ricemath_aero_basic::naca5::naca5_camber;
/// let [yc, slope] = naca5_camber(0.3_f64, 0.15, 0.15).unwrap();
/// assert!(yc > 0.01 && yc < 0.03 && slope.abs() < 1e-12);
/// ```
pub fn naca5_camber<T: Float>(design_cl: T, p: T, x: T) -> Result<[T; 2], Error> {
    check_design_cl(design_cl)?;
    check_p(p)?;
    check_in("x", x, T::ZERO, T::ONE)?;
    let [m, k1] = constants_of(design_cl, p)?;
    let [yc, slope] = mean_line(m, k1, x);
    Ok([finite(yc)?, finite(slope)?])
}

/// The surface points `[xu, yu, xl, yl]` of the NACA 5-digit section at the mean-line
/// position `x`: the NACA 4-digit half thickness is laid off normal to the 5-digit mean line.
///
/// `t` is the thickness as a fraction of the chord and `te` the trailing edge, as in
/// [`crate::naca4_thickness`]. With `h = hypot(1, slope)`, `yt` the half thickness and
/// `[yc, slope]` the mean line:
///
/// ```text
/// xu = x - yt slope / h,  yu = yc + yt / h
/// xl = x + yt slope / h,  yl = yc - yt / h
/// ```
///
/// # Errors
///
/// `InvalidInput` `"design_cl"` and `"p"` as in [`naca5_constants`]; `"t"` when `t` is not
/// finite or not in `(0, 1]`; `"x"` when `x` is not finite or not in `[0, 1]`. Checked in
/// the order of the arguments. `NotFinite` when a result is not finite. `NotConverged`
/// cannot happen for a valid `p`.
///
/// # Example
///
/// ```
/// use ricemath_aero_basic::TrailingEdge;
/// use ricemath_aero_basic::naca5::naca5_surface;
/// let [_, yu, _, yl] = naca5_surface(0.3_f64, 0.15, 0.12, 0.3, TrailingEdge::Open).unwrap();
/// assert!(yu > 0.04 && yl < 0.0 && yu > yl);
/// ```
pub fn naca5_surface<T: Float>(
    design_cl: T,
    p: T,
    t: T,
    x: T,
    te: TrailingEdge,
) -> Result<[T; 4], Error> {
    check_design_cl(design_cl)?;
    check_p(p)?;
    let yt = crate::naca4_thickness(t, x, te)?;
    let [m, k1] = constants_of(design_cl, p)?;
    let [yc, slope] = mean_line(m, k1, x);
    let [xu, yu, xl, yl] = crate::naca4::surface_from(yt, yc, slope, x);
    Ok([finite(xu)?, finite(yu)?, finite(xl)?, finite(yl)?])
}
