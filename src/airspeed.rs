//! Air-data functions: impact and dynamic pressure, calibrated, true and equivalent airspeed, Mach
//! number and total temperature.
//!
//! Units: pressure in Pa, temperature in K, speed in m/s, density in kg/m^3, Mach number and
//! ratios without unit. The plain forms use air, ratio of specific heats `g = 1.4`; the sea-level
//! pressure `P0`, temperature `T0`, the gas constant and `g` are the constants of
//! [`crate::atmosphere`] (none is defined twice). The speed of sound at sea level is
//! `a0 = sqrt(g R T0)`. The `_gamma` forms take `g` as an argument. The `_at_altitude` forms take
//! a geopotential altitude in m and get `P` and `T` from [`crate::atmosphere::standard_atmosphere`].
//!
//! Method (isentropic flow, subsonic): `Pt/P = (1 + (g-1)/2 M^2)^(g/(g-1))`, impact pressure
//! `qc = Pt - P`. Above `M = 1` the Rayleigh pitot formula
//! `Pt2/P = [(g+1)^2 M^2 / (4 g M^2 - 2 (g-1))]^(g/(g-1)) (1 - g + 2 g M^2)/(g+1)` gives
//! `qc = Pt2 - P`; it equals the subsonic value at `M = 1`, with the same first derivative. The
//! inverse is closed form for `qc/P <= ((g+1)/2)^(g/(g-1)) - 1` (0.8929291587378538 for air) and
//! else a bisection on `[1, 10]`. Calibrated airspeed is `a0` times the Mach number that gives the
//! same `qc` at the pressure `P0`. Equivalent airspeed keeps the dynamic pressure,
//! `EAS = TAS sqrt(rho/rho0)`. Total temperature is `T (1 + r (g-1)/2 M^2)` with recovery factor
//! `r`.
//!
//! Sources: Wikipedia, "Impact pressure" and "Calibrated airspeed" (read 2026-12-24, via the text that
//! asked for this module; the primary NASA and NACA reports were not read).
//! The Rayleigh formula, the equivalent airspeed and the total temperature are derived or from the
//! task text, not read in a source. Written from the equations, not from another library.
//!
//! Accuracy: the work is done in `f64` through `libm`; for `f32` the result is the `f64` result
//! rounded. Valid range: pressure and temperature greater than 0, Mach number 0 or more, and a
//! Mach number of at most 10 in the inverse of the impact pressure.

use crate::atmosphere::{GAMMA, GAS_R, MOLAR_MASS, P0, T0, standard_atmosphere};
use crate::error::{Error, check_finite, check_positive, finite, invalid};
use crate::float::Float;
use crate::solve::bisect;
use crate::uncertain::{
    Inputs, Measured, Range, Uncertain, UncertainError, assemble, corr_f64, std_devs_of,
};

/// The largest Mach number of the inverse of the impact pressure.
const MACH_MAX: f64 = 10.0;

/// Specific gas constant of air, J/(kg K).
fn r_air() -> f64 {
    GAS_R / MOLAR_MASS
}

/// Speed of sound at sea level, m/s.
fn a0() -> f64 {
    libm::sqrt(GAMMA * r_air() * T0)
}

/// Density at sea level, kg/m^3.
fn rho0() -> f64 {
    P0 / (r_air() * T0)
}

/// `qc / P` for the Mach number `m` and the ratio of specific heats `g`.
fn qc_ratio(m: f64, g: f64) -> f64 {
    let e = g / (g - 1.0);
    if m <= 1.0 {
        libm::expm1(e * libm::log1p((g - 1.0) / 2.0 * m * m))
    } else {
        let m2 = m * m;
        let a = (g + 1.0) * (g + 1.0) * m2 / (4.0 * g * m2 - 2.0 * (g - 1.0));
        libm::pow(a, e) * (2.0 * g * m2 + 1.0 - g) / (g + 1.0) - 1.0
    }
}

/// The slope of `qc / P` with respect to the Mach number.
fn qc_ratio_slope(m: f64, g: f64) -> f64 {
    if m <= 1.0 {
        g * m * libm::pow(1.0 + (g - 1.0) / 2.0 * m * m, 1.0 / (g - 1.0))
    } else {
        let m2 = m * m;
        let d = 4.0 * g * m2 - 2.0 * (g - 1.0);
        let b = (2.0 * g * m2 + 1.0 - g) / (g + 1.0);
        let dln_a = 2.0 / m - 8.0 * g * m / d;
        let db = 4.0 * g * m / (g + 1.0);
        (qc_ratio(m, g) + 1.0) * (g / (g - 1.0) * dln_a + db / b)
    }
}

/// The Mach number for `qc / P = x`; `name` is the argument in the error.
fn mach_of_ratio(x: f64, g: f64, name: &'static str) -> Result<f64, Error> {
    let e = g / (g - 1.0);
    let limit = libm::pow(g.midpoint(1.0), e) - 1.0;
    if x <= limit {
        return Ok(libm::sqrt(
            2.0 / (g - 1.0) * libm::expm1(libm::log1p(x) / e),
        ));
    }
    if qc_ratio(MACH_MAX, g) < x {
        return Err(invalid(name, "gives a Mach number above 10"));
    }
    bisect(|m: f64| qc_ratio(m, g) - x, 1.0, MACH_MAX)
}

/// Checks a Mach number: finite and 0 or more.
fn check_mach<T: Float>(mach: T) -> Result<(), Error> {
    check_finite("mach", mach)?;
    if mach < T::ZERO {
        return Err(invalid("mach", "must be 0 or more"));
    }
    Ok(())
}

/// Checks a value that is finite and 0 or more.
fn check_nonneg<T: Float>(name: &'static str, v: T) -> Result<(), Error> {
    check_finite(name, v)?;
    if v < T::ZERO {
        return Err(invalid(name, "must be 0 or more"));
    }
    Ok(())
}

/// Checks the ratio of specific heats: finite and greater than 1.
fn check_gamma<T: Float>(g: T) -> Result<(), Error> {
    check_finite("gamma", g)?;
    if g <= T::ONE {
        return Err(invalid("gamma", "must be greater than 1"));
    }
    Ok(())
}

/// `f64` core of the impact pressure.
fn impact_f64(mach: f64, p: f64, g: f64) -> f64 {
    p * qc_ratio(mach, g)
}

