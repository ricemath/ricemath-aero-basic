//! Thin-airfoil theory of the NACA 4-digit mean line: the zero-lift angle, the lift
//! coefficient, the moment coefficients about the leading edge and the quarter chord, and the
//! Fourier coefficients `A_n` of the camber-line slope.
//!
//! Status: planned. Row `THIN-AIRFOIL` writes this module and its test file
//! `tests/thin_airfoil.rs`, and sets `status: implemented` in `spec/thin_airfoil.yaml`.
//! Nothing else is in this file yet.
//!
//! Items to write (keep each signature exactly; the spec file holds the formula, the input
//! rules, the citations and the routes):
//!
//! ```text
//! pub fn thin_naca4<T: Float>(m: T, p: T, alpha: T) -> Result<[T; 4], Error>
//!     // [alpha_l0, cl, cm_le, cm_c4]
//! pub fn thin_naca4_fourier<T: Float>(m: T, p: T, n: u32) -> Result<T, Error>
//!     // A_n, n >= 1
//! ```
//!
//! Theory: with `x = (1 - cos th) / 2` and the slope `s(th)` of the NACA 4-digit mean line
//! (module `naca4`), `I_n = int_0^pi s(th) cos(n th) dth`; `alpha_l0 = (I_0 - I_1) / pi`,
//! `A_0 = alpha - I_0 / pi`, `A_n = 2 I_n / pi`, `cl = 2 pi (alpha - alpha_l0)`,
//! `cm_le = -(pi / 2) (A_0 + A_1 - A_2 / 2)`, `cm_c4 = (pi / 4) (A_2 - A_1)`. The slope is
//! `c (p - 1/2 + cos(th) / 2)` with `c1 = 2 m / p^2` on `[0, th_p]` and `c2 = 2 m / (1 - p)^2`
//! on `[th_p, pi]`, `cos th_p = 1 - 2 p`. Closed forms without the 1/n cancellation (the
//! fixtures were measured with this operation order):
//!
//! ```text
//! m == 0: every I_n = 0 (alpha_l0 = 0, cl = 2 pi alpha, cm_le = -(pi/2) alpha, cm_c4 = 0, A_n = 0)
//! c1 = (m + m) / (p * p); c2 = (m + m) / ((1 - p) * (1 - p))
//! sp = 2 * sqrt(p * (1 - p)); cp = 1 - (p + p); tp = atan2(sp, cp)
//! I_0 = c1 * ((sp - cp * tp) * 0.5) + c2 * (-((cp * (pi - tp) + sp) * 0.5))
//! I_1 = (c1 - c2) * ((tp - sp * cp) * 0.25) + c2 * FRAC_PI_4
//! n >= 2: f = n as T; nt = f * tp;
//!         I_n = (c1 - c2) * ((cp * sin(nt) / f - sp * cos(nt)) / (2 * (f * f - 1)))
//! alpha_l0 = (I_0 - I_1) / pi; a0 = alpha - I_0 / pi; a1 = (I_1 + I_1) / pi; a2 = (I_2 + I_2) / pi
//! cl = (pi + pi) * (alpha - alpha_l0); cm_le = -(FRAC_PI_2 * ((a0 + a1) - a2 * 0.5))
//! cm_c4 = FRAC_PI_4 * (a2 - a1);  A_n = (I_n + I_n) / pi
//! ```
//!
//! Inputs, in this order: `m`, `p` as `naca4_camber` (use `crate::naca4::check_mp`: `m` in
//! `[0, 0.5]`, `p` in `[0, 1)`, `p > 0` when `m > 0`); `alpha` finite (`InvalidInput`
//! `"alpha"`); `n` in `1..=100_000` (`"n"`). Convert `n` with `T::from_u32`.
//!
//! Fixture rows: `thin_naca4` (`args` = `m,p,alpha`, `index` 0 to 3), `thin_naca4_fourier`
//! (`args` = `m,p`, `method` = `n:<n>`, `index` 0; read `n` with `Case::count`).
//!
//! Use the crate-internal helpers `crate::error::{invalid, check_finite, check_positive,
//! check_in, finite}` for the input checks and the result check, and `crate::solve::bisect`
//! for a root search. No slice indexing in `src/` (the lint `indexing_slicing` is an error).
