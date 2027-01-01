//! Thwaites' integral method for the laminar boundary layer: momentum thickness from an
//! edge-velocity distribution, the pressure-gradient parameter, and the Cebeci and Bradshaw
//! fits of the shear correlation `l(lambda)` and the shape factor `H(lambda)`.
//!
//! Units: lengths in one length unit, velocities in length per time, `nu` in length squared
//! per time, so `lambda` is non-dimensional. The correlations are for laminar,
//! incompressible flow with a smooth wall.
//!
//! Sources: B. Thwaites, "Approximate calculation of the laminar boundary layer",
//! Aeronautical Quarterly 1 (1949) 245-280; T. Cebeci and P. Bradshaw, Momentum Transfer in
//! Boundary Layers (1977), the fits for `l` and `H`. Written from the published formulas.

use crate::error::{Error, check_finite, check_in, check_positive, finite, invalid};
use crate::float::Float;

/// Lowest `lambda` of the correlations (laminar separation is near -0.09).
const LAMBDA_MIN: f64 = -0.09;
/// Highest `lambda` of the correlations.
const LAMBDA_MAX: f64 = 0.1;

/// Estimates how thick the slow layer of air on a wall is, from the air speed along the wall (the
/// momentum thickness of a laminar boundary layer).
///
/// The momentum thickness `theta` at the last station of an edge-velocity distribution,
/// `theta^2 = 0.45 nu / U^6 * integral(U^5 dx)` (Thwaites 1949), by the trapezoid rule.
///
/// Units: `x` in length, `u` in length per time, `nu` in length squared per time; the result
/// is a length. Valid range: at least 2 stations, `x[0] == 0` and `x` strictly increasing,
/// `u` finite and greater than 0, `nu > 0`; the layer starts at `x[0]` with no thickness.
/// Citation: Thwaites (1949), Aeronautical Quarterly 1, 245-280.
///
/// # Usage
///
/// Use to get the momentum thickness at the end of a surface from its edge-velocity distribution.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad input, [`Error::NotFinite`] for an overflow.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::thwaites_theta;
/// // Flat plate, U = 10, nu = 1.5e-5: Blasius gives theta = 0.664 sqrt(nu x / U).
/// let x = [0.0_f64, 0.5, 1.0];
/// let u = [10.0_f64; 3];
/// let th = thwaites_theta(&x, &u, 1.5e-5).unwrap();
/// assert!((th / (0.664 * (1.5e-5_f64 * 1.0 / 10.0).sqrt()) - 1.0).abs() < 0.02);
/// ```
///
/// # How it fits
///
/// Call [`thwaites_lambda`] next with the thickness that this function returns. Then use
/// [`thwaites_l_cb`] and [`thwaites_h_cb`] for the wall shear and the shape factor. Method: see
/// [boundary layer](https://en.wikipedia.org/wiki/Boundary_layer).
///
/// # See also
///
/// - [`thwaites_lambda`] — pressure-gradient parameter from theta.
///
/// # References
///
/// Method: `docs/methods/thwaites.md#thwaites_theta`.
///
/// Not complete: the source was not read with a locator (read: none). Thwaites (1949), missing; read: none.
pub fn thwaites_theta<T: Float>(x: &[T], u: &[T], nu: T) -> Result<T, Error> {
    check_positive("nu", nu)?;
    if x.len() != u.len() || x.len() < 2 {
        return Err(invalid("x", "x and u need the same length, at least 2"));
    }
    let mut integral = T::ZERO;
    let mut prev: Option<(T, T)> = None;
    for (&xi, &ui) in x.iter().zip(u.iter()) {
        check_finite("x", xi)?;
        check_positive("u", ui)?;
        let f = {
            let u2 = ui * ui;
            u2 * u2 * ui
        };
        match prev {
            None => {
                if xi != T::ZERO {
                    return Err(invalid("x", "the first station must be 0"));
                }
            }
            Some((xp, fp)) => {
                if xi <= xp {
                    return Err(invalid("x", "must be strictly increasing"));
                }
                integral = integral + (xi - xp) * (f + fp) * T::HALF;
            }
        }
        prev = Some((xi, f));
    }
    let u_end = u.last().copied().unwrap_or(T::ONE);
    let u3 = u_end * u_end * u_end;
    let theta2 = T::from_f64(0.45) * nu * integral / (u3 * u3);
    finite(theta2.sqrt())
}

