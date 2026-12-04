# Compute airfoil pressure with Hess-Smith panels

Compute airfoil pressure coefficients, lift and pitching moment with the Hess-Smith panel method from clockwise nodes in chord units. Run the example body in a function returning `Result<(), ricemath_aero_basic::Error>`.

## Generate nodes and solve for pressure

```rust
use ricemath_aero_basic::{Error, TrailingEdge, hess_smith, naca4_nodes};
use std::io::Write;
let mut nodes = [[0.0_f64; 2]; 25]; // 24 panels in chord units.
naca4_nodes(0.02, 0.4, 0.12, TrailingEdge::Closed, &mut nodes)?;
let mut work = [0.0; 25 * 26];
let mut cp = [0.0; 24];
let alpha = 0.0698; // Radians.
let [cl_circulation, cl_pressure, cm_origin] = hess_smith(&nodes, alpha, &mut work, &mut cp)?;
assert!(cl_circulation > 0.5 && cl_circulation < 1.2);
assert!(cp.iter().all(|value| value.is_finite()));
let output = (cl_circulation, cl_pressure, cm_origin, cp);
assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
Ok::<(), Error>(())
```

## Supply inputs

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `nodes` | chord | `n + 1` finite points, `n >= 3`; nonzero panel lengths | `InvalidInput` |
| Node order | orientation | Clockwise: lower trailing edge, leading edge, upper trailing edge | Caller ensures order |
| `alpha` | rad | Finite | `InvalidInput` |
| `work` | scratch values | At least `(n + 1) * (n + 2)` values | `InvalidInput` |
| `cp` | 1 | Exactly `n` output values | `InvalidInput` |

## Handle errors and pitfalls

Propagate errors with `?`; match `InvalidInput { name, reason }` to correct inputs or buffers. Include a fallback for non-exhaustive `Error`.
`Singular` means a zero pivot: check geometry and node order. `NotFinite` means a nonfinite result.
The example prints `(cl_circulation, cl_pressure, cm_origin, cp)`, all dimensionless; `cp[j]` is evaluated at panel midpoints.
Moment is about the coordinate origin, positive nose up. Scratch and pressure buffers are overwritten.
A closed edge repeats the endpoint; never add consecutive duplicate nodes. See [NACA input rules](naca-airfoil-coordinates.md) for node generation.
Use radians, not degrees. `f32` rounds geometry and solve arithmetic more than `f64`; changing panel count changes the discrete model.
Constant sources and one vortex strength enforce a Kutta condition. The model has no viscosity, stall or compressibility correction.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error / (`eps * scale`), f64 / f32.
`hess_smith`: 2.992e1 / 1.929e1; `naca4_nodes`: 5.000e-1 / 6.951e-1.
Route O solves the discrete equations with 60-digit mpmath; route X uses numpy. This does not bound panel discretization error.
These are fixture maxima with per-row bounds, not uniform accuracy guarantees or agreement with measured data.

## Related

[Panel spec](../../spec/panel.yaml) records Hess and Smith and Katz and Plotkin attributions.
Compare [Joukowski pressure](joukowski-airfoil-lift-and-pressure.md), [thin-airfoil lift](thin-airfoil-lift-and-moment.md), or [finite-wing lift](wing-lift-and-induced-drag.md).