/// `f64` core of the Mach number from the calibrated airspeed.
fn mach_from_cas_f64(cas: f64, p: f64) -> Result<f64, Error> {
    if cas / a0() > MACH_MAX {
        return Err(invalid("cas", "gives a Mach number above 10"));
    }
    let x = qc_ratio(cas / a0(), GAMMA) * P0 / p;
    mach_of_ratio(x, GAMMA, "cas")
}

/// `f64` core of the calibrated airspeed.
fn cas_from_mach_f64(mach: f64, p: f64) -> Result<f64, Error> {
    let x = qc_ratio(mach, GAMMA) * p / P0;
    Ok(a0() * mach_of_ratio(x, GAMMA, "mach")?)
}

/// `sqrt(g R T)`.
fn sound(t: f64) -> f64 {
    libm::sqrt(GAMMA * r_air() * t)
}

/// Gives the impact pressure `qc = Pt - P` for a ratio of specific heats `gamma`.
///
/// Units: `mach` without unit, `static_pressure` in Pa, `gamma` without unit; the result is in Pa.
/// Valid range: `mach >= 0`, `static_pressure > 0`, `gamma > 1`, all finite. Both branches
/// (subsonic isentropic, supersonic Rayleigh pitot) are used.
/// Citation: Wikipedia "Impact pressure" (read 2026-12-24, via the task text).
///
/// # Usage
///
/// Use for a gas other than air, or for a test of the air case.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument; [`Error::NotFinite`] for an overflow.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::impact_pressure_gamma;
/// let qc = impact_pressure_gamma(0.8_f64, 26436.0, 1.4).unwrap();
/// assert!((qc - 13861.452492692433).abs() < 1e-8);
/// ```
///
/// # See also
///
/// - [`impact_pressure`] — the air case.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#impact_pressure_gamma`.
///
/// Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via.
pub fn impact_pressure_gamma<T: Float>(mach: T, static_pressure: T, gamma: T) -> Result<T, Error> {
    check_mach(mach)?;
    check_positive("static_pressure", static_pressure)?;
    check_gamma(gamma)?;
    let v = impact_f64(mach.to_f64(), static_pressure.to_f64(), gamma.to_f64());
    finite(T::from_f64(v))
}

/// Gives the impact pressure `qc = Pt - P` of air.
///
/// Units: `mach` without unit, `static_pressure` in Pa; the result is in Pa. Valid range:
/// `mach >= 0`, `static_pressure > 0`.
/// Citation: Wikipedia "Impact pressure" (read 2026-12-24, via the task text).
///
/// # Usage
///
/// Use to find the pressure that a pitot probe reads above the static pressure.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::impact_pressure;
/// let qc = impact_pressure(0.8_f64, 26436.0).unwrap();
/// assert!((qc - 13861.452492692433).abs() < 1e-8);
/// ```
///
/// # See also
///
/// - [`mach_from_impact_pressure`] — the inverse.
///
/// # References
///
/// Same method as [`impact_pressure_gamma`](crate::impact_pressure_gamma). Not complete: same method as impact_pressure_gamma; the plain function is not complete.
pub fn impact_pressure<T: Float>(mach: T, static_pressure: T) -> Result<T, Error> {
    impact_pressure_gamma(mach, static_pressure, T::from_f64(GAMMA))
}

/// Gives the Mach number from the impact pressure, for a ratio of specific heats `gamma`.
///
/// Closed form for `qc/P` up to `((g+1)/2)^(g/(g-1)) - 1`, else a bisection on `[1, 10]`.
///
/// Units: `qc` and `static_pressure` in Pa; the result has no unit. Valid range: `qc >= 0`,
/// `static_pressure > 0`, `gamma > 1`, and a result of at most Mach 10.
/// Citation: Wikipedia "Impact pressure" (read 2026-12-24, via the task text).
///
/// # Usage
///
/// Use for a gas other than air.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument or a Mach number above 10.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::mach_from_impact_pressure_gamma;
/// let m = mach_from_impact_pressure_gamma(13861.452492692433_f64, 26436.0, 1.4).unwrap();
/// assert!((m - 0.8).abs() < 1e-12);
/// ```
///
/// # See also
///
/// - [`mach_from_impact_pressure`] — the air case.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#mach_from_impact_pressure_gamma`.
///
/// Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via.
pub fn mach_from_impact_pressure_gamma<T: Float>(
    qc: T,
    static_pressure: T,
    gamma: T,
) -> Result<T, Error> {
    check_nonneg("qc", qc)?;
    check_positive("static_pressure", static_pressure)?;
    check_gamma(gamma)?;
    let x = qc.to_f64() / static_pressure.to_f64();
    finite(T::from_f64(mach_of_ratio(x, gamma.to_f64(), "qc")?))
}

/// Gives the Mach number from the impact pressure of air.
///
/// Units: `qc` and `static_pressure` in Pa; the result has no unit. Valid range: `qc >= 0`,
/// `static_pressure > 0`, and a result of at most Mach 10.
/// Citation: Wikipedia "Impact pressure" (read 2026-12-24, via the task text).
///
/// # Usage
///
/// Use with the two pressures of an air-data computer.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument or a Mach number above 10.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::mach_from_impact_pressure;
/// let m = mach_from_impact_pressure(13861.452492692433_f64, 26436.0).unwrap();
/// assert!((m - 0.8).abs() < 1e-12);
/// ```
///
/// # See also
///
/// - [`impact_pressure`] — the forward map.
///
/// # References
///
/// Same method as [`mach_from_impact_pressure_gamma`](crate::mach_from_impact_pressure_gamma). Not complete: same method as mach_from_impact_pressure_gamma; the plain function is not complete.
pub fn mach_from_impact_pressure<T: Float>(qc: T, static_pressure: T) -> Result<T, Error> {
    mach_from_impact_pressure_gamma(qc, static_pressure, T::from_f64(GAMMA))
}

