# Compute airfoil pressure with Hess-Smith panels

Compute airfoil pressure coefficients, lift and pitching moment with the Hess-Smith panel method from clockwise nodes in chord units.
The method uses constant sources, one vortex strength and a Kutta condition.

## Generate nodes and solve for pressure

Run this body in a function returning `Result<(), ricemath_aero_basic::Error>`.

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
assert!(writeln!(std::io::stdout(), "cl_circulation={cl_circulation}; cl_pressure={cl_pressure}; cm_origin={cm_origin}; cp={cp:?}").is_ok());
Ok::<(), Error>(())
```

## Supply nodes and caller buffers

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `nodes` | chord | `n + 1` finite points, `n >= 3`; nonzero panel lengths | `InvalidInput` |
| Node order | orientation | Lower trailing edge, leading edge, upper trailing edge; clockwise | Caller must ensure order |
| `alpha` | rad | Finite | `InvalidInput` |
| `work` | scratch values | At least `(n + 1) * (n + 2)` values | `InvalidInput` |
| `cp` | 1 | Exactly `n` output values | `InvalidInput` |

`cp[j]` is the pressure coefficient at panel `j`'s midpoint. Buffers are overwritten.
The result is `[cl_circulation, cl_pressure, cm_origin]`, all dimensionless.
The moment is about the node coordinate origin, positive nose up, not automatically about quarter chord.

## Handle errors and geometry pitfalls

Use `?` to propagate errors. `InvalidInput { name, reason }` names an invalid input or buffer.
`Singular` means the linear system has a zero pivot; check the geometry and node order before retrying.
`NotFinite` reports a nonfinite result. Include a fallback arm when matching non-exhaustive `Error`.
A closed trailing edge repeats the endpoint; do not add a consecutive duplicate or a zero-length panel.
Use `naca4_nodes` for cosine spacing; its panel count must be even and in 4..=100000.
Its geometry ranges are in the [NACA coordinate guide](naca-airfoil-coordinates.md).
Do not pass degrees as incidence. `f32` rounds geometry and linear-system arithmetic more than `f64`.
More panels change the discrete model; agreement with its equations does not bound discretization error.
There is no viscosity, stall or compressibility correction.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error divided by `eps * scale`, f64 / f32.

| Function | f64 / f32 |
|---|---|
| `hess_smith` | 2.992e1 / 1.929e1 |
| `naca4_nodes` | 5.000e-1 / 6.951e-1 |

Route O solves the same discrete equations with 60-digit mpmath; route X uses numpy.
Each fixture has its own bound. These maxima do not establish accuracy against measured pressure.

## Related

[Panel spec](../../spec/panel.yaml) records the Hess and Smith and Katz and Plotkin attributions.
Compare [exact Joukowski pressure](joukowski-airfoil-lift-and-pressure.md), [thin-airfoil lift](thin-airfoil-lift-and-moment.md), or [finite-wing lift](wing-lift-and-induced-drag.md).
