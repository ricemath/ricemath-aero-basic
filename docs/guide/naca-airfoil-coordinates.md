# Compute NACA 4-digit and 5-digit airfoil coordinates

Compute NACA airfoil surface coordinates, half thickness and camber in chord units with `naca4_*` and `naca5_*`. Run the example body in a function returning `Result<(), ricemath_aero_basic::Error>`.

## Compute surface points and panel nodes

```rust
use ricemath_aero_basic::{Error, TrailingEdge, naca4_nodes, naca4_surface, naca5_surface};
use std::io::Write;
let (m, p, t, x) = (0.02_f64, 0.4, 0.12, 0.3); // Chord fractions: NACA 2412.
let four = naca4_surface(m, p, t, x, TrailingEdge::Closed)?;
let five = naca5_surface(0.3, 0.15, t, x, TrailingEdge::Closed)?;
let mut nodes = [[0.0; 2]; 25]; // 24 panels; coordinates in chord units.
naca4_nodes(m, p, t, TrailingEdge::Closed, &mut nodes)?;
assert!(four[1] > four[3] && five[1] > five[3]);
assert!(nodes.iter().flatten().all(|value| value.is_finite()));
let output = (four, five, nodes);
assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
Ok::<(), Error>(())
```

## Supply inputs

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `m` (4-digit camber) | chord | Finite, [0, 0.5] | `InvalidInput` |
| `p` (4-digit camber position) | chord | Finite, [0, 1); positive if `m > 0` | `InvalidInput` |
| `design_cl` (5-digit lift) | 1 | Finite, (0, 2] | `InvalidInput` |
| `p` (5-digit camber position) | chord | Finite, [0.05, 0.4] | `InvalidInput` |
| `t`, `x` | chord | Finite; `t` in (0, 1]; `x` in [0, 1] | `InvalidInput` |
| `te` | enum | `TrailingEdge::Open` or `Closed` | No other variant |
| `out` for nodes | chord points | `n + 1` points; even `n` in 4..=100000 | `InvalidInput` |

## Handle errors and pitfalls

Use `?` to propagate errors; match `InvalidInput { name, reason }` to correct inputs, with a fallback for non-exhaustive `Error`.
`NotFinite` means a nonfinite result; `NotConverged { steps }` can arise in thickness-maximum or 5-digit root searches.
Use chord fractions, not percentages. Open and closed edges use different polynomials; `f32` rounds small closed-edge coordinates.
Use `m = 0` for symmetric 4-digit sections. The 5-digit functions support standard, non-reflexed mean lines only.
Thickness functions return half thickness; maxima return `[x, yt]`; camber functions return `[yc, slope]`.
Surfaces return `[xu, yu, xl, yl]`; the example prints `(four, five, nodes)` in this order.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error / (`eps * scale`), f64 / f32.
`naca4_thickness`: 3.060e0 / 1.250e0; `naca4_camber`: 9.375e-1 / 1.229e0; `naca4_surface`: 5.000e-1 / 4.157e-1.
`naca4_thickness_max`: 1.669e0 / 1.239e0; `naca5_constants`: 1.030e2 / 5.616e1; `naca5_camber`: 1.056e2 / 5.561e1.
`naca5_surface`: 2.627e-1 / 4.437e-1; `naca4_nodes`: 5.000e-1 / 6.951e-1.
These are fixture maxima with per-row bounds, not uniform accuracy guarantees or agreement with measured data.

## Related

[4-digit spec](../../spec/naca4.yaml), [5-digit spec](../../spec/naca5.yaml) and [node spec](../../spec/nodes.yaml) record NACA Report 460 (Jacobs, Ward and Pinkerton) / 537 (Jacobs and Pinkerton) attributions.
Use [Hess-Smith pressure](hess-smith-airfoil-pressure.md) with these nodes, or [thin-airfoil lift](thin-airfoil-lift-and-moment.md) with the mean line.