/// Gives the calibrated airspeed from the Mach number and the static pressure.
///
/// `CAS = a0 M'`, where `M'` gives the same impact pressure at the pressure `P0`.
///
/// Units: `mach` without unit, `static_pressure` in Pa; the result is in m/s. Valid range:
/// `mach >= 0`, `static_pressure > 0`, and a calibrated speed of at most `10 a0`.
/// Citation: Wikipedia "Calibrated airspeed" (read 2026-12-24, via the task text).
///
/// # Usage
///
/// Use to find what the airspeed indicator shows.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument or a result above `10 a0`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::cas_from_mach;
/// let cas = cas_from_mach(0.8_f64, 26436.0).unwrap();
/// assert!((cas - 146.984325607764).abs() < 1e-3);
/// ```
///
/// # See also
///
/// - [`mach_from_cas`] — the inverse.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#cas_from_mach`.
///
/// Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via.
pub fn cas_from_mach<T: Float>(mach: T, static_pressure: T) -> Result<T, Error> {
    check_mach(mach)?;
    check_positive("static_pressure", static_pressure)?;
    let v = cas_from_mach_f64(mach.to_f64(), static_pressure.to_f64())?;
    finite(T::from_f64(v))
}

/// Gives the Mach number from the calibrated airspeed and the static pressure.
///
/// Units: `cas` in m/s, `static_pressure` in Pa; the result has no unit. Valid range: `cas >= 0`,
/// `static_pressure > 0`, and a Mach number of at most 10.
/// Citation: Wikipedia "Calibrated airspeed" (read 2026-12-24, via the task text).
///
/// # Usage
///
/// Use to turn an airspeed indicator reading and a static pressure into a Mach number.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument or a Mach number above 10.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::{cas_from_mach, mach_from_cas};
/// let cas = cas_from_mach(0.8_f64, 26436.0).unwrap();
/// assert!((mach_from_cas(cas, 26436.0).unwrap() - 0.8).abs() < 1e-12);
/// ```
///
/// # See also
///
/// - [`cas_from_mach`] — the inverse.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#mach_from_cas`.
///
/// Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via.
pub fn mach_from_cas<T: Float>(cas: T, static_pressure: T) -> Result<T, Error> {
    check_nonneg("cas", cas)?;
    check_positive("static_pressure", static_pressure)?;
    let v = mach_from_cas_f64(cas.to_f64(), static_pressure.to_f64())?;
    finite(T::from_f64(v))
}

/// Gives the true airspeed `TAS = M sqrt(g R T)`.
///
/// Units: `mach` without unit, `temperature` in K; the result is in m/s. Valid range: `mach >= 0`,
/// `temperature > 0`.
/// Citation: speed of sound of an ideal gas (formula of the task text, derived).
///
/// # Usage
///
/// Use with the static temperature (see [`static_temperature`]).
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::tas_from_mach;
/// let v = tas_from_mach(1.0_f64, 288.15).unwrap();
/// assert!((v - 340.294).abs() < 1e-3);
/// ```
///
/// # See also
///
/// - [`mach_from_tas`] — the inverse.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#tas_from_mach`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn tas_from_mach<T: Float>(mach: T, temperature: T) -> Result<T, Error> {
    check_mach(mach)?;
    check_positive("temperature", temperature)?;
    finite(T::from_f64(mach.to_f64() * sound(temperature.to_f64())))
}

/// Gives the Mach number from the true airspeed.
///
/// Units: `tas` in m/s, `temperature` in K; the result has no unit. Valid range: `tas >= 0`,
/// `temperature > 0`.
/// Citation: speed of sound of an ideal gas (derived).
///
/// # Usage
///
/// Use when the speed over the air is known.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::{mach_from_tas, tas_from_mach};
/// let v = tas_from_mach(0.5_f64, 250.0).unwrap();
/// assert!((mach_from_tas(v, 250.0).unwrap() - 0.5).abs() < 1e-14);
/// ```
///
/// # See also
///
/// - [`tas_from_mach`] — the inverse.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#mach_from_tas`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn mach_from_tas<T: Float>(tas: T, temperature: T) -> Result<T, Error> {
    check_nonneg("tas", tas)?;
    check_positive("temperature", temperature)?;
    finite(T::from_f64(tas.to_f64() / sound(temperature.to_f64())))
}

/// Gives the calibrated airspeed from the true airspeed.
///
/// Units: `tas` in m/s, `static_pressure` in Pa, `temperature` in K; the result is in m/s. Valid
/// range: `tas >= 0`, `static_pressure > 0`, `temperature > 0`.
/// Citation: [`mach_from_tas`] and [`cas_from_mach`].
///
/// # Usage
///
/// Use to find the indicated speed for a known true speed.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument or a result above `10 a0`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::cas_from_tas;
/// let cas = cas_from_tas(0.0_f64, 26436.0, 223.15).unwrap();
/// assert_eq!(cas, 0.0);
/// ```
///
/// # See also
///
/// - [`tas_from_cas`] — the inverse.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#cas_from_tas`.
///
/// Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via.
pub fn cas_from_tas<T: Float>(tas: T, static_pressure: T, temperature: T) -> Result<T, Error> {
    check_nonneg("tas", tas)?;
    check_positive("static_pressure", static_pressure)?;
    check_positive("temperature", temperature)?;
    let m = tas.to_f64() / sound(temperature.to_f64());
    finite(T::from_f64(cas_from_mach_f64(m, static_pressure.to_f64())?))
}

/// Gives the true airspeed from the calibrated airspeed.
///
/// Units: `cas` in m/s, `static_pressure` in Pa, `temperature` in K; the result is in m/s. Valid
/// range: `cas >= 0`, `static_pressure > 0`, `temperature > 0`, and a Mach number of at most 10.
/// Citation: [`mach_from_cas`] and [`tas_from_mach`].
///
/// # Usage
///
/// Use to turn the indicated speed into the speed over the air.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument or a Mach number above 10.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::{cas_from_tas, tas_from_cas};
/// let tas = tas_from_cas(150.0_f64, 26436.0, 223.15).unwrap();
/// assert!((cas_from_tas(tas, 26436.0, 223.15).unwrap() - 150.0).abs() < 1e-9);
/// ```
///
/// # See also
///
/// - [`cas_from_tas`] — the inverse.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#tas_from_cas`.
///
/// Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via.
pub fn tas_from_cas<T: Float>(cas: T, static_pressure: T, temperature: T) -> Result<T, Error> {
    check_nonneg("cas", cas)?;
    check_positive("static_pressure", static_pressure)?;
    check_positive("temperature", temperature)?;
    let m = mach_from_cas_f64(cas.to_f64(), static_pressure.to_f64())?;
    finite(T::from_f64(m * sound(temperature.to_f64())))
}

