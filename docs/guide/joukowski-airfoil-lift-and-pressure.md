# Compute Joukowski airfoil lift and pressure

Compute Joukowski airfoil lift, circulation and surface pressure coefficient with exact potential flow, using angles in radians.
`joukowski_point` maps a circle to airfoil coordinates with `z = zeta + 1/zeta`.

## Map a point and evaluate lift and pressure

Run this body in a function returning `Result<(), ricemath_aero_basic::Error>`.

```rust
use ricemath_aero_basic::{Error, joukowski_cp, joukowski_lift, joukowski_point};
use std::io::Write;

let (mux, muy) = (0.1_f64, 0.05); // Offsets in map length units.
let (alpha, theta) = (0.1, core::f64::consts::FRAC_PI_2); // Radians.
let point = joukowski_point(mux, muy, theta)?;
let [cl, chord, gamma] = joukowski_lift(mux, muy, alpha)?;
let cp = joukowski_cp(mux, muy, alpha, theta)?;
assert!(cl > 0.0 && chord > 0.0 && cp.is_finite());
assert!((cl - 2.0 * gamma / chord).abs() <= f64::EPSILON);
assert!(writeln!(std::io::stdout(), "point={point:?}; cl={cl}; chord={chord}; gamma={gamma}; cp={cp}").is_ok());
Ok::<(), Error>(())
```

## Supply circle geometry and angles

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `mux`, `muy` | map length | Finite, [0, 0.5] | `InvalidInput` |
| `alpha` | rad | Finite | `InvalidInput` |
| `theta` (circle angle) | rad | Finite | `InvalidInput` |

The circle centre is `(-mux, muy)` and its radius is `hypot(1 + mux, muy)`.
Point and chord use map length units, not chord fractions. `cl` and `cp` are dimensionless.
`gamma` is clockwise circulation in map length times unit free-stream speed.

## Handle errors and the trailing-edge singularity

Use `?` to propagate errors. `InvalidInput { name, reason }` identifies an invalid input.
`NotFinite` reports a nonfinite result; `NotConverged { steps }` can arise in the lift root search.
Include a fallback arm when matching the non-exhaustive `Error` enum.
The pressure expression is singular at the trailing edge: `theta = -beta`, where `beta = atan2(muy, 1 + mux)`.
`joukowski_cp` supplies no limiting value there. A nonfinite evaluation returns `NotFinite`.
Do not assume a near-singular finite value is accurate; `f32` loses precision there sooner than `f64`.
The pressure fixtures exclude points within 0.05 rad of the trailing edge.
The flat-plate limit (`mux = muy = 0`) has chord 4 and `cl = 2 * pi * sin(alpha)`.
These are incompressible, inviscid results; there is no stall or boundary-layer model.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error divided by `eps * scale`, f64 / f32.

| Function | f64 / f32 |
|---|---|
| `joukowski_point` | 2.000e0 / 1.610e0 |
| `joukowski_lift` | 4.976e0 / 3.568e0 |
| `joukowski_cp` | 3.312e1 / 1.760e1 |

These are observed fixture maxima with per-row bounds, not uniform physical accuracy guarantees.
Route O uses 60-digit mpmath; point and pressure also have numpy complex route X checks.
The lift rows have no route X values in the report.

## Related

[Joukowski spec](../../spec/joukowski.yaml) records the Joukowski and Katz and Plotkin attributions and validation routes.
Compare [Hess-Smith panel pressure](hess-smith-airfoil-pressure.md), or use [thin-airfoil theory](thin-airfoil-lift-and-moment.md) for NACA mean lines.
