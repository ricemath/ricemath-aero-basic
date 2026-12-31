//! NACA 6-series thickness forms (families 63, 64, 65, 66) and surface points.
//!
//! ```text
//! pub enum Naca6Family { S63, S64, S65, S66 }
//! pub fn naca6_thickness<T: Float>(family, t, x) -> Result<[T; 2], Error>   // [y, slope]
//! pub fn naca6_thickness_max<T: Float>(family) -> Result<T, Error>          // x of the maximum
//! pub fn naca6_leading_edge_radius<T: Float>(family, t) -> Result<T, Error>
//! pub fn naca6_surface<T: Float>(family, t, a, design_cl, x) -> Result<[T; 4], Error>
//! ```
//!
//! Method (derived; `read: via` the request text, from NASA TM 4741 and NACA
//! report 824). A circle is mapped to the section with
//!
//! ```text
//! psi = r sum A_n cos(n phi),   eps = r sum A_n sin(n phi),   phi in [0, pi]
//! X = 2 cosh(psi) cos(phi - eps),   Y = 2 sinh(psi) sin(phi - eps),   c = X(0) - X(pi)
//! x = (X(0) - X) / c,   y = Y / c,   slope = (dY/dphi) / -(dX/dphi)
//! ```
//!
//! One list `A_n` (n = 0..31) per family is stored; `r` sets the thickness and is found so that
//! `2 max(y) = t`. The lists come from `tools/oracle/fit_naca6.py` (least squares to the printed
//! coordinates of report 824). They are the definition of a shape in few numbers, an exception
//! to the rule "no data tables" that AGENTS.md records. All arithmetic is done in `f64` and
//! rounded once to `T`.

use crate::error::{Error, check_finite, check_in, finite, invalid};
use crate::float::Float;

mod coeffs;
use coeffs::COEFFS;

const N: usize = 32;

/// The NACA 6-series family of the thickness form.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Naca6Family {
    /// 63-series.
    S63,
    /// 64-series.
    S64,
    /// 65-series.
    S65,
    /// 66-series.
    S66,
}

fn coeffs_of(f: Naca6Family) -> &'static [f64; N] {
    match f {
        Naca6Family::S63 => &COEFFS[0],
        Naca6Family::S64 => &COEFFS[1],
        Naca6Family::S65 => &COEFFS[2],
        Naca6Family::S66 => &COEFFS[3],
    }
}

/// `[X, Y, dX/dphi, dY/dphi]` of the map at `phi`.
fn map_point(a: &[f64; N], r: f64, phi: f64) -> [f64; 4] {
    let (mut psi, mut eps, mut dpsi, mut deps) = (0.0, 0.0, 0.0, 0.0);
    let mut nf = 0.0_f64;
    for an in a {
        let (s, c) = libm::sincos(nf * phi);
        psi += an * c;
        eps += an * s;
        dpsi -= an * nf * s;
        deps += an * nf * c;
        nf += 1.0;
    }
    let (psi, eps, dpsi, deps) = (r * psi, r * eps, r * dpsi, r * deps);
    let (sp, cp) = libm::sincos(phi - eps);
    let (sh, ch) = (libm::sinh(psi), libm::cosh(psi));
    let dang = 1.0 - deps;
    let x = 2.0 * ch * cp;
    let y = 2.0 * sh * sp;
    let dx = 2.0 * (sh * dpsi * cp - ch * sp * dang);
    let dy = 2.0 * (ch * dpsi * sp + sh * cp * dang);
    [x, y, dx, dy]
}

fn chord(a: &[f64; N], r: f64) -> [f64; 2] {
    let x0 = map_point(a, r, 0.0)[0];
    let x1 = map_point(a, r, core::f64::consts::PI)[0];
    [x0, x0 - x1]
}

/// `[x, y, slope]` (chord units) at `phi`.
fn section_at(a: &[f64; N], r: f64, phi: f64) -> [f64; 3] {
    let [x0, c] = chord(a, r);
    let [x, y, dx, dy] = map_point(a, r, phi);
    [(x0 - x) / c, y / c, dy / -dx]
}