/// Gives the equivalent airspeed `EAS = a0 M sqrt(P/P0)`.
///
/// Units: `mach` without unit, `static_pressure` in Pa; the result is in m/s. Valid range:
/// `mach >= 0`, `static_pressure > 0`.
/// Citation: derived (equivalent airspeed keeps the dynamic pressure), task text.
///
/// # Usage
///
/// Use for loads, which follow the dynamic pressure.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::eas_from_mach;
/// let eas = eas_from_mach(0.8_f64, 26436.0).unwrap();
/// assert!((eas / 340.294 - 0.4086293458196425).abs() < 1e-6);
/// ```
///
/// # See also
///
/// - [`eas_from_tas`] — from the density.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#eas_from_mach`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn eas_from_mach<T: Float>(mach: T, static_pressure: T) -> Result<T, Error> {
    check_mach(mach)?;
    check_positive("static_pressure", static_pressure)?;
    let v = a0() * mach.to_f64() * libm::sqrt(static_pressure.to_f64() / P0);
    finite(T::from_f64(v))
}

/// Gives the equivalent airspeed `EAS = TAS sqrt(rho/rho0)`.
///
/// Units: `tas` in m/s, `density` in kg/m^3; the result is in m/s. `rho0` is the sea-level
/// density of the atmosphere constants. Valid range: `tas >= 0`, `density > 0`.
/// Citation: derived, task text.
///
/// # Usage
///
/// Use when the density is known more directly than the pressure.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::eas_from_tas;
/// assert!((eas_from_tas(100.0_f64, 1.225 / 4.0).unwrap() - 50.0).abs() < 0.01);
/// ```
///
/// # See also
///
/// - [`tas_from_eas`] — the inverse.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#eas_from_tas`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn eas_from_tas<T: Float>(tas: T, density: T) -> Result<T, Error> {
    check_nonneg("tas", tas)?;
    check_positive("density", density)?;
    let v = tas.to_f64() * libm::sqrt(density.to_f64() / rho0());
    finite(T::from_f64(v))
}

/// Gives the true airspeed from the equivalent airspeed, `TAS = EAS sqrt(rho0/rho)`.
///
/// Units: `eas` in m/s, `density` in kg/m^3; the result is in m/s. Valid range: `eas >= 0`,
/// `density > 0`.
/// Citation: derived, task text.
///
/// # Usage
///
/// Use to go back from [`eas_from_tas`].
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::{eas_from_tas, tas_from_eas};
/// let e = eas_from_tas(120.0_f64, 0.5).unwrap();
/// assert!((tas_from_eas(e, 0.5).unwrap() - 120.0).abs() < 1e-12);
/// ```
///
/// # See also
///
/// - [`eas_from_tas`] — the inverse.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#tas_from_eas`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn tas_from_eas<T: Float>(eas: T, density: T) -> Result<T, Error> {
    check_nonneg("eas", eas)?;
    check_positive("density", density)?;
    let v = eas.to_f64() * libm::sqrt(rho0() / density.to_f64());
    finite(T::from_f64(v))
}

/// Gives the equivalent airspeed from the calibrated airspeed and the static pressure.
///
/// Units: `cas` in m/s, `static_pressure` in Pa; the result is in m/s. Valid range: `cas >= 0`,
/// `static_pressure > 0`, and a Mach number of at most 10.
/// Citation: [`mach_from_cas`] and [`eas_from_mach`].
///
/// # Usage
///
/// Use to compare an indicated speed with a load limit.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument or a Mach number above 10.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::eas_from_cas;
/// let eas = eas_from_cas(100.0_f64, 101325.0).unwrap();
/// assert!((eas - 100.0).abs() < 1e-9);
/// ```
///
/// # See also
///
/// - [`eas_from_mach`] — from the Mach number.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#eas_from_cas`.
///
/// Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via.
pub fn eas_from_cas<T: Float>(cas: T, static_pressure: T) -> Result<T, Error> {
    check_nonneg("cas", cas)?;
    check_positive("static_pressure", static_pressure)?;
    let p = static_pressure.to_f64();
    let m = mach_from_cas_f64(cas.to_f64(), p)?;
    finite(T::from_f64(a0() * m * libm::sqrt(p / P0)))
}

/// Gives the dynamic pressure `q = (g/2) P M^2` for a ratio of specific heats `gamma`.
///
/// Units: `mach` without unit, `static_pressure` in Pa; the result is in Pa. Valid range:
/// `mach >= 0`, `static_pressure > 0`, `gamma > 1`.
/// Citation: task text (`q = rho V^2/2` with `rho V^2 = g P M^2`, derived).
///
/// # Usage
///
/// Use for a gas other than air.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::dynamic_pressure_gamma;
/// let q = dynamic_pressure_gamma(0.8_f64, 26436.0, 1.4).unwrap();
/// assert!((q - 11843.328).abs() < 1e-6);
/// ```
///
/// # See also
///
/// - [`dynamic_pressure`] — the air case.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#dynamic_pressure_gamma`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn dynamic_pressure_gamma<T: Float>(mach: T, static_pressure: T, gamma: T) -> Result<T, Error> {
    check_mach(mach)?;
    check_positive("static_pressure", static_pressure)?;
    check_gamma(gamma)?;
    let m = mach.to_f64();
    finite(T::from_f64(
        gamma.to_f64() / 2.0 * static_pressure.to_f64() * m * m,
    ))
}

/// Gives the dynamic pressure `q = (g/2) P M^2` of air.
///
/// Units: `mach` without unit, `static_pressure` in Pa; the result is in Pa. Valid range:
/// `mach >= 0`, `static_pressure > 0`.
/// Citation: task text (derived).
///
/// # Usage
///
/// Use for aerodynamic loads from a Mach number and a static pressure.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::dynamic_pressure;
/// let q = dynamic_pressure(0.8_f64, 26436.0).unwrap();
/// assert!((q - 11843.328).abs() < 1e-6);
/// ```
///
/// # See also
///
/// - [`dynamic_pressure_from_tas`] — from speed and density.
///
/// # References
///
/// Same method as [`dynamic_pressure_gamma`](crate::dynamic_pressure_gamma).
pub fn dynamic_pressure<T: Float>(mach: T, static_pressure: T) -> Result<T, Error> {
    dynamic_pressure_gamma(mach, static_pressure, T::from_f64(GAMMA))
}

