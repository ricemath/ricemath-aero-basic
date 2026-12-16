//! Prandtl lifting-line theory of a straight, tapered, linearly twisted wing (the monoplane
//! equation solved by collocation), and the closed forms of the elliptic wing.
//!
//! Row `LIFTING-LINE`; tests are in `tests/lifting_line.rs`. The spec holds the input
//! rules, citations and validation routes. Public signatures:
//!
//! ```text
//! pub fn lifting_line<T: Float>(aspect_ratio: T, taper: T, alpha_root: T, washout: T, a0: T,
//!     n: usize, work: &mut [T]) -> Result<[T; 3], Error>              // [CL, CDi, e]
//! pub fn elliptic_wing<T: Float>(aspect_ratio: T, a0: T, alpha: T) -> Result<[T; 2], Error> // [CL, CDi]
//! ```
//!
//! Wing: span `b`, chord `c = c_r (1 - (1 - taper) |2 y / b|)`, `c_r / b = 2 / (AR (1 +
//! taper))`, geometric angle `alpha_root - washout |2 y / b|` (washout > 0: the tip has the
//! smaller angle), section lift slope `a0` (2 pi for thin-airfoil theory). With
//! `y = -(b / 2) cos th` and `Gamma = 2 b U sum A_k sin(k th)` over the odd `k = 1, 3, ...,
//! 2 n - 1` (symmetric loading), the equation at `th_j = pi j / (2 n)`, `j = 1..=n`:
//! `sum_k A_k sin(k th_j) (sin th_j + k mu_j) = mu_j alpha_j sin th_j`,
//! `mu_j = a0 c(th_j) / (4 b)`. Then `CL = pi AR A_1`, `CDi = pi AR sum k A_k^2`,
//! `e = A_1^2 / sum k A_k^2`. Operation order (the fixtures were measured with it):
//!
//! ```text
//! cr_b = 2 / (ar * (1 + taper))
//! row j (1..=n): th = pi * j / (2 n) (as T::PI * from_u32(j) / from_u32(2 n)); c = cos(th); sn = sin(th)
//!     mu = a0 * 0.25 * cr_b * (1 - (1 - taper) * c); al = alpha_root - washout * c
//!     column k (1..=n): fk = from_u32(2 k - 1); sin(fk * th) * (sn + fk * mu); rhs = mu * al * sn
//! solve: crate::solve_dense(&mut work[..n * (n + 1)], n); A_k in the last column
//! tot = 0; tot = tot + from_u32(2 k - 1) * A * A (k ascending); pa = pi * ar
//! [pa * A_1, pa * tot, A_1 * A_1 / tot]     each checked with finite (zero lift: e is NotFinite)
//! elliptic: pa = pi * ar; cl = a0 * alpha / (1 + a0 / pa); [cl, cl * cl / pa]
//! ```
//!
//! Inputs, in this order: `aspect_ratio` finite and > 0 (`InvalidInput` `"aspect_ratio"`);
//! `taper` finite in `[0, 10]` (`"taper"`); `alpha_root`, `washout` finite (`"alpha_root"`,
//! `"washout"`); `a0` finite and > 0 (`"a0"`); `n` in `1..=500` (`"n"`); `work` (`"work"`:
//! length at least `n * (n + 1)`). `elliptic_wing`: `"aspect_ratio"`, `"a0"`, `"alpha"`.
//!
//! Fixture rows: `lifting_line` (`args` = `aspect_ratio,taper,alpha_root,washout,a0`,
//! `method` = `n:<n>`, read with `Case::count`; `index` 0 to 2), `elliptic_wing` (`args` =
//! `aspect_ratio,a0,alpha`, `index` 0 and 1).
//!
//! Use the crate-internal helpers `crate::error::{invalid, check_finite, check_positive,
//! check_in, finite}` for the input checks and the result check. No slice indexing in `src/`
//! (the lint `indexing_slicing` is an error): fill the rows with `chunks_exact_mut`. Convert
//! the counts with `u32::try_from` (no `as` cast).

