//! Full-span lifting line for an unswept trapezoidal wing, derived by collocation.
//!
//! Set `y/b = -cos(theta)/2`, `theta_j = pi (j+1)/(n+1)`, and write circulation
//! `Gamma/(2 b U) = g = sum_{k=1}^n A_k sin(k theta)`. The trailing-vortex induced
//! angle is `w/U = sum k A_k sin(k theta)/sin(theta)`. Equating section lift
//! `rho U Gamma` to `rho U^2 c cl/2` gives `g = (c/b) cl/4`. For a linear section
//! `cl = a0 (alpha - w/U)`, multiplication by `sin(theta)` gives the collocation
//! matrix `sin(k theta) (sin(theta) + k mu)`, with right side `mu alpha sin(theta)`
//! and `mu = a0 (c/b)/4`. All integer Fourier orders are retained.
//!
//! Since `S = b^2/AR`, integration of lift gives `CL = pi AR A_1`. Orthogonality
//! of the sines in the lift-times-induced-angle integral gives
//! `CDi = pi AR sum k A_k^2`. Define roll as `integral y dL / (q S b)`;
//! `sin(theta) cos(theta) = sin(2 theta)/2` then gives `Cl = -pi AR A_2/4`.
//! This sign means extra upward lift at positive `y` gives positive roll.
//!
//! For a nonlinear section curve the target is `g_j = (c_j/b) f(j, alpha_j-w_j/U)/4`.
//! Discrete sine orthogonality gives its coefficients directly:
//! `B_k = 2/(n+1) sum_j g_j sin(k theta_j)`. Iterate
//! `A <- A + damping (B-A)` from zero. Convergence requires the undamped station
//! residual `max |g_target-g_current| <= tolerance`, checked before updating.
//! No convergence guarantee is made for arbitrary caller curves or damping.
//! No fitted constants or source text are used (method: Fourier lifting-line
//! collocation and damped fixed point; locator: missing; read: none).

use crate::error::{check_finite, check_in, check_positive, finite, invalid};
use crate::{Error, Float};

/// Finds the lift, the induced drag and the rolling moment of a straight wing that can have a
/// different angle at each point of its span.
///
/// Returns dimensionless `[CL, CDi, Cl]` for full-span linear section loading.
///
/// # Usage
///
/// Supply finite `aspect_ratio > 0`, tip/root chord ratio `taper` in `[0, 10]`,
/// `alpha` in radians at the stations defined in the module doc, and finite section
/// slope `a0 > 0` per radian. `alpha.len()` is in `1..=500` and sets the order `n`.
/// The first `n*(n+1)` entries of `work` are overwritten; its tail is untouched.
/// Angles are measured relative to the section's zero-lift angle. The wing has no sweep.
/// Positive `Cl` means more upward lift on the positive-y half-span.
///
/// # Errors
///
/// `InvalidInput` names the first invalid argument (`aspect_ratio`, `taper`, `alpha`,
/// `a0`, `work`); `Singular` denotes a zero pivot; `NotFinite` denotes numerical
/// overflow. The dense solve may report invalid `a` for nonfinite matrix entries.
/// Zero loading returns three zeros.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::lifting_line_general::lifting_line_general;
/// let mut work = [0.0_f64; 12];
/// let [cl, drag, roll] = lifting_line_general(8.0, 0.4,
///     &[0.06, 0.1, 0.12], 6.0, &mut work).unwrap();
/// assert!(cl > 0.0 && drag > 0.0 && roll > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`lifting_line`](crate::lifting_line()) when the wing is symmetric. For a section curve that
/// is not a straight line use [`lifting_line_nonlinear`]. It calls
/// [`solve_dense`](crate::solve_dense).
///
/// # See also
///
/// [`crate::lifting_line()`] for symmetric loading; [`lifting_line_nonlinear`]
/// for a caller-supplied section curve.
///
/// # References
///
/// Method: `docs/methods/lifting_line_general.md#lifting_line_general`.
///
/// Not complete: the source was not read with a locator (read: none). Prandtl (1918), missing; read: none.
pub fn lifting_line_general<T: Float>(
    aspect_ratio: T,
    taper: T,
    alpha: &[T],
    a0: T,
    work: &mut [T],
) -> Result<[T; 3], Error> {
    check_wing(aspect_ratio, taper, alpha)?;
    check_positive("a0", a0)?;
    let n = alpha.len();
    let matrix = work
        .get_mut(..n * (n + 1))
        .ok_or_else(|| invalid("work", "length must be at least n*(n+1)"))?;
    for ((j, row), angle) in matrix.chunks_exact_mut(n + 1).enumerate().zip(alpha) {
        let theta = station::<T>(j, n)?;
        let sn = theta.sin();
        let mu = a0 * chord(aspect_ratio, taper, theta) / T::from_u32(4);
        for (k, value) in row.iter_mut().take(n).enumerate() {
            let order = count::<T>(k + 1)?;
            *value = (order * theta).sin() * (sn + order * mu);
        }
        if let Some(rhs) = row.get_mut(n) {
            *rhs = mu * *angle * sn;
        }
    }
    crate::solve_dense(matrix, n)?;
    coefficients_result(
        aspect_ratio,
        matrix.chunks_exact(n + 1).filter_map(|r| r.get(n).copied()),
    )
}