/// Computes the pressure-gradient number of Thwaites from the layer thickness, the viscosity and
/// the change of air speed along the wall.
///
/// The Thwaites parameter `lambda = theta^2 / nu * dU/dx`.
///
/// Units: `theta` in length, `nu` in length squared per time, `dudx` in 1 per time; the result
/// is non-dimensional. Valid range: `theta >= 0` and finite, `nu > 0`, `dudx` finite.
/// Citation: Thwaites (1949), Aeronautical Quarterly 1, 245-280. A stagnation point `U = a x`
/// has `lambda = 0.075`.
///
/// # Usage
///
/// Use after `thwaites_theta` to get lambda at a station.
///
/// # Errors
///
/// [`Error::InvalidInput`] for a bad input, [`Error::NotFinite`] for an overflow.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::thwaites_lambda;
/// // theta^2 = 0.075 nu / a at a stagnation point, so lambda = 0.075.
/// let (nu, a) = (1.0e-5_f64, 2.0);
/// let l = thwaites_lambda((0.075 * nu / a).sqrt(), nu, a).unwrap();
/// assert!((l - 0.075).abs() < 1e-12);
/// ```
///
/// # How it fits
///
/// The thickness comes from [`thwaites_theta`]. The result is the input of [`thwaites_l_cb`] and
/// [`thwaites_h_cb`]. Method: see [boundary layer](https://en.wikipedia.org/wiki/Boundary_layer).
///
/// # See also
///
/// - [`thwaites_theta`] — momentum thickness.
/// - [`thwaites_l_cb`] — shear correlation.
///
/// # References
///
/// Method: `docs/methods/thwaites.md#thwaites_lambda`.
///
/// Complete: the method page gives the definition.
pub fn thwaites_lambda<T: Float>(theta: T, nu: T, dudx: T) -> Result<T, Error> {
    check_finite("theta", theta)?;
    if theta < T::ZERO {
        return Err(invalid("theta", "must not be negative"));
    }
    check_positive("nu", nu)?;
    check_finite("dudx", dudx)?;
    finite(theta * theta / nu * dudx)
}

/// Gives the wall-shear correlation of a laminar boundary layer from the pressure-gradient number
/// of Thwaites.
///
/// The shear correlation `l(lambda) = theta tau_w / (mu U)`, Cebeci and Bradshaw (1977) fit:
/// `0.22 + 1.402 L + 0.018 L / (L + 0.107)` for `L >= 0`, `0.22 + 1.57 L - 1.8 L^2` for `L < 0`.
///
/// Non-dimensional. Valid range: `lambda` in `[-0.09, 0.1]`.
/// Citation: Cebeci and Bradshaw (1977), Momentum Transfer in Boundary Layers.
///
/// # Usage
///
/// Use to get the shear correlation from lambda.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `lambda` outside the range or not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::thwaites_l_cb;
/// assert!((thwaites_l_cb(0.0_f64).unwrap() - 0.22).abs() < 1e-15);
/// ```
///
/// # How it fits
///
/// Take the input from [`thwaites_lambda`]. For the shape of the speed profile use
/// [`thwaites_h_cb`] with the same input. Method: see [boundary
/// layer](https://en.wikipedia.org/wiki/Boundary_layer).
///
/// # See also
///
/// - [`thwaites_h_cb`] — shape factor.
/// - [`thwaites_lambda`] — the parameter.
///
/// # References
///
/// Method: `docs/methods/thwaites.md#thwaites_l_cb`.
///
/// Not complete: the source was not read with a locator (read: none). Cebeci and others (1977), missing; read: none; Thwaites (1949), missing; read: none.
pub fn thwaites_l_cb<T: Float>(lambda: T) -> Result<T, Error> {
    check_in(
        "lambda",
        lambda,
        T::from_f64(LAMBDA_MIN),
        T::from_f64(LAMBDA_MAX),
    )?;
    let l = T::from_f64(0.22);
    let v = if lambda >= T::ZERO {
        l + T::from_f64(1.402) * lambda
            + T::from_f64(0.018) * lambda / (lambda + T::from_f64(0.107))
    } else {
        l + T::from_f64(1.57) * lambda - T::from_f64(1.8) * lambda * lambda
    };
    finite(v)
}

