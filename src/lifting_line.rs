//! Prandtl lifting-line theory of a straight, tapered, linearly twisted wing (the monoplane
//! equation solved by collocation), and the closed forms of the elliptic wing.
//!
//! Status: planned. Row `LIFTING-LINE` writes this module and its test file
//! `tests/lifting_line.rs`, and sets `status: implemented` in `spec/lifting_line.yaml`.
//! Nothing else is in this file yet.
//!
//! Items to write (keep each signature exactly; the spec file holds the formula, the input
//! rules, the citations and the routes):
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
