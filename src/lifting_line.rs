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

/// Returns `[CL, CDi, Cl]` of a trapezoidal wing with ailerons and roll rate: the monoplane
/// equation with all Fourier terms `k = 1..=n`, collocated at `th_j = pi j / (n + 1)`.
///
/// # Usage
///
/// `wing` is `[aspect_ratio, taper, alpha_root, washout, a0]` with the units and ranges of
/// [`lifting_line()`]. `control` is `[aileron, eta_inner, eta_outer, roll_rate]`:
/// `aileron` (rad) is the change of the effective section incidence, added on the left
/// (`y < 0`) and subtracted on the right for `eta_inner <= |2 y / b| <= eta_outer`
/// (`0 <= eta_inner <= eta_outer <= 1`); `roll_rate` is `p b / (2 U)`, positive right wing
/// down. `Cl` is the rolling moment divided by `q S b`, positive right wing down.
/// `n` is in `2..=500`; the first `n * (n + 1)` entries of `work` are overwritten.
/// The jumps of incidence at the aileron ends make the result converge slowly with `n`.
///
/// Method: Prandtl lifting-line theory, Fourier collocation (citation not read).
///
/// # Precision
///
/// Evaluated entirely in `T`, with no promotion to `f64`. No error bound is stated.
///
/// # Errors
///
/// `InvalidInput` names the first argument outside its range (`"aspect_ratio"`, `"taper"`,
/// `"alpha_root"`, `"washout"`, `"a0"`, `"aileron"`, `"eta_inner"`, `"eta_outer"`,
/// `"roll_rate"`, `"n"`, `"work"`). `Singular` and `NotFinite` as in [`lifting_line()`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::lifting_line::lifting_line_asymmetric;
/// let mut work = [0.0_f64; 420];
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
    check_asymmetric(wing, control)?;
    if !(2..=500).contains(&n) {
        return Err(invalid("n", "must be in 2..=500"));
    }
    let matrix = work
        .get_mut(..n * (n + 1))
        .ok_or_else(|| invalid("work", "length must be at least n * (n + 1)"))?;
    fill_full_matrix(wing, control, n, matrix)?;
    crate::solve_dense(matrix, n)?;
    let solution = || {
        matrix
            .chunks_exact(n + 1)
            .map(|row| row.get(n).copied().unwrap_or(T::NAN))
    };
    let [aspect_ratio, ..] = wing;
    let [lift, drag] = lift_and_drag(aspect_ratio, solution())?;
    let second = solution().nth(1).unwrap_or(T::NAN);
    let roll = T::PI * aspect_ratio * second * T::from_f64(0.25);
    Ok([lift, drag, finite(roll)?])
}

/// Checks the wing and control inputs of the asymmetric wing, in argument order.
fn check_asymmetric<T: Float>(wing: [T; 5], control: [T; 4]) -> Result<(), Error> {
    let [aspect_ratio, taper, alpha_root, washout, a0] = wing;
    let [aileron, inner, outer, roll_rate] = control;
    check_positive("aspect_ratio", aspect_ratio)?;
    check_in("taper", taper, T::ZERO, T::from_f64(10.0))?;
    check_finite("alpha_root", alpha_root)?;
    check_finite("washout", washout)?;
    check_positive("a0", a0)?;
    check_finite("aileron", aileron)?;
    check_in("eta_inner", inner, T::ZERO, T::ONE)?;
    check_in("eta_outer", outer, inner, T::ONE)?;
    check_finite("roll_rate", roll_rate)
}

/// Assembles the augmented equations with all Fourier terms.
fn fill_full_matrix<T: Float>(
    wing: [T; 5],
    control: [T; 4],
    n: usize,
    matrix: &mut [T],
) -> Result<(), Error> {
    let [aspect_ratio, taper, alpha_root, washout, a0] = wing;
    let [aileron, inner, outer, roll_rate] = control;
    let spacing = T::PI / count::<T>(n + 1)?;
    let root_mu = a0 * T::HALF / (aspect_ratio * (T::ONE + taper));
    for (j, row) in (1..=n).zip(matrix.chunks_exact_mut(n + 1)) {
        let theta = spacing * count::<T>(j)?;
        let eta = -theta.cos();
        let span = eta.abs();
        let sine = theta.sin();
        let mu = root_mu * (T::ONE - (T::ONE - taper) * span);
        let mut alpha = alpha_root - washout * span + roll_rate * eta;
        // The centre station belongs to neither aileron.
        if 2 * j != n + 1 && span >= inner && span <= outer {
            alpha = if eta < T::ZERO {
                alpha + aileron
            } else {
                alpha - aileron
            };
        }
        for (k, cell) in (1..=n).zip(row.iter_mut()) {
            let term = count::<T>(k)?;
            *cell = (term * theta).sin() * (sine + term * mu);
        }
        if let Some(rhs) = row.get_mut(n) {
            *rhs = mu * alpha * sine;
        }
    }
    Ok(())
}

