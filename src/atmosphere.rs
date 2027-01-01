//! The 1976 standard atmosphere to 84852 m (geopotential), the geopotential height, the pressure
//! and density altitudes, and the Prandtl-Glauert correction.
//!
//! Units: altitudes in m, temperature in K, pressure in Pa, density in kg/m^3, speed of sound in
//! m/s. The model has 7 layers with a constant temperature gradient `L_b` (K/m) above the base
//! altitude `H_b` (m): 0 m: -0.0065; 11000: 0; 20000: 0.001; 32000: 0.0028; 47000: 0; 51000:
//! -0.0028; 71000: -0.002; the top is 84852 m. The base values are T = 288.15 K and
//! P = 101325 Pa at 0 m. In a layer, `T = T_b + L_b (H - H_b)`; for `L_b != 0` the pressure is
//! `P = P_b (T_b / T)^(g0 M / (R L_b))`, else `P = P_b exp(-g0 M (H - H_b) / (R T_b))`.
//! The base pressures of the upper layers are computed from the layers below; none is typed.
//!
//! Constants: `g0 = 9.80665 m/s^2`, `M = 0.0289644 kg/mol` and `R = 8.31432 J/(mol K)`. The
//! value of `R` is the value of the 1976 standard, not the present CODATA value. The density is
//! `P M / (R T)` and the speed of sound is `sqrt(1.4 R T / M)`.
//!
//! The work is done in `f64` through `libm`; for `f32` the result is the `f64` result rounded.
//! Valid range of the altitude: -5000 m to 84852 m; outside it the functions give an error.
//!
//! Source: U.S. Standard Atmosphere 1976 (NOAA, NASA, USAF), as given in the Wikipedia article
//! "U.S. Standard Atmosphere" (read 2026-12-24). Written from the equations of the task text.

use crate::error::{Error, check_finite, check_in, check_positive, finite, invalid};
use crate::float::Float;

/// Gravity of the standard, m/s^2.
const G0: f64 = 9.80665;
/// Molar mass of air, kg/mol.
pub(crate) const MOLAR_MASS: f64 = 0.028_964_4;
/// Gas constant of the 1976 standard, J/(mol K) (not the CODATA value).
pub(crate) const GAS_R: f64 = 8.314_32;
/// Ratio of the specific heats of air.
pub(crate) const GAMMA: f64 = 1.4;
/// Sea-level temperature, K.
pub(crate) const T0: f64 = 288.15;
/// Sea-level pressure, Pa.
pub(crate) const P0: f64 = 101_325.0;
/// Lowest altitude, m.
const H_MIN: f64 = -5000.0;
/// Top of the model, m.
const H_MAX: f64 = 84_852.0;
/// The first layer.
const FIRST: (f64, f64) = (0.0, -0.0065);
/// Base altitude (m) and temperature gradient (K/m) of each layer.
const LAYERS: [(f64, f64); 7] = [
    FIRST,
    (11_000.0, 0.0),
    (20_000.0, 0.001),
    (32_000.0, 0.0028),
    (47_000.0, 0.0),
    (51_000.0, -0.0028),
    (71_000.0, -0.002),
];

/// Temperature and pressure after `dh` metres in a layer of gradient `l` from the state `(t, p)`.
fn advance(t: f64, p: f64, l: f64, dh: f64) -> (f64, f64) {
    let t1 = t + l * dh;
    if l.abs() <= 0.0 {
        (t1, p * libm::exp(-G0 * MOLAR_MASS * dh / (GAS_R * t)))
    } else {
        (t1, p * libm::pow(t / t1, G0 * MOLAR_MASS / (GAS_R * l)))
    }
}

/// The base state `(H_b, L_b, T_b, P_b)` of layer `i` (the last layer for a larger `i`).
fn base(i: usize) -> (f64, f64, f64, f64) {
    let (mut t, mut p) = (T0, P0);
    let mut cur = FIRST;
    for (k, (lo, hi)) in LAYERS.iter().zip(LAYERS.iter().skip(1)).enumerate() {
        if k >= i {
            break;
        }
        (t, p) = advance(t, p, lo.1, hi.0 - lo.0);
        cur = *hi;
    }
    (cur.0, cur.1, t, p)
}