/// Position `phi` and value of the largest `y` (golden section on the unimodal curve).
fn max_y(a: &[f64; N], r: f64) -> [f64; 2] {
    let g = 0.618_033_988_749_894_9;
    let (mut lo, mut hi) = (0.0, core::f64::consts::PI);
    let mut c = hi - g * (hi - lo);
    let mut d = lo + g * (hi - lo);
    let ys = |p: f64| {
        let [x0, ch] = chord(a, r);
        let _ = x0;
        map_point(a, r, p)[1] / ch
    };
    let (mut fc, mut fd) = (ys(c), ys(d));
    for _ in 0..90 {
        if fc > fd {
            hi = d;
            d = c;
            fd = fc;
            c = hi - g * (hi - lo);
            fc = ys(c);
        } else {
            lo = c;
            c = d;
            fc = fd;
            d = lo + g * (hi - lo);
            fd = ys(d);
        }
    }
    let p = f64::midpoint(lo, hi);
    [p, ys(p)]
}

/// The number `r` for the full thickness `t` (bisection, then secant steps).
fn solve_r(a: &[f64; N], t: f64) -> Result<f64, Error> {
    let f = |r: f64| 2.0 * max_y(a, r)[1] - t;
    let (mut lo, mut hi) = (0.0, 1e-3);
    let mut k = 0;
    while f(hi) < 0.0 {
        lo = hi;
        hi *= 2.0;
        k += 1;
        if k > 40 {
            return Err(Error::NotConverged { steps: 40 });
        }
    }
    let (mut flo, mut fhi) = (f(lo), f(hi));
    // Illinois regula falsi: converges to machine precision in few steps.
    let mut side = 0;
    let mut r = hi;
    for _ in 0..200 {
        r = (lo * fhi - hi * flo) / (fhi - flo);
        let fr = f(r);
        if fr.abs() < 1e-16 {
            break;
        }
        if fr * fhi > 0.0 {
            hi = r;
            fhi = fr;
            if side == -1 {
                flo *= 0.5;
            }
            side = -1;
        } else {
            lo = r;
            flo = fr;
            if side == 1 {
                fhi *= 0.5;
            }
            side = 1;
        }
        if (hi - lo).abs() < 1e-16 * hi {
            break;
        }
    }
    Ok(r)
}

fn check_t<T: Float>(t: T) -> Result<(), Error> {
    check_finite("t", t)?;
    check_in("t", t, T::from_f64(0.06), T::from_f64(0.21))
}

/// The thickness `y` (half thickness, chord units) and its slope at `x`.
///
/// # Usage
///
/// `t` is the full thickness over chord in `[0.06, 0.21]` (the printed range), `x` in `[0, 1]`
/// (chord units). Returns `[y, slope]` with `y` in chord units. At `x = 0` the slope is
/// infinite and `y = 0`; the function returns the slope as infinity there.
///
/// # Precision
///
/// The stored list `A_n` reproduces the printed values of report 824 to the tolerance in
/// `docs/expansion/naca6-complete-sections.md`; the largest thickness is exactly `t` to `1e-12`.
///
/// # Errors
///
/// `InvalidInput` `"t"` outside `[0.06, 0.21]` or not finite; `"x"` outside `[0, 1]`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca6::{Naca6Family, naca6_thickness};
/// let [y, _slope] = naca6_thickness(Naca6Family::S64, 0.12_f64, 0.4).unwrap();
/// assert!((y - 0.0598).abs() < 1e-3);
/// ```
///
/// # See also
///
/// - [`naca6_thickness_max`] — chord position of the largest thickness.
/// - [`naca6_surface`] — section points with the mean line.
///
/// # References
///
/// Method: `docs/methods/naca6.md#naca6_thickness`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn naca6_thickness<T: Float>(family: Naca6Family, t: T, x: T) -> Result<[T; 2], Error> {
    check_t(t)?;
    check_finite("x", x)?;
    check_in("x", x, T::ZERO, T::ONE)?;
    let a = coeffs_of(family);
    let r = solve_r(a, t.to_f64())?;
    let xf = x.to_f64();
    let [y, s] = thickness_f64(a, r, xf);
    Ok([finite(T::from_f64(y))?, T::from_f64(s)])
}

fn thickness_f64(a: &[f64; N], r: f64, x: f64) -> [f64; 2] {
    if x <= 0.0 {
        return [0.0, f64::INFINITY];
    }
    if x >= 1.0 {
        let [_, y, s] = section_at(a, r, core::f64::consts::PI);
        return [0.0 * y, s];
    }
    let (mut lo, mut hi) = (0.0, core::f64::consts::PI);
    for _ in 0..80 {
        let mid = f64::midpoint(lo, hi);
        if section_at(a, r, mid)[0] < x {
            lo = mid;
        } else {
            hi = mid;
        }
    }
    let phi = f64::midpoint(lo, hi);
    let [_, y, s] = section_at(a, r, phi);
    [y, s]
}

