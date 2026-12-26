# WebAssembly module and JavaScript wrapper

### `naca5_reflex_constants`

**In plain words:** Gives the three constants of a reflexed 5-digit mean line.

- **Call:** `m.f64.naca5ReflexConstants(221)`. Use `m.f32` for single precision.
- **Inputs:** designation is 221, 231, 241 or 251, with no units. All numeric inputs must be finite.
- **Result:** m, k1 and k2k1 have no units.
- **Errors:** `AeroBasicError` names an invalid input or a nonfinite result.
- **Method:** Published reflexed mean-line constants.
- **Example:**

  ```js
  console.log(JSON.stringify(m.f64.naca5ReflexConstants(221)));
  ```

  ```text
  {"m":0.13,"k1":51.99,"k2k1":0.0007638537713571533}
  ```

### `naca5_reflex_camber`

**In plain words:** Gives the height and slope of a reflexed mean line.

- **Call:** `m.f64.naca5ReflexCamber(221, 0.3, 0.5)`. Use `m.f32` for single precision.
- **Inputs:** designation as above; design_cl in (0,2], with no units; x in [0,1] in chord units. All numeric inputs must be finite.
- **Result:** yc is in chord units; slope has no units.
- **Errors:** `AeroBasicError` names an invalid input or a nonfinite result.
- **Method:** Piecewise cubic reflexed mean line.
- **Example:**

  ```js
  console.log(JSON.stringify(m.f64.naca5ReflexCamber(221, 0.3, 0.5)));
  ```

  ```text
  {"yc":0.007674516718223003,"slope":-0.02067716174413784}
  ```

### `naca5_reflex_surface`

**In plain words:** Gives upper and lower surface points of a reflexed section.

- **Call:** `m.f64.naca5ReflexSurface(221, 0.3, 0.12, 0.5, 0)`. Use `m.f32` for single precision.
- **Inputs:** designation and design_cl as above; t in (0,1] and x in [0,1] in chord units; te is 0 (open) or 1 (closed). All numeric inputs must be finite.
- **Result:** xu, yu, xl and yl are in chord units.
- **Errors:** `AeroBasicError` names an invalid input or a nonfinite result.
- **Method:** NACA 4-digit thickness normal to the reflexed mean line.
- **Example:**

  ```js
  console.log(JSON.stringify(m.f64.naca5ReflexSurface(221, 0.3, 0.12, 0.5, 0)));
  ```

  ```text
  {"xu":0.5010944202214361,"yu":0.06060345517596021,"xl":0.49890557977856387,"yl":-0.04525442173951421}
  ```

### `naca6_mean_line`

**In plain words:** Gives the height and slope of a 6-series mean line.

- **Call:** `m.f64.naca6MeanLine(0.5, 0.3, 0.5)`. Use `m.f32` for single precision.
- **Inputs:** a in [0,1] and design_cl in (0,2], with no units; x in (0,1] in chord units. All numeric inputs must be finite.
- **Result:** yc is in chord units; slope has no units.
- **Errors:** `AeroBasicError` names an invalid input or a nonfinite result.
- **Method:** NACA 6-series logarithmic mean-line equations.
- **Example:**

  ```js
  console.log(JSON.stringify(m.f64.naca6MeanLine(0.5, 0.3, 0.5)));
  ```

  ```text
  {"yc":0.022063560015265164,"slope":-0.015915494309189534}
  ```

### `naca6_mean_line_g_h`

**In plain words:** Gives the two constants of a 6-series mean line.

- **Call:** `m.f64.naca6MeanLineGH(0.5)`. Use `m.f32` for single precision.
- **Inputs:** a in [0,1), with no units. All numeric inputs must be finite.
- **Result:** g and h have no units.
- **Errors:** `AeroBasicError` names an invalid input or a nonfinite result.
- **Method:** NACA 6-series defining equations for g and h.
- **Example:**

  ```js
  console.log(JSON.stringify(m.f64.naca6MeanLineGH(0.5)));
  ```

  ```text
  {"g":-0.20171320486001365,"h":-0.5}
  ```

### `naca6_thickness`

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

- **Call:** `m.f64.naca6Thickness(64, 0.12, 0.4)`. Use `m.f32` for single precision.
- **Inputs:** family is the number 63, 64, 65 or 66; t in [0.06, 0.21], the full thickness over chord, with no unit; x in [0,1] in chord units. All numeric inputs must be finite.
- **Result:** y is in chord units; slope has no unit. At x = 0 the slope is Infinity.
- **Errors:** `AeroBasicError` names an invalid input (`family`, `t`, `a`, `design_cl` or `x`) or a nonfinite result.
- **Method:** Conformal map of the family, see docs/pages/functions.md.
- **Example:**

  ```js
  console.log(JSON.stringify(m.f64.naca6Thickness(64, 0.12, 0.4)));
  ```

  ```text
  {"y":0.05981709819519492,"slope":-0.016580628245844522}
  ```