/// Gives the dynamic pressure `q = rho V^2 / 2`.
///
/// Units: `tas` in m/s, `density` in kg/m^3; the result is in Pa. Valid range: `tas >= 0`,
/// `density > 0`.
/// Citation: the definition of the dynamic pressure.
///
/// # Usage
///
/// Use when you have a speed and a density.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::dynamic_pressure_from_tas;
/// assert_eq!(dynamic_pressure_from_tas(10.0_f64, 1.2).unwrap(), 60.0);
/// ```
///
/// # See also
///
/// - [`dynamic_pressure`] — from the Mach number.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#dynamic_pressure_from_tas`.
///
/// Complete: the method page gives the definition.
pub fn dynamic_pressure_from_tas<T: Float>(tas: T, density: T) -> Result<T, Error> {
    check_nonneg("tas", tas)?;
    check_positive("density", density)?;
    finite(density * tas * tas * T::HALF)
}

/// Gives the compressibility ratio `qc / q` of air (1 at Mach 0).
///
/// Units: `mach` without unit; the result has no unit. Valid range: `mach >= 0`.
/// Citation: task text (derived).
///
/// # Usage
///
/// Use to see how far the impact pressure is above the dynamic pressure.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `mach`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::compressibility_ratio;
/// let r = compressibility_ratio(0.8_f64).unwrap();
/// assert!((r - 1.1704018070505549).abs() < 1e-12);
/// ```
///
/// # See also
///
/// - [`impact_pressure`] and [`dynamic_pressure`].
///
/// # References
///
/// Method: `docs/methods/airspeed.md#compressibility_ratio`.
///
/// Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via.
pub fn compressibility_ratio<T: Float>(mach: T) -> Result<T, Error> {
    check_mach(mach)?;
    let m = mach.to_f64();
    if m == 0.0 {
        return Ok(T::ONE);
    }
    finite(T::from_f64(qc_ratio(m, GAMMA) / (GAMMA / 2.0 * m * m)))
}

/// Gives the total temperature `T (1 + r (g-1)/2 M^2)` of air.
///
/// Units: `static_temperature` in K, `mach` without unit, `recovery_factor` without unit (1 for an
/// ideal probe); the result is in K. Valid range: `static_temperature > 0`, `mach >= 0`,
/// `0 <= recovery_factor <= 1`.
/// Citation: task text (formula of the task, not read in a source).
///
/// # Usage
///
/// Use to find what a total-temperature probe reads.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::total_temperature;
/// let t = total_temperature(223.15_f64, 0.8, 1.0).unwrap();
/// assert!((t - 251.7132).abs() < 1e-9);
/// ```
///
/// # See also
///
/// - [`static_temperature`] — the inverse.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#total_temperature`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn total_temperature<T: Float>(
    static_temperature: T,
    mach: T,
    recovery_factor: T,
) -> Result<T, Error> {
    check_positive("static_temperature", static_temperature)?;
    check_mach(mach)?;
    check_recovery(recovery_factor)?;
    finite(T::from_f64(heat(
        static_temperature.to_f64(),
        mach.to_f64(),
        recovery_factor.to_f64(),
    )))
}

/// Checks the recovery factor: finite, 0 to 1.
fn check_recovery<T: Float>(r: T) -> Result<(), Error> {
    check_finite("recovery_factor", r)?;
    if r < T::ZERO || r > T::ONE {
        return Err(invalid("recovery_factor", "must be from 0 to 1"));
    }
    Ok(())
}

/// `T (1 + r (g-1)/2 M^2)`.
fn heat(t: f64, m: f64, r: f64) -> f64 {
    t * (1.0 + r * (GAMMA - 1.0) / 2.0 * m * m)
}

/// Gives the static temperature from the total temperature, `T = Tt / (1 + r (g-1)/2 M^2)`.
///
/// Units: `total_temperature` in K, `mach` without unit, `recovery_factor` without unit; the
/// result is in K. Valid range: `total_temperature > 0`, `mach >= 0`, `0 <= recovery_factor <= 1`.
/// Citation: task text (inverse of [`total_temperature`]).
///
/// # Usage
///
/// Use to get the air temperature from a probe reading.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad argument.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::static_temperature;
/// let t = static_temperature(251.7132_f64, 0.8, 1.0).unwrap();
/// assert!((t - 223.15).abs() < 1e-9);
/// ```
///
/// # See also
///
/// - [`total_temperature`] — the forward map.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#static_temperature`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn static_temperature<T: Float>(
    total_temperature: T,
    mach: T,
    recovery_factor: T,
) -> Result<T, Error> {
    check_positive("total_temperature", total_temperature)?;
    check_mach(mach)?;
    check_recovery(recovery_factor)?;
    let f = heat(1.0, mach.to_f64(), recovery_factor.to_f64());
    finite(T::from_f64(total_temperature.to_f64() / f))
}

/// Gives metres per second from knots (1852/3600, exact).
///
/// Units: `knots` in kt; the result is in m/s. Valid range: finite.
/// Citation: the international nautical mile, 1852 m (definition).
///
/// # Usage
///
/// Use before the functions of this module.
///
/// # Errors
///
/// [`Error::InvalidInput`] when `knots` is not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::knots_to_ms;
/// assert!((knots_to_ms(3600.0_f64).unwrap() - 1852.0).abs() < 1e-9);
/// ```
///
/// # See also
///
/// - [`feet_to_m`] — the length helper.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#knots_to_ms`.
///
/// Complete: the method page gives the definition.
pub fn knots_to_ms<T: Float>(knots: T) -> Result<T, Error> {
    check_finite("knots", knots)?;
    finite(T::from_f64(knots.to_f64() * 1852.0 / 3600.0))
}