/// `[CL, CDi]` of the Fourier coefficients `A_1, A_2, ...`.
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

/// The largest number of sweeps of the nonlinear iteration.
const SWEEPS: u32 = 20_000;

/// Returns `[CL, CDi]` of a trapezoidal wing whose section lift follows a caller curve
/// `cl(alpha)`, linear between the points of `alpha_table` and `cl_table`.
///
/// # Usage
///
/// `wing` is `[aspect_ratio, taper, alpha_root, washout]` as in [`lifting_line()`]; loading is
/// symmetric. The tables have the same length, at least 2; `alpha_table` (rad) is finite and
/// strictly increasing; `cl_table` is finite and nondecreasing (a flat stall top is allowed, a
/// falling curve is not: its solutions are not unique). The solved effective incidences must be
/// inside the table. `n` is in `1..=200`, the number of stations `th_j = pi j / (n + 1)`; the
/// first `2 n` entries of `work` are overwritten.
///
/// Method: Multhopp-type station-by-station iteration of the lifting-line equation
/// (citation not read).
///
/// # Precision
///
/// Evaluated entirely in `T`, with no promotion to `f64`. The iteration stops at a residual of
/// `(16 + 4 n)` machine epsilons of `T` times the largest loading. No error bound is stated.
///
/// # Errors
///
/// `InvalidInput` names `"aspect_ratio"`, `"taper"`, `"alpha_root"`, `"washout"`,
/// `"alpha_table"`, `"cl_table"`, `"n"` or `"work"`. `NotConverged` after 20000 sweeps,
/// `NotFinite` for a result that is not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::lifting_line::lifting_line_nonlinear;
/// let mut work = [0.0_f64; 30];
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
    let [aspect_ratio, taper, alpha_root, washout] = wing;
    check_positive("aspect_ratio", aspect_ratio)?;
    check_in("taper", taper, T::ZERO, T::from_f64(10.0))?;
    check_finite("alpha_root", alpha_root)?;
    check_finite("washout", washout)?;
    let slope = steepest_slope(alpha_table, cl_table)?;
    if !(1..=200).contains(&n) {
        return Err(invalid("n", "must be in 1..=200"));
    }
    let (values, coefficients) = work
        .get_mut(..2 * n)
        .ok_or_else(|| invalid("work", "length must be at least 2 n"))?
        .split_at_mut(n);
    values.fill(T::ZERO);
    coefficients.fill(T::ZERO);
    let section = Section {
        wing,
        alpha_table,
        cl_table,
        slope,
    };
    let tolerance = count::<T>(16 + 4 * n)? * T::EPSILON;
    for _ in 0..SWEEPS {
        let [residual, size, outside] = section.sweep(values, coefficients)?;
        if residual <= tolerance * size {
            if outside > T::ZERO {
                return Err(invalid("alpha_table", "does not cover the solution"));
            }
            return lift_and_drag(aspect_ratio, coefficients.iter().copied());
        }
    }
    Err(Error::NotConverged { steps: SWEEPS })
}

/// The wing and section curve of the nonlinear iteration.
struct Section<'a, T> {
    wing: [T; 4],
    alpha_table: &'a [T],
    cl_table: &'a [T],
    slope: T,
}