/// Finds the lift, the induced drag and the rolling moment of a straight wing when you give your
/// own rule for the lift of a wing section at each angle.
///
/// Returns dimensionless `[CL, CDi, Cl]` with a caller-supplied nonlinear section curve.
///
/// # Usage
///
/// `aspect_ratio`, `taper`, `alpha` and the station order have the same units and
/// ranges as [`lifting_line_general`]. The callback `section(station_index, angle)`
/// receives the zero-based station and effective angle in radians, and returns the
/// dimensionless section lift coefficient, including any zero-lift offset.
/// `iteration = [damping, tolerance]`: finite `0 < damping <= 1` and finite
/// `tolerance > 0`, an absolute tolerance on `Gamma/(2 b U)` at every station.
/// `max_steps > 0` bounds residual evaluations. The first `2*n` entries of `work`
/// are overwritten, starting from zero circulation each call; its tail is untouched.
/// Choose damping for the curve and resolution; finer grids may require smaller damping.
/// The callback must supply a consistent curve throughout a solve.
///
/// # Errors
///
/// `InvalidInput` names invalid `aspect_ratio`, `taper`, `alpha`, `damping`,
/// `tolerance`, `max_steps`, or `work`, checked in that order. `NotFinite` means
/// a nonfinite callback value or intermediate result. `NotConverged { steps }`
/// means the residual did not reach tolerance in `max_steps` evaluations.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::lifting_line_general::lifting_line_nonlinear;
/// let mut work = [0.0_f64; 6];
/// let curve = |_: usize, a: f64| 6.0 * a / (1.0 + a * a);
/// let result = lifting_line_nonlinear(8.0, 0.4, &[0.06, 0.1, 0.12],
///     curve, [0.1, 1e-10], 2000, &mut work).unwrap();
/// assert!(result[0] > 0.0 && result[2] > 0.0);
/// ```
///
/// # How it fits
///
/// It takes the wing and the angles as [`lifting_line_general`] does, and adds your own section
/// curve. For a linear curve, [`lifting_line_general`] is faster. Method: see [fixed-point
/// iteration](https://en.wikipedia.org/wiki/Fixed-point_iteration).
///
/// # See also
///
/// [`lifting_line_general`] for the direct linear solve. The module doc derives
/// the iteration and defines the rolling-moment sign.
///
/// # References
///
/// Method: `docs/methods/lifting_line_general.md#lifting_line_nonlinear`.
///
/// Not complete: the source was not read with a locator (read: none). Prandtl (1918), missing; read: none.
pub fn lifting_line_nonlinear<T: Float, F: FnMut(usize, T) -> T>(
    aspect_ratio: T,
    taper: T,
    alpha: &[T],
    mut section: F,
    iteration: [T; 2],
    max_steps: u32,
    work: &mut [T],
) -> Result<[T; 3], Error> {
    check_wing(aspect_ratio, taper, alpha)?;
    let [damping, tolerance] = iteration;
    check_positive("damping", damping)?;
    check_in("damping", damping, T::ZERO, T::ONE)?;
    check_positive("tolerance", tolerance)?;
    if max_steps == 0 {
        return Err(invalid("max_steps", "must be positive"));
    }
    let n = alpha.len();
    let buffers = work
        .get_mut(..2 * n)
        .ok_or_else(|| invalid("work", "length must be at least 2*n"))?;
    let (a, target) = buffers.split_at_mut(n);
    a.fill(T::ZERO);
    for _ in 0..max_steps {
        target.fill(T::ZERO);
        let mut residual = T::ZERO;
        for (j, angle) in alpha.iter().enumerate() {
            let theta = station::<T>(j, n)?;
            let mut induced = T::ZERO;
            let mut current = T::ZERO;
            for (k, coefficient) in a.iter().enumerate() {
                let order = count::<T>(k + 1)?;
                let term = *coefficient * (order * theta).sin();
                current = current + term;
                induced = induced + order * term;
            }
            let effective = finite(*angle - induced / theta.sin())?;
            let cl = finite(section(j, effective))?;
            let wanted = finite(chord(aspect_ratio, taper, theta) * cl / T::from_u32(4))?;
            residual = residual.max(finite(wanted - current)?.abs());
            for (k, value) in target.iter_mut().enumerate() {
                *value = finite(*value + wanted * (count::<T>(k + 1)? * theta).sin())?;
            }
        }
        if residual <= tolerance {
            return coefficients_result(aspect_ratio, a.iter().copied());
        }
        let factor = T::TWO / count::<T>(n + 1)?;
        for (value, next) in a.iter_mut().zip(target.iter()) {
            *value = finite(*value + damping * (factor * *next - *value))?;
        }
    }
    Err(Error::NotConverged { steps: max_steps })
}

