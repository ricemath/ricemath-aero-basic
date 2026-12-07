Mutants not caught before this row: 9; killed by this row: 0; listed as equivalent: 8 (the ninth, `src/thin_airfoil.rs` line 137, is listed below as not equivalent and not killed).

# Mutants of `src/float.rs`, `src/solve.rs`, `src/joukowski.rs` and `src/thin_airfoil.rs`

Source of the list: cargo-mutants 27.1.0 at the base commit of this row. The tests of
`tests/mutants_5_float_solve.rs` hold the boundaries of these sites (sign bit on every class,
NaN, infinity, the normal and subnormal boundary of the `f32` narrowing, the Joukowski
leading-edge search on the corners of the valid offsets, a thin-airfoil break angle of exactly
1 rad); they pass with the real code and with every mutant below.

## Equivalent mutants

| Location | Mutation | Why no test can tell it from the real code |
|---|---|---|
| `src/float.rs:121` (`f64_to_f32`) | `sign \| magnitude` to `^` | `sign` has only bit 31 set and `f32_magnitude` never sets bit 31 (its largest value is the NaN `0x7fff_ffff`), so the bits do not overlap and OR equals XOR. |
| `src/float.rs:130` (`f32_magnitude`) | `0x7f80_0000 \| …` to `^` | The other operand is 0 or `(fraction >> 29) \| 0x0040_0000`, which is below `0x0080_0000` because `fraction < 2^52`, so it has no bit in common with `0x7f80_0000`. |
| `src/float.rs:142` (`f32_magnitude`) | `fraction \| (1 << 52)` to `^` | `fraction` is masked with `0x000f_ffff_ffff_ffff` (line 118), so bit 52 is clear and OR equals XOR. |
| `src/float.rs:144` (`f32_magnitude`) | `exponent < 897` to `<=` | At `exponent == 897` the subnormal shift `926 - 897` is 29, the same value as the normal shift. |
| `src/float.rs:151` (`f32_magnitude`) | `exponent < 897` to `<=` | At `exponent == 897` the normal branch adds `(897 - 897) << 23 == 0`, so both branches return `rounded`. |
| `src/solve.rs:51` (`bisect`) | `fa < T::ZERO` to `<=` | Line 45 has already returned when `fa == 0`, and `NaN <= 0` is false like `NaN < 0`, so the two comparisons agree on every value that reaches line 51. |
| `src/solve.rs:51` (`bisect`) | `fb > T::ZERO` to `>=` | Line 48 has already returned when `fb == 0`, and NaN compares false both ways, so the two comparisons agree on every value that reaches line 51. |
| `src/joukowski.rs:174` (`joukowski_lift`) | `3.0 * FRAC_PI_2` to `3.0 + FRAC_PI_2` | The leading-edge sign change of `dx` lies inside both brackets `[pi/2, 3 pi/2]` and `[pi/2, 3 + pi/2]` for the valid offsets, and bisection ends at the same pair of neighbouring floats in any bracket that holds the sign change (checked by hand mutation: identical result bits, `f64` and `f32`, on the 51 x 51 grid of `mux`, `muy` in steps of 0.01). |

## Not equivalent, not killed

| Location | Mutation | Why |
|---|---|---|
| `src/thin_airfoil.rs:137` (`integral_gap`) | `theta_break < T::ONE` to `<=` | Only inputs with a break angle of exactly 1 rad (for example `p` near `(1 - cos 1) / 2`) reach the other branch, and there the series and the direct form differ in the last bits only (a hand mutation changed `alpha_l0` and `cl` by up to 3 ulp in `f64` and 2 ulp in `f32`); the fixtures hold no reference at such a `p`, and pinning the bits of today's output would be a hand-typed fixture value. |

The real code is not shown wrong at this site: both branches compute the same quantity, and
which one is closer to the exact value at 1 rad was not measured (the direct form loses a few
bits to cancellation there; the series is truncated after 16 terms). A kill needs an oracle fixture row at a `p` whose break angle
is exactly 1 rad, made by the generators in `tools/oracle` (outside the file set of this row).
