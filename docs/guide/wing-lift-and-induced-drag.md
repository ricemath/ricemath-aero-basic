# Compute wing lift and induced drag

Compute wing lift coefficient CL and induced-drag coefficient CDi with Prandtl lifting-line theory, an elliptic-wing formula, or a Falkner horseshoe vortex lattice.

## Choose a wing model and compute coefficients

Run this body in a function returning `Result<(), ricemath_aero_basic::Error>`.

```rust
use ricemath_aero_basic::{Error, elliptic_wing, lifting_line, vlm};
use std::io::Write;

let (aspect_ratio, taper, alpha) = (8.0_f64, 0.4, 0.1); // Ratios; incidence in rad.
let a0 = 2.0 * core::f64::consts::PI; // Section lift slope per radian.
let elliptic = elliptic_wing(aspect_ratio, a0, alpha)?;
let mut work = [0.0; 8 * 9]; // n = 8 for both solvers; overwritten on each call.
let [cl, cdi, e] = lifting_line(aspect_ratio, taper, alpha, 0.0, a0, 8, &mut work)?;
let swept = vlm(aspect_ratio, taper, 0.2, alpha, 8, &mut work)?; // Sweep in rad.
assert!(cl > 0.0 && cdi > 0.0 && e > 0.0 && e <= 1.0);
assert!(elliptic[0] > 0.0 && swept[0] > 0.0);
let output = (elliptic, [cl, cdi, e], swept);
assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
Ok::<(), Error>(())
```

## Supply inputs

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `aspect_ratio`, section slope `a0` | 1, rad⁻¹ | Finite, > 0 (`a0` for elliptic / lifting line) | `InvalidInput` |
| `taper` (tip/root chord) | 1 | Finite, [0, 10] | `InvalidInput` |
| `alpha`, `alpha_root`, `washout` | rad | Finite | `InvalidInput` |
| Leading-edge `sweep` (VLM) | rad | Finite, absolute value <= 1.4 | `InvalidInput` |
| `n` | count | Lifting line: 1..=500; VLM: even, 2..=500 | `InvalidInput` |
| `work` | scratch values | At least `n * (n + 1)`; overwritten | `InvalidInput` |

## Handle errors and pitfalls

Propagate errors with `?`; match `InvalidInput { name, reason }` to correct inputs or short buffers. Include a fallback for non-exhaustive `Error`.
`Singular` means a zero pivot; `NotFinite` means a nonfinite result. Nonfinite matrix entries can give `InvalidInput` for `a`.
Zero solved loading makes lifting-line efficiency undefined (`NotFinite`); the elliptic formula can return zero coefficients.
The example prints `(elliptic [CL, CDi], lifting_line [CL, CDi, e], vlm [CL, CDi])`; all outputs are dimensionless.
Lifting line models an unswept symmetric trapezoidal wing with linear twist; positive washout reduces tip incidence.
VLM models a flat swept tapered wing with one chordwise row and a planar wake. Neither model includes viscous drag or stall.
Use radians and slopes per radian. `f32` rounds the solve more than `f64`; fixture agreement does not bound discretization error.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error / (`eps * scale`), f64 / f32.
`lifting_line`: 2.054e0 / 1.505e0; `elliptic_wing`: 1.194e0 / 7.998e-1; `vlm`: 3.327e0 / 6.323e0.
Route O uses 60-digit mpmath; route X uses numpy. Changing `n` changes the discrete equations.
These are fixture maxima with per-row bounds, not uniform accuracy guarantees or agreement with measured data.

## Related

[Lifting-line spec](../../spec/lifting_line.yaml) and [VLM spec](../../spec/vlm.yaml) record Prandtl and Falkner attributions.
See [thin-airfoil section lift](thin-airfoil-lift-and-moment.md), [NACA geometry](naca-airfoil-coordinates.md), and [panel pressure](hess-smith-airfoil-pressure.md).
