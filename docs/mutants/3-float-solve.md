Previously uncaught: 9; killed by this row: 1; equivalent: 8.

The locations below refer to the unchanged production source.

| Location | Mutation | Code fact establishing equivalence |
| --- | --- | --- |
| `src/float.rs:107`, `f64_to_f32` | `sign \| magnitude` → `sign ^ magnitude` | `sign` contains only bit 31 and `f32_magnitude` returns at most 31 magnitude bits, so the operands have no common set bit. |
| `src/float.rs:116`, `f32_magnitude` | outer `\|` → `^` | The infinity encoding has bits 23–30 set and the payload expression occupies only bits 0–22, so OR and XOR agree. |
| `src/float.rs:128`, `f32_magnitude` | `fraction \| (1 << 52)` → `fraction ^ (1 << 52)` | The caller masks `fraction` to 52 bits, making bit 52 disjoint from the fraction. |
| `src/float.rs:130`, `f32_magnitude` | `exponent < 897` → `exponent <= 897` | At the only changed case, exponent 897, `926 - exponent` is 29, the same shift as the other branch. |
| `src/float.rs:137`, `f32_magnitude` | `exponent < 897` → `exponent <= 897` | At exponent 897 the other branch adds `(897 - 897) << 23`, which is zero, to the same rounded value. |
| `src/joukowski.rs:158`, `joukowski_lift` | upper bracket `3 * FRAC_PI_2` → `3 + FRAC_PI_2` | Both upper endpoints bracket the same leading-edge zero of `dx` for the checked offsets in `[0, 0.5]`, and the private bisection returns the nearest sign-change endpoint rather than a fixed-step approximation. |
| `src/solve.rs:51`, `bisect` | `fa < ZERO` → `fa <= ZERO` | Both signed zeros have already returned through `fa == ZERO`, while NaN makes both comparisons false. |
| `src/solve.rs:51`, `bisect` | `fb > ZERO` → `fb >= ZERO` | Both signed zeros have already returned through `fb == ZERO`, while NaN makes both comparisons false. |

The killed mutation is `src/float.rs:119`, `f32_magnitude`, payload
`fraction >> 29` → `fraction << 29`.
`tests/mutants_3_float_solve.rs::narrowing_preserves_nan_payload_bits` checks
IEEE encodings directly: a payload bit at binary64 fraction bit 29 must survive
at binary32 fraction bit 0, together with the quiet bit and the sign.
The right-shift implementation passes; the left-shift mutation fails with
`0x7fc00000` instead of `0x7fc00001`.
These encodings follow the binary formats and are not fixture values.

For the bracket mutation, temporary comparisons found identical returned bits
on a 101 by 101 grid in f64 and on 200,000 sampled offset pairs in both f32 and
f64; these checks support the bracket argument but are not an exhaustive proof
over all floating-point inputs.

Verification used cargo-mutants 27.1.0, offline, with two jobs to respect the
repository CPU limit. The initial complete scan tested 215 mutants: 9 missed,
193 caught and 13 unviable, with no timeouts. A second pass using `--iterate`
reused those 206 caught or unviable results and tested all nine previous
survivors with the new tests: 8 missed (the table above) and 1 caught (the NaN
payload shift), with no timeouts. The mutation tool exits 2 because equivalent
mutants remain; this is separate from the successful project gate.

Post-check verification: the reported Clippy report timeout did not recur.
The configured `nice -n 10 tools/gate.sh` completed with exit status 0 and
`GATE GREEN`; its workspace, all-targets Clippy check with warnings denied
finished in 0.54 seconds. The focused offline mutation regression test file
also passed both tests in 0.02 seconds. No code correction was needed.
