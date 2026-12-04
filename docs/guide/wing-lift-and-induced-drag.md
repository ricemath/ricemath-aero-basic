# Compute wing lift and induced drag

Compute wing lift coefficient CL and induced-drag coefficient CDi with Prandtl lifting-line theory, an elliptic-wing formula, or a Falkner horseshoe vortex lattice.
Angles use radians; the returned coefficients and span efficiency are dimensionless.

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
assert!(writeln!(std::io::stdout(), "elliptic={elliptic:?}; lifting_line CL={cl}, CDi={cdi}, e={e}; vlm={swept:?}").is_ok());
Ok::<(), Error>(())
```

## Supply geometry and discretization

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `aspect_ratio` | 1 | Finite, > 0 | `InvalidInput` |
| `taper` (tip/root chord) | 1 | Finite, [0, 10] | `InvalidInput` |
| `alpha`, `alpha_root`, `washout` | rad | Finite | `InvalidInput` |
| `a0` (elliptic / lifting line) | rad⁻¹ | Finite, > 0 | `InvalidInput` |
| Leading-edge `sweep` (VLM) | rad | Finite, absolute value <= 1.4 | `InvalidInput` |
| `n` (lifting line) | count | 1..=500 | `InvalidInput` |
| `n` (VLM) | count | Even, 2..=500 | `InvalidInput` |
| `work` (both solvers) | scratch values | At least `n * (n + 1)` values | `InvalidInput` |

Use `elliptic_wing` for `[CL, CDi]` of an elliptic wing, without a buffer.
Use `lifting_line` for `[CL, CDi, e]` of an unswept, symmetric trapezoidal wing with linear twist.
Positive washout reduces the tip incidence. `a0` is a section slope, not a finite-wing slope.
Use `vlm` for `[CL, CDi]` of a flat swept tapered wing: one chordwise row and a planar wake.

## Handle errors and zero loading

Propagate errors with `?`. `InvalidInput { name, reason }` identifies invalid inputs or short buffers.
Extreme inputs can produce nonfinite matrix entries, reported as `InvalidInput` for `a`.
`Singular` means a zero pivot; `NotFinite` means a nonfinite result.
Zero solved loading makes lifting-line efficiency undefined and returns `NotFinite`; the elliptic formula can return zero coefficients.
Include a fallback arm when matching the non-exhaustive `Error` enum.
Do not pass degrees or slopes per degree. `f32` loses more precision in the linear solve than `f64`.
These models are incompressible and inviscid: CDi excludes viscous drag and stall effects.
Changing `n` changes the discrete equations; fixture agreement does not bound discretization error.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error divided by `eps * scale`, f64 / f32.

| Function | f64 / f32 |
|---|---|
| `lifting_line` | 2.054e0 / 1.505e0 |
| `elliptic_wing` | 1.194e0 / 7.998e-1 |
| `vlm` | 3.327e0 / 6.323e0 |

Each fixture supplies its own bound. Route O uses 60-digit mpmath; route X uses numpy.
These maxima measure numerical model agreement, not measured-wing accuracy or a uniform bound.

## Related

[Lifting-line spec](../../spec/lifting_line.yaml) and [VLM spec](../../spec/vlm.yaml) record the Prandtl and Falkner attributions.
[Thin-airfoil section lift](thin-airfoil-lift-and-moment.md), [NACA geometry](naca-airfoil-coordinates.md), and [panel pressure](hess-smith-airfoil-pressure.md) cover section calculations.
