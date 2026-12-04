# ricemath-aero-basic

Compute airfoil coordinates, lift, pressure and induced drag in Rust for engineers and scientists using NACA geometry, thin-airfoil theory, Joukowski flow, Hess-Smith panels, Prandtl lifting-line theory and a horseshoe vortex lattice.

<<<<<<< HEAD
## What you can compute

These guide paths are reserved for the next documentation rows; the pages are not present yet.
=======
## Status: release 0.1 is ready for the owner

All items of release 0.1 are written and checked (`PLAN.md`, `docs/validation-report.json`). The owner
publishes; the steps are in `docs/release-checklist-0.1.md`. Nothing is on crates.io yet; the crate has
`publish = false` until then.
>>>>>>> origin/dev-001

- [Compute NACA 4-digit and 5-digit airfoil coordinates](docs/guide/naca-airfoil-coordinates.md): thickness, camber, surface points and cosine-spaced nodes.
- [Compute lift and moment with thin-airfoil theory](docs/guide/thin-airfoil-lift-and-moment.md): zero-lift angle, lift, pitching moment and Fourier coefficients.
- [Compute Joukowski airfoil lift and pressure](docs/guide/joukowski-airfoil-lift-and-pressure.md): mapped surface points and exact potential flow.
- [Compute airfoil pressure with Hess-Smith panels](docs/guide/hess-smith-airfoil-pressure.md): circulation lift, pressure lift and moment from caller-supplied nodes.
- [Compute wing lift and induced drag](docs/guide/wing-lift-and-induced-drag.md): Prandtl lifting-line theory, elliptic wings and swept-wing vortex lattices.
- [Solve a dense linear system](docs/guide/solve-dense-linear-system.md): Gaussian elimination with partial pivoting in a caller buffer.

## Install and compute NACA airfoil coordinates

The package is unpublished (`publish = false`). With a sibling checkout named
`ricemath-aero-basic`, add this dependency to your application's `Cargo.toml`:

```toml
[dependencies]
ricemath-aero-basic = { path = "../ricemath-aero-basic" }
```

This quick start computes the upper and lower surface at a chord position on NACA 2412.
Coordinates and the input lengths are fractions of the chord. The example body can go
in a function returning `Result<(), ricemath_aero_basic::Error>`.

```rust
use ricemath_aero_basic::{Error, TrailingEdge, naca4_surface};

// NACA 2412: camber, camber position, thickness and sample position in chord units.
let m = 0.02_f64;
let p = 0.4;
let t = 0.12;
let x = 0.3;
let [xu, yu, xl, yl] = naca4_surface(m, p, t, x, TrailingEdge::Open)?;
assert!(xu < xl && yu > yl);
Ok::<(), Error>(())
```

<<<<<<< HEAD
The same body runs in [tests/doc_examples.rs](tests/doc_examples.rs).
=======
Each row: the item, what it gives, the stated range (short form; full text in `spec/`), and the largest
route O error of the fixture replay (`worst` in `docs/validation-report.json`, f64 / f32).

