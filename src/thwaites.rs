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
/// # See also
///
/// - [`thwaites_lambda`] — pressure-gradient parameter from theta.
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
/// # See also
///
/// - [`thwaites_theta`] — momentum thickness.
/// - [`thwaites_l_cb`] — shear correlation.
pub fn thwaites_lambda<T: Float>(theta: T, nu: T, dudx: T) -> Result<T, Error> {
    check_finite("theta", theta)?;
    if theta < T::ZERO {
        return Err(invalid("theta", "must not be negative"));
    }
    check_positive("nu", nu)?;
    check_finite("dudx", dudx)?;
    finite(theta * theta / nu * dudx)
}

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
/// # See also
///
/// - [`thwaites_h_cb`] — shape factor.
/// - [`thwaites_lambda`] — the parameter.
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
/// # See also
///
/// - [`thwaites_l_cb`] — shear correlation.
/// - [`thwaites_lambda`] — the parameter.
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
