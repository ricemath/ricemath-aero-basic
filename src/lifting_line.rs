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

/// Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it
/// to size a wing for a given lift.
///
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
/// # How it fits
///
/// [`elliptic_wing`] is the closed-form best case (`e = 1`) that you can compare with. For a wing
/// that leans back use [`vlm`](crate::vlm()), and for different angles on the left and the right
/// use [`lifting_line_general`](crate::lifting_line_general::lifting_line_general). The function
/// calls [`solve_dense`](crate::solve_dense). Method: see [Prandtl's lifting-line
/// theory](https://en.wikipedia.org/wiki/Lifting-line_theory).
///
/// # See also
///
/// - [`crate::elliptic_wing`] — closed form with unit efficiency.
/// - [`crate::vlm()`] — flat swept wing.
/// - [`crate::solve_dense`] — underlying linear solve.
///
/// # References
///
/// Method: `docs/methods/lifting_line.md#lifting_line`.
///
/// Not complete: the source was not read with a locator (read: none). Prandtl (1918), missing; read: none; Anderson (unknown), missing; read: none.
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

/// Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the
/// best case. You need it as a quick estimate or as a check of `lifting_line`.
///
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
/// # How it fits
///
/// Use it as a quick estimate or to check [`lifting_line`](crate::lifting_line()), which gives an
/// efficiency of at most 1 for a tapered wing. For many wings in one call use
/// [`elliptic_wing_batch`](crate::elliptic_wing_batch). Method: see [elliptical
/// wing](https://en.wikipedia.org/wiki/Elliptical_wing).
///
/// # See also
///
/// - [`crate::lifting_line()`] — trapezoidal wing with twist and computed efficiency.
/// - [`crate::vlm()`] — flat swept wing.
///
/// # References
///
/// Method: `docs/methods/lifting_line.md#elliptic_wing`.
///
/// Not complete: the source was not read with a locator (read: none). Prandtl (1918), missing; read: none; Anderson (unknown), missing; read: none.
pub fn elliptic_wing<T: Float>(aspect_ratio: T, a0: T, alpha: T) -> Result<[T; 2], Error> {
    check_positive("aspect_ratio", aspect_ratio)?;
    check_positive("a0", a0)?;
    check_finite("alpha", alpha)?;
    let pa = T::PI * aspect_ratio;
    let cl = a0 * alpha / (T::ONE + a0 / pa);
    Ok([finite(cl)?, finite(cl * cl / pa)?])
}

mod uncertain_forms;
pub use uncertain_forms::{EllipticWingU, elliptic_wing_propagate, elliptic_wing_u};

#[rustfmt::skip]
#[path = "generated/lifting_line.rs"]
mod forms;
pub use forms::*;

mod uncertain_solver;
pub use uncertain_solver::lifting_line_u;