/// The state `(T, P)` at altitude `h` (m), `h` in range.
fn state_at(h: f64) -> (f64, f64) {
    let idx = LAYERS
        .iter()
        .take_while(|l| l.0 <= h)
        .count()
        .saturating_sub(1);
    let (hb, l, tb, pb) = base(idx);
    advance(tb, pb, l, h - hb)
}

fn density_of(t: f64, p: f64) -> f64 {
    p * MOLAR_MASS / (GAS_R * t)
}

/// Finds the layer whose base has `key >= target` and the largest altitude; `key` falls with
/// altitude. Returns the altitude of the target inside that layer.
fn invert(target: f64, key: fn(f64, f64) -> f64, density: bool) -> f64 {
    let mut idx = 0;
    for i in 1..LAYERS.len() {
        let (_, _, t, p) = base(i);
        if key(t, p) >= target {
            idx = i;
        }
    }
    let (hb, l, tb, pb) = base(idx);
    let ratio = target / key(tb, pb);
    if l.abs() <= 0.0 {
        hb - GAS_R * tb * libm::log(ratio) / (G0 * MOLAR_MASS)
    } else {
        let n = G0 * MOLAR_MASS / (GAS_R * l);
        // P ~ T^-n; rho ~ T^-(n + 1).
        let e = if density { n + 1.0 } else { n };
        let t = tb * libm::pow(ratio, -1.0 / e);
        hb + (t - tb) / l
    }
}

fn pressure_key(_t: f64, p: f64) -> f64 {
    p
}

/// Gives the standard air state at an altitude: temperature, pressure, density and speed of sound.
///
/// Layers of the 1976 standard to 84852 m, `T = T_b + L_b (H - H_b)` and the pressure law of the
/// module doc; `R = 8.31432 J/(mol K)` (the standard, not CODATA).
///
/// Units: `h` is the geopotential altitude in m; the result is `[T, P, rho, a]` in K, Pa, kg/m^3
/// and m/s. Valid range: `h` finite, -5000 m to 84852 m.
/// Citation: U.S. Standard Atmosphere 1976, as in the Wikipedia article (read 2026-12-24).
///
/// # Usage
///
/// Use to get air density and speed of sound at an altitude for an airfoil case.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `h` that is NaN, infinite or outside the range.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::atmosphere::standard_atmosphere;
/// let [t, p, rho, a] = standard_atmosphere(0.0_f64).unwrap();
/// assert!((t - 288.15).abs() < 1e-12 && (p - 101325.0).abs() < 1e-9);
/// assert!((rho - 1.225).abs() < 1e-3 && (a - 340.29).abs() < 0.01);
/// ```
///
/// # How it fits
///
/// Give `rho` and `a` to the airfoil functions; [`pressure_altitude`] and [`density_altitude`]
/// are the inverses. Method: see
/// [standard atmosphere](https://en.wikipedia.org/wiki/U.S._Standard_Atmosphere).
///
/// # See also
///
/// - [`geopotential_altitude`] — from a geometric altitude.
///
/// # References
///
/// Method: `docs/methods/atmosphere.md#standard_atmosphere`.
///
/// Not complete: the source was not read with a locator (read: via). NOAA and others (1976), missing; read: via.
pub fn standard_atmosphere<T: Float>(h: T) -> Result<[T; 4], Error> {
    check_in("h", h, T::from_f64(H_MIN), T::from_f64(H_MAX))?;
    let (t, p) = state_at(h.to_f64());
    let rho = density_of(t, p);
    let a = libm::sqrt(GAMMA * GAS_R * t / MOLAR_MASS);
    Ok([
        finite(T::from_f64(t))?,
        finite(T::from_f64(p))?,
        finite(T::from_f64(rho))?,
        finite(T::from_f64(a))?,
    ])
}