/// Chord position `x` of the largest thickness of the family.
///
/// # Usage
///
/// The position is fixed by the family only to the stored accuracy; it is evaluated at
/// `t = 0.12`. Chord units.
///
/// # Errors
///
/// `NotConverged` cannot happen for the stored lists.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca6::{Naca6Family, naca6_thickness_max};
/// let x: f64 = naca6_thickness_max(Naca6Family::S64).unwrap();
/// assert!(x > 0.3 && x < 0.45);
/// ```
///
/// # See also
///
/// - [`naca6_thickness`] — half thickness and slope at a chord position.
/// - [`naca6_leading_edge_radius`] — leading edge radius.
///
/// # References
///
/// Method: `docs/methods/naca6.md#naca6_thickness_max`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn naca6_thickness_max<T: Float>(family: Naca6Family) -> Result<T, Error> {
    let a = coeffs_of(family);
    let r = solve_r(a, 0.12)?;
    let p = max_y(a, r)[0];
    Ok(T::from_f64(section_at(a, r, p)[0]))
}

/// Leading edge radius (chord units) for the thickness `t`.
///
/// # Usage
///
/// `t` in `[0.06, 0.21]`. Result in chord units (printed in percent of the chord in report 824).
///
/// # Errors
///
/// `InvalidInput` `"t"` outside the range.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca6::{Naca6Family, naca6_leading_edge_radius};
/// let r: f64 = naca6_leading_edge_radius(Naca6Family::S63, 0.09).unwrap();
/// assert!((r - 0.00631).abs() < 5e-4);
/// ```
///
/// # See also
///
/// - [`naca6_thickness`] — half thickness and slope at a chord position.
/// - [`naca6_thickness_max`] — chord position of the largest thickness.
///
/// # References
///
/// Method: `docs/methods/naca6.md#naca6_leading_edge_radius`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn naca6_leading_edge_radius<T: Float>(family: Naca6Family, t: T) -> Result<T, Error> {
    check_t(t)?;
    let a = coeffs_of(family);
    let r = solve_r(a, t.to_f64())?;
    let (mut psi0, mut e1, mut s2) = (0.0, 0.0, 0.0);
    let mut nf = 0.0_f64;
    for an in a {
        psi0 += an;
        e1 += nf * an;
        s2 += nf * nf * an;
        nf += 1.0;
    }
    let (psi0, e1, s2) = (r * psi0, r * e1, r * s2);
    let ch = 2.0 * libm::cosh(psi0) + 2.0;
    let k = (1.0 - e1) * (1.0 - e1);
    let sh = libm::sinh(psi0);
    let rad = 2.0 * sh * sh * k / ((sh * s2 + libm::cosh(psi0) * k) * ch);
    finite(T::from_f64(rad))
}

/// Upper and lower surface points `[xu, yu, xl, yl]` of a 6-series section: the thickness at a
/// right angle to the mean line of [`naca6_mean_line`](crate::naca6::naca6_mean_line).
///
/// # Usage
///
/// `t` in `[0.06, 0.21]`, `a` in `[0, 1]`, `design_cl` in `(0, 2]`, `x` in `(0, 1]` (chord
/// units). All results are in chord units.
///
/// # Errors
///
/// `InvalidInput` for `"t"`, `"a"`, `"design_cl"`, `"x"` in that order.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca6::{Naca6Family, naca6_surface};
/// let [xu, yu, xl, yl] = naca6_surface(Naca6Family::S64, 0.12_f64, 1.0, 0.4, 0.3).unwrap();
/// assert!(yu > yl && xu < xl);
/// ```
///
/// # See also
///
/// - [`naca6_thickness`] — half thickness and slope at a chord position.
/// - [`naca6_leading_edge_radius`] — leading edge radius.
///
/// # References
///
/// Method: `docs/methods/naca6.md#naca6_surface`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn naca6_surface<T: Float>(
    family: Naca6Family,
    t: T,
    a: T,
    design_cl: T,
    x: T,
) -> Result<[T; 4], Error> {
    check_t(t)?;
    if !(a.to_f64() >= 0.0 && a.to_f64() <= 1.0) {
        return Err(invalid("a", "must be in [0, 1]"));
    }
    let [yc, slope] = crate::naca6::naca6_mean_line(a, design_cl, x)?;
    let [yt, _] = naca6_thickness(family, t, x)?;
    let pts = crate::naca4::surface_from(yt, yc, slope, x);
    Ok([
        finite(pts[0])?,
        finite(pts[1])?,
        finite(pts[2])?,
        finite(pts[3])?,
    ])
}

#[rustfmt::skip]
#[path = "generated/naca6_thickness.rs"]
mod forms;
pub use forms::*;