### `naca6_thickness_max`

**In plain words:** Gives the chord place of the largest thickness of a 6-series family, found at t = 0.12.

- **Call:** `m.f64.naca6ThicknessMax(64)`. Use `m.f32` for single precision.
- **Inputs:** family is the number 63, 64, 65 or 66. All numeric inputs must be finite.
- **Result:** One number in chord units.
- **Errors:** `AeroBasicError` names an invalid input (`family`, `t`, `a`, `design_cl` or `x`) or a nonfinite result.
- **Method:** Conformal map of the family, see docs/pages/functions.md.
- **Example:**

  ```js
  console.log(m.f64.naca6ThicknessMax(64));
  ```

  ```text
  0.3769972956901573
  ```

### `naca6_leading_edge_radius`

**In plain words:** Gives the leading edge radius of a 6-series section.

- **Call:** `m.f64.naca6LeadingEdgeRadius(63, 0.09)`. Use `m.f32` for single precision.
- **Inputs:** family is the number 63, 64, 65 or 66; t in [0.06, 0.21], with no unit. All numeric inputs must be finite.
- **Result:** One number in chord units.
- **Errors:** `AeroBasicError` names an invalid input (`family`, `t`, `a`, `design_cl` or `x`) or a nonfinite result.
- **Method:** Conformal map of the family, see docs/pages/functions.md.
- **Example:**

  ```js
  console.log(m.f64.naca6LeadingEdgeRadius(63, 0.09));
  ```

  ```text
  0.00599461595306455
  ```

### `naca6_surface`

**In plain words:** Gives the upper and lower surface points of a 6-series section with the mean line of naca6_mean_line.

- **Call:** `m.f64.naca6Surface(64, 0.12, 1, 0.4, 0.3)`. Use `m.f32` for single precision.
- **Inputs:** family is the number 63, 64, 65 or 66; t in [0.06, 0.21]; a in [0,1]; design_cl in (0,2]; x in (0,1] in chord units. All numeric inputs must be finite.
- **Result:** xu, yu, xl and yl are in chord units.
- **Errors:** `AeroBasicError` names an invalid input (`family`, `t`, `a`, `design_cl` or `x`) or a nonfinite result.
- **Method:** Thickness at a right angle to the mean line, see docs/pages/functions.md.
- **Example:**

  ```js
  console.log(JSON.stringify(m.f64.naca6Surface(64, 0.12, 1, 0.4, 0.3)));
  ```

  ```text
  {"xu":0.29842444768529086,"yu":0.07786240209355098,"xl":0.3015755523147091,"yl":-0.03897357280138421}
  ```

## Status

