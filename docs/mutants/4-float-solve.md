Previously not caught: 8; killed by this row: 0; equivalent: 8.

Production source is unchanged. Each mutant below gives the same result as the real code for
every input the code can receive, so no test can fail on it. Locations are those of the head
of this row (the original run named lines 14 lower in `float.rs` and 16 lower in `joukowski.rs`).

| Location | Mutation | Code fact that makes the mutant equal |
|---|---|---|
| `src/float.rs:121`, `f64_to_f32` | `sign \| magnitude` to `sign ^ magnitude` | `sign` holds only bit 31 and `f32_magnitude` returns at most `0x7fff_ffff`, so the operands have no common set bit. |
| `src/float.rs:130`, `f32_magnitude` | `0x7f80_0000 \| payload` to `0x7f80_0000 ^ payload` | The payload is `0` or `(fraction >> 29) \| 0x0040_0000` with `fraction < 2^52`, so it uses only bits 0 to 22, disjoint from bits 23 to 30. |
| `src/float.rs:142`, `f32_magnitude` | `fraction \| (1 << 52)` to `fraction ^ (1 << 52)` | The caller masks `fraction` with `0x000f_ffff_ffff_ffff`, so bit 52 is never set in it. |
| `src/float.rs:144`, `f32_magnitude` | `exponent < 897` to `exponent <= 897` | The only new case is `exponent == 897`, where `926 - exponent` is 29, the same shift as the other branch. |
| `src/float.rs:151`, `f32_magnitude` | `exponent < 897` to `exponent <= 897` | At `exponent == 897` the other branch returns `((897 - 897) << 23) + rounded`, which equals `rounded`. |
| `src/joukowski.rs:174`, `joukowski_lift` | upper bound `3 * FRAC_PI_2` to `3 + FRAC_PI_2` | Both upper bounds (4.71 and 4.57) lie past the sign change of `dx` at the leading edge for offsets in `[0, 0.5]`, and `bisect` returns the float next to that sign change, not a value set by the bound. |
| `src/solve.rs:51`, `bisect` | `fa < ZERO` to `fa <= ZERO` | `fa == ZERO` (both signed zeros) returned on an earlier line, and a NaN `fa` makes both comparisons false. |
| `src/solve.rs:51`, `bisect` | `fb > ZERO` to `fb >= ZERO` | `fb == ZERO` (both signed zeros) returned on an earlier line, and a NaN `fb` makes both comparisons false. |

The Joukowski entry rests on the shape of `dx` rather than on one line of code. Row 3
(`docs/mutants/3-float-solve.md`) compared the returned bits of the real code and the mutant on
a 101 by 101 grid in `f64` and on 200,000 sampled offset pairs in `f32` and `f64`, and found
no difference; that is evidence, not a proof over all inputs.

`tests/mutants_4_float_solve.rs` adds boundary tests for the narrowing near the lines above:
the neighbours of each binary32 boundary (smallest subnormal, the tie to zero, largest
subnormal, the first normal binade at `f64` exponent 897, `f32::MAX` and the tie to infinity)
must narrow to the bits of the exact decimal value parsed as `f32`, for both signs. These tests
kill no listed mutant (the mutants are equal), but a hand change of the rounding test
`discarded > halfway` to `>=` makes them fail.

No mutant showed a fault in the real code.

Verification: cargo-mutants 27.1.0, offline, on the three files at the head of this row found
215 mutants: 8 missed (the table above), 194 caught, 13 unviable, no timeouts. The run was
interrupted once and finished with `--iterate`, which kept the 44 results already caught.