use crate::error::{Error, check_finite, check_in, check_positive, finite, invalid};
use crate::float::Float;

/// Returns `[CL, CDi, e]` for a symmetric trapezoidal wing with linear washout.
///
/// # Usage
///
/// Use for `[CL, CDi, e]` of a straight symmetric trapezoidal wing with linear twist;
/// use `vlm` for sweep or `elliptic_wing` for the elliptic closed form.
/// All scalar inputs are finite: `aspect_ratio > 0`, tip/root chord ratio `taper`
/// in `[0, 10]`, section lift slope `a0 > 0` per radian, and `alpha_root`, `washout`
/// in radians. Positive washout reduces the tip angle. `n` is in `1..=500`;
/// the first `n * (n + 1)` entries of `work` are overwritten.
/// Do not pass degrees; zero loading makes the efficiency undefined.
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
/// `InvalidInput` names the first argument outside the Usage ranges, including `"work"`
/// when fewer than `n * (n + 1)` entries are supplied. The dense solve can also name
/// `"a"` if extreme inputs produce nonfinite matrix entries.
/// `Singular` means a zero pivot in the system. `NotFinite` means a nonfinite result,
/// including undefined efficiency when the solved loading is zero.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::lifting_line;
/// let mut work = [0.0_f64; 72];
/// let [cl, cdi, e] = lifting_line(8.0, 0.4, 0.1, 0.0,
///     2.0 * core::f64::consts::PI, 8, &mut work).unwrap();
/// assert!(cl > 0.0 && cdi > 0.0 && e > 0.98 && e <= 1.0);
/// ```
///
/// # See also
///
/// - [`crate::elliptic_wing`] — closed form with unit efficiency.
/// - [`crate::vlm()`] — flat swept wing.
/// - [`crate::solve_dense`] — underlying linear solve.
pub fn lifting_line<T: Float>(
    aspect_ratio: T,
    taper: T,
    alpha_root: T,
    washout: T,
    a0: T,
    n: usize,
    work: &mut [T],
) -> Result<[T; 3], Error> {
    check_positive("aspect_ratio", aspect_ratio)?;
    check_in("taper", taper, T::ZERO, T::from_f64(10.0))?;
    check_finite("alpha_root", alpha_root)?;
    check_finite("washout", washout)?;
    check_positive("a0", a0)?;
    if !(1..=500).contains(&n) {
        return Err(invalid("n", "must be in 1..=500"));
    }
    let matrix = work
        .get_mut(..n * (n + 1))
        .ok_or_else(|| invalid("work", "length must be at least n * (n + 1)"))?;
    fill_matrix([aspect_ratio, taper, alpha_root, washout, a0], n, matrix)?;
    crate::solve_dense(matrix, n)?;
    let first = matrix.get(n).copied().unwrap_or(T::NAN);
    let mut total = T::ZERO;
    for (k, row) in (1..=n).zip(matrix.chunks_exact(n + 1)) {
        let odd = count::<T>(2 * k - 1)?;
        let coefficient = row.get(n).copied().unwrap_or(T::NAN);
        total = total + odd * coefficient * coefficient;
    }
    let pa = T::PI * aspect_ratio;
    Ok([
        finite(pa * first)?,
        finite(pa * total)?,
        finite(first * first / total)?,
    ])
}

/// Converts a bounded collocation count without a narrowing cast.
fn count<T: Float>(value: usize) -> Result<T, Error> {
    u32::try_from(value)
        .map(T::from_u32)
        .map_err(|_| invalid("n", "count must fit in u32"))
}

