# PLAN: ricemath-aero-basic

Status 2026-12-04: all rows of release 0.1 are done; the owner publishes (steps in
`docs/release-checklist-0.1.md`). Seed status of 2026-12-01: repository seeded (shared API, private
bisection, dense solve, NACA 4-digit geometry complete, the oracle and fixtures of every planned item,
stubs and specs, gate with lint standard v1). The rows below are drafted for the SkyBuild project of this repository; a row key is written here by its
tail (the service adds the project prefix `AERO-`). Nothing is published. Plan source: the owner's
`ricemathplan` directory (domains/fluid-fluids-aero.md row FLUID-7, size L, "Education + early design").

## Why this crate is still worth it (risk and overlap check)

1. The shelf table lists no mature Rust crate for airfoils, panel methods or vortex lattices. The known
   programs are XFOIL and AVL (GPL: forbidden here) and AeroSandbox (Python, MIT). A gap remains.
2. `no_std`, `f32` and no allocation (the solvers use a caller `work` slice): the methods run in
   calculator pages (WebAssembly), in teaching tools and on small devices.
3. Every value is checked by two mpmath routes at 60 digits (largest difference 2.7e-58 of the scale)
   and by numpy and scipy, with committed fixtures that any port or binding can replay.
4. Provenance is clean: written from the mathematics; no code of AeroSandbox, XFOIL or AVL was read.
5. The overlap risk of the plan row is the standard atmosphere ("adequate" Rust crates exist): it is
   left out of 0.1 (adjustment 1), so the crate does not repeat them.

## Scope of release 0.1

Incompressible, inviscid aerodynamics, for `f32` and `f64`:

- `naca4_thickness`, `naca4_camber`, `naca4_surface`, `naca4_thickness_max`, `TrailingEdge` (seed).
- `solve_dense` (seed): the dense solve that the panel, lifting-line and lattice rows use.
- `thin_naca4`, `thin_naca4_fourier`: thin-airfoil theory of the NACA 4-digit mean line.
- `naca5_constants`, `naca5_camber`, `naca5_surface`: the NACA 5-digit standard mean line.
- `joukowski_point`, `joukowski_lift`, `joukowski_cp`: the exact Joukowski airfoil flow.
- `hess_smith`: the Hess-Smith panel method for a caller node list.
- `naca4_nodes`: cosine-spaced panel nodes of a NACA 4-digit airfoil.
- `lifting_line`, `elliptic_wing`: Prandtl lifting-line theory and the elliptic wing.
- `vlm`: a horseshoe vortex lattice of a flat, swept, tapered wing.

Owner rules: licence `MIT OR Apache-2.0`, copyright holder Kevin J. Rice; all transcendental math through
`libm`; `no_std` with the default feature `std`; no allocation; no unsafe code in the default build (the optional feature `simd` uses it, in `src/simd/` only); `publish = false` until the
owner publishes; dependency `libm` only, no dev-dependency, no other ricemath crate. Lengths are in chord
units (airfoils) or span units (wings); angles are in radians; the free-stream speed is 1.

Adjustments to the plan row FLUID-7 (2026-12-01). The owner can change each one:

1. No standard atmosphere in 0.1 (since added: module `atmosphere`, task AERO-STANDARD-ATMOSPHERE-RS). The plan row says "standard atmosphere wrapper". A wrapper of another
   crate is not possible (no dependency rule), and the layer table of the U.S. Standard Atmosphere 1976
   is data from a source that was not read in the seed session (data rule of the seed brief). Rust
   crates for it exist. Density and speed are caller inputs; the coefficients need neither.
2. NACA 5-digit: the standard (not reflexed) mean lines only, with `m` and `k1` computed from their
   defining conditions (the zero slope at `p`, the ideal lift `design_cl`), not copied from the printed
   table. The computed values differ from the printed ones in the last printed digits (`p = 0.15`:
   `m = 0.20268`, `k1 = 15.9197`; the printed table has 0.2025 and 15.957). Reflexed mean lines (module `naca5_reflexed`, printed constants) and the
   NACA 6-series mean line (module `naca6`) are built; 6-series thickness is later. `p` is limited to `[0.05, 0.4]` (below 0.05 the closed form loses digits).
3. Panel method: Hess-Smith (constant sources, one vortex strength). The linear-strength vortex panel
   method of Katz and Plotkin is later; the book was not read.
