# ricemath-aero-basic

This Rust library calculates airfoil coordinates, lift, pressure and induced drag.
It is for engineers and scientists.
It uses NACA geometry, thin-airfoil theory, Joukowski flow, Hess-Smith panels, Prandtl lifting-line theory and a horseshoe vortex lattice.
The methods assume incompressible, inviscid flow.

- `no_std`: disable the default `std` feature.
- No allocation: the caller supplies the output and work buffers.
- No unsafe code (`#![forbid(unsafe_code)]`).
- Each function accepts `f32` or `f64`.
- The same bits on every platform: all transcendental functions go through the sole dependency, `libm`.

## Install

```sh
cargo add ricemath-aero-basic
```

Or add this line to the `[dependencies]` section of your `Cargo.toml`:

```toml
ricemath-aero-basic = "0.1"
```

For `no_std`, disable the default `std` feature:

```toml
ricemath-aero-basic = { version = "0.1", default-features = false }
```

For JavaScript, install the npm package. Use Node 22 or later, or a browser. The package is an ES module only:

```sh
npm install @ricemath/aero-basic
```

See [docs/wasm.md](docs/wasm.md).

For Python 3.11 or newer, install the PyPI package:

```sh
pip install pyrmathaerobasic
```

See [docs/python.md](docs/python.md).

## Example

This example calculates the upper and lower surface of NACA 2412 at one chord position.
Coordinates and input lengths are fractions of the chord.
Put the body in a function that returns `Result<(), ricemath_aero_basic::Error>`.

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

The same body runs in [tests/doc_examples.rs](tests/doc_examples.rs).

A Hess-Smith lift calculation for NACA 2412 has these steps:

1. Make the nodes with `naca4_nodes`, `TrailingEdge::Closed` and a 25-point output buffer (24 panels).
2. Give the nodes to `hess_smith` at `alpha = 0.0698` rad (about 4 degrees).
3. Use a `25 * 26` work buffer and a 24-value pressure buffer.

The first value that `hess_smith` returns is the circulation lift coefficient.
For this example, it is between 0.5 and 1.2.

## What you can calculate

The [guide index](docs/guide/index.md) maps common questions to functions and task pages.

- [Compute NACA 4-digit and 5-digit airfoil coordinates](docs/guide/naca-airfoil-coordinates.md): thickness, camber, surface points and cosine-spaced nodes.
- [Compute lift and moment with thin-airfoil theory](docs/guide/thin-airfoil-lift-and-moment.md): zero-lift angle, lift, pitching moment and Fourier coefficients.
- [Compute Joukowski airfoil lift and pressure](docs/guide/joukowski-airfoil-lift-and-pressure.md): mapped surface points and exact potential flow.
- [Compute airfoil pressure with Hess-Smith panels](docs/guide/hess-smith-airfoil-pressure.md): circulation lift, pressure lift and moment from caller-supplied nodes.
- [Compute wing lift and induced drag](docs/guide/wing-lift-and-induced-drag.md): Prandtl lifting-line theory, elliptic wings and swept-wing vortex lattices.
- [Solve a dense linear system](docs/guide/solve-dense-linear-system.md): Gaussian elimination with partial pivoting in a caller buffer.

## Functions

The [crate root](src/lib.rs) re-exports all 18 functions below.
Each function returns a `Result<_, Error>`.
In the table, **1** means dimensionless and **rad** means radians.
Airfoil lengths are in chord units.
The Joukowski map is the exception: its lengths are in map-scale units (`z = zeta + 1/zeta`).
Wing geometry is in span units. The free-stream speed is 1.
`cl`/`CL`, `cm`, `cp` and `CDi` are the lift, moment, pressure and induced-drag coefficients.

The input ranges are short forms; the full contracts are in [spec/](spec/).
The last column is the largest route O error in the fixture replay, f64 / f32
(`worst` in [the validation report](docs/validation-report.json)).