/// Assembles the augmented monoplane equations in the documented operation order.
fn fill_matrix<T: Float>(inputs: [T; 5], n: usize, matrix: &mut [T]) -> Result<(), Error> {
    let [ar, taper, alpha_root, washout, a0] = inputs;
    let cr_b = T::TWO / (ar * (T::ONE + taper));
    let twice_n = count::<T>(2 * n)?;
    for (j, row) in (1..=n).zip(matrix.chunks_exact_mut(n + 1)) {
        let theta = T::PI * count::<T>(j)? / twice_n;
        let cosine = theta.cos();
        let sine = theta.sin();
        let mu = a0 * T::from_f64(0.25) * cr_b * (T::ONE - (T::ONE - taper) * cosine);
        let alpha = alpha_root - washout * cosine;
        for (k, cell) in (1..=n).zip(row.iter_mut()) {
            let odd = count::<T>(2 * k - 1)?;
            *cell = (odd * theta).sin() * (sine + odd * mu);
        }
        if let Some(rhs) = row.get_mut(n) {
            *rhs = mu * alpha * sine;
        }
    }
    Ok(())
}

/// Returns `[CL, CDi]` for an elliptic wing: `CL = a0 alpha / (1 + a0 / (pi AR))`
/// and `CDi = CL^2 / (pi AR)`. Span efficiency is exactly one.
///
/// # Usage
///
/// Use for dimensionless lift and induced drag of an elliptically loaded wing;
/// use `lifting_line` for trapezoidal geometry and twist.
/// `aspect_ratio` and the section lift slope `a0` are finite and positive;
/// `a0` is per radian and `alpha` is finite, in radians. No work buffer is needed.
/// Do not pass degrees or use this unit-efficiency model for a general planform.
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
/// `InvalidInput` names `"aspect_ratio"` or `"a0"` when nonfinite or nonpositive,
/// or `"alpha"` when nonfinite, checked in that order.
/// `NotFinite` means the inputs produce a nonfinite lift or induced drag.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::elliptic_wing;
/// let [cl, cdi] = elliptic_wing(8.0_f64, 2.0 * core::f64::consts::PI, 0.1).unwrap();
/// assert!(cl > 0.0 && cdi > 0.0);
/// ```
///
/// # See also
///
/// - [`crate::lifting_line()`] — trapezoidal wing with twist and computed efficiency.
/// - [`crate::vlm()`] — flat swept wing.
pub fn elliptic_wing<T: Float>(aspect_ratio: T, a0: T, alpha: T) -> Result<[T; 2], Error> {
    check_positive("aspect_ratio", aspect_ratio)?;
    check_positive("a0", a0)?;
    check_finite("alpha", alpha)?;
    let pa = T::PI * aspect_ratio;
    let cl = a0 * alpha / (T::ONE + a0 / pa);
    Ok([finite(cl)?, finite(cl * cl / pa)?])
}

