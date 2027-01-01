//! NACA 4-digit airfoil geometry: the half thickness, the mean line and its slope, the upper
//! and lower surface points, and the point of largest thickness.
//!
//! Design point D7 (`PLAN.md`). All lengths are in units of the chord (`x` from 0 at the
//! leading edge to 1 at the trailing edge). The airfoil `NACA MPXX` has the largest camber
//! `m = M / 100` at `p = P / 10` and the thickness `t = XX / 100`:
//!
//! ```text
//! yt = 5 t (0.2969 sqrt(x) - 0.1260 x - 0.3516 x^2 + 0.2843 x^3 + a4 x^4)
//!      a4 = -0.1015 (open trailing edge) or -0.1036 (closed trailing edge)
//! yc = m / p^2 (2 p x - x^2),              dyc/dx = 2 m / p^2 (p - x)          for x < p
//! yc = m / (1 - p)^2 (1 - 2 p + 2 p x - x^2), dyc/dx = 2 m / (1 - p)^2 (p - x) for x >= p
//! xu = x - yt sin(theta), yu = yc + yt cos(theta)
//! xl = x + yt sin(theta), yl = yc - yt cos(theta),   theta = atan(dyc/dx)
//! ```
//!
//! Operation order (the fixtures were measured with it):
//!
//! ```text
//! thickness: poly = a1 + x * (a2 + x * (a3 + x * a4)); y = a0 * sqrt(x) + x * poly;
//!            (5 * t) * y
//! camber, x < p:  c = m / (p * p); yc = c * (x * ((p + p) - x)); slope = (c + c) * (p - x)
//! camber, x >= p: q = 1 - p; c = m / (q * q); yc = c * ((1 - x) * (q + (x - p)));
//!                 slope = (c + c) * (p - x)
//! surface:   h = hypot(1, slope); a = yt * slope / h; b = yt / h;
//!            [x - a, yc + b, x + a, yc - b]
//! largest thickness: bisection (crate::solve::bisect) on [0.1, 0.5] of
//!            g(x) = -(0.14845 + sqrt(x) * (-0.1260 + x * (-0.7032 + x * (0.8529 + x * d4))))
//!            (the slope of yt times sqrt(x) / (5 t), negated; d4 = 4 a4), then yt at the root
//! ```

use crate::error::{Error, check_in, check_positive, finite, invalid};
use crate::float::Float;
use crate::solve::bisect;

/// The form of the trailing edge of the NACA 4-digit thickness distribution.
///
/// Provenance: the two `x^4` coefficients are the section-family definitions (NACA public
/// domain reports). No text of those reports was read for this crate (`read: none` in
/// `PROVENANCE.md`), so no locator is given.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4_thickness};
/// let open = naca4_thickness(0.12_f64, 1.0, TrailingEdge::Open).unwrap();
/// let closed = naca4_thickness(0.12_f64, 1.0, TrailingEdge::Closed).unwrap();
/// assert!(open > 0.0 && closed.abs() < 1e-16);
/// ```
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum TrailingEdge {
    /// The original definition: the last coefficient is -0.1015, so the half thickness at
    /// `x = 1` is `0.0105 t`.
    Open,
    /// The closed form: the last coefficient is -0.1036, so the half thickness at `x = 1` is 0.
    Closed,
}

impl TrailingEdge {
    /// The coefficient of `x^4` of the thickness polynomial.
    pub(crate) fn a4<T: Float>(self) -> T {
        match self {
            Self::Open => T::from_f64(-0.1015),
            Self::Closed => T::from_f64(-0.1036),
        }
    }

    /// Four times [`Self::a4`].
    fn d4<T: Float>(self) -> T {
        match self {
            Self::Open => T::from_f64(-0.406),
            Self::Closed => T::from_f64(-0.4144),
        }
    }
}

/// Checks `t` in `(0, 1]`.
fn check_t<T: Float>(t: T) -> Result<(), Error> {
    check_positive("t", t)?;
    if t > T::ONE {
        return Err(invalid("t", "must be at most 1"));
    }
    Ok(())
}

