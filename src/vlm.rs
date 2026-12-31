//! A vortex lattice of horseshoe vortices (one chordwise row) for a flat, swept, tapered wing:
//! the lift coefficient and the induced drag coefficient (Trefftz plane).
//!
//! Row `VORTEX-LATTICE`; validation is in `tests/vlm.rs`.
//!
//! Item to write (keep the signature exactly; the spec file holds the formula, the input
//! rules, the citations and the routes):
//!
//! ```text
//! pub fn vlm<T: Float>(aspect_ratio: T, taper: T, sweep: T, alpha: T, n: usize, work: &mut [T])
//!     -> Result<[T; 2], Error>          // [CL, CDi]
//! ```
//!
//! Wing in the plane z = 0, span 2 (y from -1 to 1), area `S = 4 / AR`, root chord
//! `c_r = S / (1 + taper)`, chord `c(y) = c_r (1 - (1 - taper) |y|)`, leading edge
//! `x = |y| tan(sweep)` (sweep of the leading edge, radians). `n` strips of equal width
//! `2 / n`; strip edges `y_k = -1 + 2 k / n`. Strip `k` has a horseshoe vortex: a bound
//! segment on the quarter-chord line from `A = (|y_k| tan + c(y_k) / 4, y_k)` to
//! `B` (same at `y_k+1`), and trailing legs from `+inf` to `A` and from `B` to `+inf` along
//! `x`. Control points: the three-quarter-chord point of the strip centre. Condition: the
//! induced `w` plus `sin(alpha)` is 0 at each control point. `CL = 2 sum Gamma_k (2 / n) / S`;
//! Trefftz plane: `w_i = sum_k Gamma_k (1 / (y_i - y_k+1) - 1 / (y_i - y_k)) / (2 pi)` at the
//! strip centres, `CDi = -sum_i Gamma_i w_i (2 / n) / S`. Operation order (the fixtures were
//! measured with it):
//!
//! ```text
//! area = 4 / ar; cr = area / (1 + taper); tl = tan(sweep); fp = 4 * pi
//! edge k: y = -1 + 2 * from_u32(k) / from_u32(n); x = |y| * tl + chord(y) * 0.25
//! ctrl k: y = -1 + from_u32(2 k + 1) / from_u32(n); x = |y| * tl + chord(y) * 0.75
//! leg(P, A) = (r1x / hypot(r1x, r1y) + 1) / (fp * r1y), r1 = P - A
//! w(P, A, B) = d / (fp * cz) - leg(P, A) + leg(P, B); r0 = B - A, r1 = P - A, r2 = P - B,
//!     cz = r1x * r2y - r1y * r2x, d = r0x * (r1x / |r1| - r2x / |r2|) + r0y * (r1y / |r1| - r2y / |r2|)
//! row i: [w(ctrl_i, edge_k, edge_k+1) for k], rhs = -sin(alpha); solve with
//!     crate::solve_dense(&mut work[..n * (n + 1)], n)
//! dy = 2 / n; tot = sum of Gamma (ascending, start 0); CL = 2 * tot * dy / area
//! w_i = 0; w_i = w_i + Gamma_k * (1 / (y_i - y_k+1) - 1 / (y_i - y_k)) / (pi + pi) (k ascending)
//! di = 0; di = di + Gamma_i * w_i * dy (i ascending); CDi = -di / area
//! ```
//!
//! Inputs, in this order: `aspect_ratio` finite and > 0 (`InvalidInput` `"aspect_ratio"`);
//! `taper` finite in `[0, 10]` (`"taper"`); `sweep` finite with `|sweep| <= 1.4` (`"sweep"`);
//! `alpha` finite (`"alpha"`); `n` even, in `2..=500` (`"n"`); `work` (`"work"`: length at
//! least `n * (n + 1)`). A result that is not finite gives `NotFinite`.
//!
//! Fixture rows: `vlm` (`args` = `aspect_ratio,taper,sweep,alpha`, `method` = `n:<n>`, read
//! with `Case::count`; `index` 0 and 1).
//!
//! Use the crate-internal helpers `crate::error::{invalid, check_finite, check_positive,
//! check_in, finite}` for the input checks and the result check. No slice indexing in `src/`
//! (the lint `indexing_slicing` is an error): fill the rows with `chunks_exact_mut`. Convert
//! the counts with `u32::try_from` (no `as` cast).

use crate::error::{Error, check_finite, check_in, check_positive, finite, invalid};
use crate::float::Float;
use crate::linalg::solve_dense;