| Function | Returns (units) | Main inputs (units) | Note | Stated range | Worst O error f64 / f32 |
|---|---|---|---|---|---|
| `naca4_thickness` | Half thickness `yt` (chord) | Thickness ratio `t` (1), `x` (chord), trailing edge | NACA 4-digit thickness polynomial; double `yt` for full thickness. | `t` in (0, 1], `x` in [0, 1] | 3.060e0 / 1.250e0 |
| `naca4_camber` | `[yc, slope]` (chord, 1) | Maximum camber `m`, its position `p`, `x` (chord) | Piecewise NACA 4-digit mean line. | `m` in [0, 0.5], `p` in [0, 1) | 9.375e-1 / 1.229e0 |
| `naca4_surface` | `[xu, yu, xl, yl]` (chord) | `m`, `p`, `t` (1), `x` (chord), trailing edge | Thickness measured normal to the mean line. | `m`, `p`, `t`, `x` as above | 5.000e-1 / 4.157e-1 |
| `naca4_thickness_max` | `[x, yt]` (chord) | `t` (1), trailing edge | Bisection of the thickness derivative; returns half thickness. | `t` in (0, 1] | 1.669e0 / 1.239e0 |
| `solve_dense` | `()`; solution in the matrix's last column (caller units) | Mutable row-major augmented matrix `a` (caller units), dimension `n` (count) | Gaussian elimination with partial pivoting overwrites `a`. | `n >= 1`, finite; zero pivot gives `Singular` | 2.499e1 / 9.397e1 |
| `thin_naca4` | `[alpha_l0, cl, cm_le, cm_c4]` (rad, 1, 1, 1) | `m`, `p` (1), incidence `alpha` (rad) | Thin-airfoil theory; moments about leading edge and quarter chord. | `m`, `p` as the mean line | 3.188e1 / 1.700e2 |
| `thin_naca4_fourier` | Camber-slope coefficient `A_n` (1) | `m`, `p` (1), order `n` (count) | Fourier orders start at 1; independent of incidence. | `n` in 1..=100000 | 3.935e1 / 4.621e-1 |
| `naca5_constants` | `[m, k1]` (1, 1) | Design lift `design_cl` (1), maximum-camber position `p` (chord) | Standard, non-reflexed mean line; constants solved from defining conditions. | `design_cl` in (0, 2], `p` in [0.05, 0.4] | 1.030e2 / 5.616e1 |
| `naca5_camber` | `[yc, slope]` (chord, 1) | `design_cl` (1), `p`, `x` (chord) | Uses computed constants rather than a printed table. | as above | 1.056e2 / 5.561e1 |
| `naca5_surface` | `[xu, yu, xl, yl]` (chord) | `design_cl`, `t` (1), `p`, `x` (chord), trailing edge | Standard 5-digit mean line with 4-digit thickness. | `design_cl`, `p` as above; `t` in (0, 1], `x` in [0, 1] | 2.627e-1 / 4.437e-1 |
| `joukowski_point` | `[x, y]` (map length) | Circle offsets `mux`, `muy` (map length), `theta` (rad) | Maps a circle centred at `(-mux, muy)` through `zeta = 1`. | `mux`, `muy` in [0, 0.5] | 2.000e0 / 1.610e0 |
| `joukowski_lift` | `[cl, chord, gamma]` (1, map length, map length × unit speed) | `mux`, `muy` (map length), `alpha` (rad) | Kutta condition; clockwise circulation `gamma`. | as above | 4.976e0 / 3.568e0 |
| `joukowski_cp` | Surface `cp` (1) | `mux`, `muy` (map length), `alpha`, `theta` (rad) | Exact potential flow; no limiting value at the trailing-edge singularity. | as above | 3.312e1 / 1.760e1 |
| `hess_smith` | `[cl_circulation, cl_pressure, cm_origin]` (1); writes `cp` (1) | Clockwise nodes (chord), `alpha` (rad), mutable `work`, `cp` buffers | Constant sources and one vortex strength; moment about coordinate origin, positive nose up. | 4 or more finite nodes | 2.992e1 / 1.929e1 |
| `naca4_nodes` | `()`; writes `[x, y]` nodes (chord) | `m`, `p`, `t` (1), trailing edge, mutable `out` | Cosine spacing, lower trailing edge to leading edge to upper trailing edge. | `out.len() - 1` even, 4..=100000 | 5.000e-1 / 6.951e-1 |
| `lifting_line` | `[CL, CDi, e]` (1) | Aspect ratio, taper (1), `alpha_root`, washout (rad), section slope `a0` (rad⁻¹), `n`, `work` | Prandtl theory for an unswept symmetric trapezoidal wing; `e` is span efficiency. | taper in [0, 10], `n` in 1..=500 | 2.054e0 / 1.505e0 |
| `elliptic_wing` | `[CL, CDi]` (1) | Aspect ratio (1), `a0` (rad⁻¹), `alpha` (rad) | Closed form for an elliptic wing. | aspect ratio > 0 | 1.194e0 / 7.998e-1 |
| `vlm` | `[CL, CDi]` (1) | Aspect ratio, taper (1), leading-edge sweep, `alpha` (rad), `n`, `work` | Falkner vortex-lattice method: flat wing, one chordwise row, equal-width strips and planar wake. | `\|sweep\| <= 1.4`, `n` even in 2..=500 | 3.327e0 / 6.323e0 |

## Errors

[`Error`](src/error.rs) is non-exhaustive. A `match` on its variants must have a fallback arm.

- `InvalidInput { name, reason }` identifies an invalid argument: NaN, infinity, an out-of-range value or a wrong buffer length.
- `NotFinite`: a calculated result is not finite.
- `Singular`: a linear solve found a zero pivot.
- `NotConverged { steps }`: a root search did not finish. Root searches occur in thickness maxima, NACA 5-digit constants and Joukowski lift.