/// Gives the shape factor of a laminar boundary layer (displacement thickness divided by momentum
/// thickness) from the pressure-gradient number of Thwaites.
///
/// The shape factor `H(lambda) = delta* / theta`, Cebeci and Bradshaw (1977) fit
/// `2 + 4.14 z - 83.5 z^2 + 854 z^3 - 3337 z^4 + 4576 z^5` with `z = 0.25 - lambda`.
///
/// Non-dimensional. Valid range: `lambda` in `[-0.09, 0.1]`.
/// Citation: Cebeci and Bradshaw (1977), Momentum Transfer in Boundary Layers.
///
/// # Usage
///
/// Use to get the shape factor from lambda.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `lambda` outside the range or not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::thwaites_h_cb;
/// let h = thwaites_h_cb(0.0_f64).unwrap();
/// assert!((h - 2.59).abs() < 0.02); // flat plate, Blasius H = 2.59
/// ```
///
/// # How it fits
///
/// Take the input from [`thwaites_lambda`]. For the wall shear use [`thwaites_l_cb`] with the same
/// input. Method: see [boundary layer](https://en.wikipedia.org/wiki/Boundary_layer).
///
/// # See also
///
/// - [`thwaites_l_cb`] — shear correlation.
/// - [`thwaites_lambda`] — the parameter.
///
/// # References
///
/// Method: `docs/methods/thwaites.md#thwaites_h_cb`.
///
/// Not complete: the source was not read with a locator (read: none). Cebeci and others (1977), missing; read: none; Thwaites (1949), missing; read: none.
pub fn thwaites_h_cb<T: Float>(lambda: T) -> Result<T, Error> {
    check_in(
        "lambda",
        lambda,
        T::from_f64(LAMBDA_MIN),
        T::from_f64(LAMBDA_MAX),
    )?;
    let z = T::from_f64(0.25) - lambda;
    let c = [4576.0, -3337.0, 854.0, -83.5, 4.14, 2.0];
    let v = c.iter().fold(T::ZERO, |acc, &k| acc * z + T::from_f64(k));
    finite(v)
}

/// Largest `|Lambda|` of the Pohlhausen quartic profile.
const KP_LAMBDA_MAX: f64 = 12.0;

fn kp_check<T: Float>(lambda: T) -> Result<(), Error> {
    check_in(
        "lambda",
        lambda,
        T::from_f64(-KP_LAMBDA_MAX),
        T::from_f64(KP_LAMBDA_MAX),
    )
}

/// Gives the ratio of displacement thickness to layer thickness for the Karman-Pohlhausen speed
/// profile.
///
/// Karman-Pohlhausen (KP) displacement ratio `delta*/delta = 3/10 - Lambda/120` of the quartic
/// profile `u/U = 2e - 2e^3 + e^4 + (Lambda/6) e (1-e)^3`, `Lambda = delta^2 / nu dU/dx`.
///
/// Non-dimensional. Valid range: `Lambda` in `[-12, 12]`.
/// Citation: Pohlhausen (1921), ZAMM 1, 252-290 (locator of the formula: missing, not read).
///
/// # Usage
///
/// Use to get the displacement thickness from the layer thickness.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `Lambda` outside the range or not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::kp_delta_star_ratio;
/// assert!((kp_delta_star_ratio(0.0_f64).unwrap() - 0.3).abs() < 1e-12);
/// ```
///
/// # How it fits
///
/// The three `kp_` functions take the same input. [`kp_theta_ratio`] gives the momentum ratio and
/// [`kp_wall_shear_parameter`] gives the wall shear. Method: see [boundary
/// layer](https://en.wikipedia.org/wiki/Boundary_layer).
///
/// # See also
///
/// - [`kp_theta_ratio`] — momentum thickness ratio.
///
/// # References
///
/// Method: `docs/methods/thwaites.md#kp_delta_star_ratio`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn kp_delta_star_ratio<T: Float>(lambda: T) -> Result<T, Error> {
    kp_check(lambda)?;
    finite(T::from_f64(0.3) - lambda / T::from_f64(120.0))
}