/// Returns `[CL, CDi, Cl]` of a trapezoidal wing with ailerons and roll rate (all Fourier terms).
///
/// # Usage
///
/// `wing` is `[aspect_ratio, taper, alpha_root, washout, a0]` as in [`lifting_line()`].
/// `control` is `[aileron, eta_inner, eta_outer, roll_rate]`: `aileron` (rad) is added to the
/// incidence on the left (`y < 0`) and subtracted on the right for
/// `0 <= eta_inner <= |2 y / b| <= eta_outer <= 1`; `roll_rate` is `p b / (2 U)`, positive right
/// wing down, as is `Cl` (rolling moment over `q S b`). `n` is in `2..=500`; `work` needs
/// `n * (n + 2)` entries. Aileron ends make convergence in `n` slow. Citation not read.
///
/// # Precision
///
/// Evaluated entirely in `T`. No error bound is stated.
///
/// # Errors
///
/// `InvalidInput` names the argument outside its range; `Singular` and `NotFinite` as in
/// [`lifting_line()`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::lifting_line::lifting_line_asymmetric;
/// let mut work = [0.0_f64; 440];
/// let [_, _, roll] = lifting_line_asymmetric([8.0, 0.5, 0.08, 0.0, 6.2],
///     [0.1, 0.5, 0.95, 0.0], 20, &mut work).unwrap();
/// assert!(roll > 0.0);
/// ```
///
/// # See also
///
/// - [`crate::lifting_line()`] — symmetric loading.
pub fn lifting_line_asymmetric<T: Float>(
    wing: [T; 5],
    control: [T; 4],
    n: usize,
    work: &mut [T],
) -> Result<[T; 3], Error> {
    let [aspect_ratio, taper, alpha_root, washout, a0] = wing;
    let [aileron, inner, outer, roll_rate] = control;
    let planform = [aspect_ratio, taper, alpha_root, washout];
    check_planform(planform)?;
    check_positive("a0", a0)?;
    check_finite("aileron", aileron)?;
    check_in("eta_inner", inner, T::ZERO, T::ONE)?;
    check_in("eta_outer", outer, inner, T::ONE)?;
    check_finite("roll_rate", roll_rate)?;
    let (matrix, _) = split_work(n, work)?;
    solve_full(planform, control, matrix, n, |_, alpha| [a0, a0 * alpha])?;
    let [lift, drag] = lift_and_drag(aspect_ratio, solution(matrix, n))?;
    let second = solution(matrix, n).nth(1).unwrap_or(T::NAN);
    let roll = T::PI * aspect_ratio * second * T::from_f64(0.25);
    Ok([lift, drag, finite(roll)?])
}

/// Returns `[CL, CDi]` of a trapezoidal wing with the section curve `cl(alpha)` of the caller,
/// linear between the points of `alpha_table` (rad) and `cl_table`.
///
/// # Usage
///
/// `wing` is `[aspect_ratio, taper, alpha_root, washout]` as in [`lifting_line()`]. The tables
/// have one length, at least 2; angles are finite and strictly increasing; lifts are finite and
/// nondecreasing (a falling curve has no unique solution). The solved effective incidences must
/// be inside the table. `n` is in `2..=500`; `work` needs `n * (n + 2)` entries. Newton
/// iteration on the table segments of the lifting-line equation (citation not read).
///
/// # Precision
///
/// Evaluated entirely in `T`. No error bound is stated.
///
/// # Errors
///
/// `InvalidInput` names the argument outside its range. `NotConverged` when the segments still
/// change after 100 solves. `Singular` and `NotFinite` as in [`lifting_line()`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::lifting_line::lifting_line_nonlinear;
/// let mut work = [0.0_f64; 255];
/// let [cl, cdi] = lifting_line_nonlinear([8.0, 0.5, 0.2, 0.0],
///     &[-0.5, 0.2, 0.9], &[-3.0, 1.2, 1.2], 15, &mut work).unwrap();
/// assert!(cl > 0.0 && cl < 1.2 && cdi > 0.0);
/// ```
///
/// # See also
///
/// - [`crate::lifting_line()`] — linear section curve.
pub fn lifting_line_nonlinear<T: Float>(
    wing: [T; 4],
    alpha_table: &[T],
    cl_table: &[T],
    n: usize,
    work: &mut [T],
) -> Result<[T; 2], Error> {
    check_planform(wing)?;
    check_curve(alpha_table, cl_table)?;
    let (matrix, effective) = split_work(n, work)?;
    effective.fill(T::ZERO);
    let control = [T::ZERO, T::ZERO, T::ONE, T::ZERO];
    for _ in 0..SOLVES {
        solve_full(wing, control, matrix, n, |j, alpha| {
            let at = effective.get(j - 1).copied().unwrap_or(T::NAN);
            let (_, [x, y], slope) = segment(alpha_table, cl_table, at);
            [slope, y + slope * (alpha - x)]
        })?;
        let mut changed = false;
        for (j, at) in (1..=n).zip(effective.iter_mut()) {
            let (theta, alpha) = station(wing, control, n, j)?;
            let mut next = alpha;
            for (k, a) in (1..=n).zip(solution(matrix, n)) {
                let term = count::<T>(k)?;
                next = next - term * a * (term * theta).sin() / theta.sin();
            }
            changed |=
                segment(alpha_table, cl_table, next).0 != segment(alpha_table, cl_table, *at).0;
            *at = next;
        }
        if !changed {
            let low = alpha_table.first().copied().unwrap_or(T::NAN);
            let high = alpha_table.last().copied().unwrap_or(T::NAN);
            if effective.iter().any(|&a| a < low || a > high) {
                return Err(invalid("alpha_table", "does not cover the solution"));
            }
            return lift_and_drag(wing.first().copied().unwrap_or(T::NAN), solution(matrix, n));
        }
    }
    Err(Error::NotConverged { steps: SOLVES })
}

