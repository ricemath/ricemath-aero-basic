# WebAssembly module and JavaScript wrapper

## Status

| Part | Content | Status |
|---|---|---|
| 1 | `wasm/`: plain C ABI module, call of the 18 functions, this ABI section | done |
| 2, 3, 4 | JavaScript wrapper (`BigInt` above 53 bits); gate step (types check, fixture replay); document and example | not yet |

## Module ABI

Build: `cargo build --release --target wasm32-unknown-unknown -p ricemath-aero-basic-wasm`. The
module has no import (`WebAssembly.Module.imports` is `[]`) and no wasm-bindgen. An address is a
`u32` offset in the exported `memory`. Exports (prefix `rm_aerobasic_wasm_`):

| Export | Result |
|---|---|
| `args(count: u32)` | address of an argument list of `count` f64 zeros (0 above 16777216) |
| `call(function: u32)`, `call_f32(function: u32)` | status; `call_f32` rounds each float argument to `f32` |
| `result_ptr()`, `result_len()`, `error_ptr()` | address and count of the f64 result list; address of the detail record |
| `function_count()`, `function_name(function: u32)` | 18; address of a zero-terminated name, 0 if unknown |
| `status_name(status: i32)`, `version()` | address of a zero-terminated status name or version |

Call order: `args(count)`, write `count` f64 values at the address, `call` or `call_f32`, read the
status, then the result list (empty on an error) or the detail record. Read the addresses again
after each call.

Record layout (`RmAerobasicErrorDetail` of [c-api.md](c-api.md)): `code` i32 at 0, `set` u32 at
4, `expected` u64 at 8, `found` u64 at 16, `index` u64 at 24, `expected_value` f64 at 32,
`found_value` f64 at 40, `field` 32 bytes at 48, `reason` 128 bytes at 80; 208 bytes.

Status codes: 0 ok; a core error gives the C library code (see c-api.md); 100 `bad_call`
(`RM_AEROBASIC_WASM_BAD_CALL`: wrong argument count, unknown function number, a count that is not
a whole number from 0 to 16777216, or a list above 16777216 values). `te` is 0 (open) or 1
(closed). An integer wider than 53 bits travels as its bit pattern in an f64 slot
(`f64::from_bits`); no function of part 1 has one. The module allocates `work` and `cp` itself.

| No. | Function | Arguments | Results |
|---|---|---|---|
| 0 | `solve_dense` | the matrix, `n` rows of `n + 1` values | the `n` solution values |
| 1 | `naca4_thickness` | `t, x, te` | half thickness |
| 2 | `naca4_camber` | `m, p, x` | `yc, slope` |
| 3 | `naca4_surface` | `m, p, t, x, te` | `xu, yu, xl, yl` |
| 4 | `naca4_thickness_max` | `t, te` | `x, value` |
| 5 | `joukowski_point` | `mux, muy, theta` | `x, y` |
| 6 | `joukowski_lift` | `mux, muy, alpha` | `cl, chord, gamma` |
| 7 | `joukowski_cp` | `mux, muy, alpha, theta` | `cp` |
| 8 | `lifting_line` | `aspect_ratio, taper, alpha_root, washout, a0, n` | the 3 lifting-line values |
| 9 | `elliptic_wing` | `aspect_ratio, a0, alpha` | `CL, CDi` |
| 10 | `naca5_constants` | `design_cl, p` | `m, k1` |
| 11 | `naca5_camber` | `design_cl, p, x` | `yc, slope` |
| 12 | `naca5_surface` | `design_cl, p, t, x, te` | `xu, yu, xl, yl` |
| 13 | `naca4_nodes` | `m, p, t, te, n` | `n + 1` nodes as x, y pairs |
| 14 | `hess_smith` | `alpha`, then the nodes as x, y pairs | the 3 values, then `cp` per panel |
| 15 | `thin_naca4` | `m, p, alpha` | the 4 thin-airfoil values |
| 16 | `thin_naca4_fourier` | `m, p, n` | coefficient `n` |
| 17 | `vlm` | `aspect_ratio, taper, sweep, alpha, n` | `CL, CDi` |
