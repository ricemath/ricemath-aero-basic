# Compute Joukowski airfoil lift and pressure

Compute Joukowski airfoil lift, circulation and surface pressure coefficient with exact potential flow, using angles in radians.

## Map a point and compute lift and pressure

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
let output = (point, cl, chord, gamma, cp);
assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
Ok::<(), Error>(())
```

## Supply inputs

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `mux`, `muy` | map length | Finite, [0, 0.5] | `InvalidInput` |
| `alpha`, `theta` (circle angle) | rad | Finite | `InvalidInput` |

## Handle errors and pitfalls

Propagate errors with `?`; match `InvalidInput { name, reason }` to correct inputs, with a fallback for non-exhaustive `Error`.
`NotFinite` means a nonfinite result; `NotConverged { steps }` can arise in the lift root search.
The circle centre is `(-mux, muy)`, radius `hypot(1 + mux, muy)`; the map is `z = zeta + 1/zeta`.
The example prints `(point, cl, chord, gamma, cp)`. Point and chord use map lengths, not chord fractions; coefficients are dimensionless.
`gamma` is clockwise circulation in map length times unit speed. Angles are radians, not degrees.
Pressure is singular at `theta = -atan2(muy, 1 + mux)`; no limiting value is supplied. Nonfinite evaluation returns `NotFinite`.
Near this edge, prefer `f64` to `f32`; fixtures exclude points within 0.05 rad. The model has no viscosity or stall.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error / (`eps * scale`), f64 / f32.
`joukowski_point`: 2.000e0 / 1.610e0; `joukowski_lift`: 4.976e0 / 3.568e0; `joukowski_cp`: 3.312e1 / 1.760e1.
Route O uses 60-digit mpmath; point and pressure have numpy complex route X checks. Lift has no route X rows.
These are fixture maxima with per-row bounds, not uniform accuracy guarantees or agreement with measured data.

## Related

[Joukowski spec](../../spec/joukowski.yaml) records Joukowski and Katz and Plotkin attributions.
Compare [Hess-Smith pressure](hess-smith-airfoil-pressure.md) or [thin-airfoil lift](thin-airfoil-lift-and-moment.md).