/// Gives the ratio of momentum thickness to layer thickness for the Karman-Pohlhausen speed
/// profile.
///
/// Karman-Pohlhausen (KP) momentum ratio
/// `theta/delta = 37/315 - Lambda/945 - Lambda^2/9072`.
///
/// Non-dimensional. Valid range: `Lambda` in `[-12, 12]`.
/// Citation: Pohlhausen (1921), ZAMM 1, 252-290 (locator: missing, not read).
///
/// # Usage
///
/// Use to get the momentum thickness from the layer thickness.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `Lambda` outside the range or not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::kp_theta_ratio;
/// assert!((kp_theta_ratio(0.0_f64).unwrap() - 37.0 / 315.0).abs() < 1e-12);
/// ```
///
/// # How it fits
///
/// The three `kp_` functions take the same input. [`kp_delta_star_ratio`] gives the displacement
/// ratio and [`kp_wall_shear_parameter`] gives the wall shear. Method: see [boundary
/// layer](https://en.wikipedia.org/wiki/Boundary_layer).
///
/// # See also
///
/// - [`kp_delta_star_ratio`] — displacement ratio.
///
/// # References
///
/// Method: `docs/methods/thwaites.md#kp_theta_ratio`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn kp_theta_ratio<T: Float>(lambda: T) -> Result<T, Error> {
    kp_check(lambda)?;
    let v = T::from_f64(37.0 / 315.0)
        - lambda / T::from_f64(945.0)
        - lambda * lambda / T::from_f64(9072.0);
    finite(v)
}

/// Gives the wall-shear number for the Karman-Pohlhausen speed profile. The shear is 0 at the input
/// -12, where the layer separates.
///
/// Karman-Pohlhausen (KP) wall shear parameter `tau_w delta / (mu U) = 2 + Lambda/6`.
/// The wall shear is this value times `mu U / delta`.
///
/// Non-dimensional. Valid range: `Lambda` in `[-12, 12]` (zero shear at -12, separation).
/// Citation: Pohlhausen (1921), ZAMM 1, 252-290 (locator: missing, not read).
///
/// # Usage
///
/// Use to get the wall shear from `delta`, `U` and `mu`.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `Lambda` outside the range or not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::kp_wall_shear_parameter;
/// assert!((kp_wall_shear_parameter(-12.0_f64).unwrap()).abs() < 1e-12);
/// ```
///
/// # How it fits
///
/// The three `kp_` functions take the same input. [`kp_delta_star_ratio`] and [`kp_theta_ratio`]
/// give the two thickness ratios. Method: see [boundary
/// layer](https://en.wikipedia.org/wiki/Boundary_layer).
///
/// # See also
///
/// - [`kp_theta_ratio`] — momentum thickness ratio.
///
/// # References
///
/// Method: `docs/methods/thwaites.md#kp_wall_shear_parameter`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn kp_wall_shear_parameter<T: Float>(lambda: T) -> Result<T, Error> {
    kp_check(lambda)?;
    finite(T::TWO + lambda / T::from_f64(6.0))
}

fn pow_f<T: Float>(x: T, e: f64) -> Result<T, Error> {
    finite(T::from_f64(libm::pow(x.to_f64(), e)))
}

/// Gives the entrainment shape number `H1` of Head from the shape factor `H` of a turbulent
/// boundary layer.
///
/// Head (1958) entrainment shape `H1(H)`, curve fit (`_cb`: Cebeci and Bradshaw 1977):
/// `3.3 + 0.8234 (H-1.1)^-1.287` for `H <= 1.6`, `3.3 + 1.5501 (H-0.6778)^-3.064` above.
///
/// Non-dimensional. Valid range: finite `H > 1.1` (the fit has a pole at 1.1).
/// Citation: Head (1958), ARC R&M 3152; fit: Cebeci and Bradshaw (1977) (locators: missing).
///
/// # Usage
///
/// Use with `head_entrainment_f_cb` to march Head's method.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `H` at or below 1.1 (including `H <= 1`) or not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::head_h1_cb;
/// let h1 = head_h1_cb(1.4_f64).unwrap();
/// assert!(h1 > 3.3 && h1 < 8.0);
/// ```
///
/// # How it fits
///
/// Use the result as the input of [`head_entrainment_f_cb`]. For skin friction from `H` use
/// [`ludwieg_tillmann_cf`]. Method: see [boundary
/// layer](https://en.wikipedia.org/wiki/Boundary_layer).
///
/// # See also
///
/// - [`head_entrainment_f_cb`] — entrainment function.
///
/// # References
///
/// Method: `docs/methods/thwaites.md#head_h1_cb`.
///
/// Not complete: the source was not read with a locator (read: none). Head (1958), missing; read: none; Cebeci and others (1977), missing; read: none.
pub fn head_h1_cb<T: Float>(h: T) -> Result<T, Error> {
    check_finite("h", h)?;
    if h <= T::from_f64(1.1) {
        return Err(invalid("h", "must be greater than 1.1 (and than 1)"));
    }
    let v = if h <= T::from_f64(1.6) {
        T::from_f64(3.3) + T::from_f64(0.8234) * pow_f(h - T::from_f64(1.1), -1.287)?
    } else {
        T::from_f64(3.3) + T::from_f64(1.5501) * pow_f(h - T::from_f64(0.6778), -3.064)?
    };
    finite(v)
}

