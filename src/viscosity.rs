//! Sutherland viscosity, kinematic viscosity and the Reynolds number.
//!
//! Units: temperature in K, dynamic viscosity in Pa s, density in kg/m^3, speed in m/s, length in
//! m, pressure in Pa; the Reynolds number has no unit. The work is done in `f64` through `libm`;
//! for `f32` the result is the `f64` result rounded.
//!
//! Sutherland's law: `mu = mu_ref (T/T_ref)^(3/2) (T_ref + S)/(T + S)` (Wikipedia, "Temperature
//! dependence of viscosity", read 2026-12-24, via the text
//! that asked for this module). The constants are arguments: no table of air
//! constants is in this crate, and `air_viscosity` with fixed constants is left out because the
//! atmosphere task left no cited source for them. The air density of `reynolds_per_length` is
//! `P / (R T)` with the gas constant of [`crate::atmosphere`].

use crate::atmosphere::{GAMMA, GAS_R, MOLAR_MASS};
use crate::error::{Error, check_finite, check_positive, finite, invalid};
use crate::float::Float;

/// Gives the dynamic viscosity from Sutherland's law.
///
/// Units: `t` and `t_ref` in K, `mu_ref` in Pa s, `s` (Sutherland temperature) in K; the result
/// is in Pa s. Valid range: `t`, `mu_ref`, `t_ref` greater than 0, `s >= 0`, all finite.
/// Citation: Wikipedia "Temperature dependence of viscosity" (read 2026-12-24, via the task text).
///
/// # Usage
///
/// Give the constants of your gas from a source you trust.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::viscosity::sutherland_viscosity;
/// let mu = sutherland_viscosity(300.0_f64, 1.716e-5, 273.15, 110.4).unwrap();
/// assert!((mu - 1.8459162511975804e-5).abs() < 1e-17);
/// ```
///
/// # See also
///
/// - [`kinematic_viscosity`] — divide by the density.
///
/// # References
///
/// Method: `docs/methods/viscosity.md#sutherland_viscosity`.
///
/// Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via.
pub fn sutherland_viscosity<T: Float>(t: T, mu_ref: T, t_ref: T, s: T) -> Result<T, Error> {
    check_positive("t", t)?;
    check_positive("mu_ref", mu_ref)?;
    check_positive("t_ref", t_ref)?;
    check_finite("s", s)?;
    if s < T::ZERO {
        return Err(invalid("s", "must be 0 or more"));
    }
    let (t, mu_ref, t_ref, s) = (t.to_f64(), mu_ref.to_f64(), t_ref.to_f64(), s.to_f64());
    let r = t / t_ref;
    finite(T::from_f64(
        mu_ref * r * libm::sqrt(r) * (t_ref + s) / (t + s),
    ))
}

/// Gives the kinematic viscosity `nu = mu / rho`.
///
/// Units: `mu` in Pa s, `density` in kg/m^3; the result is in m^2/s. Valid range: both greater
/// than 0.
/// Citation: the definition of the kinematic viscosity.
///
/// # Usage
///
/// Use with [`sutherland_viscosity`].
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::viscosity::kinematic_viscosity;
/// assert_eq!(kinematic_viscosity(2.0e-5_f64, 2.0).unwrap(), 1.0e-5);
/// ```
///
/// # See also
///
/// - [`reynolds_number`] — uses `mu` and the density.
///
/// # References
///
/// Method: `docs/methods/viscosity.md#kinematic_viscosity`.
///
/// Complete: the method page gives the definition.
pub fn kinematic_viscosity<T: Float>(mu: T, density: T) -> Result<T, Error> {
    check_positive("mu", mu)?;
    check_positive("density", density)?;
    finite(mu / density)
}

/// Gives the Reynolds number `rho V L / mu`.
///
/// Units: `density` in kg/m^3, `speed` in m/s, `length` in m, `mu` in Pa s; the result has no
/// unit. Valid range: `speed >= 0`, the others greater than 0.
/// Citation: the definition of the Reynolds number.
///
/// # Usage
///
/// Use the chord as the length for an airfoil.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::viscosity::reynolds_number;
/// let re = reynolds_number(1.225_f64, 50.0, 1.0, 1.8e-5).unwrap();
/// assert!((re - 3.402777777777778e6).abs() < 1e-3);
/// ```
///
/// # See also
///
/// - [`reynolds_per_length`] — from the Mach number.
///
/// # References
///
/// Method: `docs/methods/viscosity.md#reynolds_number`.
///
/// Complete: the method page gives the definition.
pub fn reynolds_number<T: Float>(density: T, speed: T, length: T, mu: T) -> Result<T, Error> {
    check_positive("density", density)?;
    check_finite("speed", speed)?;
    if speed < T::ZERO {
        return Err(invalid("speed", "must be 0 or more"));
    }
    check_positive("length", length)?;
    check_positive("mu", mu)?;
    finite(density * speed * length / mu)
}

/// Gives the Reynolds number per metre of air, `rho V / mu`, from the Mach number.
///
/// `rho = P / (R T)`, `V = M sqrt(g R T)`.
///
/// Units: `mach` without unit, `static_pressure` in Pa, `temperature` in K, `mu` in Pa s; the
/// result is in 1/m. Valid range: `mach >= 0`, the others greater than 0.
/// Citation: the definition of the Reynolds number; the ideal gas law.
///
/// # Usage
///
/// Multiply by the chord length.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::viscosity::reynolds_per_length;
/// let r = reynolds_per_length(0.0_f64, 101325.0, 288.15, 1.8e-5).unwrap();
/// assert_eq!(r, 0.0);
/// ```
///
/// # See also
///
/// - [`reynolds_number`] — from the speed.
///
/// # References
///
/// Method: `docs/methods/viscosity.md#reynolds_per_length`.
///
/// Not complete: `standard_atmosphere` is not complete.
pub fn reynolds_per_length<T: Float>(
    mach: T,
    static_pressure: T,
    temperature: T,
    mu: T,
) -> Result<T, Error> {
    check_finite("mach", mach)?;
    if mach < T::ZERO {
        return Err(invalid("mach", "must be 0 or more"));
    }
    check_positive("static_pressure", static_pressure)?;
    check_positive("temperature", temperature)?;
    check_positive("mu", mu)?;
    let r = GAS_R / MOLAR_MASS;
    let (t, p) = (temperature.to_f64(), static_pressure.to_f64());
    let rho = p / (r * t);
    let v = mach.to_f64() * libm::sqrt(GAMMA * r * t);
    finite(T::from_f64(rho * v / mu.to_f64()))
}

#[rustfmt::skip]
#[path = "generated/viscosity.rs"]
mod forms;
pub use forms::*;