4. Vortex lattice: one chordwise row of horseshoe vortices, equal strip widths, flat wing, planar
   wake, the Trefftz-plane induced drag at the strip centres. `vlm_general` adds cosine spacing, camber
   slopes, dihedral, several chordwise rows and the moment coefficient (row VLM-GENERAL, 2026-12-22).
5. Lifting line: straight (unswept), symmetric, trapezoidal wing with linear twist; collocation of the
   symmetric (odd) terms. The later Rust extension `lifting_line_general` adds all Fourier terms
   and arbitrary station angles; `lifting_line_nonlinear` adds a caller-supplied section curve.
   Sweep corrections remain later.
6. No viscous or compressible effects (no boundary layer, no stall, no Prandtl-Glauert factor): the
   compressibility corrections overlap `ricemath-fluid-compressible` (FLUID-3).
7. The books of Katz and Plotkin, of Abbott and von Doenhoff and of Anderson, and the NACA reports, were
   not read (`read: none`). The NACA coefficients are the well-known definitions of the families.

## Design points

| Point | Rule |
|---|---|
| D1 | `Float` (`src/float.rs`): a sealed trait for `f32` and `f64` with the constants and the `libm` functions the crate needs (sqrt, hypot, sin, cos, tan, atan2, ln); `from_f64` rounds to the type. |
| D2 | Chord or span units; radians; free-stream speed 1; no unit types. |
| D3 | `Error` (`src/error.rs`, `#[non_exhaustive]`): `InvalidInput { name, reason }`, `NotFinite`, `NotConverged { steps }`, `Singular`. Inputs are checked first, in the order of the arguments; helpers `crate::error::{invalid, check_finite, check_positive, check_in, finite}`. |
| D4 | Input rules: `t` in `(0, 1]`; `m` in `[0, 0.5]`; `p` in `[0, 1)` and `> 0` when `m > 0`; `x` in `[0, 1]`; angles finite; aspect ratio, `a0` > 0; taper in `[0, 10]`; `|sweep| <= 1.4`; slice lengths as each stub doc says (`InvalidInput` `"work"`, `"cp"`, `"out"`, `"nodes"`). |
| D5 | Root searches use `crate::solve::bisect` (seed): bisection to the last bit, sure on every bracket, the same bits on every platform. |
| D6 | Linear systems use `solve_dense` (seed): Gaussian elimination with partial pivoting in the caller buffer, no allocation; a zero pivot gives `Singular`. |
| D7 | NACA 4-digit (seed): Horner form of the thickness polynomial; the factored mean line `x (2 p - x)` and `(1 - x) ((1 - p) + (x - p))`; the surface with `hypot(1, slope)` (no `atan`). |
| D8 | Results with several values are arrays (`[T; 2]`, `[T; 3]`, `[T; 4]`); slices are caller buffers (`work`, `cp`, `out`). |
| D9 | No allocation and no slice indexing in `src/` (lint `indexing_slicing`): iterate with `chunks_exact`, `zip`, `get`. |
| D10 | Accuracy. Each fixture row holds its bound `|y - o| <= k * eps * scale`. `scale` is `|o|`, or a stated floor for results that can be near 0 by cancellation (`t` for the thickness, `m` for the 4-digit mean line, `design_cl / 10` for the 5-digit mean line, 1 for coordinates and pressure coefficients). `k` is the smallest power of two at least 4 times the largest error of a float mirror of the stated method (`tools/oracle/mirror.py`, numpy, same type), at least 16. |
| D11 | Hard cases in the fixtures: `x` = 0, 1e-30, 1e-8 and 1 (square root and trailing edge, the closed edge is 0 by cancellation); `x` just below, at and above `p`; `m = 0`; `t` from 1e-6 to 1; `p` = 0.05 and 0.95 in thin-airfoil theory (large `c1` or `c2`); `A_n` up to `n = 200`; a Hilbert matrix and a pivot of 1e-20; Joukowski flat plate (`mux = muy = 0`) and pressure 0.05 rad from the trailing edge; panel counts 12 to 24 and a 12-gon; one-term lifting line; a pointed wing (taper 0); swept forward and back lattices. |
| D12 | One public module per row, declared in the seed. A stub holds only its doc (row, signatures, method). Only the seed items are re-exported at the crate root now; the report row adds the other re-exports, so no function row edits `src/lib.rs`. |

## Sources and validation routes

No source text was read in the seed session, and nothing was downloaded. Each spec cites its book,
report or paper with `read: none` and no locator (`PROVENANCE.md`).

