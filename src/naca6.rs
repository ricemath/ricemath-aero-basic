//! NACA 6-series mean line with the loading extent `a` (`a = 0.8` is the "a = 0.8" line).
//!
//! ```text
//! pub fn naca6_mean_line<T: Float>(a: T, design_cl: T, x: T) -> Result<[T; 2], Error> // [yc, slope]
//! pub fn naca6_mean_line_g_h<T: Float>(a: T) -> Result<[T; 2], Error>                 // [g, h]
//! ```
//!
//! Method (NASA TM 4741, "6-series" equations, `read: direct`). With `A = a`, `x` in chord units:
//!
//! ```text
//! yc = cl_i / (2 pi (A+1)) { 1/(1-A) [ (A-x)^2 ln|A-x| / 2 - (1-x)^2 ln(1-x) / 2
//!                                      + (1-x)^2 / 4 - (A-x)^2 / 4 ] - x ln x + g - h x }
//! g  = -1/(1-A) [ A^2 (ln(A)/2 - 1/4) + 1/4 ],   h = 1/(1-A) [ (1-A)^2 ln(1-A)/2 - (1-A)^2/4 ] + g
//! ```
//!
//! The slope is the exact derivative of this expression. Valid for `a` in `[0, 1]` (the constants `g`, `h` need `a < 1`); at
//! `a = 1` the mean line uses the limit `yc = -(cl/(4 pi)) [(1-x) ln(1-x) + x ln x]`.
//! The thickness forms of the families 63 to 66 are in `naca6_thickness` (re-exported here):
//! one list of 32 numbers for each family, see that module and `AGENTS.md`.

use crate::error::{Error, check_finite, check_positive, finite, invalid};
use crate::float::Float;

/// `t ln t` with the limit 0 at `t = 0`.
fn t_ln_t<T: Float>(t: T) -> T {
    if t == T::ZERO { T::ZERO } else { t * t.ln() }
}

/// `t^2 ln|t|` with the limit 0 at `t = 0`.
fn t2_ln_abs<T: Float>(t: T) -> T {
    if t == T::ZERO {
        T::ZERO
    } else {
        t * t * t.abs().ln()
    }
}

fn check_a<T: Float>(a: T) -> Result<(), Error> {
    check_finite("a", a)?;
    if a < T::ZERO || a >= T::ONE {
        return Err(invalid("a", "must be in [0, 1)"));
    }
    Ok(())
}

fn check_a_mean<T: Float>(a: T) -> Result<(), Error> {
    check_finite("a", a)?;
    if a < T::ZERO || a > T::ONE {
        return Err(invalid("a", "must be in [0, 1]"));
    }
    Ok(())
}

fn g_h_of<T: Float>(a: T) -> [T; 2] {
    let quarter = T::from_f64(0.25);
    let oma = T::ONE - a;
    let ln_a = if a == T::ZERO { T::ZERO } else { a.ln() };
    let g = -(a * a * (T::HALF * ln_a - quarter) + quarter) / oma;
    let h = (T::HALF * oma * oma * oma.ln() - quarter * oma * oma) / oma + g;
    [g, h]
}

mod uncertain_forms;
pub use crate::naca6_thickness::{
    Naca6Family, naca6_leading_edge_radius, naca6_surface, naca6_thickness, naca6_thickness_max,
};
pub use uncertain_forms::{
    Naca6GhU, Naca6MeanLineU, naca6_mean_line_g_h_propagate, naca6_mean_line_g_h_u,
    naca6_mean_line_propagate, naca6_mean_line_u,
};

/// The constants `[g, h]` of the 6-series mean line for the loading extent `a`.
///
/// # Usage
///
/// `a` is dimensionless, in `[0, 1)`.
///
/// # Errors
///
/// `InvalidInput` `"a"` when `a` is not finite or not in `[0, 1)`.
///
/// # Examples
///
/// ```
/// let [g, h] = ricemath_aero_basic::naca6::naca6_mean_line_g_h(0.8_f64).unwrap();
/// assert!(g.is_finite() && h.is_finite());
/// ```
///
/// # See also
///
/// - [`naca6_mean_line`] — the mean line.
///
/// # References
///
/// Method: `docs/methods/naca6.md#naca6_mean_line_g_h`.
///
/// Complete. Ladson and others (1996), p. 8, the 6-series equation with g and h; read: direct; Abbott and others (1945), listed as the origin of the mean lines; equations taken from TM 4741; read: none.
pub fn naca6_mean_line_g_h<T: Float>(a: T) -> Result<[T; 2], Error> {
    check_a(a)?;
    let [g, h] = g_h_of(a);
    Ok([finite(g)?, finite(h)?])
}

/// Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the
/// place `a` on the chord.
///
/// The 6-series mean line `[yc, slope]` at `x` for the loading extent `a` and the design lift
/// coefficient `design_cl`.
///
/// # Usage
///
/// `a` in `[0, 1]`, `design_cl` in `(0, 2]` (dimensionless), `x` in `(0, 1]` (chord units).
/// `yc` is in chord units; `slope` is `dyc/dx`. At `x = 0` the slope is infinite, so `x = 0` is outside the range and the
/// function returns `InvalidInput`.
///
/// # Errors
///
/// `InvalidInput` `"a"`, `"design_cl"`, `"x"`, checked in the order of the arguments;
/// `NotFinite` when the result is not finite.
///
/// # Examples
///
/// ```
/// let [yc, slope] = ricemath_aero_basic::naca6::naca6_mean_line(0.8_f64, 0.4, 0.5).unwrap();
/// assert!(yc > 0.0 && slope.abs() < 0.2);
/// ```
///
/// # How it fits
///
/// `naca6_mean_line_g_h` gives the two constants `g` and `h`. For the NACA 4-digit and 5-digit
/// lines see [`naca4_camber`](crate::naca4_camber) and [`naca5_camber`](crate::naca5_camber).
///
/// # See also
///
/// - [`naca6_mean_line_g_h`] — the constants.
///
/// # References
///
/// Method: `docs/methods/naca6.md#naca6_mean_line`.
///
/// Complete. Ladson and others (1996), p. 8, the 6-series equation with g and h; read: direct; Abbott and others (1945), listed as the origin of the mean lines; equations taken from TM 4741; read: none.
pub fn naca6_mean_line<T: Float>(a: T, design_cl: T, x: T) -> Result<[T; 2], Error> {
    check_a_mean(a)?;
    check_finite("design_cl", design_cl)?;
    check_positive("design_cl", design_cl)?;
    if design_cl > T::TWO {
        return Err(invalid("design_cl", "must be in (0, 2]"));
    }
    check_positive("x", x)?;
    if x > T::ONE {
        return Err(invalid("x", "must be in (0, 1]"));
    }
    if a == T::ONE {
        // Limit a -> 1 (derived): yc = -(cl / 4 pi) [(1-x) ln(1-x) + x ln x].
        let pi = T::from_f64(core::f64::consts::PI);
        let k = design_cl / (T::from_f64(4.0) * pi);
        let omx = T::ONE - x;
        let yc = -k * (t_ln_t(omx) + t_ln_t(x));
        let lo = if omx == T::ZERO { T::ZERO } else { omx.ln() };
        let slope = k * (lo - x.ln());
        return Ok([finite(yc)?, finite(slope)?]);
    }
    let quarter = T::from_f64(0.25);
    let [g, h] = g_h_of(a);
    let oma = T::ONE - a;
    let omx = T::ONE - x;
    let ax = a - x;
    let pi = T::from_f64(core::f64::consts::PI);
    let scale = design_cl / (T::TWO * pi * (a + T::ONE));
    let bracket = (T::HALF * t2_ln_abs(ax) - T::HALF * t2_ln_abs(omx) + quarter * omx * omx
        - quarter * ax * ax)
        / oma;
    let yc = scale * (bracket - t_ln_t(x) + g - h * x);
    let aln = if ax == T::ZERO {
        T::ZERO
    } else {
        ax * ax.abs().ln()
    };
    let oln = if omx == T::ZERO {
        T::ZERO
    } else {
        omx * omx.ln()
    };
    let slope = scale * ((oln - aln) / oma - x.ln() - T::ONE - h);
    Ok([finite(yc)?, finite(slope)?])
}

#[rustfmt::skip]
#[path = "generated/naca6.rs"]
mod forms;
pub use forms::*;