/// Checks `m` in `[0, 0.5]` and `p` in `[0, 1)`, with `p > 0` when `m > 0`.
pub(crate) fn check_mp<T: Float>(m: T, p: T) -> Result<(), Error> {
    check_in("m", m, T::ZERO, T::HALF)?;
    check_in("p", p, T::ZERO, T::ONE)?;
    if p >= T::ONE || (m > T::ZERO && p <= T::ZERO) {
        return Err(invalid("p", "must be in (0, 1) when m > 0, and below 1"));
    }
    Ok(())
}

/// The half thickness without input checks.
fn thickness<T: Float>(t: T, x: T, te: TrailingEdge) -> T {
    // Published decimal coefficients: evaluate in f64 and round once to the caller type.
    let (t, x) = (t.to_f64(), x.to_f64());
    let a4 = te.a4::<f64>();
    let y = 5.0 * t * (0.2969 * x.sqrt() + x * (-0.1260 + x * (-0.3516 + x * (0.2843 + x * a4))));
    T::from_f64(y)
}

/// The mean line and its slope without input checks.
fn camber<T: Float>(m: T, p: T, x: T) -> [T; 2] {
    if m <= T::ZERO {
        return [T::ZERO, T::ZERO];
    }
    if x < p {
        let c = m / (p * p);
        [c * (x * ((p + p) - x)), (c + c) * (p - x)]
    } else {
        let q = T::ONE - p;
        let c = m / (q * q);
        [c * ((T::ONE - x) * (q + (x - p))), (c + c) * (p - x)]
    }
}

/// The surface points `[xu, yu, xl, yl]` from the half thickness, the mean line and its
/// slope at `x` (crate-internal; the NACA 5-digit row uses it).
pub(crate) fn surface_from<T: Float>(yt: T, yc: T, slope: T, x: T) -> [T; 4] {
    let h = T::ONE.hypot(slope);
    let a = yt * slope / h;
    let b = yt / h;
    [x - a, yc + b, x + a, yc - b]
}

/// Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you
/// draw only the thickness of a wing section. The answer is half of the full thickness at that
/// place.
///
/// The half thickness `yt` of the NACA 4-digit section at `x` (chord units).
///
/// # Usage
///
/// Use for half thickness alone; use `naca4_surface` for upper and lower points.
/// Finite `t` is the full thickness/chord ratio in `(0, 1]` (0.12 for NACA 0012);
/// finite `x` is in `[0, 1]` chord units. `te` chooses an open or closed trailing edge.
/// The result is in chord units. Do not pass a percentage or double it when placing
/// each surface. An open trailing edge retains nonzero thickness at `x = 1`.
///
/// # Precision
///
/// The published decimal coefficients are evaluated with `f64` intermediates for both `f32` and
/// `f64` inputs, and the result is rounded once to `T`. The method is the same for
/// both types. This documentation states no error bound: the measured differences from the
/// reference values are those of the replay tests in `tests/`. Inputs outside the valid range
/// given in Usage return `Error`, and a result that overflows `T` returns `Error::NotFinite`.
///
/// # Errors
///
/// `InvalidInput` `"t"` when `t` is not finite or not in `(0, 1]`; `"x"` when `x` is not
/// finite or not in `[0, 1]`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4_thickness};
/// let yt = naca4_thickness(0.12_f64, 0.3, TrailingEdge::Open).unwrap();
/// assert!((yt - 0.060_017_266_393_970_29).abs() < 1e-16);
/// let te = naca4_thickness(0.12_f64, 1.0, TrailingEdge::Closed).unwrap();
/// assert!(te.abs() < 1e-16);
/// ```
///
/// # How it fits
///
/// Use [`naca4_camber`] for the curve of the centre line and [`naca4_surface`] to put thickness and
/// curve together. To find the thickest point, use [`naca4_thickness_max`]. For many points in one
/// call, use [`naca4_thickness_batch`](crate::naca4_thickness_batch). Method: see
/// [polynomial](https://en.wikipedia.org/wiki/Polynomial).
///
/// # See also
///
/// - [`crate::naca4_surface`] — thickness placed normal to the mean line.
/// - [`crate::naca4_thickness_max`] — location and value of maximum half thickness.
///
/// # References
///
/// Method: `docs/methods/naca4.md#naca4_thickness`.
///
/// Not complete: the source was not read with a locator (read: none). Jacobs and others (1933), missing; read: none; Abbott and others (1949), missing; read: none.
pub fn naca4_thickness<T: Float>(t: T, x: T, te: TrailingEdge) -> Result<T, Error> {
    check_t(t)?;
    check_in("x", x, T::ZERO, T::ONE)?;
    Ok(thickness(t, x, te))
}

/// Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one
/// place along the chord. You need it when you want the curve without the thickness.
///
/// The mean line `[yc, dyc/dx]` of the NACA 4-digit section at `x` (chord units).
///
/// # Usage
///
/// Use for mean-line height and dimensionless slope; use `naca4_surface` to add thickness.
/// All inputs are finite: maximum camber/chord `m` is in `[0, 0.5]`, its chord position
/// `p` in `[0, 1)`, and `x` in `[0, 1]` chord units. `p` must be positive if `m > 0`.
/// For `m = 0` the result is `[0, 0]`, including at `p = 0`.
/// Do not pass NACA digit values directly: NACA 2412 has `m = 0.02`, `p = 0.4`.
/// The returned slope is not an angle in radians.
///
/// # Precision
///
/// Evaluated entirely in `T`: `f32` inputs use `f32` arithmetic and the `f32` `libm` functions,
/// with no promotion to `f64`; constants are rounded once from `f64`. The method is the same for
/// both types. This documentation states no error bound: the measured differences from the
/// reference values are those of the replay tests in `tests/`. Inputs outside the valid range
/// given in Usage return `Error`, and a result that overflows `T` returns `Error::NotFinite`.
///
/// # Errors
///
/// `InvalidInput` `"m"` when `m` is not finite or not in `[0, 0.5]`; `"p"` when `p` is not
/// finite, not in `[0, 1)`, or 0 with `m > 0`; `"x"` when `x` is not in `[0, 1]`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca4_camber;
/// let [yc, slope] = naca4_camber(0.02_f64, 0.4, 0.4).unwrap();
/// assert!((yc - 0.02).abs() < 1e-17 && slope.abs() < 1e-17);
/// ```
///
/// # How it fits
///
/// Pair it with [`naca4_thickness`], or call [`naca4_surface`], which does both.
/// [`thin_naca4`](crate::thin_naca4) uses its slope to estimate lift, and
/// [`naca5_camber`](crate::naca5_camber) is the 5-digit version. For many points use
/// [`naca4_camber_batch`](crate::naca4_camber_batch). Method: see
/// [parabolas](https://en.wikipedia.org/wiki/Parabola).
///
/// # See also
///
/// - [`crate::naca4_surface`] — upper and lower surface points.
/// - [`crate::naca5_camber`] — standard 5-digit mean line.
/// - [`crate::thin_naca4`] — thin-airfoil coefficients from this mean line.
///
/// # References
///
/// Method: `docs/methods/naca4.md#naca4_camber`.
///
/// Not complete: the source was not read with a locator (read: none). Jacobs and others (1933), missing; read: none; Abbott and others (1949), missing; read: none.
pub fn naca4_camber<T: Float>(m: T, p: T, x: T) -> Result<[T; 2], Error> {
    check_mp(m, p)?;
    check_in("x", x, T::ZERO, T::ONE)?;
    let [yc, slope] = camber(m, p, x);
    Ok([finite(yc)?, finite(slope)?])
}

/// Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit
/// airfoil. You need it when you draw the outline of a wing section. The thickness is set at a
/// right angle to the curved centre line.
///
/// The surface points `[xu, yu, xl, yl]` of the NACA 4-digit section at the mean-line
/// position `x`: the thickness is laid off normal to the mean line.
///
/// # Usage
///
/// Use for individual upper and lower points; use `naca4_nodes` for a panel node list.
/// All inputs are finite: camber/chord `m` in `[0, 0.5]`, camber position `p` in `[0, 1)`
/// (positive if `m > 0`), thickness/chord `t` in `(0, 1]`, and `x` in `[0, 1]`.
/// `te` selects the trailing edge; returned coordinates are in chord units.
/// `x` is the mean-line position: normal offsets can give `xu != x` and `xl != x`.
/// Use chord fractions rather than NACA digit values or percentages.
///
/// # Precision
///
/// The half thickness is evaluated from the published coefficients with `f64` intermediates and
/// rounded once to `T`; the mean line and the surface offsets are then evaluated in `T`, with
/// constants rounded once from `f64`. The method is the same for
/// both types. This documentation states no error bound: the measured differences from the
/// reference values are those of the replay tests in `tests/`. Inputs outside the valid range
/// given in Usage return `Error`, and a result that overflows `T` returns `Error::NotFinite`.
///
/// # Errors
///
/// `InvalidInput` `"m"`, `"p"`, `"t"` or `"x"` as in [`naca4_camber`] and
/// [`naca4_thickness`], checked in the order of the arguments.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4_surface};
/// let [xu, yu, xl, yl] = naca4_surface(0.0_f64, 0.0, 0.12, 0.3, TrailingEdge::Open).unwrap();
/// assert!(xu == 0.3 && xl == 0.3 && (yu + yl).abs() < 1e-17);
/// ```
///
/// # How it fits
///
/// It combines [`naca4_thickness`] and [`naca4_camber`]. Call it for a list of `x` values to draw
/// the outline. For the points of a panel method use [`naca4_nodes`](crate::naca4_nodes), which
/// calls the same rule at cosine-spaced places. Method: see
/// [normal](https://en.wikipedia.org/wiki/Normal_%28geometry%29).
///
/// # See also
///
/// - [`crate::naca4_camber`] — mean line without thickness.
/// - [`crate::naca4_thickness`] — half thickness alone.
/// - [`crate::naca4_nodes`] — cosine-spaced panel nodes.
/// - [`crate::naca5_surface`] — standard 5-digit camber.
///
/// # References
///
/// Method: `docs/methods/naca4.md#naca4_surface`.
///
/// Not complete: depends on `naca4_thickness`, `naca4_camber`, which is not complete.
pub fn naca4_surface<T: Float>(m: T, p: T, t: T, x: T, te: TrailingEdge) -> Result<[T; 4], Error> {
    check_mp(m, p)?;
    check_t(t)?;
    check_in("x", x, T::ZERO, T::ONE)?;
    let [yc, slope] = camber(m, p, x);
    let pts = surface_from(thickness(t, x, te), finite(yc)?, finite(slope)?, x);
    Ok([
        finite(pts[0])?,
        finite(pts[1])?,
        finite(pts[2])?,
        finite(pts[3])?,
    ])
}

/// Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to
/// check or to label a section.
///
/// The point of largest thickness `[x_max, yt_max]` of the NACA 4-digit thickness
/// distribution (about `x = 0.2998`, `yt = 0.5001 t`).
///
/// # Usage
///
/// Use to locate maximum half thickness; use `naca4_thickness` to sample at a known `x`.
/// Finite `t` is the full thickness/chord ratio in `(0, 1]` and `te` selects the edge.
/// Both returned coordinates are in chord units. The position depends on `te`,
/// not on `t`. Do not mistake the returned half thickness for full thickness,
/// or the maximum thickness position for the maximum camber position `p`.
///
/// # Precision
///
/// The position is found by bisection in `T`, with constants rounded once from `f64`; the half
/// thickness at that position is evaluated from the published coefficients with `f64`
/// intermediates and rounded once to `T`. The method is the same for
/// both types. This documentation states no error bound: the measured differences from the
/// reference values are those of the replay tests in `tests/`. Inputs outside the valid range
/// given in Usage return `Error`, and a result that overflows `T` returns `Error::NotFinite`.
///
/// # Errors
///
/// `InvalidInput` `"t"` when `t` is not finite or not in `(0, 1]`; `NotConverged` cannot
/// happen for valid input (the bracket is fixed).
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4_thickness_max};
/// let [x, yt] = naca4_thickness_max(0.12_f64, TrailingEdge::Open).unwrap();
/// assert!((x - 0.299_827_878_070_144_4).abs() < 1e-15);
/// assert!((yt - 0.060_017_273_087_986_81).abs() < 1e-16);
/// ```
///
/// # How it fits
///
/// Use it to label a section or to check the output of [`naca4_thickness`]. The half thickness at
/// any other place comes from that function. Method: see [bisection
/// search](https://en.wikipedia.org/wiki/Bisection_method).
///
/// # See also
///
/// - [`crate::naca4_thickness`] — half thickness at a specified position.
/// - [`crate::naca4_camber`] — mean-line height and slope.
///
/// # References
///
/// Method: `docs/methods/naca4.md#naca4_thickness_max`.
///
/// Not complete: depends on `naca4_thickness`, which is not complete.
pub fn naca4_thickness_max<T: Float>(t: T, te: TrailingEdge) -> Result<[T; 2], Error> {
    check_t(t)?;
    let d4 = te.d4::<T>();
    let g = |x: T| {
        -(T::from_f64(0.148_45)
            + x.sqrt()
                * (T::from_f64(-0.1260)
                    + x * (T::from_f64(-0.7032) + x * (T::from_f64(0.8529) + x * d4))))
    };
    let x = bisect(g, T::from_f64(0.1), T::HALF)?;
    Ok([x, thickness(t, x, te)])
}

#[rustfmt::skip]
#[path = "generated/naca4.rs"]
mod forms;
pub use forms::*;

#[cfg(test)]
mod tests {
    use super::{TrailingEdge, naca4_camber, naca4_surface, naca4_thickness, naca4_thickness_max};
    use crate::error::Error;

    #[test]
    fn inputs_are_checked() {
        assert!(matches!(
            naca4_thickness(0.0_f64, 0.5, TrailingEdge::Open),
            Err(Error::InvalidInput { name: "t", .. })
        ));
        assert!(matches!(
            naca4_thickness(0.12_f32, 1.5, TrailingEdge::Closed),
            Err(Error::InvalidInput { name: "x", .. })
        ));
        assert!(matches!(
            naca4_camber(0.02_f64, 0.0, 0.5),
            Err(Error::InvalidInput { name: "p", .. })
        ));
        assert!(matches!(
            naca4_camber(0.6_f64, 0.4, 0.5),
            Err(Error::InvalidInput { name: "m", .. })
        ));
        assert!(matches!(
            naca4_surface(0.02_f64, 0.4, 2.0, 0.5, TrailingEdge::Open),
            Err(Error::InvalidInput { name: "t", .. })
        ));
        assert!(matches!(
            naca4_thickness_max(f64::NAN, TrailingEdge::Open),
            Err(Error::InvalidInput { name: "t", .. })
        ));
    }

    #[test]
    fn symmetric_section_and_trailing_edges() {
        let s = naca4_surface(0.0_f64, 0.0, 0.12, 0.25, TrailingEdge::Open).unwrap();
        assert_eq!(s[0].to_bits(), s[2].to_bits());
        assert_eq!(s[1].to_bits(), (-s[3]).to_bits());
        let open = naca4_thickness(0.1_f64, 1.0, TrailingEdge::Open).unwrap();
        assert!((open - 0.00105).abs() < 1e-15);
        let closed = naca4_thickness(0.1_f32, 1.0, TrailingEdge::Closed).unwrap();
        assert!(closed.abs() < 1e-7);
        let [x, _] = naca4_thickness_max(0.2_f32, TrailingEdge::Closed).unwrap();
        assert!((x - 0.3).abs() < 0.01);
    }
}

mod uncertain_forms;
pub use uncertain_forms::{naca4_thickness_propagate, naca4_thickness_u};
mod uncertain_more;
pub use uncertain_more::{
    Naca4CamberU, Naca4SurfaceU, ThicknessMaxU, naca4_camber_propagate, naca4_camber_u,
    naca4_surface_propagate, naca4_surface_u, naca4_thickness_max_propagate, naca4_thickness_max_u,
};
pub(crate) use uncertain_more::{surface_d, thick};