/// Turns a geometric altitude into the geopotential altitude, `H = r0 z / (r0 + z)`.
///
/// Units: `z` in m, `r0` in m (the standard uses 6356766 m; it is an argument here); the result
/// is in m. Valid range: `r0 > 0` finite, `z` finite and `z > -r0`.
/// Citation: U.S. Standard Atmosphere 1976, as in the Wikipedia article (read 2026-12-24).
///
/// # Usage
///
/// Use before [`standard_atmosphere`] when you know the height above the sea.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `r0` or `z`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::atmosphere::geopotential_altitude;
/// let h = geopotential_altitude(10_000.0_f64, 6_356_766.0).unwrap();
/// assert!((h - 9_984.3).abs() < 0.1);
/// ```
///
/// # How it fits
///
/// [`geometric_altitude`] is the inverse. Method: see
/// [geopotential height](https://en.wikipedia.org/wiki/Geopotential_height).
///
/// # See also
///
/// - [`geometric_altitude`] — the inverse.
///
/// # References
///
/// Method: `docs/methods/atmosphere.md#geopotential_altitude`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn geopotential_altitude<T: Float>(z: T, r0: T) -> Result<T, Error> {
    check_positive("r0", r0)?;
    check_finite("z", z)?;
    if z <= -r0 {
        return Err(invalid("z", "must be greater than -r0"));
    }
    finite(r0 * z / (r0 + z))
}

/// Turns a geopotential altitude into the geometric altitude, `z = r0 H / (r0 - H)`.
///
/// Units: `h` in m, `r0` in m; the result is in m. Valid range: `r0 > 0` finite, `h` finite and
/// `h < r0`.
/// Citation: U.S. Standard Atmosphere 1976, as in the Wikipedia article (read 2026-12-24).
///
/// # Usage
///
/// Use to turn a result of [`pressure_altitude`] into a height above the sea.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `r0` or `h`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::atmosphere::{geometric_altitude, geopotential_altitude};
/// let h = geopotential_altitude(10_000.0_f64, 6_356_766.0).unwrap();
/// let z = geometric_altitude(h, 6_356_766.0).unwrap();
/// assert!((z - 10_000.0).abs() < 1e-6);
/// ```
///
/// # How it fits
///
/// The inverse of [`geopotential_altitude`]. Method: see
/// [geopotential height](https://en.wikipedia.org/wiki/Geopotential_height).
///
/// # See also
///
/// - [`geopotential_altitude`] — the forward map.
///
/// # References
///
/// Method: `docs/methods/atmosphere.md#geometric_altitude`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn geometric_altitude<T: Float>(h: T, r0: T) -> Result<T, Error> {
    check_positive("r0", r0)?;
    check_finite("h", h)?;
    if h >= r0 {
        return Err(invalid("h", "must be less than r0"));
    }
    finite(r0 * h / (r0 - h))
}

/// Gives the geopotential altitude at which the standard pressure is `p`.
///
/// The closed-form inverse of the pressure law in each layer.
///
/// Units: `p` in Pa; the result is in m. Valid range: `p` finite, from the pressure at 84852 m
/// to the pressure at -5000 m.
/// Citation: U.S. Standard Atmosphere 1976, as in the Wikipedia article (read 2026-12-24).
///
/// # Usage
///
/// Use to turn an altimeter pressure into an altitude.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `p` that is not finite or outside the range.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::atmosphere::{pressure_altitude, standard_atmosphere};
/// let [_, p, _, _] = standard_atmosphere(5000.0_f64).unwrap();
/// assert!((pressure_altitude(p).unwrap() - 5000.0).abs() < 1e-6);
/// ```
///
/// # How it fits
///
/// The inverse of the pressure of [`standard_atmosphere`].
///
/// # See also
///
/// - [`density_altitude`] — the same for the density.
///
/// # References
///
/// Method: `docs/methods/atmosphere.md#pressure_altitude`.
///
/// Not complete: depends on `standard_atmosphere`, which is not complete. NOAA and others (1976), missing; read: via.
pub fn pressure_altitude<T: Float>(p: T) -> Result<T, Error> {
    check_positive("p", p)?;
    let pv = p.to_f64();
    if pv > state_at(H_MIN).1 || pv < state_at(H_MAX).1 {
        return Err(invalid("p", "is outside its stated range"));
    }
    finite(T::from_f64(invert(pv, pressure_key, false)))
}

