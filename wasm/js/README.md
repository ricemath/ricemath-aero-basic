# @ricemath/aero-basic

This package calculates airfoil coordinates, lift, pressure and induced drag.
It uses NACA geometry, thin-airfoil theory, Joukowski flow, Hess-Smith panels, lifting-line theory and a vortex lattice.
The methods assume incompressible, inviscid flow.
The package wraps the WebAssembly module of the Rust crate `ricemath-aero-basic`.
The JavaScript wrapper computes nothing: every number comes from the packaged `.wasm` file, `aero-basic.wasm`.
The package has no dependency.

## Install

```sh
npm install @ricemath/aero-basic
```

Use Node 22 or later, or a browser.
The package is an ES module only.
Use `import`, not `require`.

## Example (Node)

Save this program as `example.mjs`.
Run `node example.mjs`.
Each `// Output:` comment shows one printed line.

```js
import { load, AeroBasicError } from '@ricemath/aero-basic';

const m = await load(); // no argument: loads the packaged aero-basic.wasm

// Half thickness of a 12 percent section at x = 0.3, open trailing edge (0).
console.log(m.f64.naca4Thickness(0.12, 0.3, 0));
// Output: 0.06001726639397028

// Joukowski airfoil: offsets 0.1 and 0.1, incidence 0.05 rad.
const { cl, chord } = m.f64.joukowskiLift(0.1, 0.1, 0.05);
console.log(cl, chord);
// Output: 0.9648586919904191 4.033604192910891

try {
  m.f64.naca4Thickness(0, 0.3, 0);
} catch (e) {
  if (!(e instanceof AeroBasicError)) throw e;
  console.log(e.code, e.input, e.reason);
  // Output: invalid_input t must be finite and greater than 0
}
```

## Example (browser)

With no argument, `load()` finds `aero-basic.wasm` next to `aero-basic.js`.
It makes the address with `new URL('aero-basic.wasm', import.meta.url)`.
In a browser, it reads the file with `fetch`.
Serve the two files from the same folder.

```js
import { load } from '@ricemath/aero-basic';

const m = await load();
console.log(m.version);
```

A bundler can move the `.wasm` file.
Then give `load` the bytes of the file.
Replace the address with the address that your server uses.

```js
import { load } from '@ricemath/aero-basic';

const response = await fetch('/assets/aero-basic.wasm');
const m = await load(await response.arrayBuffer());
```

You can also give `load` a `WebAssembly.Module`.

```js
import { load } from '@ricemath/aero-basic';

const module = await WebAssembly.compileStreaming(fetch('/assets/aero-basic.wasm'));
const m = await load(module);
```

`compileStreaming` needs the server to send the content type `application/wasm`.

## Functions

The package exports `load`, `STATUS` and `AeroBasicError`.
`load(source)` gives an object with `version`, `exports`, `functionNames`, `f64` and `f32`.
The members of `f64` and `f32` are in the table.