/// Gives metres from feet (0.3048, exact).
///
/// Units: `feet` in ft; the result is in m. Valid range: finite.
/// Citation: the international foot, 0.3048 m (definition).
///
/// # Usage
///
/// Use to turn a flight level into an altitude for [`standard_atmosphere`].
///
/// # Errors
///
/// [`Error::InvalidInput`] when `feet` is not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::feet_to_m;
/// assert!((feet_to_m(1000.0_f64).unwrap() - 304.8).abs() < 1e-9);
/// ```
///
/// # See also
///
/// - [`knots_to_ms`] — the speed helper.
///
/// # References
///
/// Method: `docs/methods/airspeed.md#feet_to_m`.
///
/// Complete: the method page gives the definition.
pub fn feet_to_m<T: Float>(feet: T) -> Result<T, Error> {
    check_finite("feet", feet)?;
    finite(T::from_f64(feet.to_f64() * 0.3048))
}

/// The standard `(T, P)` at an altitude, as `f64`.
fn tp_at<T: Float>(h: T) -> Result<(f64, f64), Error> {
    let [t, p, _, _] = standard_atmosphere(h)?;
    Ok((t.to_f64(), p.to_f64()))
}

/// Gives the impact pressure of air at a standard altitude. See [`impact_pressure`].
///
/// Units: `mach` without unit, `altitude` in m (geopotential, -5000 to 84852); the result is in Pa.
/// Citation: as [`impact_pressure`] and [`standard_atmosphere`].
///
/// # Usage
///
/// Use when the pressure is not measured.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::impact_pressure_at_altitude;
/// assert_eq!(impact_pressure_at_altitude(0.0_f64, 0.0).unwrap(), 0.0);
/// ```
///
/// # See also
///
/// - [`impact_pressure`] — with a measured pressure.
///
/// # References
///
/// Same method as [`impact_pressure`](crate::impact_pressure). Not complete: same method as impact_pressure and it uses standard_atmosphere; the plain function is not complete.
pub fn impact_pressure_at_altitude<T: Float>(mach: T, altitude: T) -> Result<T, Error> {
    check_mach(mach)?;
    let (_, p) = tp_at(altitude)?;
    finite(T::from_f64(impact_f64(mach.to_f64(), p, GAMMA)))
}

/// Gives the calibrated airspeed of air at a standard altitude. See [`cas_from_mach`].
///
/// Units: `mach` without unit, `altitude` in m (geopotential, -5000 to 84852); the result is in
/// m/s.
/// Citation: as [`cas_from_mach`] and [`standard_atmosphere`].
///
/// # Usage
///
/// Use for a flight plan at a pressure altitude.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `mach` or an altitude out of range, or a result above `10 a0`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::cas_from_mach_at_altitude;
/// let v = cas_from_mach_at_altitude(0.0_f64, 5000.0).unwrap();
/// assert_eq!(v, 0.0);
/// ```
///
/// # See also
///
/// - [`cas_from_mach`] — with a measured pressure.
///
/// # References
///
/// Same method as [`cas_from_mach`](crate::cas_from_mach). Not complete: same method as cas_from_mach and it uses standard_atmosphere; the plain function is not complete.
pub fn cas_from_mach_at_altitude<T: Float>(mach: T, altitude: T) -> Result<T, Error> {
    check_mach(mach)?;
    let (_, p) = tp_at(altitude)?;
    finite(T::from_f64(cas_from_mach_f64(mach.to_f64(), p)?))
}

/// Gives the Mach number from the calibrated airspeed at a standard altitude.
///
/// Units: `cas` in m/s, `altitude` in m (geopotential, -5000 to 84852); the result has no unit.
/// Citation: as [`mach_from_cas`] and [`standard_atmosphere`].
///
/// # Usage
///
/// Use for a flight plan at a pressure altitude.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::mach_from_cas_at_altitude;
/// let m = mach_from_cas_at_altitude(100.0_f64, 0.0).unwrap();
/// assert!((m - 0.2938).abs() < 1e-3);
/// ```
///
/// # See also
///
/// - [`mach_from_cas`] — with a measured pressure.
///
/// # References
///
/// Same method as [`mach_from_cas`](crate::mach_from_cas). Not complete: same method as mach_from_cas and it uses standard_atmosphere; the plain function is not complete.
pub fn mach_from_cas_at_altitude<T: Float>(cas: T, altitude: T) -> Result<T, Error> {
    check_nonneg("cas", cas)?;
    let (_, p) = tp_at(altitude)?;
    finite(T::from_f64(mach_from_cas_f64(cas.to_f64(), p)?))
}

/// Gives the true airspeed from the Mach number at a standard altitude.
///
/// Units: `mach` without unit, `altitude` in m (geopotential, -5000 to 84852); the result is in
/// m/s.
/// Citation: as [`tas_from_mach`] and [`standard_atmosphere`].
///
/// # Usage
///
/// Use for a flight plan at a pressure altitude.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::tas_from_mach_at_altitude;
/// let v = tas_from_mach_at_altitude(1.0_f64, 0.0).unwrap();
/// assert!((v - 340.294).abs() < 1e-3);
/// ```
///
/// # See also
///
/// - [`tas_from_mach`] — with a measured temperature.
///
/// # References
///
/// Same method as [`tas_from_mach`](crate::tas_from_mach). Not complete: same method as tas_from_mach and it uses standard_atmosphere.
pub fn tas_from_mach_at_altitude<T: Float>(mach: T, altitude: T) -> Result<T, Error> {
    check_mach(mach)?;
    let (t, _) = tp_at(altitude)?;
    finite(T::from_f64(mach.to_f64() * sound(t)))
}

/// Gives the true airspeed from the calibrated airspeed at a standard altitude.
///
/// Units: `cas` in m/s, `altitude` in m (geopotential, -5000 to 84852); the result is in m/s.
/// Citation: as [`tas_from_cas`] and [`standard_atmosphere`].
///
/// # Usage
///
/// Use for a flight plan at a pressure altitude.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::tas_from_cas_at_altitude;
/// let v = tas_from_cas_at_altitude(100.0_f64, 0.0).unwrap();
/// assert!((v - 100.0).abs() < 1e-9);
/// ```
///
/// # See also
///
/// - [`tas_from_cas`] — with measured values.
///
/// # References
///
/// Same method as [`tas_from_cas`](crate::tas_from_cas). Not complete: same method as tas_from_cas and it uses standard_atmosphere; the plain function is not complete.
pub fn tas_from_cas_at_altitude<T: Float>(cas: T, altitude: T) -> Result<T, Error> {
    check_nonneg("cas", cas)?;
    let (t, p) = tp_at(altitude)?;
    let m = mach_from_cas_f64(cas.to_f64(), p)?;
    finite(T::from_f64(m * sound(t)))
}