impl<T: Float> Section<'_, T> {
    /// One Gauss-Seidel sweep over the stations: `values` are `sum A_k sin(k th_j)`,
    /// `coefficients` are `A_k`. Gives the largest residual, the largest value and a
    /// positive number when a station is outside the table.
    fn sweep(&self, values: &mut [T], coefficients: &mut [T]) -> Result<[T; 3], Error> {
        let [aspect_ratio, taper, alpha_root, washout] = self.wing;
        let n = values.len();
        let spacing = T::PI / count::<T>(n + 1)?;
        let scale = T::TWO / count::<T>(n + 1)?;
        let root_chord = T::HALF / (aspect_ratio * (T::ONE + taper));
        let [mut residual, mut largest, mut outside] = [T::ZERO; 3];
        for (j, value) in (1..=n).zip(values.iter_mut()) {
            let theta = spacing * count::<T>(j)?;
            let span = theta.cos().abs();
            let sine = theta.sin();
            let mu = root_chord * (T::ONE - (T::ONE - taper) * span);
            let mut induced = T::ZERO;
            let mut diagonal = T::ZERO;
            for (k, a) in (1..=n).zip(coefficients.iter()) {
                let term = count::<T>(k)?;
                let wave = (term * theta).sin();
                induced = induced + term * *a * wave / sine;
                diagonal = diagonal + scale * term * wave * wave / sine;
            }
            let effective = alpha_root - washout * span - induced;
            let inside = self
                .alpha_table
                .first()
                .is_some_and(|&low| effective >= low)
                && self
                    .alpha_table
                    .last()
                    .is_some_and(|&high| effective <= high);
            if !inside {
                outside = T::ONE;
            }
            let lift = section_lift(self.alpha_table, self.cl_table, effective);
            let error = mu * lift - *value;
            let step = error / (T::ONE + mu * self.slope * diagonal);
            *value = *value + step;
            for (k, a) in (1..=n).zip(coefficients.iter_mut()) {
                *a = *a + scale * step * (count::<T>(k)? * theta).sin();
            }
            residual = residual.max(error.abs());
            largest = largest.max(value.abs());
        }
        Ok([residual, largest, outside])
    }
}

/// Checks the section curve and gives its largest slope.
fn steepest_slope<T: Float>(alpha_table: &[T], cl_table: &[T]) -> Result<T, Error> {
    if alpha_table.len() < 2 || alpha_table.iter().any(|a| !a.is_finite()) {
        return Err(invalid("alpha_table", "needs at least 2 finite values"));
    }
    if cl_table.len() != alpha_table.len() || cl_table.iter().any(|c| !c.is_finite()) {
        return Err(invalid("cl_table", "needs one finite value per angle"));
    }
    let mut slope = T::ZERO;
    let angles = alpha_table.iter().zip(alpha_table.iter().skip(1));
    let lifts = cl_table.iter().zip(cl_table.iter().skip(1));
    for ((&a0, &a1), (&c0, &c1)) in angles.zip(lifts) {
        if a1 <= a0 {
            return Err(invalid("alpha_table", "must be strictly increasing"));
        }
        if c1 < c0 {
            return Err(invalid("cl_table", "must be nondecreasing"));
        }
        slope = slope.max((c1 - c0) / (a1 - a0));
    }
    Ok(slope)
}

/// Linear interpolation of the section curve; the end values outside the table.
fn section_lift<T: Float>(alpha_table: &[T], cl_table: &[T], alpha: T) -> T {
    let mut points = alpha_table.iter().copied().zip(cl_table.iter().copied());
    let Some(mut low) = points.next() else {
        return T::NAN;
    };
    if alpha <= low.0 {
        return low.1;
    }
    for high in points {
        if alpha <= high.0 {
            return low.1 + (high.1 - low.1) * (alpha - low.0) / (high.0 - low.0);
        }
        low = high;
    }
    low.1
}

/// Returns the lift-curve slope (per radian) of a swept wing:
/// `pi AR / (1 + sqrt(1 + (pi AR / (a0 cos(sweep)))^2))`.
///
/// # Usage
///
/// Helmbold-Diederich formula for incompressible flow. `aspect_ratio > 0`; `sweep` is the
/// half-chord sweep in radians, `|sweep| <= 1.4`; `a0 > 0` is the unswept section lift slope
/// per radian. The Polhamus (DATCOM) formula at Mach 0 is algebraically the same.
/// Citation not read.
///
/// # Precision
///
/// Evaluated entirely in `T`, with no promotion to `f64`. No error bound is stated.
///
/// # Errors
///
/// `InvalidInput` names `"aspect_ratio"`, `"sweep"` or `"a0"`; `NotFinite` for a result
/// that is not finite.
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