/// Gives the entrainment function of Head from the entrainment shape number `H1` of a turbulent
/// boundary layer.
///
/// Head (1958) entrainment function `F(H1) = 0.0306 (H1 - 3)^-0.6169`, with
/// `F = (1/U) d(U theta H1)/dx` for the entrainment of a turbulent layer.
///
/// Non-dimensional. Valid range: finite `H1 > 3`.
/// Citation: Head (1958), ARC R&M 3152 (locator: missing, not read).
///
/// # Usage
///
/// Use with `head_h1_cb` in the marching step of Head's method.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `H1` at or below 3 or not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::head_entrainment_f_cb;
/// let f = head_entrainment_f_cb(4.0_f64).unwrap();
/// assert!((f - 0.0306).abs() < 1e-12);
/// ```
///
/// # How it fits
///
/// Take `H1` from [`head_h1_cb`], which takes the shape factor `H`. Method: see [boundary
/// layer](https://en.wikipedia.org/wiki/Boundary_layer).
///
/// # See also
///
/// - [`head_h1_cb`] — the shape relation.
///
/// # References
///
/// Method: `docs/methods/thwaites.md#head_entrainment_f_cb`.
///
/// Not complete: the source was not read with a locator (read: none). Head (1958), missing; read: none; Cebeci and others (1977), missing; read: none.
pub fn head_entrainment_f_cb<T: Float>(h1: T) -> Result<T, Error> {
    check_finite("h1", h1)?;
    if h1 <= T::from_f64(3.0) {
        return Err(invalid("h1", "must be greater than 3"));
    }
    finite(T::from_f64(0.0306) * pow_f(h1 - T::from_f64(3.0), -0.6169)?)
}

/// Gives the skin-friction coefficient of a turbulent boundary layer from the shape factor `H` and
/// the Reynolds number `Re_theta`.
///
/// Ludwieg-Tillmann skin friction `cf = 0.246 * 10^(-0.678 H) * Re_theta^-0.268`.
///
/// Non-dimensional. Valid range: finite `H > 1`, finite `Re_theta > 0`
/// (fitted for `Re_theta` 250 to 10000 and `H` 1.2 to 2.8).
/// Citation: Ludwieg and Tillmann (1949), Ing.-Arch. 17, 288-299 (locator: missing, not read).
///
/// # Usage
///
/// Use as the closure of Head's method to get the wall shear.
///
/// # Errors
///
/// [`Error::InvalidInput`] for `H <= 1`, `Re_theta <= 0` or a non-finite input.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::ludwieg_tillmann_cf;
/// let cf = ludwieg_tillmann_cf(1.4_f64, 1000.0).unwrap();
/// assert!(cf > 0.001 && cf < 0.01);
/// ```
///
/// # How it fits
///
/// The shape factor `H` is the input of [`head_h1_cb`] too. For a laminar layer use
/// [`thwaites_l_cb`]. Method: see [boundary layer](https://en.wikipedia.org/wiki/Boundary_layer).
///
/// # See also
///
/// - [`head_h1_cb`] — shape relation.
///
/// # References
///
/// Method: `docs/methods/thwaites.md#ludwieg_tillmann_cf`.
///
/// Not complete: the source was not read with a locator (read: none). Ludwieg and others (1949), missing; read: none.
pub fn ludwieg_tillmann_cf<T: Float>(h: T, re_theta: T) -> Result<T, Error> {
    check_finite("h", h)?;
    if h <= T::ONE {
        return Err(invalid("h", "must be greater than 1"));
    }
    check_positive("re_theta", re_theta)?;
    let p = libm::pow(10.0, -0.678 * h.to_f64());
    finite(T::from_f64(0.246 * p) * pow_f(re_theta, -0.268)?)
}