| Item | Gives | Stated range | Worst O error f64 / f32 |
|---|---|---|---|
| `naca4_thickness` | half thickness of the NACA 4-digit airfoil | `t` in (0, 1], `x` in [0, 1] | 3.060e0 / 1.250e0 |
| `naca4_camber` | mean line and slope | `m` in [0, 0.5], `p` in [0, 1) | 9.375e-1 / 1.229e0 |
| `naca4_surface` | upper and lower surface points | as above | 5.000e-1 / 4.157e-1 |
| `naca4_thickness_max` | point of largest thickness | `t` in (0, 1] | 1.669e0 / 1.239e0 |
| `solve_dense` | dense linear solve in a caller buffer | `n >= 1`, finite; zero pivot gives `Singular` | 2.499e1 / 9.397e1 |
| `thin_naca4` | zero-lift angle, `cl`, moments of the mean line | `m`, `p` as the mean line | 4.482e1 / 1.700e2 |
| `thin_naca4_fourier` | Fourier coefficients `A_n` | `n` in 1..=100000 | 3.935e1 / 4.621e-1 |
| `naca5_constants` | `m` and `k1` of the 5-digit mean line | `design_cl` in (0, 2], `p` in [0.05, 0.4] | 1.030e2 / 5.616e1 |
| `naca5_camber` | 5-digit mean line and slope | as above | 1.056e2 / 5.561e1 |
| `naca5_surface` | 5-digit surface points | as above, `t` in (0, 1] | 2.627e-1 / 4.437e-1 |
| `joukowski_point` | Joukowski surface points | `mux`, `muy` in [0, 0.5] | 2.000e0 / 1.610e0 |
| `joukowski_lift` | circulation, chord, lift coefficient | as above | 4.976e0 / 3.568e0 |
| `joukowski_cp` | surface pressure coefficient | as above | 3.312e1 / 1.760e1 |
| `hess_smith` | panel lift (circulation, pressure), moment, `cp` | 4 or more finite nodes | 2.992e1 / 1.929e1 |
| `naca4_nodes` | cosine-spaced panel nodes | `out.len() - 1` even, 4..=100000 | 5.000e-1 / 6.951e-1 |
| `lifting_line` | `CL`, `CDi`, span efficiency of a tapered wing | taper in [0, 10], `n` in 1..=500 | 2.054e0 / 1.505e0 |
| `elliptic_wing` | the elliptic wing in closed form | aspect ratio > 0 | 1.194e0 / 7.998e-1 |
| `vlm` | `CL` and `CDi` of a swept, tapered wing | `\|sweep\| <= 1.4`, `n` even in 2..=500 | 3.327e0 / 6.323e0 |

```rust
use ricemath_aero_basic::{TrailingEdge, hess_smith, naca4_nodes};

// NACA 2412 with 24 panels at 4 degrees: Hess-Smith lift.
let mut nodes = [[0.0_f64; 2]; 25];
naca4_nodes(0.02, 0.4, 0.12, TrailingEdge::Closed, &mut nodes).unwrap();
let mut work = [0.0; 25 * 26];
let mut cp = [0.0; 24];
let [cl, _, _] = hess_smith(&nodes, 0.0698, &mut work, &mut cp).unwrap();
assert!(cl > 0.5 && cl < 1.2);
```
>>>>>>> origin/dev-001

## Find a function by result and inputs

All 18 functions below are re-exported at the [crate root](src/lib.rs).
Each returns a `Result<_, Error>`. Here, **1** means dimensionless and **rad** means radians.
Airfoil lengths use chord units, except the Joukowski map, whose lengths use its map scale
(`z = zeta + 1/zeta`). Wing geometry uses span units. Free-stream speed is 1.
`cl`/`CL`, `cm`, `cp` and `CDi` are lift, moment, pressure and induced-drag coefficients.