/// The wing: root chord, taper and the tangent of the sweep.
struct Wing<T> {
    /// Root chord.
    cr: T,
    /// Taper ratio.
    taper: T,
    /// Tangent of the leading-edge sweep.
    tl: T,
}

impl<T: Float> Wing<T> {
    /// The chord at span position `y`.
    fn chord(&self, y: T) -> T {
        self.cr * (T::ONE - (T::ONE - self.taper) * y.abs())
    }

    /// The point at span position `y` at the chord fraction `f`.
    fn point(&self, y: T, f: T) -> [T; 2] {
        [y.abs() * self.tl + self.chord(y) * f, y]
    }
}

/// The count `k` as a `T`.
fn count<T: Float>(k: usize) -> Result<T, Error> {
    u32::try_from(k)
        .map(T::from_u32)
        .map_err(|_| invalid("n", "is too large"))
}

/// The span position of strip edge `k`.
fn edge_y<T: Float>(k: usize, n: usize) -> Result<T, Error> {
    Ok(-T::ONE + T::TWO * count::<T>(k)? / count::<T>(n)?)
}

/// The span position of the centre of strip `i`.
fn ctrl_y<T: Float>(i: usize, n: usize) -> Result<T, Error> {
    Ok(-T::ONE + count::<T>(2 * i + 1)? / count::<T>(n)?)
}

/// The velocity factor of one trailing leg seen from `p` with the leg start `a`.
fn leg<T: Float>(p: [T; 2], a: [T; 2], fp: T) -> T {
    let (rx, ry) = (p[0] - a[0], p[1] - a[1]);
    (rx / rx.hypot(ry) + T::ONE) / (fp * ry)
}

/// The velocity `w` at `p` of the horseshoe with the bound segment from `a` to `b`.
fn horseshoe<T: Float>(p: [T; 2], a: [T; 2], b: [T; 2]) -> T {
    let fp = T::from_u32(4) * T::PI;
    let (r0x, r0y) = (b[0] - a[0], b[1] - a[1]);
    let (r1x, r1y) = (p[0] - a[0], p[1] - a[1]);
    let (r2x, r2y) = (p[0] - b[0], p[1] - b[1]);
    let (n1, n2) = (r1x.hypot(r1y), r2x.hypot(r2y));
    let cz = r1x * r2y - r1y * r2x;
    let d = r0x * (r1x / n1 - r2x / n2) + r0y * (r1y / n1 - r2y / n2);
    d / (fp * cz) - leg(p, a, fp) + leg(p, b, fp)
}

/// Fills the system: row `i` holds the influence of every horseshoe, then the right side.
fn fill<T: Float>(wing: &Wing<T>, alpha: T, n: usize, sys: &mut [T]) -> Result<(), Error> {
    let quarter = T::from_f64(0.25);
    let three = T::from_f64(0.75);
    for (i, row) in sys.chunks_exact_mut(n + 1).enumerate() {
        let p = wing.point(ctrl_y(i, n)?, three);
        for (k, cell) in row.iter_mut().take(n).enumerate() {
            let a = wing.point(edge_y(k, n)?, quarter);
            let b = wing.point(edge_y(k + 1, n)?, quarter);
            *cell = horseshoe(p, a, b);
        }
        if let Some(rhs) = row.last_mut() {
            *rhs = -alpha.sin();
        }
    }
    Ok(())
}

/// The Trefftz-plane drag sum `sum Gamma_i w_i dy` of the solved system.
fn trefftz<T: Float>(sys: &[T], n: usize, dy: T) -> Result<T, Error> {
    let mut di = T::ZERO;
    for (i, row) in sys.chunks_exact(n + 1).enumerate() {
        let yi = ctrl_y::<T>(i, n)?;
        let mut w = T::ZERO;
        for (k, other) in sys.chunks_exact(n + 1).enumerate() {
            let g = other.last().copied().unwrap_or(T::ZERO);
            let (y0, y1) = (edge_y::<T>(k, n)?, edge_y::<T>(k + 1, n)?);
            w = w + g * (T::ONE / (yi - y1) - T::ONE / (yi - y0)) / (T::PI + T::PI);
        }
        di = di + row.last().copied().unwrap_or(T::ZERO) * w * dy;
    }
    Ok(di)
}