fn check_wing<T: Float>(aspect_ratio: T, taper: T, alpha: &[T]) -> Result<(), Error> {
    check_positive("aspect_ratio", aspect_ratio)?;
    check_in("taper", taper, T::ZERO, T::from_u32(10))?;
    if !(1..=500).contains(&alpha.len()) {
        return Err(invalid("alpha", "length must be in 1..=500"));
    }
    for angle in alpha {
        check_finite("alpha", *angle)?;
    }
    Ok(())
}

fn count<T: Float>(value: usize) -> Result<T, Error> {
    u32::try_from(value)
        .map(T::from_u32)
        .map_err(|_| invalid("alpha", "count exceeds u32"))
}

fn station<T: Float>(index: usize, n: usize) -> Result<T, Error> {
    Ok(T::PI * count::<T>(index + 1)? / count::<T>(n + 1)?)
}

fn chord<T: Float>(ar: T, taper: T, theta: T) -> T {
    T::TWO / (ar * (T::ONE + taper)) * (T::ONE - (T::ONE - taper) * theta.cos().abs())
}

fn coefficients_result<T: Float>(
    ar: T,
    coefficients: impl Iterator<Item = T>,
) -> Result<[T; 3], Error> {
    let mut first = T::ZERO;
    let mut second = T::ZERO;
    let mut total = T::ZERO;
    for (k, coefficient) in coefficients.enumerate() {
        if k == 0 {
            first = coefficient;
        }
        if k == 1 {
            second = coefficient;
        }
        total = total + count::<T>(k + 1)? * coefficient * coefficient;
    }
    let pa = T::PI * ar;
    Ok([
        finite(pa * first)?,
        finite(pa * total)?,
        finite(-pa * second / T::from_u32(4))?,
    ])
}

#[rustfmt::skip]
#[path = "generated/lifting_line_general.rs"]
mod forms;
pub use forms::*;
