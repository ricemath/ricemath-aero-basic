//! Thin-airfoil theory of the NACA 4-digit mean line: the zero-lift angle, the lift
//! coefficient, the moment coefficients about the leading edge and the quarter chord, and the
//! Fourier coefficients `A_n` of the camber-line slope.
//!
//! Row `THIN-AIRFOIL`. Validation is `tests/thin_airfoil.rs`. `spec/thin_airfoil.yaml` has
//! `status: implemented`.
//!
//! Signatures (the spec file holds the formula, the input rules, the citations and the routes):
//!
//! ```text
//! pub fn thin_naca4<T: Float>(m: T, p: T, alpha: T) -> Result<[T; 4], Error>
//!     // [alpha_l0, cl, cm_le, cm_c4]
//! pub fn thin_naca4_fourier<T: Float>(m: T, p: T, n: u32) -> Result<T, Error>
//!     // A_n, n >= 1
//! ```
//!
//! Theory: with `x = (1 - cos th) / 2` and the slope `s(th)` of the NACA 4-digit mean line
//! (module `naca4`), `I_n = int_0^pi s(th) cos(n th) dth`; `alpha_l0 = (I_0 - I_1) / pi`,
//! `A_0 = alpha - I_0 / pi`, `A_n = 2 I_n / pi`, `cl = 2 pi (alpha - alpha_l0)`,
//! `cm_le = -(pi / 2) (A_0 + A_1 - A_2 / 2)`, `cm_c4 = (pi / 4) (A_2 - A_1)`. The slope is
//! `c (p - 1/2 + cos(th) / 2)` with `c1 = 2 m / p^2` on `[0, th_p]` and `c2 = 2 m / (1 - p)^2`
//! on `[th_p, pi]`, `cos th_p = 1 - 2 p`. Closed forms without the 1/n cancellation (the
//! fixtures were measured with this operation order):
//!
//! ```text
//! m == 0: every I_n = 0 (alpha_l0 = 0, cl = 2 pi alpha, cm_le = -(pi/2) alpha, cm_c4 = 0, A_n = 0)
//! c1 = (m + m) / (p * p); c2 = (m + m) / ((1 - p) * (1 - p))
//! sp = 2 * sqrt(p * (1 - p)); cp = 1 - (p + p); tp = atan2(sp, cp)
//! I_0 = c1 * ((sp - cp * tp) * 0.5) + c2 * (-((cp * (pi - tp) + sp) * 0.5))
//! I_1 = (c1 - c2) * ((tp - sp * cp) * 0.25) + c2 * FRAC_PI_4
//! n >= 2: f = n as T; nt = f * tp;
//!         I_n = (c1 - c2) * ((cp * sin(nt) / f - sp * cos(nt)) / (2 * (f * f - 1)))
//! alpha_l0 = (I_0 - I_1) / pi; a0 = alpha - I_0 / pi; a1 = (I_1 + I_1) / pi; a2 = (I_2 + I_2) / pi
//! cl = (pi + pi) * (alpha - alpha_l0); cm_le = -(FRAC_PI_2 * ((a0 + a1) - a2 * 0.5))
//! cm_c4 = FRAC_PI_4 * (a2 - a1);  A_n = (I_n + I_n) / pi
//! ```
//!
//! Inputs, in this order: `m`, `p` as `naca4_camber` (use `crate::naca4::check_mp`: `m` in
//! `[0, 0.5]`, `p` in `[0, 1)`, `p > 0` when `m > 0`); `alpha` finite (`InvalidInput`
//! `"alpha"`); `n` in `1..=100_000` (`"n"`). Convert `n` with `T::from_u32`.
//!
//! Fixture rows: `thin_naca4` (`args` = `m,p,alpha`, `index` 0 to 3), `thin_naca4_fourier`
//! (`args` = `m,p`, `method` = `n:<n>`, `index` 0; read `n` with `Case::count`).
//!
//! Use the crate-internal helpers `crate::error::{invalid, check_finite, check_positive,
//! check_in, finite}` for the input checks and the result check, and `crate::solve::bisect`
//! for a root search. No slice indexing in `src/` (the lint `indexing_slicing` is an error).

use crate::error::{Error, check_finite, finite, invalid};
use crate::float::Float;
use crate::naca4::check_mp;

/// Largest Fourier index `n` (`1..=MAX_ORDER`).
const MAX_ORDER: u32 = 100_000;

