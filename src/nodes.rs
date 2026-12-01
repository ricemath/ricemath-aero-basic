//! Cosine-spaced panel nodes of a NACA 4-digit airfoil, in the order that the panel method
//! takes them.
//!
//! Row `PANEL-NODES`; fixture replays and geometric properties are in `tests/nodes.rs`.
//!
//! Item to write (keep the signature exactly; the spec file holds the formula, the input
//! rules, the citations and the routes):
//!
//! ```text
//! pub fn naca4_nodes<T: Float>(m: T, p: T, t: T, te: TrailingEdge, out: &mut [[T; 2]])
//!     -> Result<(), Error>
//! ```
//!
//! `out` receives `n + 1` nodes for `n = out.len() - 1` panels (`n` even, at least 4): node
//! `i <= n / 2` is the lower surface point `(xl, yl)` at `x = sin^2(pi k / n)` with
//! `k = n / 2 - i` (node 0 is the trailing edge, node `n / 2` the leading edge); node
//! `i > n / 2` is the upper surface point `(xu, yu)` with `k = i - n / 2`. The points are
//! those of `crate::naca4_surface`. Operation order (the fixtures were measured with it):
//!
//! ```text
//! s = sin(pi * k / n)        (pi * T::from_u32(k) / T::from_u32(n), left to right)
//! x = s * s; [xu, yu, xl, yl] = naca4_surface(m, p, t, x, te)
//! ```
//!
//! Inputs, in this order: `m`, `p`, `t` as `naca4_surface` (`InvalidInput` `"m"`, `"p"`,
//! `"t"`); `out` (`"out"`: `out.len() - 1` even, at least 4 and at most 100 000). Convert the
//! counts with `u32::try_from` (no `as` cast).
//!
//! Fixture rows: `naca4_nodes`; `args` = `m,p,t`; `method` = `<te>:<n>` (`open:16`,
//! `closed:24`; read them with `Case::trailing_edge` and `Case::count`); `index` `2 i` is the
//! `x` of node `i`, `2 i + 1` its `y`. Scale floor 1.
//!
//! Use the crate-internal helpers `crate::error::{invalid, check_finite, check_positive,
//! check_in, finite}` for the input checks. No slice indexing in `src/` (the lint
//! `indexing_slicing` is an error): iterate with `iter_mut().enumerate()`.

use crate::error::{Error, check_positive, finite, invalid};
use crate::float::Float;
use crate::naca4::check_mp;
use crate::{TrailingEdge, naca4_surface};

/// Writes cosine-spaced NACA 4-digit panel nodes into the caller's buffer.
///
/// For `n = out.len() - 1`, the chord position is `sin(pi * k / n)^2`.
/// Nodes traverse the lower surface from the trailing edge to the leading edge
/// (`k = n / 2 - i`), then the upper surface back (`k = i - n / 2`).
/// `m` is in `[0, 0.5]`, `p` in `[0, 1)` (positive when `m > 0`), and
/// `t` in `(0, 1]`. All three must be finite. The panel count must be even
/// and in `4..=100_000`; `out` has one more node than panels.
///
/// # Errors
///
/// Returns `InvalidInput` for `"m"`, `"p"`, `"t"`, or `"out"` when the
/// corresponding input violates these rules, checked in that order before writing.
/// Returns `NotFinite` if a surface coordinate is not finite in the chosen type.
///
/// # Example
///
/// ```
/// use ricemath_aero_basic::nodes::naca4_nodes;
/// use ricemath_aero_basic::TrailingEdge;
/// let mut out = [[0.0_f64; 2]; 25];
/// naca4_nodes(0.0, 0.0, 0.12, TrailingEdge::Open, &mut out).unwrap();
/// assert_eq!(out[0][0], 1.0);
/// assert_eq!(out[12], [0.0, 0.0]);
/// assert_eq!(out[24][0], 1.0);
/// ```
pub fn naca4_nodes<T: Float>(
    m: T,
    p: T,
    t: T,
    te: TrailingEdge,
    out: &mut [[T; 2]],
) -> Result<(), Error> {
    check_mp(m, p)?;
    check_positive("t", t)?;
    if t > T::ONE {
        return Err(invalid("t", "must be at most 1"));
    }
    let n = out.len().saturating_sub(1);
    if !(4..=100_000).contains(&n) || n % 2 != 0 {
        return Err(invalid("out", "panel count must be even and in 4..=100000"));
    }
    let count = u32::try_from(n).map_err(|_| invalid("out", "panel count must fit u32"))?;
    for (i, node) in out.iter_mut().enumerate() {
        let k = u32::try_from(i.abs_diff(n / 2))
            .map_err(|_| invalid("out", "node count must fit u32"))?;
        let s = (T::PI * T::from_u32(k) / T::from_u32(count)).sin();
        let [xu, yu, xl, yl] = naca4_surface(m, p, t, s * s, te)?;
        let [x, y] = if i <= n / 2 { [xl, yl] } else { [xu, yu] };
        *node = [finite(x)?, finite(y)?];
    }
    Ok(())
}