| Part | Content | Status |
|---|---|---|
| 1 | `wasm/`: plain C ABI module, call of the 18 functions, this ABI section | done |
| 2 | `wasm/js/`: JavaScript wrapper, hand-written declarations, `package.json`; the section [JavaScript wrapper](#javascript-wrapper) | done |
| 3 | gate step: types check, fixture replay with the bits of the native build | done |
| 4 | the sections Build, Use from Node, Rules and Example; `wasm/js/example.mjs` and its gate step | done |

## Install from npm

Use Node 22 or later. The package is an ES module only. Run this command:

```sh
npm install @ricemath/aero-basic
```

The [npm page](https://www.npmjs.com/package/@ricemath/aero-basic) shows how to use the package.
To build the module from source, use the section [Build](#build).

## Build

1. Owner step, once per machine: `rustup target add wasm32-unknown-unknown`.
2. `cargo build --release --target wasm32-unknown-unknown -p ricemath-aero-basic-wasm`.
3. The module is `target/wasm32-unknown-unknown/release/ricemath_aero_basic_wasm.wasm`. Copy it
   next to `wasm/js/aero-basic.js` or give its path to your program.

## Use from Node

Node 22 or later. Read the module file, give its bytes to `load` of `wasm/js/aero-basic.js`, then
call the members of `f64` (double) or `f32` (each float argument rounded to `f32`). A failed call
throws an `AeroBasicError` with `status`, `code`, `input` and `reason`. The section
[JavaScript wrapper](#javascript-wrapper) lists the members, and [Example](#example) is a complete
program. Run it with `node wasm/js/example.mjs <path of the module>`.

## Rules

- One instance per thread: an instance keeps its argument list, result list and detail record in its
  own memory, and a call overwrites them. In a worker, call `load` again.
- The module imports nothing (`WebAssembly.Module.imports` is `[]`); the wrapper imports only
  `node:fs/promises` and `node:url`, in Node, when `load()` has no argument.
- `f32` rounds each float argument to `f32` before the call; the results are `f32` values in an f64.
- An argument list holds at most 16777216 values; above it, or with a wrong count, the call gives
  status 100 `bad_call`.
- A panic in the module is a `WebAssembly.RuntimeError` (a trap), not an `AeroBasicError`; after it,
  make a new instance with `load`.
- The npm package `@ricemath/aero-basic` holds the module as `aero-basic.wasm`; `wasm/build-npm.sh`
  builds it into `wasm/js/`, and `.github/workflows/npm.yml` publishes it on a tag `npm-v*`.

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

## JavaScript wrapper

`wasm/js/aero-basic.js` is an ES module for Node 22 and browsers (JSDoc types; `load()` with no
argument reads the packaged `aero-basic.wasm`: Node `node:fs/promises`, browser `fetch`); `wasm/js/aero-basic.d.ts` holds its hand-written declarations and `wasm/js/package.json`
names it `@ricemath/aero-basic` (public, no dependencies). The wrapper computes nothing: every
number comes from the module.

| Export | Content |
|---|---|
| `STATUS` | frozen status codes: `OK` 0 to `UNKNOWN_ERROR` 7 (the C kinds) and `BAD_CALL: 100` |
| `AeroBasicError` | `extends Error`; `status` (the C code, or 100), `code` (status name, for example `invalid_input`), `input` (the `field` of the detail record), `reason` |
| `load(source)` | `source`: an `ArrayBuffer`, a typed array or a `WebAssembly.Module`, or no argument for the packaged `aero-basic.wasm`; gives a frozen object with exactly `version`, `exports`, `functionNames`, `f64`, `f32` |

`f64` and `f32` have `call(name, args)` and one member per function. `call` finds the function
number by its name in `functionNames`, flattens `args` (numbers and lists of them), writes them to
the argument list, calls the module and gives the frozen result list. It makes new memory views
after each export call (the memory can grow). An unknown name throws status 100 with no call. A
member checks its argument count, then calls `call` and shapes the result (frozen objects; field
names of the Rust documentation):

| Member | Function | Arguments | Result |
|---|---|---|---|
| `solveDense` | `solve_dense` | `a` | list |
| `naca4Thickness` | `naca4_thickness` | `t, x, te` | number |
| `naca4Camber`, `naca5Camber` | `naca4_camber`, `naca5_camber` | `m, p, x`; `design_cl, p, x` | `{yc, slope}` |
| `naca4Surface`, `naca5Surface` | `naca4_surface`, `naca5_surface` | `m, p, t, x, te`; `design_cl, p, t, x, te` | `{xu, yu, xl, yl}` |
| `naca4ThicknessMax` | `naca4_thickness_max` | `t, te` | `{x, value}` |
| `joukowskiPoint` | `joukowski_point` | `mux, muy, theta` | `{x, y}` |
| `joukowskiLift` | `joukowski_lift` | `mux, muy, alpha` | `{cl, chord, gamma}` |
| `joukowskiCp` | `joukowski_cp` | `mux, muy, alpha, theta` | number |
| `liftingLine` | `lifting_line` | `aspect_ratio, taper, alpha_root, washout, a0, n` | `{CL, CDi, e}` |
| `ellipticWing` | `elliptic_wing` | `aspect_ratio, a0, alpha` | `{CL, CDi}` |
| `naca5Constants` | `naca5_constants` | `design_cl, p` | `{m, k1}` |
| `naca4Nodes` | `naca4_nodes` | `m, p, t, te, n` | list of `n + 1` `[x, y]` pairs |
| `hessSmith` | `hess_smith` | `alpha, nodes` (pairs or a flat list) | `{cl_circulation, cl_pressure, cm_origin, cp}` |
| `thinNaca4` | `thin_naca4` | `m, p, alpha` | `{alpha_l0, cl, cm_le, cm_c4}` |
| `thinNaca4Fourier` | `thin_naca4_fourier` | `m, p, n` | number |
| `vlm` | `vlm` | `aspect_ratio, taper, sweep, alpha, n` | `{CL, CDi}` |

The interface `Functions` of the declarations lists exactly these members and `call`.

```js
import { readFile } from 'node:fs/promises';
import { load, AeroBasicError } from './wasm/js/aero-basic.js';

const m = await load(await readFile('target/wasm32-unknown-unknown/release/ricemath_aero_basic_wasm.wasm'));
console.log(m.f64.naca4Camber(0.02, 0.4, 0.3)); // { yc, slope }
try {
  m.f64.naca4Thickness(-0.1, 0.3, 0);
} catch (e) {
  if (e instanceof AeroBasicError) console.log(e.status, e.code, e.input, e.reason);
}
```

## Measured inputs in JavaScript

The measured form of a member takes `{ value, stdDev }` records and plain numbers in the order of the plain arguments. The wrapper checks for a record only after the plain path finds a nonnumeric argument, so plain calls keep their signatures, errors, result bits and speed. The module exports `rm_aerobasic_wasm_measured` and `rm_aerobasic_wasm_measured_f32` (the argument list holds the lead exact values, the values, the deviations and the tail exact values), `rm_aerobasic_wasm_measured_info` and `rm_aerobasic_wasm_note_text`. They call the `_propagate` functions of the C library with independent inputs. The result list holds, for each output, the value, the deviation, the encoded note and the gradient. The member gives `{ value, stdDev, gradient }` for each output, with `warnings` (`near_limit`, also written with `console.warn`) and `unavailable` (the reason for an output with no deviation). Status 8 (`bad_std_dev`), 9 (`bad_correlation`) and 10 (`unavailable`) are the new kinds. Tests: `wasm/tests/measured.mjs`.

The measured form also exists for `machFromImpactPressure`, `casFromMach`, `tasFromCas` and `totalTemperature`. Each gives one `{ value, stdDev, gradient }` result. At Mach 0, `machFromImpactPressure` throws `unavailable`, because the slope is not finite.

## Tests and proof of equal bits

The gate step "WebAssembly: module builds; types check and fixture replay under Node, same bits as
the native build" needs `node` and the Rust target `wasm32-unknown-unknown`; when one is missing, the
step fails and names it (gate tools are required). The step:

1. builds the module (`--release --target wasm32-unknown-unknown`) and copies it to `target/wasm/`;
2. runs `node wasm/tests/check-types.mjs <module>`: the value exports of `aero-basic.js` (no
   `export {`, no `export default`) equal the keys of the imported module, each has a declaration in
   `aero-basic.d.ts` and each declaration an export; the members of the interface `Functions` equal
   `Object.keys(m.f64)`; `package.json` is public (no `private`) and has no dependencies. It prints `types check:`;
3. runs the native example `wasm/examples/fixture_results.rs`. It reads `tests/fixtures/cases.tsv` and
   `cases_f32.tsv` (by `include_str!`), calls `call` for each row (the trailing edge of the method
   column as 0 open or 1 closed, then its count, after the row arguments) and writes one line per row:
   `R`, the type, the function number, the case, the arguments and the results as the 16 hex digits of
   `f64::to_bits` (comma separated, `-` for none), the status and the detail field (`-` for none). The
   last line is `END <count>`. A row without an error must give `Ok`, a row with an error the C kind
   and field of its column; anything else, and a bad call, stops it with exit 1. Output:
   `target/wasm/fixture_results.tsv`;
4. runs `node wasm/tests/replay.mjs <module> target/wasm/fixture_results.tsv`: the module has no
   import; each `R` line is called through `call` in its type and the status, the detail field and
   the bits of each result (NaN by bits) must equal the native line. It fails on any difference (at
   most 20 printed), when the count differs from `END` or when a function number has no line in a
   type, and when the members `thinNaca4`, `naca4Nodes` (f32) and `hessSmith` differ from `call`. It
   prints `wasm replay: <n> fixture rows with equal bits` (2896 rows: 1448 per type).

## Example

[`wasm/js/example.mjs`](../wasm/js/example.mjs) makes typical calls of different modules and one
failed call. A step of `tools/gate.sh` runs it with the module of the gate build and compares its
output with the block below, so this block stays current.

<!-- expected output of wasm/js/example.mjs -->
```text
version 0.1.2
naca4Thickness t=0.12 x=0.3: 0.06001726639397028
naca5Camber cl=0.3 p=0.15 x=0.25: 0.01656872137395988 -0.02209162849861317
joukowskiLift mu=(0.1,0.1) alpha=0.05: 0.9648586919904191 4.033604192910891 1.9459290327895362
liftingLine AR=8 taper=0.5 n=4: 0.24954377346831438 0.0025142066717584476 0.9854909530368217
thinNaca4 f32 m=0.02 p=0.4 alpha=0.05: -0.036254677921533585 0.5419541597366333 -0.18860803544521332 -0.05311950668692589
failed call naca4Thickness t=0: status 257 code invalid_input input "t" reason "must be finite and greater than 0"
```

## Expanded wing calls

### `lifting_line_general`

**In plain words:** Finds lift, induced drag and roll for a straight wing with a different angle at each span station.

**Call:** `m.f64.liftingLineGeneral(8, 0.4, 6, [0.06, 0.1, 0.12])`. Use `m.f32` for single precision.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| ar, taper, a0 | number | none, none, per radian | aspect ratio, tip/root chord ratio, section slope | ar and a0 > 0; taper in [0,10] |
| alpha | number[] | radians | full-span station angles | 1..500 finite values |
| work | number[] | none | overwritten scratch space | at least n*(n+1) values; tail preserved |

**Result:** A frozen record with CL, CDi and Cl (roll). Values have no units.

**Errors:** `AeroBasicError` names invalid inputs; singular systems and nonfinite arithmetic are reported.

**Example:**

  ```js
  const r = m.f64.liftingLineGeneral(8, 0.4, 6, [0.06, 0.1, 0.12]);
  console.log([r.CL, r.CDi, r.Cl].map(x => x.toFixed(6)).join(" "));
  ```

  ```text
  0.466521 0.009426 0.020240
  ```

**Method:** Full-span Fourier collocation with every integer sine order.

### `vlm_general`

**In plain words:** Finds lift, induced drag and pitch for a wing with several chord rows, camber slopes and dihedral.

**Call:** `m.f64.vlmGeneral(6, 1, 0, 0.1, 10, 1)`. Use `m.f32` for single precision.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| ar, taper, sweep, alpha | number | none, none, radians, radians | wing geometry and incidence | ar>0; taper in [0,10]; absolute sweep<=1.4; finite alpha |
| strips, rows | int | none | span strips and chord rows | even strips in 2..100; rows in 1..8; product<=200 |
| options | VlmOptions[T] | radians and half-span units | spacing, dihedral, slopes, moment reference | see options below |
| work | number[] | none | overwritten scratch space | at least N*(N+1); tail preserved |

**Result:** A frozen record with CL, CDi and CM (pitch). Values have no units.

**Errors:** `AeroBasicError` names invalid inputs; singular systems and nonfinite arithmetic are reported.

**Example:**

  ```js
  const r = m.f64.vlmGeneral(6, 1, 0, 0.1, 10, 1);
  console.log([r.CL, r.CDi, r.CM].map(x => x.toFixed(6)).join(" "));
  ```

  ```text
  0.443139 0.009611 -0.110231
  ```

**Method:** Three-dimensional horseshoe influences, a dense solve and Trefftz-plane induced drag.

`liftingLineGeneral` uses station theta=pi*(j+1)/(n+1), y/b=-cos(theta)/2; alpha is relative to section zero lift. Positive Cl means more lift at positive y. `vlmGeneral` accepts optional arguments after its six plain arguments: spacing (0 equal, 1 cosine), dihedral in [-1.2,1.2] radians, xref, zref (finite half-span units), and empty or N camber slopes in [-1,1], ordered by strip then chord row. Defaults are all zero and no slopes. Workspace is allocated inside WebAssembly.

Not in this language: lifting_line_nonlinear

`lifting_line_nonlinear` needs a caller section callback. The current WebAssembly module has no imports or callback channel, so it cannot offer this function. Use native Go, Ada or Rust for a caller curve.


The packed `call` ABI appends function 28 `lifting_line_general` with arguments `[AR,taper,a0,...alpha]`, and function 29 `vlm_general` with `[AR,taper,sweep,alpha,strips,rows,spacing,dihedral,xref,zref,...slopes]`. Counts and spacing remain f64 numbers even for f32 calls. The earlier function numbers and results are unchanged.

The WebAssembly module has the six standard atmosphere functions as function numbers 35 to 40: `standard_atmosphere` (result `T`, `P`, `rho`, `a`), `geopotential_altitude`, `geometric_altitude`, `pressure_altitude`, `density_altitude` and `prandtl_glauert`. They have no measured form.

The module has the 34 airspeed and viscosity functions as function numbers 41 to 74, in the order of the C export lines from `impact_pressure_gamma` to `reynolds_per_length`. Each has one result and no measured form. The JavaScript page `wasm/js/README.md` has a section with a checked example for each.

The module has the four 6-series thickness functions as function numbers 75 to 78: `naca6_thickness`, `naca6_thickness_max`, `naca6_leading_edge_radius` and `naca6_surface`. The family is the number 63, 64, 65 or 66. They have no measured form.
