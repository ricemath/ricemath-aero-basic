# ricemath-aero-basic

Basic aerodynamics in Rust for `f32` and `f64`: NACA 4-digit and 5-digit airfoil geometry, thin-airfoil
theory (zero-lift angle, lift and moment coefficients), the exact flow about a Joukowski airfoil, the
Hess-Smith panel method, cosine-spaced panel nodes, Prandtl lifting-line theory with the elliptic wing,
and a horseshoe vortex lattice of a swept, tapered wing. No allocation (the solvers use a caller `work`
slice), `no_std`, no unsafe code, results bit-identical on every platform (all transcendental math
through `libm`).

## Status: started, nothing published

The repository is seeded: the shared API (`Float`, `Error`, `TrailingEdge`), the dense solve
`solve_dense`, the NACA 4-digit geometry, the oracle fixtures of every planned item and the gate. The
SkyBuild factory writes the other items row by row (`PLAN.md`). Nothing is on crates.io; the crate has
`publish = false`.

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

The release row fills this table (item, what it gives, stated range, measured agreement).

## Licence

MIT OR Apache-2.0. See `NOTICE` for the third-party material used to design and check it.
