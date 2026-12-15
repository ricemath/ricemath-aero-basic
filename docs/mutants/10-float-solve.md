7 mutants not caught before this row, 0 killed by this row, 7 listed as equivalent (5 in src/float.rs, 2 in src/solve.rs on one line).

| Location | Mutation | Why it is equal |
|---|---|---|
| src/float.rs line 121 (f64_to_f32) | `\|` to `^` in `sign \| magnitude` | `sign` only has bit 31 and `magnitude` is at most 0x7f80_0000, so the two share no bit and OR equals XOR. |
| src/float.rs line 130 (f32_magnitude) | `\|` to `^` after `0x7f80_0000` | The payload `(fraction >> 29) \| 0x0040_0000` has at most 23 bits, so it shares no bit with 0x7f80_0000. |
| src/float.rs line 142 (f32_magnitude) | `\|` to `^` in `fraction \| (1 << 52)` | `fraction` is masked to 52 bits, so bit 52 is never set in it. |
| src/float.rs line 144 (f32_magnitude) | `<` to `<=` in `exponent < 897` | At exponent 897 the subnormal shift `926 - 897` is 29, the same as the normal shift. |
| src/float.rs line 151 (f32_magnitude) | `<` to `<=` in `exponent < 897` | At exponent 897 the normal branch adds `(897 - 897) << 23` = 0 to `rounded`, which is the value of the other branch. |
| src/solve.rs line 51 (bisect) | `<` to `<=` and `>` to `>=` in the bracket test | `fa == 0` and `fb == 0` return before this line, so equality never reaches it. |
