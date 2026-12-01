//! The NACA 5-digit standard (not reflexed) mean line: its constants `m` and `k1` from the
//! design lift coefficient and the position of the largest camber, the mean line and its
//! slope, and the surface points with the NACA 4-digit thickness.
//!
//! Status: planned. Row `NACA5-MEAN-LINE` writes this module and its test file
//! `tests/naca5.rs`, and sets `status: implemented` in `spec/naca5.yaml`. Nothing else is in
//! this file yet.
//!
//! Items to write (keep each signature exactly; the spec file holds the formula, the input
//! rules, the citations and the routes):
//!
//! ```text
//! pub fn naca5_constants<T: Float>(design_cl: T, p: T) -> Result<[T; 2], Error>   // [m, k1]
//! pub fn naca5_camber<T: Float>(design_cl: T, p: T, x: T) -> Result<[T; 2], Error> // [yc, slope]
//! pub fn naca5_surface<T: Float>(design_cl: T, p: T, t: T, x: T, te: TrailingEdge)
//!     -> Result<[T; 4], Error>                                                    // [xu, yu, xl, yl]
//! ```
//!
//! The airfoil `NACA LPQXX` (Q = 0) has `design_cl = 0.15 L` and `p = 0.05 P`. The mean line
//! is `yc = (k1 / 6) (x^3 - 3 m x^2 + m^2 (3 - m) x)` for `x < m` and
//! `yc = (k1 m^3 / 6) (1 - x)` for `x >= m`. The crate computes `m` and `k1` from their
//! defining conditions, not from a printed table: `m` is the root of `m (1 - sqrt(m / 3)) = p`
//! (the slope is 0 at `x = p`), and `k1` gives the ideal lift coefficient `design_cl` of thin
//! airfoil theory, `k1 = design_cl / (2 I_1)` with `I_1 = int_0^pi s(th) cos(th) dth` of the
//! mean line with `k1 = 1`. Operation order (the fixtures were measured with it):
//!
//! ```text
//! m = crate::solve::bisect(|mm| mm * (1 - sqrt(mm / 3)) - p, p, 4 / 3)       (3 = from_f64(3.0))
//! s1 = 2 * sqrt(m * (1 - m)); cm = 1 - (m + m); tm = atan2(s1, cm)
//! s2 = tm * 0.5 + s1 * cm * 0.5; s3 = s1 - s1 * s1 * s1 / 3
//! i1 = (((0.75 - 3 * m) + m * m * (3 - m)) * s1 + (3 * m - 1.5) * s2 + 0.75 * s3) / 6
//!      + m * m * m * s1 / 6
//! k1 = design_cl / (i1 + i1)
//! camber, x < m:  c = k1 / 6; d = m * m * (3 - m);
//!                 yc = c * (x * (x * (x - 3 * m) + d)); slope = c * ((3 * x) * (x - (m + m)) + d)
//! camber, x >= m: e = k1 * m * m * m / 6; yc = e * (1 - x); slope = -e
//! surface: crate::naca4::surface_from(naca4 thickness yt, yc, slope, x)
//! ```
//!
//! The computed constants differ from the rounded values of the printed NACA table in their
//! last printed digits (for `p = 0.15`: `m = 0.20268`, `k1 = 15.920`). Inputs, in this order:
//! `design_cl` finite in `(0, 2]` (`InvalidInput` `"design_cl"`); `p` finite in `[0.05, 0.4]`
//! (`"p"`; below 0.05 the closed form of `I_1` loses digits); `t` as `naca4_thickness`
//! (`"t"`, in `(0, 1]`); `x` in `[0, 1]` (`"x"`).
//!
//! Fixture rows: `naca5_constants` (`args` = `design_cl,p`, `index` 0 and 1), `naca5_camber`
//! (`args` = `design_cl,p,x`), `naca5_surface` (`args` = `design_cl,p,t,x`, `method` =
//! `open` or `closed`; read it with `Case::trailing_edge`).
//!
//! Use the crate-internal helpers `crate::error::{invalid, check_finite, check_positive,
//! check_in, finite}` for the input checks and the result check, and `crate::solve::bisect`
//! for a root search. The thickness: `crate::naca4_thickness` (public). No slice indexing in
//! `src/` (the lint `indexing_slicing` is an error).