/// Gives the geopotential altitude at which the standard density is `rho`.
///
/// The closed-form inverse of the density in each layer.
///
/// Units: `rho` in kg/m^3; the result is in m. Valid range: `rho` finite, from the density at
/// 84852 m to the density at -5000 m.
/// Citation: U.S. Standard Atmosphere 1976, as in the Wikipedia article (read 2026-12-24).
///
/// # Usage
///
/// Use to turn a measured air density into the altitude of the standard air.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `rho` that is not finite or outside the range.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::atmosphere::{density_altitude, standard_atmosphere};
/// let [_, _, rho, _] = standard_atmosphere(30_000.0_f64).unwrap();
/// assert!((density_altitude(rho).unwrap() - 30_000.0).abs() < 1e-5);
/// ```
///
/// # How it fits
///
/// The inverse of the density of [`standard_atmosphere`].
///
/// # See also
///
/// - [`pressure_altitude`] — the same for the pressure.
///
/// # References
///
/// Method: `docs/methods/atmosphere.md#density_altitude`.
///
/// Not complete: depends on `standard_atmosphere`, which is not complete. NOAA and others (1976), missing; read: via.
pub fn density_altitude<T: Float>(rho: T) -> Result<T, Error> {
    check_positive("rho", rho)?;
    let rv = rho.to_f64();
    let (t_lo, p_lo) = state_at(H_MIN);
    let (t_hi, p_hi) = state_at(H_MAX);
    if rv > density_of(t_lo, p_lo) || rv < density_of(t_hi, p_hi) {
        return Err(invalid("rho", "is outside its stated range"));
    }
    finite(T::from_f64(invert(rv, density_of, true)))
}

/// Corrects a pressure coefficient or a lift slope for compressibility, `value / sqrt(1 - M^2)`.
///
/// This is a linear theory for thin bodies below the critical Mach number. It does not hold
/// near `M = 1`.
///
/// Units: `value` is non-dimensional (a pressure coefficient or a lift slope); `mach` is
/// non-dimensional. Valid range: `value` finite, `0 <= mach < 1`.
/// Citation: Prandtl-Glauert rule; no source text was read (`read: none`).
///
/// # Usage
///
/// Use to scale an incompressible `cp` or lift slope to a subsonic Mach number.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad `value` or a `mach` outside `[0, 1)`; [`Error::NotFinite`]
/// for an overflow.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::atmosphere::prandtl_glauert;
/// let v = prandtl_glauert(-0.6_f64, 0.6).unwrap();
/// assert!((v + 0.75).abs() < 1e-12);
/// ```
///
/// # How it fits
///
/// Apply it to the output of the incompressible methods of this crate, with the Mach number
/// from [`standard_atmosphere`] speed of sound.
///
/// # See also
///
/// - [`standard_atmosphere`] — gives the speed of sound.
///
/// # References
///
/// Method: `docs/methods/atmosphere.md#prandtl_glauert`.
///
/// Not complete: no source was read and no full derivation is written.
pub fn prandtl_glauert<T: Float>(value: T, mach: T) -> Result<T, Error> {
    check_finite("value", value)?;
    check_in("mach", mach, T::ZERO, T::ONE)?;
    if mach >= T::ONE {
        return Err(invalid("mach", "must be less than 1"));
    }
    finite(value / (T::ONE - mach * mach).sqrt())
}

#[rustfmt::skip]
#[path = "generated/atmosphere.rs"]
mod forms;
pub use forms::*;

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn base_pressures_continue() {
        let b = base(3);
        let (t, p) = state_at(32_000.0);
        assert!((t - b.2).abs() < 1e-9 && (p / b.3 - 1.0).abs() < 1e-12);
    }
}
