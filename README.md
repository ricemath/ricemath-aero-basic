# ricemath-aero-basic

Basic aerodynamics in Rust for `f32` and `f64`: NACA 4-digit and 5-digit airfoil geometry, thin-airfoil
theory (zero-lift angle, lift and moment coefficients), the exact flow about a Joukowski airfoil, the
Hess-Smith panel method, cosine-spaced panel nodes, Prandtl lifting-line theory with the elliptic wing,
and a horseshoe vortex lattice of a swept, tapered wing. No allocation (the solvers use a caller `work`
slice), `no_std`, no unsafe code, results bit-identical on every platform (all transcendental math
through `libm`).

## Status: release 0.1 is ready for the owner

All items of release 0.1 are written and checked (`PLAN.md`, `docs/validation-report.json`). The owner
publishes; the steps are in `docs/release-checklist-0.1.md`. Nothing is on crates.io yet; the crate has
`publish = false` until then.

Every function is checked against an mpmath oracle at 60 digits with a second, independent mpmath route
(for example the integral of a slope by `mpmath.quad`, the complex potential of a circle, complex
logarithms for the panel influences, the Biot-Savart integral), with bounds of a few units of rounding
measured with a float mirror of the stated method, and against numpy and scipy values as a coarse check.

```rust
use ricemath_aero_basic::{TrailingEdge, naca4_surface, naca4_thickness_max};

// NACA 2412 at 30 % chord: upper and lower surface points.
let [_, yu, _, yl] = naca4_surface(0.02_f64, 0.4, 0.12, 0.3, TrailingEdge::Open).unwrap();
assert!(yu > 0.07 && yl < -0.04);
// The point of largest thickness of NACA 0012.
let [x, yt] = naca4_thickness_max(0.12_f64, TrailingEdge::Open).unwrap();
assert!((x - 0.2998).abs() < 1e-4 && (yt - 0.06).abs() < 1e-4);
```

Lengths are in units of the chord (airfoils) or of the span (wings); angles are in radians; the
free-stream speed is 1, so the results are the usual non-dimensional coefficients.

The methods are inviscid and incompressible: no boundary layer, no stall, no compressibility. They are
models for teaching and early design. Check every result that a design depends on.

## Functions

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

## Licence

MIT OR Apache-2.0. See `NOTICE` for the third-party material used to design and check it.