mod uncertain_forms;
pub use uncertain_forms::{
    head_entrainment_f_cb_propagate, head_entrainment_f_cb_u, head_h1_cb_propagate, head_h1_cb_u,
    kp_delta_star_ratio_propagate, kp_delta_star_ratio_u, kp_theta_ratio_propagate,
    kp_theta_ratio_u, kp_wall_shear_parameter_propagate, kp_wall_shear_parameter_u,
    ludwieg_tillmann_cf_propagate, ludwieg_tillmann_cf_u, thwaites_h_cb_propagate, thwaites_h_cb_u,
    thwaites_l_cb_propagate, thwaites_l_cb_u, thwaites_lambda_propagate, thwaites_lambda_u,
};

#[rustfmt::skip]
#[path = "generated/thwaites.rs"]
mod forms;
pub use forms::*;

#[cfg(test)]
mod tests {
    use super::*;

    fn stations() -> ([f64; 201], [f64; 201]) {
        let mut x = [0.0; 201];
        let mut u = [0.0; 201];
        let mut k = 0.0_f64;
        for (xi, ui) in x.iter_mut().zip(u.iter_mut()) {
            *xi = k / 200.0;
            *ui = 3.0 * *xi;
            k += 1.0;
        }
        (x, u)
    }

    #[test]
    fn flat_plate_blasius() {
        let x = [0.0_f64, 0.25, 0.5, 1.0];
        let u = [5.0_f64; 4];
        let nu = 1.0e-5;
        let th = thwaites_theta(&x, &u, nu).unwrap();
        // Blasius, Schlichting: theta = 0.664 sqrt(nu x / U).
        let r = th / (nu * 1.0 / 5.0_f64).sqrt();
        assert!((r - 0.664).abs() / 0.664 < 0.02);
    }

    #[test]
    fn stagnation_lambda() {
        let (x, u) = stations();
        let nu = 2.0e-5;
        // U = a x has U = 0 at the start: lift the first station slightly (exact 0 is invalid).
        let mut u2 = u;
        u2[0] = 1.0e-9;
        let th = thwaites_theta(&x, &u2, nu).unwrap();
        let lam = thwaites_lambda(th, nu, 3.0).unwrap();
        // Thwaites (1949): lambda = 0.075 at a stagnation point.
        assert!((lam - 0.075).abs() / 0.075 < 0.01);
    }

    #[test]
    fn correlations_known_points() {
        // Cebeci and Bradshaw fits at lambda = 0: l = 0.22, H = 2.59.
        assert!((thwaites_l_cb(0.0_f64).unwrap() - 0.22).abs() < 1e-12);
        // Shear grows with a favourable gradient and the fit is continuous at 0.
        assert!(thwaites_l_cb(0.075_f64).unwrap() > thwaites_l_cb(0.0_f64).unwrap());
        assert!(thwaites_l_cb(-0.09_f64).unwrap() < 0.1);
        assert!(
            (thwaites_l_cb(1e-9_f64).unwrap() - thwaites_l_cb(-1e-9_f64).unwrap()).abs() < 1e-6
        );
        assert!((thwaites_h_cb(0.0_f64).unwrap() - 2.59).abs() < 0.02);
        assert!(thwaites_h_cb(0.09_f64).unwrap() < 2.4);
        assert!(thwaites_h_cb(-0.09_f64).unwrap() > 3.4);
    }

    #[test]
    fn errors_do_not_panic() {
        assert!(thwaites_l_cb(0.2_f64).is_err());
        assert!(thwaites_l_cb(-0.2_f32).is_err());
        assert!(thwaites_h_cb(f64::NAN).is_err());
        assert!(thwaites_lambda(0.1_f64, 0.0, 1.0).is_err());
        assert!(thwaites_lambda(0.1_f64, -1.0, 1.0).is_err());
        assert!(thwaites_theta(&[0.0_f64, 1.0], &[1.0, 1.0], 0.0).is_err());
        assert!(thwaites_theta(&[0.0_f64], &[1.0], 1.0).is_err());
        assert!(thwaites_theta(&[1.0_f64, 2.0], &[1.0, 1.0], 1.0).is_err());
        assert!(thwaites_theta(&[0.0_f64, 1.0], &[1.0, -1.0], 1.0).is_err());
    }
}