| Function | Returns (units) | Main inputs (units) | Note |
|---|---|---|---|
| `naca4_thickness` | Half thickness `yt` (chord) | Thickness ratio `t` (1), `x` (chord), trailing edge | NACA 4-digit thickness polynomial; double `yt` for full thickness. |
| `naca4_camber` | `[yc, slope]` (chord, 1) | Maximum camber `m`, its position `p`, `x` (chord) | Piecewise NACA 4-digit mean line. |
| `naca4_surface` | `[xu, yu, xl, yl]` (chord) | `m`, `p`, `t` (1), `x` (chord), trailing edge | Thickness measured normal to the mean line. |
| `naca4_thickness_max` | `[x, yt]` (chord) | `t` (1), trailing edge | Bisection of the thickness derivative; returns half thickness. |
| `solve_dense` | `()`; solution in the matrix's last column (caller units) | Mutable row-major augmented matrix `a` (caller units), dimension `n` (count) | Gaussian elimination with partial pivoting overwrites `a`. |
| `thin_naca4` | `[alpha_l0, cl, cm_le, cm_c4]` (rad, 1, 1, 1) | `m`, `p` (1), incidence `alpha` (rad) | Thin-airfoil theory; moments about leading edge and quarter chord. |
| `thin_naca4_fourier` | Camber-slope coefficient `A_n` (1) | `m`, `p` (1), order `n` (count) | Fourier orders start at 1; independent of incidence. |
| `naca5_constants` | `[m, k1]` (1, 1) | Design lift `design_cl` (1), maximum-camber position `p` (chord) | Standard, non-reflexed mean line; constants solved from defining conditions. |
| `naca5_camber` | `[yc, slope]` (chord, 1) | `design_cl` (1), `p`, `x` (chord) | Uses computed constants rather than a printed table. |
| `naca5_surface` | `[xu, yu, xl, yl]` (chord) | `design_cl`, `t` (1), `p`, `x` (chord), trailing edge | Standard 5-digit mean line with 4-digit thickness. |
| `joukowski_point` | `[x, y]` (map length) | Circle offsets `mux`, `muy` (map length), `theta` (rad) | Maps a circle centred at `(-mux, muy)` through `zeta = 1`. |
| `joukowski_lift` | `[cl, chord, gamma]` (1, map length, map length × unit speed) | `mux`, `muy` (map length), `alpha` (rad) | Kutta condition; clockwise circulation `gamma`. |
| `joukowski_cp` | Surface `cp` (1) | `mux`, `muy` (map length), `alpha`, `theta` (rad) | Exact potential flow; no limiting value at the trailing-edge singularity. |
| `hess_smith` | `[cl_circulation, cl_pressure, cm_origin]` (1); writes `cp` (1) | Clockwise nodes (chord), `alpha` (rad), mutable `work`, `cp` buffers | Constant sources and one vortex strength; moment about coordinate origin, positive nose up. |
| `naca4_nodes` | `()`; writes `[x, y]` nodes (chord) | `m`, `p`, `t` (1), trailing edge, mutable `out` | Cosine spacing, lower trailing edge to leading edge to upper trailing edge. |
| `lifting_line` | `[CL, CDi, e]` (1) | Aspect ratio, taper (1), `alpha_root`, washout (rad), section slope `a0` (rad⁻¹), `n`, `work` | Prandtl theory for an unswept symmetric trapezoidal wing; `e` is span efficiency. |
| `elliptic_wing` | `[CL, CDi]` (1) | Aspect ratio (1), `a0` (rad⁻¹), `alpha` (rad) | Closed form for an elliptic wing. |
| `vlm` | `[CL, CDi]` (1) | Aspect ratio, taper (1), leading-edge sweep, `alpha` (rad), `n`, `work` | Falkner vortex-lattice method: flat wing, one chordwise row, equal-width strips and planar wake. |

## Handle errors and choose float and buffer types

