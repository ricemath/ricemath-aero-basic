//! A dense linear solve without allocation: Gaussian elimination with partial pivoting on a
//! caller buffer.
//!
//! Design point D6 (`PLAN.md`). The panel method, the lifting line and the vortex lattice
//! solve a small dense system in the caller's `work` slice with this function. It is public,
//! so that a caller can solve a system of the same form.
//!
//! Method (the fixtures were measured with this order): for each column `k`, the pivot is the
//! first row `r >= k` with the largest `|a[r][k]|`; rows `k` and `r` swap; each row `r > k`
//! gets `a[r][j] = a[r][j] - f * a[k][j]` for `j = k..=n` with `f = a[r][k] / a[k][k]`. Back
//! substitution from the last row: `s = a[k][n]`, then `s = s - a[k][j] * x[j]` for
//! `j = k + 1..n` in ascending order, and `x[k] = s / a[k][k]`.

use crate::error::{Error, finite, invalid};
use crate::float::Float;

/// Solves a set of linear equations. You need it when you have your own equations with `n` unknowns
/// and you want the unknowns.
///
/// Solves the `n` by `n` system held as the augmented matrix `a` (row-major, `n` rows of
/// `n + 1` values: the coefficients, then the right-hand side). On success the last column
/// (`a[r * (n + 1) + n]` for row `r`) holds the solution; the other values are overwritten.
///
/// # Usage
///
/// Use for a dense linear system in a caller buffer; use the aerodynamic solvers
/// when you want them to assemble the system. `n >= 1`, `a.len() = n * (n + 1)`,
/// and every entry must be finite. Units are those of the caller's equations.
/// Store each row's right-hand side after its coefficients, not in a separate block.
/// The buffer is overwritten; save it first if you need the original equations.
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
/// `InvalidInput` `"n"` when `n` is 0 or `n + 1` overflows `usize`; `"a"` when
/// `n * (n + 1)` overflows `usize`, `a.len()` differs from that product, or a value is not
/// finite; `Singular` when a pivot is 0; `NotFinite` when a value of the solution is not finite.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::solve_dense;
/// // 2 x + y = 3, x + 3 y = 5: x = 0.8, y = 1.4.
/// let mut a = [2.0_f64, 1.0, 3.0, 1.0, 3.0, 5.0];
/// solve_dense(&mut a, 2).unwrap();
/// assert!((a[2] - 0.8).abs() < 1e-15 && (a[5] - 1.4).abs() < 1e-15);
/// ```
///
/// # How it fits
///
/// [`hess_smith`](crate::hess_smith), [`lifting_line`](crate::lifting_line()) and
/// [`vlm`](crate::vlm()) all call it on their own equations. Call it when you have equations of the
/// same form. Method: see [Gaussian
/// elimination](https://en.wikipedia.org/wiki/Gaussian_elimination).
///
/// # See also
///
/// - [`crate::hess_smith`] — assembles a section panel system.
/// - [`crate::lifting_line()`] — assembles a lifting-line system.
/// - [`crate::vlm()`] — assembles a vortex lattice.
///
/// # References
///
/// Method: `docs/methods/linalg.md#solve_dense`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn solve_dense<T: Float>(a: &mut [T], n: usize) -> Result<(), Error> {
    if n == 0 {
        return Err(invalid("n", "must be at least 1"));
    }
    let w = n
        .checked_add(1)
        .ok_or_else(|| invalid("n", "n + 1 must fit in usize"))?;
    if n.checked_mul(w) != Some(a.len()) {
        return Err(invalid("a", "length must be n * (n + 1)"));
    }
    if a.iter().any(|v| !v.is_finite()) {
        return Err(invalid("a", "must be finite"));
    }
    for k in 0..n {
        eliminate(a, w, k)?;
    }
    for k in (0..n).rev() {
        let (upper, lower) = a.split_at_mut((k + 1) * w);
        let Some(row) = upper.get_mut(k * w..) else {
            return Err(Error::Singular);
        };
        let mut s = row.get(n).copied().unwrap_or(T::NAN);
        for (other, c) in lower.chunks_exact(w).zip(row.iter().skip(k + 1)) {
            s = s - *c * other.get(n).copied().unwrap_or(T::NAN);
        }
        let d = row.get(k).copied().unwrap_or(T::NAN);
        if let Some(x) = row.get_mut(n) {
            *x = finite(s / d)?;
        }
    }
    Ok(())
}

/// One elimination step on column `k`: pivot search, row swap, elimination below row `k`.
fn eliminate<T: Float>(a: &mut [T], w: usize, k: usize) -> Result<(), Error> {
    let mut piv = k;
    let mut best = T::ZERO;
    for (r, row) in a.chunks_exact(w).enumerate().skip(k) {
        let v = row.get(k).copied().unwrap_or(T::ZERO).abs();
        if v > best {
            best = v;
            piv = r;
        }
    }
    if best <= T::ZERO || best.is_nan() {
        return Err(Error::Singular);
    }
    if piv != k {
        let (top, bottom) = a.split_at_mut(piv * w);
        if let (Some(rk), Some(rp)) = (top.get_mut(k * w..(k + 1) * w), bottom.get_mut(..w)) {
            rk.swap_with_slice(rp);
        }
    }
    let (upper, lower) = a.split_at_mut((k + 1) * w);
    let pivot_row = upper.get(k * w..).unwrap_or(&[]);
    let pk = pivot_row.get(k).copied().unwrap_or(T::NAN);
    for row in lower.chunks_exact_mut(w) {
        let f = row.get(k).copied().unwrap_or(T::ZERO) / pk;
        for (x, p) in row.iter_mut().zip(pivot_row).skip(k) {
            *x = *x - f * *p;
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::solve_dense;
    use crate::error::Error;

    #[test]
    fn solves_with_a_row_swap() {
        // 0 x + y = 3, 2 x + y = 5: the first pivot is 0, so the rows swap.
        let mut a = [0.0_f64, 1.0, 3.0, 2.0, 1.0, 5.0];
        solve_dense(&mut a, 2).unwrap();
        assert_eq!(a[2].to_bits(), 1.0_f64.to_bits());
        assert_eq!(a[5].to_bits(), 3.0_f64.to_bits());
        let mut b = [4.0_f32, 2.0];
        solve_dense(&mut b, 1).unwrap();
        assert_eq!(b[1].to_bits(), 0.5_f32.to_bits());
    }

    #[test]
    fn errors() {
        let mut a = [1.0_f64, 2.0, 3.0];
        assert!(matches!(
            solve_dense(&mut a, 2),
            Err(Error::InvalidInput { name: "a", .. })
        ));
        assert!(matches!(
            solve_dense(&mut a, 0),
            Err(Error::InvalidInput { name: "n", .. })
        ));
        let mut s = [1.0_f64, 2.0, 1.0, 2.0, 4.0, 1.0];
        assert_eq!(solve_dense(&mut s, 2), Err(Error::Singular));
        let mut h = [1e-300_f64, 1e300];
        assert_eq!(solve_dense(&mut h, 1), Err(Error::NotFinite));
    }
}