/// Gives the calibrated airspeed from the true airspeed at a standard altitude.
///
/// Units: `tas` in m/s, `altitude` in m (geopotential, -5000 to 84852); the result is in m/s.
/// Citation: as [`cas_from_tas`] and [`standard_atmosphere`].
///
/// # Usage
///
/// Use for a flight plan at a pressure altitude.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `tas`, an altitude out of range or a result above `10 a0`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::cas_from_tas_at_altitude;
/// let v = cas_from_tas_at_altitude(100.0_f64, 0.0).unwrap();
/// assert!((v - 100.0).abs() < 1e-9);
/// ```
///
/// # See also
///
/// - [`cas_from_tas`] — with measured values.
///
/// # References
///
/// Same method as [`cas_from_tas`](crate::cas_from_tas). Not complete: same method as cas_from_tas and it uses standard_atmosphere; the plain function is not complete.
pub fn cas_from_tas_at_altitude<T: Float>(tas: T, altitude: T) -> Result<T, Error> {
    check_nonneg("tas", tas)?;
    let (t, p) = tp_at(altitude)?;
    finite(T::from_f64(cas_from_mach_f64(tas.to_f64() / sound(t), p)?))
}

/// Gives the equivalent airspeed from the calibrated airspeed at a standard altitude.
///
/// Units: `cas` in m/s, `altitude` in m (geopotential, -5000 to 84852); the result is in m/s.
/// Citation: as [`eas_from_cas`] and [`standard_atmosphere`].
///
/// # Usage
///
/// Use for a load check at a pressure altitude.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::eas_from_cas_at_altitude;
/// let v = eas_from_cas_at_altitude(100.0_f64, 0.0).unwrap();
/// assert!((v - 100.0).abs() < 1e-9);
/// ```
///
/// # See also
///
/// - [`eas_from_cas`] — with a measured pressure.
///
/// # References
///
/// Same method as [`eas_from_cas`](crate::eas_from_cas). Not complete: same method as eas_from_cas and it uses standard_atmosphere; the plain function is not complete.
pub fn eas_from_cas_at_altitude<T: Float>(cas: T, altitude: T) -> Result<T, Error> {
    check_nonneg("cas", cas)?;
    let (_, p) = tp_at(altitude)?;
    let m = mach_from_cas_f64(cas.to_f64(), p)?;
    finite(T::from_f64(a0() * m * libm::sqrt(p / P0)))
}

/// Gives the dynamic pressure of air at a standard altitude. See [`dynamic_pressure`].
///
/// Units: `mach` without unit, `altitude` in m (geopotential, -5000 to 84852); the result is in Pa.
/// Citation: as [`dynamic_pressure`] and [`standard_atmosphere`].
///
/// # Usage
///
/// Use when the static pressure is not measured.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::dynamic_pressure_at_altitude;
/// let q = dynamic_pressure_at_altitude(1.0_f64, 0.0).unwrap();
/// assert!((q - 70927.5).abs() < 1e-6);
/// ```
///
/// # See also
///
/// - [`dynamic_pressure`] — with a measured pressure.
///
/// # References
///
/// Same method as [`dynamic_pressure`](crate::dynamic_pressure). Not complete: same method as dynamic_pressure and it uses standard_atmosphere.
pub fn dynamic_pressure_at_altitude<T: Float>(mach: T, altitude: T) -> Result<T, Error> {
    check_mach(mach)?;
    let (_, p) = tp_at(altitude)?;
    let m = mach.to_f64();
    finite(T::from_f64(GAMMA / 2.0 * p * m * m))
}

/// The result of an uncertain form: value, gradient and the standard deviations.
fn finish<T: Float, const N: usize>(
    value: T,
    gradient: [f64; N],
    inputs: &Inputs<N>,
) -> Result<Uncertain<T>, UncertainError> {
    let corr = corr_f64::<T, N>(None)?;
    Ok(assemble(value, gradient, inputs, &corr, false)?.output)
}

/// A range from `lo` up, with `lo` excluded when `open`.
const fn from(lo: f64, open: bool) -> Range {
    Range {
        lo,
        hi: f64::INFINITY,
        lo_open: open,
    }
}

/// Gives the Mach number from measured `qc` and static pressure, with its standard deviation.
///
/// First-order rule: `dM/dqc = 1 / (P f'(M))` and `dM/dP = -(qc/P) / (P f'(M))`, with
/// `f = qc/P` as a function of `M`; the slope is continuous at `M = 1`. The value is the plain
/// result, bit for bit. At `M = 0` the slope is not finite and the call gives `Unavailable` when
/// an input has an uncertainty.
///
/// Units: Pa for both inputs; the result has no unit.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`mach_from_impact_pressure`].
///
/// # Errors
///
/// `Plain` with the error of the plain call; `Unavailable` at Mach 0.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::mach_from_impact_pressure_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = mach_from_impact_pressure_u(m(13861.45_f64, 50.0), m(26436.0, 50.0)).unwrap();
/// assert!((r.value - 0.8).abs() < 1e-6 && r.std_dev > 0.0);
/// ```
///
/// # See also
///
/// - [`mach_from_impact_pressure`] — the plain call.
///
/// # References
///
/// Same method as [`mach_from_impact_pressure`](crate::mach_from_impact_pressure). Not complete: same method as mach_from_impact_pressure; the plain function is not complete.
pub fn mach_from_impact_pressure_u<T: Float>(
    qc: Measured<T>,
    static_pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let value = mach_from_impact_pressure(qc.value(), static_pressure.value())?;
    let names = ["qc", "static_pressure"];
    let sd = std_devs_of(&names, &[qc.std_dev(), static_pressure.std_dev()])?;
    let (q, p, m) = (
        qc.value().to_f64(),
        static_pressure.value().to_f64(),
        value.to_f64(),
    );
    let slope = qc_ratio_slope(m, GAMMA);
    let g = [1.0 / (p * slope), -(q / p) / (p * slope)];
    let inputs = Inputs {
        names,
        values: [q, p],
        std_devs: sd,
        ranges: [from(0.0, false), from(0.0, true)],
    };
    finish(value, g, &inputs)
}