/// Slope factors of the two mean-line branches and the break angle.
///
/// `fore` is `c1 = 2 m / p^2`, `aft` is `c2 = 2 m / (1 - p)^2`, `sin_break` is
/// `2 sqrt(p (1 - p))`, `cos_break` is `1 - 2 p` and `theta_break` is `atan2` of those.
#[derive(Clone, Copy)]
struct Factors<T> {
    fore: T,
    aft: T,
    sin_break: T,
    cos_break: T,
    theta_break: T,
}

/// Rejects `n` outside `1..=100_000`.
fn check_order(n: u32) -> Result<(), Error> {
    if n == 0 || n > MAX_ORDER {
        return Err(invalid("n", "must be in 1..=100000"));
    }
    Ok(())
}

/// The two slope factors and the break angle. `m > 0` and `p` in `(0, 1)`.
fn factors<T: Float>(m: T, p: T) -> Factors<T> {
    let fore = (m + m) / (p * p);
    let aft = (m + m) / ((T::ONE - p) * (T::ONE - p));
    let sin_break = T::TWO * (p * (T::ONE - p)).sqrt();
    let cos_break = T::ONE - (p + p);
    let theta_break = sin_break.atan2(cos_break);
    Factors {
        fore,
        aft,
        sin_break,
        cos_break,
        theta_break,
    }
}

/// `I_0` from the slope factors, in the operation order of the module doc.
fn integral_0<T: Float>(s: Factors<T>) -> T {
    let fore_part = (s.sin_break - s.cos_break * s.theta_break) * T::HALF;
    let aft_part = -((s.cos_break * (T::PI - s.theta_break) + s.sin_break) * T::HALF);
    s.fore * fore_part + s.aft * aft_part
}

/// `I_1` from the slope factors, in the operation order of the module doc.
fn integral_1<T: Float>(s: Factors<T>) -> T {
    let quarter = T::HALF * T::HALF;
    let fore_part = (s.theta_break - s.sin_break * s.cos_break) * quarter;
    (s.fore - s.aft) * fore_part + s.aft * T::FRAC_PI_4
}

/// `I_n` for `n >= 2`, without the cancelling `1/n` terms of the textbook form.
fn integral_n<T: Float>(s: Factors<T>, n: u32) -> T {
    let f = T::from_u32(n);
    let nt = f * s.theta_break;
    let numer = s.cos_break * nt.sin() / f - s.sin_break * nt.cos();
    let denom = T::TWO * (f * f - T::ONE);
    (s.fore - s.aft) * (numer / denom)
}

/// `I_n`. A zero camber returns 0 and does not divide by `p`.
fn integral<T: Float>(m: T, p: T, n: u32) -> T {
    if m <= T::ZERO {
        return T::ZERO;
    }
    let s = factors(m, p);
    if n == 0 {
        return integral_0(s);
    }
    if n == 1 {
        return integral_1(s);
    }
    integral_n(s, n)
}

/// `I_0 - I_1` with the common terms grouped per branch to limit cancellation.
fn integral_gap<T: Float>(s: Factors<T>) -> T {
    let quarter = T::HALF * T::HALF;
    let fore_part = (s.sin_break - s.cos_break * s.theta_break) * T::HALF;
    let shared = (s.theta_break - s.sin_break * s.cos_break) * quarter;
    let aft_part = -((s.cos_break * (T::PI - s.theta_break) + s.sin_break) * T::HALF);
    let fore_gap = if s.theta_break < T::ONE {
        fore_gap_series(s.theta_break)
    } else {
        fore_part - shared
    };
    s.fore * fore_gap + s.aft * ((aft_part + shared) - T::FRAC_PI_4)
}

/// `(sin t (2 + cos t) - t (1 + 2 cos t)) / 4` by its Taylor series (the direct form cancels
/// for a small break angle `t`): the coefficient of `t^(2k+1)` is
/// `(-1)^k ((2 + 4^k) / (2k+1)! - 2 / (2k)!) / 4`, zero for `k` = 0 and 1.
fn fore_gap_series<T: Float>(t: T) -> T {
    let t2 = t * t;
    let mut power = t * t2 * t2;
    let mut even = T::from_u32(24);
    let mut four = T::from_u32(16);
    let mut sign = T::ONE;
    let mut sum = T::ZERO;
    for k in 2_u32..16 {
        let odd = even * T::from_u32(2 * k + 1);
        let coef = (T::TWO + four) / odd - T::TWO / even;
        sum = sum + sign * coef * power;
        power = power * t2;
        even = odd * T::from_u32(2 * k + 2);
        four = four * T::from_u32(4);
        sign = -sign;
    }
    sum * T::HALF * T::HALF
}

