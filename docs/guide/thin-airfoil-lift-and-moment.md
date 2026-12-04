# Compute lift and moment with thin-airfoil theory

Compute NACA 4-digit section lift and pitching-moment coefficients with thin-airfoil theory, using incidence in radians.
`thin_naca4` also returns the zero-lift angle; `thin_naca4_fourier` returns camber-slope Fourier coefficients.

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
assert!(writeln!(std::io::stdout(), "alpha_l0={alpha_l0} rad; cl={cl}; cm_le={cm_le}; cm_c4={cm_c4}; A1={a1}").is_ok());
Ok::<(), Error>(())
```

## Supply camber and incidence

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `m` | chord | Finite, [0, 0.5] | `InvalidInput` |
| `p` | chord | Finite, [0, 1); positive if `m > 0` | `InvalidInput` |
| `alpha` | rad | Finite | `InvalidInput` |
| `n` for Fourier coefficient | count | 1..=100000 | `InvalidInput` |

The output order is `[alpha_l0, cl, cm_le, cm_c4]`. Only `alpha_l0` has units (rad).
The moments refer to the leading edge and quarter chord. `cm_le = cm_c4 - cl / 4`.
Fourier orders start at 1 and describe the camber slope; they do not depend on incidence.

## Handle errors and model limits

Propagate errors with `?`, or match `Error::InvalidInput { name, reason }` and correct that input.
`NotFinite` reports a nonfinite computed result. Include a fallback when matching non-exhaustive `Error`.
Angles are radians, never degrees. Thickness is not an input to this mean-line model.
A symmetric section (`m = 0`) gives the flat-plate lift `2 * pi * alpha`.
Finite incidence is an API rule, not evidence that thin-airfoil assumptions hold at large incidence.
The model is incompressible and inviscid; it predicts neither stall nor viscous drag.
`f32` has less precision near cancellation and at large Fourier orders; choose `f64` when needed.
The fixtures cover `p` from 0.05 to 0.95 and Fourier orders up to 200, less than the admitted range.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error divided by `eps * scale`, f64 / f32.

| Function | f64 / f32 |
|---|---|
| `thin_naca4` | 4.482e1 / 1.700e2 |
| `thin_naca4_fourier` | 3.935e1 / 4.621e-1 |

These are fixture maxima, not a uniform accuracy bound or agreement with measured sections.
Route O uses 60-digit mpmath; route X checks the defining integrals with scipy.
Each fixture supplies its own error bound; Fourier coefficients have no route X rows in the report.

## Related

[Thin-airfoil spec](../../spec/thin_airfoil.yaml) records the Abbott and von Doenhoff and Anderson attributions and validation routes.
[Generate NACA coordinates](naca-airfoil-coordinates.md), [compute panel pressure](hess-smith-airfoil-pressure.md), or [compute finite-wing lift](wing-lift-and-induced-drag.md).
