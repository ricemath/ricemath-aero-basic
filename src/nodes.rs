//! Cosine-spaced panel nodes of a NACA 4-digit airfoil, in the order that the panel method
//! takes them.
//!
//! Status: planned. Row `PANEL-NODES` writes this module and its test file `tests/nodes.rs`,
//! and sets `status: implemented` in `spec/nodes.yaml`. Nothing else is in this file yet.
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