| Export or member | Content |
|---|---|
| `load(source?)` | Loads the module. |
| `STATUS` | The status codes. |
| `AeroBasicError` | The error of a failed call. |
| `call(name, args)` | Calls a function by its name in `functionNames` and gives a list. |
| `solveDense(a)` | Solves a dense linear system: `n` rows of `n + 1` values. |
| `naca4Thickness(t, x, te)` | NACA 4-digit half thickness. |
| `naca4Camber(m, p, x)` | NACA 4-digit mean line: `{yc, slope}`. |
| `naca4Surface(m, p, t, x, te)` | NACA 4-digit surface points: `{xu, yu, xl, yl}`. |
| `naca4ThicknessMax(t, te)` | Position and value of the maximum half thickness: `{x, value}`. |
| `naca4Nodes(m, p, t, te, n)` | `n + 1` cosine-spaced nodes as `[x, y]` pairs. |
| `naca5Constants(design_cl, p)` | NACA 5-digit mean-line constants: `{m, k1}`. |
| `naca5Camber(design_cl, p, x)` | NACA 5-digit mean line: `{yc, slope}`. |
| `naca5Surface(design_cl, p, t, x, te)` | NACA 5-digit surface points: `{xu, yu, xl, yl}`. |
| `thinNaca4(m, p, alpha)` | Thin-airfoil theory: `{alpha_l0, cl, cm_le, cm_c4}`. |
| `thinNaca4Fourier(m, p, n)` | Camber-slope Fourier coefficient `n`. |
| `joukowskiPoint(mux, muy, theta)` | Joukowski surface point: `{x, y}`. |
| `joukowskiLift(mux, muy, alpha)` | Joukowski lift: `{cl, chord, gamma}`. |
| `joukowskiCp(mux, muy, alpha, theta)` | Joukowski surface pressure coefficient. |
| `hessSmith(alpha, nodes)` | Hess-Smith panels: `{cl_circulation, cl_pressure, cm_origin, cp}`. |
| `liftingLine(aspect_ratio, taper, alpha_root, washout, a0, n)` | Lifting-line wing: `{CL, CDi, e}`. |
| `ellipticWing(aspect_ratio, a0, alpha)` | Elliptic wing: `{CL, CDi}`. |
| `vlm(aspect_ratio, taper, sweep, alpha, n)` | Vortex-lattice wing: `{CL, CDi}`. |

The argument `te` is 0 (open trailing edge) or 1 (closed).

## Errors

A failed call throws an `AeroBasicError`, which extends `Error`.
It has these properties:

- `status`: the status number of the call.
- `code`: the name of the status.
- `input`: the name of the wrong argument.
- `reason`: the reason in words.

For an error of the library, the low byte of `status` is the kind: use `status & 255`.
Compare the kind with `STATUS`.
For example, `status` 257 has the kind `STATUS.INVALID_INPUT`.

| `STATUS` member | Kind | `code` |
|---|---|---|
| `OK` | 0 | `ok` |
| `INVALID_INPUT` | 1 | `invalid_input` |
| `NOT_FINITE` | 2 | `not_finite` |
| `NOT_CONVERGED` | 3 | `not_converged` |
| `SINGULAR` | 4 | `singular` |
| `NULL_POINTER` | 5 | `null_pointer` |
| `PANIC` | 6 | `panic` |
| `UNKNOWN_ERROR` | 7 | `unknown` |
| `BAD_CALL` | 100 | `bad_call` |

`bad_call` means a wrong argument count, an unknown function name, a wrong argument type or a list that is too long.
An argument list holds at most 16777216 values.
A panic in the module is a `WebAssembly.RuntimeError`, not an `AeroBasicError`.
After a panic, call `load` again.

## Numbers and accuracy

All arguments and results are JavaScript numbers.
`f64` calculates in double precision.
`f32` rounds each float argument to `f32`, and its results are `f32` values.

Angles are in radians.
Airfoil lengths are in chord units.
Joukowski lengths are in map-scale units (`z = zeta + 1/zeta`).
Wing geometry is in span units.
The free-stream speed is 1.
Lift, moment, pressure and drag coefficients have no unit.

The tests of the repository call the module with 2896 fixture rows, 1448 for each precision.
The status, the error field and the bits of each result are equal to the native Rust build.
This check does not compare the results with measured airfoil data.

Use one instance for each thread.
In a worker, call `load` again.

## Documentation

[docs/wasm.md](https://github.com/ricemath/ricemath-aero-basic/blob/HEAD/docs/wasm.md) describes the wrapper and the module.
The [README of the repository](https://github.com/ricemath/ricemath-aero-basic/blob/HEAD/README.md) gives the input ranges and the accuracy of each function.

## Licence

MIT OR Apache-2.0, at your option (`LICENSE-MIT`, `LICENSE-APACHE`, `NOTICE`).
