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

use crate::error::{Error, check_in, check_positive, invalid};
use crate::float::Float;
use crate::solve::bisect;

/// The form of the trailing edge of the NACA 4-digit thickness distribution.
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
    fn a4<T: Float>(self) -> T {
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
    let poly =
        T::from_f64(-0.1260) + x * (T::from_f64(-0.3516) + x * (T::from_f64(0.2843) + x * te.a4()));
    let y = T::from_f64(0.2969) * x.sqrt() + x * poly;
    T::from_f64(5.0) * t * y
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

/// The half thickness `yt` of the NACA 4-digit section at `x` (chord units).
///
/// `t` is the thickness as a fraction of the chord (0.12 for `NACA 0012`), `x` the chord
/// position, `te` the form of the trailing edge.
///
/// # Errors
///
/// `InvalidInput` `"t"` when `t` is not finite or not in `(0, 1]`; `"x"` when `x` is not
/// finite or not in `[0, 1]`.
///
/// # Example
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4_thickness};
/// let yt = naca4_thickness(0.12_f64, 0.3, TrailingEdge::Open).unwrap();
/// assert!((yt - 0.060_017_266_393_970_29).abs() < 1e-16);
/// let te = naca4_thickness(0.12_f64, 1.0, TrailingEdge::Closed).unwrap();
/// assert!(te.abs() < 1e-16);
/// ```
pub fn naca4_thickness<T: Float>(t: T, x: T, te: TrailingEdge) -> Result<T, Error> {
    check_t(t)?;
    check_in("x", x, T::ZERO, T::ONE)?;
    Ok(thickness(t, x, te))
}

/// The mean line `[yc, dyc/dx]` of the NACA 4-digit section at `x` (chord units).
///
/// `m` is the largest camber (0.02 for `NACA 2412`), `p` its chord position (0.4). For
/// `m = 0` the result is `[0, 0]` for every `p` in `[0, 1)`.
///
/// # Errors
///
/// `InvalidInput` `"m"` when `m` is not finite or not in `[0, 0.5]`; `"p"` when `p` is not
/// finite, not in `[0, 1)`, or 0 with `m > 0`; `"x"` when `x` is not in `[0, 1]`.
///
/// # Example
///
/// ```
/// use ricemath_aero_basic::naca4_camber;
/// let [yc, slope] = naca4_camber(0.02_f64, 0.4, 0.4).unwrap();
/// assert!((yc - 0.02).abs() < 1e-17 && slope.abs() < 1e-17);
/// ```
pub fn naca4_camber<T: Float>(m: T, p: T, x: T) -> Result<[T; 2], Error> {
    check_mp(m, p)?;
    check_in("x", x, T::ZERO, T::ONE)?;
    Ok(camber(m, p, x))
}

/// The surface points `[xu, yu, xl, yl]` of the NACA 4-digit section at the mean-line
/// position `x`: the thickness is laid off normal to the mean line.
///
/// # Errors
///
/// `InvalidInput` `"m"`, `"p"`, `"t"` or `"x"` as in [`naca4_camber`] and
/// [`naca4_thickness`], checked in the order of the arguments.
///
/// # Example
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4_surface};
/// let [xu, yu, xl, yl] = naca4_surface(0.0_f64, 0.0, 0.12, 0.3, TrailingEdge::Open).unwrap();
/// assert!(xu == 0.3 && xl == 0.3 && (yu + yl).abs() < 1e-17);
/// ```
pub fn naca4_surface<T: Float>(m: T, p: T, t: T, x: T, te: TrailingEdge) -> Result<[T; 4], Error> {
    check_mp(m, p)?;
    check_t(t)?;
    check_in("x", x, T::ZERO, T::ONE)?;
    let [yc, slope] = camber(m, p, x);
    Ok(surface_from(thickness(t, x, te), yc, slope, x))
}

/// The point of largest thickness `[x_max, yt_max]` of the NACA 4-digit thickness
/// distribution (about `x = 0.2998`, `yt = 0.5001 t`).
///
/// # Errors
///
/// `InvalidInput` `"t"` when `t` is not finite or not in `(0, 1]`; `NotConverged` cannot
/// happen for valid input (the bracket is fixed).
///
/// # Example
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4_thickness_max};
/// let [x, yt] = naca4_thickness_max(0.12_f64, TrailingEdge::Open).unwrap();
/// assert!((x - 0.299_827_878_070_144_4).abs() < 1e-15);
/// assert!((yt - 0.060_017_273_087_986_81).abs() < 1e-16);
/// ```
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