/// Checks the inputs in the stated order.
fn check<T: Float>(
    ar: T,
    taper: T,
    sweep: T,
    alpha: T,
    n: usize,
    work: usize,
) -> Result<(), Error> {
    check_positive("aspect_ratio", ar)?;
    check_in("taper", taper, T::ZERO, T::from_u32(10))?;
    check_in("sweep", sweep, T::from_f64(-1.4), T::from_f64(1.4))?;
    check_finite("alpha", alpha)?;
    if n % 2 != 0 || !(2..=500).contains(&n) {
        return Err(invalid("n", "must be even and in 2..=500"));
    }
    if work < n * (n + 1) {
        return Err(invalid("work", "is shorter than n * (n + 1)"));
    }
    Ok(())
}

/// Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need
/// it when the wing leans back, so `lifting_line` does not fit.
///
/// A horseshoe vortex lattice of a flat swept tapered wing (span 2, area `S = 4 / AR`).
///
/// # Usage
///
/// Use for dimensionless `[CL, CDi]` of a flat swept tapered wing with one chordwise row;
/// use `lifting_line` for an unswept wing with linear twist and a specified section slope.
/// All scalar inputs are finite: `aspect_ratio > 0`, tip/root chord ratio `taper`
/// in `[0, 10]`, `sweep` in `[-1.4, 1.4]` radians and `alpha` in radians.
/// The wing has span 2 and area `4 / aspect_ratio` in the same length units.
/// `n` is even in `2..=500`; the first `n * (n + 1)` entries of `work` are overwritten.
/// Do not pass sweep in degrees or use an odd strip count; this model has no camber.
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
/// for fewer than `n * (n + 1)` entries. The dense solve can also name `"a"` if
/// extreme geometry produces nonfinite matrix entries. `Singular` means a zero pivot
/// in the system; `NotFinite` means a nonfinite solution, lift or induced drag.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::vlm;
/// let mut work = [0.0_f64; 10 * 11];
/// let [cl, cdi] = vlm(6.0, 1.0, 0.0, 0.05, 10, &mut work).unwrap();
/// assert!(cl > 0.0 && cdi > 0.0);
/// ```
///
/// # How it fits
///
/// [`lifting_line`](crate::lifting_line()) is faster, but it has no sweep. For several rows along
/// the chord, camber, dihedral or the pitching moment use
/// [`vlm_general`](crate::vlm_general::vlm_general). The function calls [`solve_dense`]. Method:
/// see [vortex lattice method](https://en.wikipedia.org/wiki/Vortex_lattice_method).
///
/// # See also
///
/// - [`crate::lifting_line()`] — unswept wing with twist.
/// - [`crate::elliptic_wing`] — closed form for elliptic loading.
/// - [`crate::solve_dense`] — underlying linear solve.
///
/// # References
///
/// Method: `docs/methods/vlm.md#vlm`.
///
/// Not complete: the source was not read with a locator (read: none). Falkner (unknown), missing; read: none; Katz and others (unknown), missing; read: none.
pub fn vlm<T: Float>(
    aspect_ratio: T,
    taper: T,
    sweep: T,
    alpha: T,
    n: usize,
    work: &mut [T],
) -> Result<[T; 2], Error> {
    check(aspect_ratio, taper, sweep, alpha, n, work.len())?;
    let area = T::from_u32(4) / aspect_ratio;
    let wing = Wing {
        cr: area / (T::ONE + taper),
        taper,
        tl: sweep.tan(),
    };
    let sys = work
        .get_mut(..n * (n + 1))
        .ok_or_else(|| invalid("work", "is shorter than n * (n + 1)"))?;
    fill(&wing, alpha, n, sys)?;
    solve_dense(sys, n)?;
    let dy = T::TWO / count::<T>(n)?;
    let mut tot = T::ZERO;
    for row in sys.chunks_exact(n + 1) {
        tot = tot + row.last().copied().unwrap_or(T::ZERO);
    }
    let cl = T::TWO * tot * dy / area;
    let cdi = -trefftz(sys, n, dy)? / area;
    Ok([finite(cl)?, finite(cdi)?])
}

#[rustfmt::skip]
#[path = "generated/vlm.rs"]
mod forms;
pub use forms::*;

#[cfg(test)]
mod tests {
    use super::check;
    use crate::Error;

    #[test]
    fn workspace_validation_at_the_exact_limit() {
        // Given two strips, when checking five, six and seven slots, then only five fails.
        assert!(matches!(
            check(6.0_f64, 1.0, 0.0, 0.1, 2, 5),
            Err(Error::InvalidInput { name: "work", .. })
        ));
        assert_eq!(check(6.0_f64, 1.0, 0.0, 0.1, 2, 6), Ok(()));
        assert_eq!(check(6.0_f64, 1.0, 0.0, 0.1, 2, 7), Ok(()));
    }
}
