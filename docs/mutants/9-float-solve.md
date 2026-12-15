Mutants not caught before this row: 7; killed by this row: 0; listed as equivalent: 7.

| Location | Mutation | Why it is equal |
|---|---|---|
| src/float.rs line 121 (f64_to_f32), col 42 | `\|` to `^` | `sign` has only bit 31 and `magnitude` is at most 0x7f80_0000, so the two share no bit and OR equals XOR. |
| src/float.rs line 130 (f32_magnitude), col 13 | `\|` to `^` | 0x7f80_0000 and the payload (below 2^23) share no bit, so OR equals XOR. |
| src/float.rs line 142 (f32_magnitude), col 32 | `\|` to `^` | `fraction` has 52 bits and `1 << 52` is bit 52, so they share no bit and OR equals XOR. |
| src/float.rs line 144 (f32_magnitude), col 29 | `<` to `<=` | At exponent 897 the subnormal shift `926 - exponent` is 29, the same as the normal shift. |
| src/float.rs line 151 (f32_magnitude), col 17 | `<` to `<=` | At exponent 897 the normal result is `(0 << 23) + rounded`, which equals `rounded`. |
| src/solve.rs line 51 (bisect), col 22 | `<` to `<=` | `fa == 0` returns earlier, so `fa <= 0` and `fa < 0` differ only for `fa == 0`, which cannot reach this line. |
| src/solve.rs line 51 (bisect), col 38 | `>` to `>=` | `fb == 0` returns earlier, so `fb >= 0` and `fb > 0` differ only for `fb == 0`, which cannot reach this line. |