[`Error`](src/error.rs) is non-exhaustive; callers matching variants must include a fallback arm.
`InvalidInput { name, reason }` identifies an invalid argument: NaN, infinity, an out-of-range
value or a wrong buffer length. Inputs are checked in argument order, with `solve_dense`
checking `n` before `a`. `NotFinite` means a computed result is not finite.
`Singular` means a linear solve encountered a zero pivot. `NotConverged { steps }` reports
a root search that did not finish; root searches occur in thickness maxima, NACA 5-digit
constants and Joukowski lift. See each [module's contract](src/lib.rs) for details.

- NACA 4-digit inputs: `t` in `(0, 1]`, `m` in `[0, 0.5]`, `p` in `[0, 1)`
  (positive when `m > 0`), and `x` in `[0, 1]`. `TrailingEdge::Open` uses the
  original thickness polynomial; `Closed` selects its closed-edge form.
- NACA 5-digit inputs: `design_cl` in `(0, 2]`, `p` in `[0.05, 0.4]`, and the
  same thickness and chord-position rules. Only standard, non-reflexed mean lines exist.
- Joukowski offsets are in `[0, 0.5]`. Angles must be finite radians. The surface
  pressure expression is singular at the trailing edge (`theta = -beta`, with
  `beta = atan2(muy, 1 + mux)`); a nonfinite evaluation returns `NotFinite`.
- Wing aspect ratio and section lift slope must be positive; taper is in `[0, 10]`.
  Vortex-lattice sweep satisfies `|sweep| <= 1.4` rad. These are API input limits,
  not guarantees that the physical model suits every admitted input.
- `solve_dense` needs exactly `n * (n + 1)` values with `n > 0`.
  Hess-Smith needs `n + 1` clockwise nodes for `n >= 3` nonzero-length panels,
  at least `(n + 1) * (n + 2)` work values and exactly `n` pressure values.
- NACA nodes need `n + 1` output points for an even `n` in `4..=100_000`.
  Lifting line uses `n` in `1..=500`; the lattice uses even `n` in `2..=500`.
  Both wing solvers need at least `n * (n + 1)` work values. Fourier order is
  in `1..=100_000`. At zero loading, lifting-line efficiency is undefined and
  returns `NotFinite`.

All functions accept `f32` or `f64` through the sealed `Float` trait. Change the example's
`0.02_f64` to `0.02_f32` to select single precision. The crate allocates nothing;
callers supply the output and work buffers. Solvers overwrite their working storage.
All transcendental functions go through the sole dependency, `libm`.

For `no_std`, disable the default `std` feature:

```toml
[dependencies]
ricemath-aero-basic = { path = "../ricemath-aero-basic", default-features = false }
```

The methods assume incompressible, inviscid flow. They do not model viscosity, boundary
layers, stall or compressibility. Density, speed and any measured section data are caller
inputs; there is no standard-atmosphere table. Scope and model restrictions are in [PLAN.md](PLAN.md).

## Assess accuracy and validation

[The validation report](docs/validation-report.json) covers 18 functions for both `f64` and `f32`: 1,448 fixture rows per type, including 79 error rows and 1,109 rows with route X values.
Route O evaluates the stated formulas or discrete equations with mpmath at 60 digits; route S checks them independently with mpmath during fixture generation.
Route X uses numpy/scipy float64 as a coarse check; route P tests properties such as symmetry, linearity and limiting cases in the Rust tests.
The report's `worst` is the largest absolute route O error divided by `eps * scale`; each fixture row supplies its own bound `k * eps * scale`, as [the replay helper](tests/common/mod.rs) defines.
These checks measure agreement with the mathematical models, not agreement with measured airfoil data or a uniform accuracy guarantee; see [the specifications](spec/) for each method's routes.

## Trace citations and licence

The [specifications](spec/) record the following method citations with `read: none`
and `locator: missing`. No source text was read; these are the recorded attributions.

| Source | Method or quantity |
|---|---|
| Jacobs, Ward and Pinkerton, NACA Report 460 (1933) | NACA 4-digit sections and panel nodes |
| Jacobs and Pinkerton, NACA Report 537 (1935) | NACA 5-digit standard mean lines |
| Abbott and von Doenhoff, *Theory of Wing Sections* | NACA geometry and thin-airfoil theory |
| Katz and Plotkin, *Low-Speed Aerodynamics* | Joukowski flow, panels and vortex lattice |
| Anderson, *Fundamentals of Aerodynamics* | Thin-airfoil and lifting-line theory |
| Joukowski, conformal map of a circle to an airfoil | Joukowski airfoil |
| Hess and Smith, source panel method | Hess-Smith panels |
| Prandtl, lifting-line theory | Finite-wing lift and induced drag |
| Falkner, vortex-lattice method | Horseshoe vortex lattice |

The specs also record mpmath 1.4.1, numpy 2.5.5 and scipy 1.18.1 (BSD-3-Clause)
with `read: none`; their locators say values only, called with source not read.
They supply reference values, not library dependencies. See [PROVENANCE.md](PROVENANCE.md)
and [NOTICE](NOTICE) for the source and licence records.

Licence: **MIT OR Apache-2.0**, as declared in [Cargo.toml](Cargo.toml).
See [LICENSE-MIT](LICENSE-MIT) and [LICENSE-APACHE](LICENSE-APACHE).
