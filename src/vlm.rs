//! A vortex lattice of horseshoe vortices (one chordwise row) for a flat, swept, tapered wing:
//! the lift coefficient and the induced drag coefficient (Trefftz plane).
//!
//! Status: planned. Row `VORTEX-LATTICE` writes this module and its test file
//! `tests/vlm.rs`, and sets `status: implemented` in `spec/vlm.yaml`. Nothing else is in this
//! file yet.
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