/// The largest number of linear solves of the nonlinear iteration.
const SOLVES: u32 = 100;

/// Checks `[aspect_ratio, taper, alpha_root, washout]`.
fn check_planform<T: Float>(wing: [T; 4]) -> Result<(), Error> {
    let [aspect_ratio, taper, alpha_root, washout] = wing;
    check_positive("aspect_ratio", aspect_ratio)?;
    check_in("taper", taper, T::ZERO, T::from_f64(10.0))?;
    check_finite("alpha_root", alpha_root)?;
    check_finite("washout", washout)
}

/// Splits `work` into the augmented matrix and `n` further entries.
fn split_work<T: Float>(n: usize, work: &mut [T]) -> Result<(&mut [T], &mut [T]), Error> {
    if !(2..=500).contains(&n) {
        return Err(invalid("n", "must be in 2..=500"));
    }
    work.get_mut(..n * (n + 2))
        .ok_or_else(|| invalid("work", "length must be at least n * (n + 2)"))
        .map(|used| used.split_at_mut(n * (n + 1)))
}

/// Gives `th_j = pi j / (n + 1)` and the geometric incidence there.
fn station<T: Float>(wing: [T; 4], control: [T; 4], n: usize, j: usize) -> Result<(T, T), Error> {
    let [_, _, alpha_root, washout] = wing;
    let [aileron, inner, outer, roll_rate] = control;
    let theta = T::PI / count::<T>(n + 1)? * count::<T>(j)?;
    let eta = -theta.cos();
    let span = eta.abs();
    let mut alpha = alpha_root - washout * span + roll_rate * eta;
    // The centre station belongs to neither aileron.
    if 2 * j != n + 1 && span >= inner && span <= outer {
        alpha = if eta < T::ZERO {
            alpha + aileron
        } else {
            alpha - aileron
        };
    }
    Ok((theta, alpha))
}

/// Assembles and solves the equations with all Fourier terms. `section` gives the lift slope
/// and the lift at the geometric incidence of station `j`.
fn solve_full<T: Float>(
    wing: [T; 4],
    control: [T; 4],
    matrix: &mut [T],
    n: usize,
    section: impl Fn(usize, T) -> [T; 2],
) -> Result<(), Error> {
    let [aspect_ratio, taper, ..] = wing;
    let root_mu = T::HALF / (aspect_ratio * (T::ONE + taper));
    for (j, row) in (1..=n).zip(matrix.chunks_exact_mut(n + 1)) {
        let (theta, alpha) = station(wing, control, n, j)?;
        let sine = theta.sin();
        let mu = root_mu * (T::ONE - (T::ONE - taper) * theta.cos().abs());
        let [slope, lift] = section(j, alpha);
        for (k, cell) in (1..=n).zip(row.iter_mut()) {
            let term = count::<T>(k)?;
            *cell = (term * theta).sin() * (sine + term * mu * slope);
        }
        if let Some(rhs) = row.get_mut(n) {
            *rhs = mu * lift * sine;
        }
    }
    crate::solve_dense(matrix, n)?;
    Ok(())
}