/// Gives the calibrated airspeed from measured Mach number and static pressure, with its
/// standard deviation.
///
/// First-order rule: `CAS = a0 M'(x)` with `x = (P/P0) f(M)`; so
/// `dCAS/dM = a0 (P/P0) f'(M) / f'(M')` and `dCAS/dP = a0 (f(M)/P0) / f'(M')`. The value is the
/// plain result, bit for bit.
///
/// Units: Mach without unit, pressure in Pa; the result is in m/s.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`cas_from_mach`].
///
/// # Errors
///
/// `Plain` with the error of the plain call; `Unavailable` at Mach 0.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::cas_from_mach_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = cas_from_mach_u(m(0.8_f64, 0.01), m(26436.0, 100.0)).unwrap();
/// assert!((r.value - 146.984325607764).abs() < 1e-3 && r.std_dev > 0.0);
/// ```
///
/// # See also
///
/// - [`cas_from_mach`] — the plain call.
///
/// # References
///
/// Same method as [`cas_from_mach`](crate::cas_from_mach). Not complete: same method as cas_from_mach; the plain function is not complete.
pub fn cas_from_mach_u<T: Float>(
    mach: Measured<T>,
    static_pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let value = cas_from_mach(mach.value(), static_pressure.value())?;
    let names = ["mach", "static_pressure"];
    let sd = std_devs_of(&names, &[mach.std_dev(), static_pressure.std_dev()])?;
    let (m, p) = (mach.value().to_f64(), static_pressure.value().to_f64());
    let mc = value.to_f64() / a0();
    let sc = qc_ratio_slope(mc, GAMMA);
    let g = [
        a0() * (p / P0) * qc_ratio_slope(m, GAMMA) / sc,
        a0() * (qc_ratio(m, GAMMA) / P0) / sc,
    ];
    let inputs = Inputs {
        names,
        values: [m, p],
        std_devs: sd,
        ranges: [from(0.0, false), from(0.0, true)],
    };
    finish(value, g, &inputs)
}

/// Gives the true airspeed from measured calibrated airspeed, static pressure and temperature,
/// with its standard deviation.
///
/// First-order rule: `M` from `x = (P0/P) f(CAS/a0)`; `dM/dCAS = (P0/P) f'(CAS/a0) / (a0 f'(M))`,
/// `dM/dP = -(x/P) / f'(M)`, and `TAS = M sqrt(g R T)`. The value is the plain result, bit for
/// bit.
///
/// Units: m/s, Pa and K; the result is in m/s.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`tas_from_cas`].
///
/// # Errors
///
/// `Plain` with the error of the plain call; `Unavailable` at Mach 0.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::tas_from_cas_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = tas_from_cas_u(m(150.0_f64, 1.0), m(26436.0, 100.0), m(223.15, 1.0)).unwrap();
/// assert!(r.value > 150.0 && r.std_dev > 0.0);
/// ```
///
/// # See also
///
/// - [`tas_from_cas`] — the plain call.
///
/// # References
///
/// Same method as [`tas_from_cas`](crate::tas_from_cas). Not complete: same method as tas_from_cas; the plain function is not complete.
pub fn tas_from_cas_u<T: Float>(
    cas: Measured<T>,
    static_pressure: Measured<T>,
    temperature: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let value = tas_from_cas(cas.value(), static_pressure.value(), temperature.value())?;
    let names = ["cas", "static_pressure", "temperature"];
    let sd = std_devs_of(
        &names,
        &[
            cas.std_dev(),
            static_pressure.std_dev(),
            temperature.std_dev(),
        ],
    )?;
    let (c, p, t) = (
        cas.value().to_f64(),
        static_pressure.value().to_f64(),
        temperature.value().to_f64(),
    );
    let a = sound(t);
    let m = value.to_f64() / a;
    let mc = c / a0();
    let x = qc_ratio(mc, GAMMA) * P0 / p;
    let sm = qc_ratio_slope(m, GAMMA);
    let dm_dcas = (P0 / p) * qc_ratio_slope(mc, GAMMA) / (a0() * sm);
    let dm_dpres = -(x / p) / sm;
    let g = [a * dm_dcas, a * dm_dpres, m * a / (2.0 * t)];
    let inputs = Inputs {
        names,
        values: [c, p, t],
        std_devs: sd,
        ranges: [from(0.0, false), from(0.0, true), from(0.0, true)],
    };
    finish(value, g, &inputs)
}

/// Gives the total temperature from measured static temperature, Mach number and recovery factor,
/// with its standard deviation.
///
/// First-order rule: `dTt/dT = 1 + r (g-1)/2 M^2`, `dTt/dM = T r (g-1) M`,
/// `dTt/dr = T (g-1)/2 M^2`. The value is the plain result, bit for bit.
///
/// Units: K, Mach without unit, factor without unit; the result is in K.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`total_temperature`].
///
/// # Errors
///
/// `Plain` with the error of the plain call.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::airspeed::total_temperature_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = total_temperature_u(m(223.15_f64, 0.5), m(0.8, 0.01), m(1.0, 0.0)).unwrap();
/// assert!((r.value - 251.7132).abs() < 1e-9 && r.std_dev > 0.0);
/// ```
///
/// # See also
///
/// - [`total_temperature`] — the plain call.
///
/// # References
///
/// Same method as [`total_temperature`](crate::total_temperature).
pub fn total_temperature_u<T: Float>(
    static_temperature: Measured<T>,
    mach: Measured<T>,
    recovery_factor: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let value = total_temperature(
        static_temperature.value(),
        mach.value(),
        recovery_factor.value(),
    )?;
    let names = ["static_temperature", "mach", "recovery_factor"];
    let sd = std_devs_of(
        &names,
        &[
            static_temperature.std_dev(),
            mach.std_dev(),
            recovery_factor.std_dev(),
        ],
    )?;
    let (t, m, r) = (
        static_temperature.value().to_f64(),
        mach.value().to_f64(),
        recovery_factor.value().to_f64(),
    );
    let k = GAMMA - 1.0;
    let g = [heat(1.0, m, r), t * r * k * m, t * k / 2.0 * m * m];
    let inputs = Inputs {
        names,
        values: [t, m, r],
        std_devs: sd,
        ranges: [from(0.0, true), from(0.0, false), {
            Range {
                lo: 0.0,
                hi: 1.0,
                lo_open: false,
            }
        }],
    };
    finish(value, g, &inputs)
}
