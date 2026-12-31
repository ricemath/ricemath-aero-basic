//! The Joukowski airfoil: the exact potential flow of a circle mapped by `z = zeta + 1/zeta`.
//! The surface points, the lift (circulation from the Kutta condition, chord, lift
//! coefficient) and the pressure coefficient on the surface. These exact values check the
//! panel method.
//!
//! Row `JOUKOWSKI-AIRFOIL`; validation is in `tests/joukowski.rs`.
//!
//! Items to write (keep each signature exactly; the spec file holds the formula, the input
//! rules, the citations and the routes):
//!
//! ```text
//! pub fn joukowski_point<T: Float>(mux: T, muy: T, theta: T) -> Result<[T; 2], Error>  // [x, y]
//! pub fn joukowski_lift<T: Float>(mux: T, muy: T, alpha: T) -> Result<[T; 3], Error>   // [cl, chord, gamma]
//! pub fn joukowski_cp<T: Float>(mux: T, muy: T, alpha: T, theta: T) -> Result<T, Error>
//! ```
//!
//! The circle has the centre `(-mux, muy)` and passes through `zeta = 1` (the trailing edge,
//! `z = 2`): `R = hypot(1 + mux, muy)`, `beta = atan2(muy, 1 + mux)`. The surface point of
//! the angle `theta` is `zeta = (-mux + R cos theta, muy + R sin theta)`. The free stream has
//! speed 1 at the angle `alpha`. The Kutta condition gives `gamma = 4 pi R sin(alpha + beta)`
//! (clockwise, lift = rho U gamma); the speed on the circle is
//! `q = 2 (sin(theta - alpha) + sin(alpha + beta))`, and on the airfoil
//! `q / |1 - 1/zeta^2|`. The chord is `2 - x_le`, with `x_le` the smallest `x` of the surface
//! (`dx/dtheta = 0` in `[pi/2, 3 pi/2]`); `cl = 2 gamma / chord`. Operation order (the
//! fixtures were measured with it):
//!
//! ```text
//! r = hypot(1 + mux, muy); xi = r * cos(theta) - mux; eta = muy + r * sin(theta)
//! point: d = xi * xi + eta * eta; [xi + xi / d, eta - eta / d]
//! lift:  beta = atan2(muy, 1 + mux); gamma = 4 * pi * r * sin(alpha + beta)
//!        dx(th) = dxi + (dxi * rho - xi * drho) / (rho * rho), with dxi = -r sin(th),
//!        deta = r cos(th), rho = xi^2 + eta^2 (as xi * xi + eta * eta), drho = 2 * (xi * dxi + eta * deta)
//!        th_le = crate::solve::bisect(dx, FRAC_PI_2, 3 * FRAC_PI_2); chord = 2 - x(th_le)
//!        [(gamma + gamma) / chord, chord, gamma]
//! cp:    q = 2 * (sin(theta - alpha) + sin(alpha + beta))
//!        d = hypot((xi * xi - eta * eta) - 1, 2 * xi * eta) / (xi * xi + eta * eta)
//!        v = q / d; 1 - v * v
//! ```
//!
//! At the trailing edge (`theta = -beta`) the pressure formula is 0/0; the fixtures hold no
//! point closer than 0.05 rad to it. Inputs, in this order: `mux` finite in `[0, 0.5]`
//! (`InvalidInput` `"mux"`), `muy` finite in `[0, 0.5]` (`"muy"`), `alpha` finite
//! (`"alpha"`), `theta` finite (`"theta"`).
//!
//! Fixture rows: `joukowski_point` (`args` = `mux,muy,theta`, `index` 0 and 1),
//! `joukowski_lift` (`args` = `mux,muy,alpha`, `index` 0 to 2), `joukowski_cp` (`args` =
//! `mux,muy,alpha,theta`). Coordinates and `cp` rows have the scale floor 1 (fixture header).
//!
//! Use the crate-internal helpers `crate::error::{invalid, check_finite, check_positive,
//! check_in, finite}` for the input checks and the result check, and `crate::solve::bisect`
//! for a root search. No slice indexing in `src/` (the lint `indexing_slicing` is an error).

use crate::error::{Error, check_finite, check_in, finite};
use crate::float::Float;
use crate::solve::bisect;

