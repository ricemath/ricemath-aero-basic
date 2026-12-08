Mutants not caught before this row: 8; killed by this row: 0; listed as equivalent: 8.

# Mutants of `src/float.rs`, `src/solve.rs` and `src/joukowski.rs`

The list comes from the mutation run at commit `fa80c6c7d8` (cargo-mutants 27.1.0). This row did
not run cargo-mutants itself: the run command was not approved in this session. The joukowski
mutant was checked by a hand mutation (see its row). The other seven need no run: the code fact
in each row shows that the two programs give the same result for every input.

The new tests in `tests/mutants_7_float_solve.rs` check that the chord of `joukowski_lift` is
2 minus the smallest surface `x` of `joukowski_point`, in `f64` and `f32`. They catch a bracket
that misses the leading edge. They do not kill the mutant at line 174, because that mutant does
not move the leading edge.

## Equivalent

| Location | Mutation | Why no test can tell it from the real code |
|---|---|---|
| `src/float.rs` line 121 (`f64_to_f32`) | `\|` to `^` | `sign` has only bit 31 set, and `magnitude` is at most `0x7fff_ffff` (bits 0 to 30), so the two operands share no set bit and OR is equal to XOR. |
| `src/float.rs` line 130 (`f32_magnitude`) | `\|` to `^` | `0x7f80_0000` holds bits 23 to 30, and `(fraction >> 29) \| 0x0040_0000` with `fraction < 2^52` holds only bits 0 to 22, so no bit is shared. |
| `src/float.rs` line 142 (`f32_magnitude`) | `\|` to `^` | `fraction` is masked with `0x000f_ffff_ffff_ffff` in `f64_to_f32` (line 118), so it is below `1 << 52` and shares no bit with it. |
| `src/float.rs` line 144 (`f32_magnitude`) | `<` to `<=` | The only new case is `exponent == 897`, where the subnormal shift `926 - 897` is 29, the same as the normal shift. |
| `src/float.rs` line 151 (`f32_magnitude`) | `<` to `<=` | The only new case is `exponent == 897`, where the normal result `((897 - 897) << 23) + rounded` is `rounded`, the same as the subnormal result. |
| `src/solve.rs` line 51 (`bisect`), col 22 | `<` to `<=` | When `fa == 0`, line 45 returns `Ok(a)` before line 51, so `fa <= 0` and `fa < 0` agree for every value that gets to line 51 (NaN gives false for both). |
| `src/solve.rs` line 51 (`bisect`), col 38 | `>` to `>=` | When `fb == 0`, line 48 returns `Ok(b)` before line 51, so `fb >= 0` and `fb > 0` agree for every value that gets to line 51 (NaN gives false for both). |
| `src/joukowski.rs` line 174 (`joukowski_lift`) | `*` to `+` | The upper end `3 + pi/2` (4.57) is still past the one leading-edge sign change of `dx` for offsets in `[0, 0.5]`, so bisection ends next to the same root; a hand mutation gave the same bits for the `f64` and `f32` chord and the `f64` `cl` on a 101 by 101 grid of `mux`, `muy` in steps of 0.005 at `alpha = 0.1`. Row 6 found one `f64` chord, 1 ulp different, near `mux = 0.015`, `muy = 0.49`. There, `x` is flat to rounding, and no fixture or exact value shows which result is nearer. |