/// The coefficients `A_1, A_2, ...` of a solved augmented matrix.
fn solution<T: Float>(matrix: &[T], n: usize) -> impl Iterator<Item = T> {
    matrix
        .chunks_exact(n + 1)
        .map(move |row| row.get(n).copied().unwrap_or(T::NAN))
}

/// `[CL, CDi]` of the Fourier coefficients.
fn lift_and_drag<T: Float>(
    aspect_ratio: T,
    coefficients: impl Iterator<Item = T>,
) -> Result<[T; 2], Error> {
    let mut first = T::ZERO;
    let mut total = T::ZERO;
    for (k, a) in (1..).zip(coefficients) {
        if k == 1 {
            first = a;
        }
        total = total + count::<T>(k)? * a * a;
    }
    let pa = T::PI * aspect_ratio;
    Ok([finite(pa * first)?, finite(pa * total)?])
}

/// Checks the section curve.
fn check_curve<T: Float>(alpha_table: &[T], cl_table: &[T]) -> Result<(), Error> {
    let rising = |t: &[T], strict: bool| {
        t.iter()
            .zip(t.iter().skip(1))
            .all(|(&a, &b)| b > a || (!strict && b >= a))
    };
    if alpha_table.len() < 2
        || alpha_table.iter().any(|a| !a.is_finite())
        || !rising(alpha_table, true)
    {
        return Err(invalid("alpha_table", "needs 2 or more rising values"));
    }
    if cl_table.len() != alpha_table.len()
        || cl_table.iter().any(|c| !c.is_finite())
        || !rising(cl_table, false)
    {
        return Err(invalid(
            "cl_table",
            "needs one nondecreasing value per angle",
        ));
    }
    Ok(())
}

/// Gives the index, first point and slope of the table segment at `alpha` (end segments outside).
fn segment<T: Float>(alpha_table: &[T], cl_table: &[T], alpha: T) -> (usize, [T; 2], T) {
    let points = alpha_table.iter().copied().zip(cl_table.iter().copied());
    let pairs = points.clone().zip(points.skip(1));
    let mut found = (0, [T::NAN; 2], T::NAN);
    for (i, ((x0, y0), (x1, y1))) in pairs.enumerate() {
        if i == 0 || x0 <= alpha {
            found = (i, [x0, y0], (y1 - y0) / (x1 - x0));
        }
    }
    found
}

/// Returns the lift-curve slope (per radian) of a swept wing:
/// `pi AR / (1 + sqrt(1 + (pi AR / (a0 cos(sweep)))^2))`.
///
/// # Usage
///
/// Helmbold-Diederich formula for incompressible flow (citation not read). `aspect_ratio > 0`;
/// `sweep` is the half-chord sweep in radians, `|sweep| <= 1.4`; `a0 > 0` is the unswept
/// section lift slope per radian.
///
/// # Precision
///
/// Evaluated entirely in `T`. No error bound is stated.
///
/// # Errors
///
/// `InvalidInput` names `"aspect_ratio"`, `"sweep"` or `"a0"`; `NotFinite` for a result that
/// is not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::lifting_line::swept_lift_slope;
/// let straight = swept_lift_slope(6.0_f64, 0.0, 6.28).unwrap();
/// assert!(swept_lift_slope(6.0, 0.6, 6.28).unwrap() < straight);
/// ```
///
/// # See also
///
/// - [`crate::vlm()`] — vortex lattice of a swept wing.
pub fn swept_lift_slope<T: Float>(aspect_ratio: T, sweep: T, a0: T) -> Result<T, Error> {
    check_positive("aspect_ratio", aspect_ratio)?;
    check_in("sweep", sweep, T::from_f64(-1.4), T::from_f64(1.4))?;
    check_positive("a0", a0)?;
    let pa = T::PI * aspect_ratio;
    finite(pa / (T::ONE + T::ONE.hypot(pa / (a0 * sweep.cos()))))
}
