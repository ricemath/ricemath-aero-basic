# Expansion scope after release 0.1 (SVERIF 3)

Docs only. No code is written. Sources read: the repository (`PLAN.md` section "Later (not 0.1)", `spec/`,
`src/lib.rs` `pub use` lines) and the sources of `PROVENANCE.md`. No upstream package was downloaded
(`SKIPPED: upstream docstring read of AeroSandbox; no network use, and the names below come from the
repository text only`). No GPL or LGPL code and no Numerical Recipes were read. This crate is shelf row
FLUID-7. Oracle routes as in `spec/`: O (mpmath), X (numpy and scipy), P (properties in the test file).
Size is in rows of size m; each done-bar binding (C, wasm, Go, ctypes, pyo3) adds about 1 row per crate.
No reference value is typed here; fixtures come from `tools/oracle` when a row starts.

## Candidates

| # | Kind | Name and Rust sketch | Why a user wants it (source) | Source and licence | Route | Size | Needs |
|---|------|----------------------|------------------------------|--------------------|-------|------|-------|
| 1 | Convenience | `naca4_from_digits(code: u32) -> Result<[T;3],Error>` giving m, p, t | Users hold "2412", not m, p, t (frequent use; NACA Report 460) | NACA Report 460, public domain | P | 1 | none |
| 2 | Convenience | `naca5_from_digits(code: u32) -> Result<[T;3],Error>` giving design_cl, p, t | Users hold "23012" (NACA Report 537) | NACA Report 537, public domain | P | 1 | none |
| 3 | Convenience | `thin_naca4_alpha_for_cl(m,p,cl) -> Result<T,Error>` | Users know the target cl and need the angle (inverse form; closed form of `thin_naca4`) | textbook thin-airfoil theory (Katz and Plotkin, book) | O, X | 1 | none |
| 4 | Convenience | `lifting_line_planform(span, root_chord, tip_chord) -> Result<[T;2],Error>` giving aspect ratio and taper | Users have dimensions, `lifting_line` takes ratios (frequent use) | textbook geometry | P | 1 | none |
| 5 | Convenience | `lifting_line_alpha_for_cl(...)` (inverse of `lifting_line`, linear in alpha_root) | Trim angle for a target CL (inverse form) | Prandtl theory; solve is linear | O, X | 1 | `work` slice |
| 6 | Convenience | `hess_smith_sweep(nodes, alphas, work, cl_out)` one matrix, many angles | Lift curves need many angles; cost is the single solve (batch form) | Hess and Smith 1967 (paper) | O, X | 2 | one new `work` bound |
| 7 | Convenience | degree-input wrappers `*_deg` of the angle functions | Users hold degrees (other common unit) | none needed | P | 1 | owner decision on API shape (D-points) |
| 8 | Adjacent | `finite_wing_lift_slope(a0, aspect_ratio, e) -> Result<T,Error>`, a = a0 / (1 + a0 / (pi AR e)) | First step after `elliptic_wing` and `lifting_line` (textbook topic) | Prandtl theory; Katz and Plotkin | O, P | 1 | none |
| 9 | Adjacent | `isa_atmosphere(h) -> Result<[T;3],Error>` (T, p, rho, formula only, no table) | Every aero calculation needs density (frequent use). Owner: FLUID-7 names a "standard atmosphere wrapper" | ISO 2533 and US Standard Atmosphere 1976 (own terms; owner check of the licence) | O, X | 2 | licence note first (PLAN.md), AGENTS.md rule 4 (no table: closed-form layers only) |
| 10 | Adjacent | `prandtl_glauert(cp0, mach)` and `karman_tsien` | Compressibility corrections; owner crate: FLUID-3 | NACA TN papers (public) | O, P | 1 | FLUID-3 owner decision |
| 11 | Sibling | linear-strength vortex panel `vortex_panel` | PLAN.md: later, for a smoother cp. Still holds: needs a larger work bound | Katz and Plotkin (book) | O, X | 3 | research, new `work` bound |
| 12 | Sibling | reflexed 5-digit and 6-series mean lines | PLAN.md: not 0.1 (needs coefficient tables). Holds only if the coefficients are definitions, not data | NACA Reports 537 and 824 | X | 3 | owner check of data terms; no table rule |
| 13 | Sibling | `vlm` with cosine spacing, many rows, camber, dihedral, moments | PLAN.md: single row flat wing only in 0.1. Still holds | Katz and Plotkin (book) | O, X | 4 | new tools for lattice oracle, research |
| 14 | Sibling | asymmetric lifting line (aileron, roll) | PLAN.md: symmetric only in 0.1. Still holds | Prandtl theory (paper) | O, X | 2 | research |
| 15 | Sibling | Thwaites laminar boundary layer `thwaites` | PLAN.md: viscous coupling later. Holds; a stand-alone integral is small | Thwaites 1949 (paper) | O, X | 2 | caller gives edge speed; no coupling |
| 16 | Adjacent | airfoil coordinate parser (`std` module) | PLAN.md: coordinate files as caller inputs, separate `std` module | none | P | 2 | owner decision: `std` module and the libm-only rule |

## Draft specs

`docs/sverif/proposed/` holds 6 drafts with `status: proposed` (candidates 1, 2, 3, 4, 8, 9).
They are not in `spec/`, so `tools/check_specs.py` does not read them.

## Ranked list (best use per size first)

1. `naca4_from_digits` (`proposed/naca4_from_digits.yaml`): decide the code type (u32 or str digits) and the error for a digit pair that is invalid.
2. `finite_wing_lift_slope` (`proposed/finite_wing_lift_slope.yaml`): decide whether e defaults to 1 and the unit of a0 (per radian).
3. `lifting_line_planform` (`proposed/lifting_line_planform.yaml`): decide the name and whether the mean chord and area are also returned.
4. `thin_naca4_alpha_for_cl` (`proposed/thin_naca4_alpha_for_cl.yaml`): decide the sign and the name (`_for_cl` or `_inverse`).
5. `naca5_from_digits` (`proposed/naca5_from_digits.yaml`): decide the set of valid first digits (210 to 250 only, or also 6-series).
6. `isa_atmosphere` (no draft spec, to keep the file budget): the owner must decide the licence note, the height range and whether the crate owns it.
7. Candidates 5, 6, 7: decide the API shape first (D-points of `PLAN.md`).
8. Candidates 10, 16: decide the owner crate (FLUID-3, `std` module).
9. Candidates 11 to 15: research rows before any size is firm.