| Route | What | Where |
|---|---|---|
| O | mpmath at 60 digits of the stated formula; the discrete equations of the panel, lifting-line and lattice methods assembled at 60 digits and solved by `mpmath.lu_solve`; roots by mpmath bisection | `tools/oracle/formulas.py`, the `o` column |
| S | An independent mpmath calculation: `mpmath.quad` of slopes and of the thin-airfoil integrals, `mpmath.findroot` and `mpmath.diff`, the complex potential of the circle and the lift by integration of the surface pressure, complex logarithms for the panel influences, the Chebyshev recurrence for `sin(k th)`, `mpmath.quad` of the Biot-Savart integrand, Gauss-Jordan elimination with full pivoting. The generator stops when O and S differ by more than 1e-30 of the scale (largest 2.7e-58 over 1119 values per file) | the generator only |
| X | numpy float64 of the printed formulas, `scipy.integrate.quad`, `scipy.optimize.brentq`, `numpy.linalg.solve`, numpy complex arithmetic: a coarse check. There is no independent aerodynamics package in the oracle environment (AeroSandbox is not installed); `fluids`, `ht` and the other packages there have no airfoil functions | the `x` column |
| P | Properties in the test files: symmetry, linearity in `alpha`, continuity, limits (flat plate, elliptic wing), comparisons between methods (panel method and Joukowski), the input error rows | the test files |

Fixture rows: 1448 (f64) and 1448 (f32); function counts are in the row drafts and the test files.

## Fixture rule for the rows

The rows of 0.1 may NOT change a fixture, the generator or `tests/common/`. The tolerances of the stub
items are set from a float mirror of the method stated in the stub doc, not from the code of the row. If a
row cannot meet a tolerance with a correct method, the author does not change the fixture and writes in the
commit message: the function, the fixture rows (case, index), the largest measured error in units of the
fixture bound, and the method used. The owner then decides on a new generator run.

## Rows

| Row (key tail) | Content | Depends on |
|---|---|---|
| seed | Shared API, bisection, dense solve, NACA 4-digit, oracle, fixtures, stubs, specs, gate | - |
| THIN-AIRFOIL | `thin_airfoil`: `thin_naca4`, `thin_naca4_fourier` | - |
| NACA5-MEAN-LINE | `naca5`: 3 items | - |
| JOUKOWSKI-AIRFOIL | `joukowski`: 3 items | - |
| HESS-SMITH-PANEL | `panel`: `hess_smith` | - |
| PANEL-NODES | `nodes`: `naca4_nodes` | - |
| LIFTING-LINE | `lifting_line`: `lifting_line`, `elliptic_wing` | - |
| VORTEX-LATTICE | `vlm`: `vlm` | - |
| ROOT-RE-EXPORTS-AND-VALIDATION-REPORT | Root re-exports, `tests/validation_report.rs`, `docs/validation-report.json` | all rows above |
| RELEASE-0-1-DRY-RUN | README table, CHANGELOG, PLAN status, version 0.1.0, `docs/release-checklist-0.1.md` (the owner publishes) | report row |
| C-LIBRARY-1 to C-LIBRARY-6 | `capi/`: the C library of 39 functions, its header, smoke, replay and thread tests, `docs/c-api.md` and its example | release row |
| WASM-1 to WASM-4 | `wasm/`: the WebAssembly module, the JavaScript wrapper, the types check and fixture replay, `docs/wasm.md` and its example | release row |

Each function row edits only its own module file and spec file and creates its own test file, so the seven
rows without a dependency run in parallel without conflicts.

## Later (not 0.1)

6-series thickness forms,
the linear-strength vortex panel method, a viscous boundary-layer coupling (Thwaites, integral methods),
compressibility corrections beyond the Prandtl-Glauert rule (with FLUID-3), cosine-spaced and multi-row vortex lattices with camber,
dihedral and moments, lifting-line sweep corrections, airfoil coordinate files as caller inputs (a parser in a
separate `std` module), units, the Python package, calculator pages, C ABI and WebAssembly, the platform
matrix.

## Not measured or not done in the seed

- The stub methods were not written in Rust in the seed session (no throwaway version): the tolerances
  come from the float mirror of each stub doc. Each row writes and tests its own code.
- The float mirror uses the C library of the host for `sin`, `cos`, `tan`, `atan2`, `log` and `hypot`,
  the crate uses `libm`; the factor 4 covers the difference.
- No comparison with worked examples of the books or with tabulated section data (not read, not on this
  machine).
- The MSRV (1.85) is declared and kept by clippy's `incompatible_msrv` lint; no 1.85 toolchain build.
- No CI workflow file: adding one is an owner step.
- Speed is not measured.
