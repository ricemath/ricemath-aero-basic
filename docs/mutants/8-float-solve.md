Mutants not caught before this row: 8; killed by this row: 1; listed as equivalent: 7.

The killed mutant is `*` to `+` at `src/joukowski.rs:174:26` (test
`tests/mutants_8_float_solve.rs`). The equivalent mutants are:

| Location | Mutation | Why it is equal |
|---|---|---|
| `src/float.rs:121:42` (`f64_to_f32`) | `\|` to `^` | `sign` can set only bit 31 and `f32_magnitude` never returns more than `0x7fff_ffff`, so the operands share no bit. |
| `src/float.rs:130:13` (`f32_magnitude`) | `\|` to `^` | `0x7f80_0000` sets only bits 23 to 30, and the other operand (0, or `fraction >> 29` with bit 22 set, `fraction` having 52 bits) is below `1 << 23`. |
| `src/float.rs:142:32` (`f32_magnitude`) | `\|` to `^` | `f64_to_f32` masks `fraction` to 52 bits, so it never shares a bit with `1 << 52`. |
| `src/float.rs:144:29` (`f32_magnitude`) | `<` to `<=` | The two forms differ only at `exponent == 897`, where `926 - exponent` is 29, the value of the other branch. |
| `src/float.rs:151:17` (`f32_magnitude`) | `<` to `<=` | The two forms differ only at `exponent == 897`, where `((exponent - 897) << 23) + rounded` is `rounded`. |
| `src/solve.rs:51:22` (`bisect`) | `<` to `<=` | The function has already returned when `fa == T::ZERO`, so `fa` is never zero at this comparison. |
| `src/solve.rs:51:38` (`bisect`) | `>` to `>=` | The function has already returned when `fb == T::ZERO`, so `fb` is never zero at this comparison. |
