# Compute NACA 4-digit and 5-digit airfoil coordinates

Compute NACA airfoil surface coordinates, half thickness and camber in chord units with `naca4_*` and `naca5_*`.
The 5-digit functions support standard, non-reflexed mean lines only.

## Compute surface points and panel nodes

Run this body in a function returning `Result<(), ricemath_aero_basic::Error>`.
It prints upper/lower points for NACA 2412 and a standard 5-digit section.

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
assert!(writeln!(std::io::stdout(), "4-digit {four:?}; 5-digit {five:?}; nodes {nodes:?}").is_ok());
Ok::<(), Error>(())
```

## Supply inputs in chord units

All scalar inputs must be finite. Outside these ranges, the call returns `InvalidInput`.

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `m` (4-digit maximum camber) | chord | [0, 0.5] | `InvalidInput` |
| `p` (4-digit camber position) | chord | [0, 1); positive if `m > 0` | `InvalidInput` |
| `design_cl` (5-digit design lift) | 1 | (0, 2] | `InvalidInput` |
| `p` (5-digit camber position) | chord | [0.05, 0.4] | `InvalidInput` |
| `t`, `x` | chord | `t` in (0, 1]; `x` in [0, 1] | `InvalidInput` |
| `te` | enum | `TrailingEdge::Open` or `Closed` | No other variant |
| `out` for `naca4_nodes` | chord points | `n + 1` points; even `n` in 4..=100000 | `InvalidInput` |

## Handle errors and edge inputs

Use `?` as above, or match `Error::InvalidInput { name, reason }` to correct the named input.
Include a fallback arm: `Error` is non-exhaustive. `NotFinite` means a nonfinite result.
`NotConverged { steps }` can arise in thickness-maximum or 5-digit constant root searches.
`naca4_thickness` returns half thickness; `naca4_thickness_max` returns `[x, yt]`.
`naca4_camber` and `naca5_camber` return `[yc, slope]`; surface functions return `[xu, yu, xl, yl]`.
`naca5_constants` computes `[m, k1]` from defining conditions, rather than a printed coefficient table.
Open and closed trailing edges use different thickness polynomials. Select the edge deliberately.
Do not pass percentages as chord fractions. For symmetric 4-digit sections use `m = 0`.
Use `f64` when cancellation near the closed trailing edge matters; `f32` rounds those coordinates.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error divided by `eps * scale`, f64 / f32.
Each fixture has its own bound; these values are not uniform physical accuracy guarantees.

| Function | f64 / f32 |
|---|---|
| `naca4_thickness` | 3.060e0 / 1.250e0 |
| `naca4_camber` | 9.375e-1 / 1.229e0 |
| `naca4_surface` | 5.000e-1 / 4.157e-1 |
| `naca4_thickness_max` | 1.669e0 / 1.239e0 |
| `naca5_constants`, `naca5_camber` | 1.030e2 / 5.616e1; 1.056e2 / 5.561e1 |
| `naca5_surface`, `naca4_nodes` | 2.627e-1 / 4.437e-1; 5.000e-1 / 6.951e-1 |

## Related

[4-digit spec](../../spec/naca4.yaml), [5-digit spec](../../spec/naca5.yaml) and [node spec](../../spec/nodes.yaml) give contracts and recorded NACA Report 460 / 537 attributions.
Use these coordinates for [Hess-Smith pressure](hess-smith-airfoil-pressure.md), or the mean line for [thin-airfoil lift](thin-airfoil-lift-and-moment.md).