/// Checks the circle offsets in argument order.
fn check_offsets<T: Float>(mux: T, muy: T) -> Result<(), Error> {
    check_in("mux", mux, T::ZERO, T::HALF)?;
    check_in("muy", muy, T::ZERO, T::HALF)
}

/// The circle point before mapping, with a precomputed radius.
fn circle<T: Float>(mux: T, muy: T, r: T, theta: T) -> [T; 2] {
    [r * theta.cos() - mux, muy + r * theta.sin()]
}

/// Maps a circle point by `z = zeta + 1/zeta`.
fn map<T: Float>(xi: T, eta: T) -> [T; 2] {
    let d = xi * xi + eta * eta;
    [xi + xi / d, eta - eta / d]
}

/// The derivative of the mapped x coordinate with respect to the circle angle.
fn dx<T: Float>(mux: T, muy: T, r: T, theta: T) -> T {
    let [xi, eta] = circle(mux, muy, r, theta);
    let dxi = -r * theta.sin();
    let deta = r * theta.cos();
    let rho = xi * xi + eta * eta;
    let drho = T::TWO * (xi * dxi + eta * deta);
    dxi + (dxi * rho - xi * drho) / (rho * rho)
}

/// Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a
/// simple map, and the flow around it is known exactly. You need it to draw the outline.
///
/// Returns `[x, y]` from `z = zeta + 1/zeta`, where
/// `zeta = (-mux, muy) + hypot(1 + mux, muy) exp(i theta)`.
///
/// # Usage
///
/// Use for exact Joukowski surface coordinates; use `joukowski_cp` for pressure.
/// `mux` and `muy` are finite circle offsets in `[0, 0.5]` in mapping units;
/// `theta` is a finite circle angle in radians. The mapped trailing edge is at `x = 2`,
/// so coordinates are not normalized to a unit chord. Do not pass degrees.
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
/// `InvalidInput` names the first invalid argument (`"mux"`, `"muy"`, `"theta"`).
/// `NotFinite` indicates a nonfinite mapped coordinate.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::joukowski_point;
/// let [x, y] = joukowski_point(0.1_f64, 0.0, 0.0).unwrap();
/// assert!((x - 2.0).abs() < 1e-15 && y.abs() < 1e-15);
/// ```
///
/// # How it fits
///
/// Use [`joukowski_lift`] and [`joukowski_cp`] for the exact flow around the same shape. To feed a
/// panel method with a NACA shape, use [`naca4_nodes`](crate::naca4_nodes) instead. Method: see
/// [Joukowsky transform](https://en.wikipedia.org/wiki/Joukowsky_transform).
///
/// # See also
///
/// - [`crate::joukowski_lift`] — chord and integrated lift.
/// - [`crate::joukowski_cp`] — pressure at the same circle angle.
/// - [`crate::naca4_surface`] — NACA geometry in chord units.
///
/// # References
///
/// Method: `docs/methods/joukowski.md#joukowski_point`.
///
/// Complete: the method page gives the definition.
pub fn joukowski_point<T: Float>(mux: T, muy: T, theta: T) -> Result<[T; 2], Error> {
    check_offsets(mux, muy)?;
    check_finite("theta", theta)?;
    let r = (T::ONE + mux).hypot(muy);
    let [xi, eta] = circle(mux, muy, r, theta);
    let [x, y] = map(xi, eta);
    Ok([finite(x)?, finite(y)?])
}

/// Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known
/// true answer, for example to test a panel method.
///
/// Returns `[cl, chord, gamma]` at unit free-stream speed.
///
/// # Usage
///
/// Use for exact section lift, chord and clockwise circulation at unit free-stream speed;
/// use `hess_smith` for a section supplied as nodes. `mux` and `muy` are finite circle
/// offsets in `[0, 0.5]` in mapping units; `alpha` is finite, in radians.
/// The returned chord is in mapping units and `cl = 2 gamma / chord` is dimensionless.
/// Do not assume the mapped chord is one or supply an angle in degrees.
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
/// `InvalidInput` names the first invalid argument (`"mux"`, `"muy"`, `"alpha"`).
/// `NotConverged` indicates a failed leading-edge search; `NotFinite` a nonfinite result.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::joukowski_lift;
/// let [cl, chord, gamma] = joukowski_lift(0.0_f64, 0.0, 0.0).unwrap();
/// assert!(cl.abs() < 1e-15 && (chord - 4.0).abs() < 1e-15 && gamma.abs() < 1e-15);
/// ```
///
/// # How it fits
///
/// It gives the true answer that [`hess_smith`](crate::hess_smith) tries to match. [`joukowski_cp`]
/// gives the pressure and [`joukowski_point`] gives the outline. Method: see [Kutta
/// condition](https://en.wikipedia.org/wiki/Kutta_condition).
///
/// # See also
///
/// - [`crate::joukowski_point`] — surface geometry.
/// - [`crate::joukowski_cp`] — local pressure.
/// - [`crate::hess_smith`] — numerical lift for caller nodes.
///
/// # References
///
/// Method: `docs/methods/joukowski.md#joukowski_lift`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn joukowski_lift<T: Float>(mux: T, muy: T, alpha: T) -> Result<[T; 3], Error> {
    check_offsets(mux, muy)?;
    check_finite("alpha", alpha)?;
    let r = (T::ONE + mux).hypot(muy);
    let beta = muy.atan2(T::ONE + mux);
    let gamma = T::from_f64(4.0) * T::PI * r * (alpha + beta).sin();
    let theta = bisect(
        |th| dx(mux, muy, r, th),
        T::FRAC_PI_2,
        T::from_f64(3.0) * T::FRAC_PI_2,
    )?;
    let [xi, eta] = circle(mux, muy, r, theta);
    let [x, _] = map(xi, eta);
    let chord = T::TWO - x;
    Ok([
        finite((gamma + gamma) / chord)?,
        finite(chord)?,
        finite(gamma)?,
    ])
}

/// Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to
/// compare with a panel method or to plot the pressure.
///
/// Returns the surface pressure coefficient `cp = 1 - (q / d)^2`.
///
/// # Usage
///
/// Use for dimensionless surface pressure at unit free-stream speed;
/// use `joukowski_lift` for integrated lift. `mux` and `muy` are finite circle offsets
/// in `[0, 0.5]`; `alpha` and the circle angle `theta` are finite radians.
/// The formula is singular at the trailing edge, `theta = -atan2(muy, 1 + mux)`;
/// no limiting value is substituted. Fixtures stay at least 0.05 rad from that edge.
/// Do not confuse the circle angle with the mapped surface tangent angle.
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
/// `InvalidInput` names the first invalid argument (`"mux"`, `"muy"`, `"alpha"`,
/// `"theta"`). `NotFinite` indicates a nonfinite result, including an exact `0/0`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::joukowski_cp;
/// let cp = joukowski_cp(0.0_f64, 0.0, 0.0, core::f64::consts::FRAC_PI_2).unwrap();
/// assert!(cp.abs() < 1e-15);
/// ```
///
/// # How it fits
///
/// Compare it with the `cp` list from [`hess_smith`](crate::hess_smith). Use [`joukowski_point`]
/// for the place on the outline and [`joukowski_lift`] for the total lift. Method: see [Bernoulli's
/// principle](https://en.wikipedia.org/wiki/Bernoulli%27s_principle).
///
/// # See also
///
/// - [`crate::joukowski_point`] — coordinates at the same circle angle.
/// - [`crate::joukowski_lift`] — integrated lift.
/// - [`crate::hess_smith`] — panel pressures for arbitrary sections.
///
/// # References
///
/// Method: `docs/methods/joukowski.md#joukowski_cp`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn joukowski_cp<T: Float>(mux: T, muy: T, alpha: T, theta: T) -> Result<T, Error> {
    check_offsets(mux, muy)?;
    check_finite("alpha", alpha)?;
    check_finite("theta", theta)?;
    let r = (T::ONE + mux).hypot(muy);
    let [xi, eta] = circle(mux, muy, r, theta);
    let beta = muy.atan2(T::ONE + mux);
    let q = T::TWO * ((theta - alpha).sin() + (alpha + beta).sin());
    let d = ((xi * xi - eta * eta) - T::ONE).hypot(T::TWO * xi * eta) / (xi * xi + eta * eta);
    let v = q / d;
    finite(T::ONE - v * v)
}

mod uncertain_forms;
pub use uncertain_forms::{
    JoukowskiLiftU, JoukowskiPointU, joukowski_cp_propagate, joukowski_cp_u,
    joukowski_lift_propagate, joukowski_lift_u, joukowski_point_propagate, joukowski_point_u,
};

#[rustfmt::skip]
#[path = "generated/joukowski.rs"]
mod forms;
pub use forms::*;
