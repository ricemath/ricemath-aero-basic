# Solve a dense linear system

Solve a dense linear system `A x = b` with Gaussian elimination and partial pivoting in a caller buffer; units come from your equations. Run the example body in a function returning `Result<(), ricemath_aero_basic::Error>`.

## Pack the augmented matrix and read the solution

```rust
use ricemath_aero_basic::{Error, solve_dense};
use std::io::Write;
// 2 x + y = 3, x + 3 y = 5. Each row ends with its right-hand side.
let mut a = [2.0_f64, 1.0, 3.0, 1.0, 3.0, 5.0];
solve_dense(&mut a, 2)?;
let (x, y) = (a[2], a[5]); // The last column now contains the solution.
assert!((x - 0.8).abs() < 1e-15 && (y - 1.4).abs() < 1e-15);
let output = (x, y);
assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
Ok::<(), Error>(())
```

## Supply inputs

| Input | Unit | Valid range / rule | Outside rule |
|---|---|---|---|
| `n` | count | At least 1 | `InvalidInput` for `n` |
| `a` | caller equation units | Exactly `n * (n + 1)` finite values, row-major augmented matrix | `InvalidInput` for `a` |

Each row stores its coefficients followed by its right-hand side. Do not put all right-hand sides in a separate block.
The function allocates nothing. Use `f32` or `f64`; the buffer type selects the arithmetic.

## Handle errors and pitfalls

Propagate errors with `?`; match `InvalidInput { name, reason }` to correct the dimension, buffer length or nonfinite entries. Include a fallback for non-exhaustive `Error`.
`Singular` means a zero pivot; a unique solution cannot be obtained by this elimination. `NotFinite` means a nonfinite solution value.
The buffer is overwritten. Save the original equations before the call if you need them for a residual check or another solve.
On success, read solution component `r` at `a[r * (n + 1) + n]`. Do not interpret the overwritten coefficients as the original matrix.
The example prints `(x, y)`, in the units of the unknowns in your equations.
Partial pivoting swaps rows when needed; it does not make an ill-conditioned system well-conditioned. `f32` rounds elimination and substitution more than `f64`.
For an aerodynamic calculation, use a solver that assembles the equations from your geometry instead of assembling this matrix yourself.

## Assess numerical agreement

[Validation report](../validation-report.json): worst route O error / (`eps * scale`), f64 / f32.
`solve_dense`: 2.499e1 / 9.397e1.
Route O uses 60-digit mpmath on the rounded input matrix; route S uses independent Gauss-Jordan elimination with full pivoting. Route X uses numpy.
The property tests check residuals and row swaps. These are fixture checks with per-row bounds, not uniform accuracy guarantees for arbitrary matrices.

## Related

[Dense-solve spec](../../spec/linalg.yaml) records the input contract and validation routes.
Use [Hess-Smith panels](hess-smith-airfoil-pressure.md) for airfoil pressure or [lifting line and vortex lattices](wing-lift-and-induced-drag.md) for wing coefficients.
Find other tasks in the [guide index](index.md).
