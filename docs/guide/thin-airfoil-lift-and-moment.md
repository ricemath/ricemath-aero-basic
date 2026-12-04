# Compute lift and moment with thin-airfoil theory

Compute NACA 4-digit lift and pitching-moment coefficients with thin-airfoil theory, using incidence in radians.

## Compute section lift and pitching moments

Run this body in a function returning `Result<(), ricemath_aero_basic::Error>`.

```rust
use ricemath_aero_basic::{Error, thin_naca4, thin_naca4_fourier};
use std::io::Write;

let (m, p, alpha) = (0.02_f64, 0.4, 0.1); // Camber fractions; incidence in rad.
let [alpha_l0, cl, cm_le, cm_c4] = thin_naca4(m, p, alpha)?;
let a1 = thin_naca4_fourier(m, p, 1)?;
assert!(cl > 0.0 && alpha_l0 < 0.0);
assert!((cm_le - (cm_c4 - cl / 4.0)).abs() <= f64::EPSILON);
let output = (alpha_l0, cl, cm_le, cm_c4, a1);
assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
Ok::<(), Error>(())
```

## Supply inputs

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `m` | chord | Finite, [0, 0.5] | `InvalidInput` |
| `p` | chord | Finite, [0, 1); positive if `m > 0` | `InvalidInput` |
| `alpha` | rad | Finite | `InvalidInput` |
| Fourier order `n` | count | 1..=100000 | `InvalidInput` |

## Handle errors and pitfalls

Propagate errors with `?`, or match `InvalidInput { name, reason }` to correct inputs. Include a fallback for non-exhaustive `Error`.
`NotFinite` reports a nonfinite result. Use radians, not degrees; thickness is not an input.
The example prints `(alpha_l0, cl, cm_le, cm_c4, A1)`; only the zero-lift angle has units (rad).
Moments refer to the leading edge and quarter chord. Fourier orders start at 1 and do not depend on incidence.
A symmetric section (`m = 0`) gives `2 * pi * alpha`. This inviscid, incompressible model predicts no stall or viscous drag.
`f32` loses precision near cancellation and at large Fourier orders. Fixtures cover `p` from 0.05 to 0.95 and orders through 200.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error / (`eps * scale`), f64 / f32.
`thin_naca4`: 4.482e1 / 1.700e2; `thin_naca4_fourier`: 3.935e1 / 4.621e-1.
Route O uses 60-digit mpmath; route X checks defining integrals with scipy. Fourier coefficients have no route X rows.
These are fixture maxima with per-row bounds, not uniform accuracy guarantees or agreement with measured data.

## Related

[Thin-airfoil spec](../../spec/thin_airfoil.yaml) records Abbott and von Doenhoff and Anderson attributions.
[Generate NACA coordinates](naca-airfoil-coordinates.md), [compute panel pressure](hess-smith-airfoil-pressure.md), or [compute finite-wing lift](wing-lift-and-induced-drag.md).