The functions check inputs in argument order. `solve_dense` checks `n` before `a`.
See the [contract of each module](src/lib.rs) for details.

- NACA 4-digit inputs: `t` in `(0, 1]`, `m` in `[0, 0.5]`, `p` in `[0, 1)`
  (positive when `m > 0`), and `x` in `[0, 1]`. `TrailingEdge::Open` uses the
  original thickness polynomial. `Closed` selects its closed-edge form.
- NACA 5-digit inputs: `design_cl` in `(0, 2]`, `p` in `[0.05, 0.4]`, and the
  same thickness and chord-position rules. Only standard, non-reflexed mean lines exist.
- Joukowski offsets are in `[0, 0.5]`. Angles must be finite radians. The surface
  pressure expression is singular at the trailing edge (`theta = -beta`, with
  `beta = atan2(muy, 1 + mux)`). A nonfinite evaluation returns `NotFinite`.
- Wing aspect ratio and section lift slope must be positive. Taper is in `[0, 10]`.
  Vortex-lattice sweep satisfies `|sweep| <= 1.4` rad. These are API input limits.
  They do not guarantee that the physical model suits every admitted input.
- `solve_dense` needs exactly `n * (n + 1)` values with `n > 0`.
- Hess-Smith needs `n + 1` clockwise nodes for `n >= 3` nonzero-length panels,
  at least `(n + 1) * (n + 2)` work values and exactly `n` pressure values.
- NACA nodes need `n + 1` output points for an even `n` in `4..=100_000`.
- Lifting line uses `n` in `1..=500`. The lattice uses even `n` in `2..=500`.
  Both wing solvers need at least `n * (n + 1)` work values.
- Fourier order is in `1..=100_000`.
- At zero loading, lifting-line efficiency is undefined and returns `NotFinite`.

## Number types and buffers

All functions accept `f32` or `f64` through the sealed `Float` trait.
To use single precision, change `0.02_f64` in the example to `0.02_f32`.
The crate allocates nothing. The caller supplies the output and work buffers.
Solvers overwrite their working storage.
All transcendental functions go through the sole dependency, `libm`.

## Limits of the models

The methods assume incompressible, inviscid flow.
They do not model viscosity, boundary layers, stall or compressibility.
Density, speed and measured section data are caller inputs. The crate has no standard-atmosphere table.
[PLAN.md](PLAN.md) gives the scope and the model restrictions.

## Accuracy and validation

[The validation report](docs/validation-report.json) covers 18 functions for `f64` and `f32`.
Each type has 1,448 fixture rows: 79 error rows and 1,109 rows with route X values.

- Route O evaluates the stated formulas or discrete equations with mpmath at 60 digits.
- Route S checks them independently with mpmath during fixture generation.
- Route X uses numpy/scipy float64 as a coarse check.
- Route P tests properties such as symmetry, linearity and limit cases in the Rust tests.

The `worst` value of the report is the largest absolute route O error divided by `eps * scale`.
Each fixture row supplies its own bound `k * eps * scale`, as [the replay helper](tests/common/mod.rs) defines.
These checks measure agreement with the mathematical models.
They do not measure agreement with measured airfoil data, and they are not a uniform accuracy guarantee.
[The specifications](spec/) give the routes of each method.

## Other languages

### Python

The repository of this crate also contains the Python package `pyrmathaerobasic` (`python/`) with the 18 functions for f64 and f32.
Install it with `pip install pyrmathaerobasic`.
Status: complete. See [docs/python.md](docs/python.md).

### C

The repository of this crate also contains a C library (`capi/`) over the Rust functions: 39 functions, 18 in a `double` and a `float` form, and three for error kinds and the version.
Status: complete, not yet published.
See [docs/c-api.md](docs/c-api.md).

### WebAssembly and JavaScript

The repository of this crate also contains a WebAssembly module (`wasm/`) of the 18 functions, with no import, and a JavaScript wrapper (`wasm/js/aero-basic.js`) for Node and browsers.
The npm package `@ricemath/aero-basic` holds the module and the wrapper.
The Rust crate in `wasm/` is not on crates.io. Status: complete, not yet published.
See [docs/wasm.md](docs/wasm.md).

## Citations and licence

The [specifications](spec/) record these method citations with `read: none` and `locator: missing`.
No source text was read. These are the recorded attributions.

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

The specs also record mpmath 1.4.1, numpy 2.5.5 and scipy 1.18.1 (BSD-3-Clause) with `read: none`.
Their locators say "values only, called with source not read".
They supply reference values. They are not library dependencies.
See [PROVENANCE.md](PROVENANCE.md) and [NOTICE](NOTICE) for the source and licence records.

Licence: **MIT OR Apache-2.0**, as declared in [Cargo.toml](Cargo.toml).
See [LICENSE-MIT](LICENSE-MIT) and [LICENSE-APACHE](LICENSE-APACHE).