/// `[alpha_l0, cl, cm_le, cm_c4]` from `I_0`, `I_1` and `I_2`.
fn loading<T: Float>(alpha: T, mean: T, first: T, second: T, gap: T) -> [T; 4] {
    let _ = (mean, first);
    let alpha_l0 = gap / T::PI;
    let mode_0 = alpha - mean / T::PI;
    let mode_1 = (first + first) / T::PI;
    let mode_2 = (second + second) / T::PI;
    let cl = (T::PI + T::PI) * (alpha - alpha_l0);
    let cm_le = -(T::FRAC_PI_2 * ((mode_0 + mode_1) - mode_2 * T::HALF));
    let cm_c4 = T::FRAC_PI_4 * (mode_2 - mode_1);
    [alpha_l0, cl, cm_le, cm_c4]
}

/// Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it
/// for a first design check, before you use a slower method.
///
/// The thin-airfoil coefficients `[alpha_l0, cl, cm_le, cm_c4]` of a NACA 4-digit mean line.
///
/// `alpha_l0 = (I_0 - I_1) / pi`, `cl = 2 pi (alpha - alpha_l0)`,
/// `cm_le = -(pi / 2) (A_0 + A_1 - A_2 / 2)` and `cm_c4 = (pi / 4) (A_2 - A_1)`, with
/// `A_0 = alpha - I_0 / pi` and `A_n = 2 I_n / pi`. The integrals are the closed forms in
/// the module doc. A flat plate (`m = 0`) has `alpha_l0 = 0`, `cl = 2 pi alpha`,
/// `cm_le = -(pi / 2) alpha` and `cm_c4 = 0`.
///
/// # Usage
///
/// Call it for the ideal section loading of a cambered NACA 4-digit airfoil. `m` lies in
/// `[0, 0.5]`. `p` lies in `[0, 1)` and is greater than 0 when `m` is greater
/// than 0. `alpha` is a finite angle in radians.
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
/// finite, not below 1, or 0 while `m > 0`; `"alpha"` when `alpha` is not finite.
/// `NotFinite` when a coefficient is not finite in `T`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thin_airfoil::thin_naca4;
/// let [alpha_l0, cl, _, cm_c4] = thin_naca4(0.0_f64, 0.0, 0.1).unwrap();
/// assert!(alpha_l0.abs() < 1e-15 && cm_c4.abs() < 1e-15);
/// assert!((cl - 2.0 * core::f64::consts::PI * 0.1).abs() < 1e-15);
/// ```
///
/// # How it fits
///
/// It is the fast first check before [`hess_smith`](crate::hess_smith), which finds lift for any
/// outline. [`thin_naca4_fourier`] gives the single terms `A_n` behind these numbers.
/// [`naca4_camber`](crate::naca4_camber) gives the mean line that it uses. Method: see
/// [Thin-airfoil theory](https://en.wikipedia.org/wiki/Thin-airfoil_theory).
///
/// # See also
///
/// - [`thin_naca4_fourier`]: the Fourier coefficient behind these values.
/// - [`crate::naca4_camber`]: the mean-line height and slope.
///
/// # References
///
/// Method: `docs/methods/thin_airfoil.md#thin_naca4`.
///
/// Not complete: the source was not read with a locator (read: none). Abbott and others (1949), missing; read: none; Anderson (unknown), missing; read: none.
pub fn thin_naca4<T: Float>(m: T, p: T, alpha: T) -> Result<[T; 4], Error> {
    check_mp(m, p)?;
    check_finite("alpha", alpha)?;
    let [alpha_l0, cl, cm_le, cm_c4] = loading(
        alpha,
        integral(m, p, 0),
        integral(m, p, 1),
        integral(m, p, 2),
        if m <= T::ZERO {
            T::ZERO
        } else {
            integral_gap(factors(m, p))
        },
    );
    Ok([
        finite(alpha_l0)?,
        finite(cl)?,
        finite(cm_le)?,
        finite(cm_c4)?,
    ])
}

/// Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A
/// Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it
/// when you study the curve term by term.
///
/// The Fourier coefficient `A_n = 2 I_n / pi` of the slope of a NACA 4-digit mean line.
///
/// `I_n = int_0^pi (dyc/dx) cos(n th) dth` with `x = (1 - cos th) / 2`, evaluated with the
/// closed form in the module doc (`n >= 2` has no cancelling `1/n` pair). A flat plate
/// (`m = 0`) has `A_n = 0` for every `n`.
/// Intermediates use `f64` precision before rounding to `T`, preserving the phase
/// accuracy of `n * theta_break` for high orders with `f32` inputs.
///
/// # Usage
///
/// Call it for one Fourier mode of the camber slope. `m` lies in `[0, 0.5]`. `p` lies in
/// `[0, 1)` and is greater than 0 when `m` is greater
/// than 0. `n` is an integer in `1..=100_000`.
///
/// # Precision
///
/// The integral `I_n` is evaluated with `f64` intermediates for both `f32` and `f64` inputs, and
/// `A_n` is rounded once to `T`. The method is the same for
/// both types. This documentation states no error bound: the measured differences from the
/// reference values are those of the replay tests in `tests/`. Inputs outside the valid range
/// given in Usage return `Error`, and a result that overflows `T` returns `Error::NotFinite`.
///
/// # Errors
///
/// `InvalidInput` `"m"` or `"p"` as in [`thin_naca4`]; `"n"` when `n` is 0 or greater than
/// `100_000`. `NotFinite` when `A_n` is not finite in `T`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thin_airfoil::thin_naca4_fourier;
/// let a1 = thin_naca4_fourier(0.0_f64, 0.0, 1).unwrap();
/// assert!(a1.abs() < 1e-15);
/// ```
///
/// # How it fits
///
/// [`thin_naca4`] is built from these terms and gives the lift and moments directly. Use this
/// function when you study the shape of the loading term by term. Method: see [Fourier
/// series](https://en.wikipedia.org/wiki/Fourier_series).
///
/// # See also
///
/// - [`thin_naca4`]: the section coefficients built from these modes.
/// - [`crate::naca4_camber`]: the mean-line height and slope.
///
/// # References
///
/// Method: `docs/methods/thin_airfoil.md#thin_naca4_fourier`.
///
/// Not complete: the source was not read with a locator (read: none). Abbott and others (1949), missing; read: none; Anderson (unknown), missing; read: none.
pub fn thin_naca4_fourier<T: Float>(m: T, p: T, n: u32) -> Result<T, Error> {
    check_mp(m, p)?;
    check_order(n)?;
    let i_n = integral(m.to_f64(), p.to_f64(), n);
    finite(T::from_f64((i_n + i_n) / core::f64::consts::PI))
}

mod uncertain_forms;
pub use uncertain_forms::{
    ThinNaca4U, thin_naca4_fourier_propagate, thin_naca4_fourier_u, thin_naca4_propagate,
    thin_naca4_u,
};

#[rustfmt::skip]
#[path = "generated/thin_airfoil.rs"]
mod forms;
pub use forms::*;

#[cfg(test)]
mod tests {
    use super::{Factors, fore_gap_series, integral_0, integral_1, integral_gap};
    use crate::float::Float;

    /// Fore-branch factors only (`aft` = 0) at the break angle `t`.
    fn fore_only(t: f64) -> Factors<f64> {
        Factors {
            fore: 1.0,
            aft: 0.0,
            sin_break: Float::sin(t),
            cos_break: Float::cos(t),
            theta_break: t,
        }
    }

    #[test]
    fn gap_uses_the_direct_form_at_a_break_angle_of_exactly_one() {
        // Given the fore branch only and a break angle exactly at the branch limit 1,
        // when the gap is computed, then it is the direct form I_0 - I_1 to the bit,
        // and not the Taylor series (the series is for angles below 1 only).
        let s = fore_only(1.0);
        let direct = integral_0(s) - integral_1(s);
        let series = fore_gap_series(1.0_f64);
        assert_ne!(direct.to_bits(), series.to_bits());
        assert_eq!(integral_gap(s).to_bits(), direct.to_bits());
    }

    #[test]
    fn gap_uses_the_series_just_below_one() {
        // Given a break angle one ulp below 1, when the gap is computed, then it is the
        // Taylor series value to the bit.
        let t = f64::from_bits(1.0_f64.to_bits() - 1);
        assert_eq!(
            integral_gap(fore_only(t)).to_bits(),
            fore_gap_series(t).to_bits()
        );
    }
}
