Mutants not caught before this row: 9; killed by this row: 1; listed as equivalent: 8 (one of them, `src/joukowski.rs` line 174, is equal only within one unit in the last place; see its row).

# Mutants of `src/float.rs`, `src/solve.rs`, `src/joukowski.rs` and `src/thin_airfoil.rs`

## Killed

| Location | Mutation | Test |
|---|---|---|
| `src/thin_airfoil.rs` line 137 (`integral_gap`) | `<` to `<=` | `thin_airfoil::tests::gap_uses_the_direct_form_at_a_break_angle_of_exactly_one`: at a break angle of exactly 1 the gap is `I_0 - I_1` to the bit, and the series value has other bits. |

## Equivalent

| Location | Mutation | Why no test can tell it from the real code |
|---|---|---|
| `src/float.rs` line 121 (`f64_to_f32`) | `\|` to `^` | `sign` has only bit 31 set and `magnitude` is at most `0x7fff_ffff` (bits 0 to 30), so the two operands share no set bit and OR equals XOR. |
| `src/float.rs` line 130 (`f32_magnitude`) | `\|` to `^` | `0x7f80_0000` holds bits 23 to 30 and the other operand is `(fraction >> 29) \| 0x0040_0000` with `fraction < 2^52`, so it holds only bits 0 to 22; no bit is shared. |
| `src/float.rs` line 142 (`f32_magnitude`) | `\|` to `^` | `fraction` is masked with `0x000f_ffff_ffff_ffff` in `f64_to_f32`, so it is below `1 << 52` and shares no bit with it. |
| `src/float.rs` line 144 (`f32_magnitude`) | `<` to `<=` | The only new case is `exponent == 897`, where the subnormal shift `926 - 897` is 29, the same as the normal shift. |
| `src/float.rs` line 151 (`f32_magnitude`) | `<` to `<=` | The only new case is `exponent == 897`, where the normal result `((897 - 897) << 23) + rounded` is `rounded`, the same as the subnormal result. |
| `src/solve.rs` line 51 (`bisect`) | `<` to `<=` (col 22) | `fa == 0` returns `Ok(a)` on line 45 before line 51, so `fa <= 0` and `fa < 0` agree for every value that reaches it (NaN gives false for both). |
| `src/solve.rs` line 51 (`bisect`) | `>` to `>=` (col 38) | `fb == 0` returns `Ok(b)` on line 48 before line 51, so `fb >= 0` and `fb > 0` agree for every value that reaches it (NaN gives false for both). |
| `src/joukowski.rs` line 174 (`joukowski_lift`) | `*` to `+` | The upper end `3 + pi/2` (4.57) is still past the one leading-edge sign change of `dx` (below `pi + 0.47` for offsets in `[0, 0.5]`), so bisection ends next to the same root; a scan of a 101 by 101 grid of `mux` and `muy` in `[0, 0.5]` found one different result, an `f64` chord at `mux = 0.015`, `muy = 0.49` that is 1 ulp smaller, where `x` is flat to rounding over many neighbouring angles and no fixture or exact value tells which of the two is nearer. |
