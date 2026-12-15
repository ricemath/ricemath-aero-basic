# Excel add-in (Office.js custom functions)

## Status

Nothing is published: no AppSource entry and no npm package. The add-in is built and tested in
this repository only. The XLL chain (`docs/excel-xll.md`) follows as a separate way to load the
same functions into desktop Excel.

## Functions

The add-in has 18 custom functions in the namespace `AEROBASIC`. They use double precision only:
there is no single-precision function. Angles are in radians. A result of many values spills over
the cells below or to the right of the formula cell. The table comes from
`excel/generated/functions.json`, which is made from the JSDoc of `excel/src/functions.ts`.

| Excel name | Arguments (units and ranges) | Result | Rust function |
|---|---|---|---|
| `AEROBASIC.SOLVE_DENSE` | `a`: Finite augmented matrix, n rows of n+1 columns; caller equation units.<br>`n`: Dimensionless integer, at least 1, at most 2^53-1. | matrix | `solve_dense` |
| `AEROBASIC.NACA4_THICKNESS` | `t`: Thickness/chord, finite in (0, 1].<br>`x`: Position in chord units, finite in [0, 1].<br>`te`: Dimensionless trailing edge: 0 (open), 1 (closed). | scalar | `naca4_thickness` |
| `AEROBASIC.NACA4_CAMBER` | `m`: Camber/chord, finite in [0, 0.5].<br>`p`: Camber position in chord units, finite in [0, 1); positive when m > 0.<br>`x`: Position in chord units, finite in [0, 1]. | matrix | `naca4_camber` |
| `AEROBASIC.NACA4_SURFACE` | `m`: Camber/chord, finite in [0, 0.5].<br>`p`: Camber position in chord units, finite in [0, 1); positive when m > 0.<br>`t`: Thickness/chord, finite in (0, 1].<br>`x`: Mean-line position in chord units, finite in [0, 1].<br>`te`: Dimensionless trailing edge: 0 (open), 1 (closed). | matrix | `naca4_surface` |
| `AEROBASIC.NACA4_THICKNESS_MAX` | `t`: Thickness/chord, finite in (0, 1].<br>`te`: Dimensionless trailing edge: 0 (open), 1 (closed). | matrix | `naca4_thickness_max` |
| `AEROBASIC.JOUKOWSKI_POINT` | `mux`: Circle offset in mapping units, finite in [0, 0.5].<br>`muy`: Circle offset in mapping units, finite in [0, 0.5].<br>`theta`: Circle angle in radians, finite. | matrix | `joukowski_point` |
| `AEROBASIC.JOUKOWSKI_LIFT` | `mux`: Circle offset in mapping units, finite in [0, 0.5].<br>`muy`: Circle offset in mapping units, finite in [0, 0.5].<br>`alpha`: Angle of attack in radians, finite. | matrix | `joukowski_lift` |
| `AEROBASIC.JOUKOWSKI_CP` | `mux`: Circle offset in mapping units, finite in [0, 0.5].<br>`muy`: Circle offset in mapping units, finite in [0, 0.5].<br>`alpha`: Angle of attack in radians, finite.<br>`theta`: Circle angle in radians, finite. | scalar | `joukowski_cp` |
| `AEROBASIC.LIFTING_LINE` | `aspect_ratio`: Dimensionless, finite and above 0.<br>`taper`: Tip/root chord ratio, finite in [0, 10].<br>`alpha_root`: Root angle in radians, finite.<br>`washout`: Tip washout in radians, finite.<br>`a0`: Section lift slope per radian, finite and above 0.<br>`n`: Dimensionless integer, in [1, 500]. The wrapper allocates the work space. | matrix | `lifting_line` |
| `AEROBASIC.ELLIPTIC_WING` | `aspect_ratio`: Dimensionless, finite and above 0.<br>`a0`: Section lift slope per radian, finite and above 0.<br>`alpha`: Angle of attack in radians, finite. | matrix | `elliptic_wing` |
| `AEROBASIC.NACA5_CONSTANTS` | `design_cl`: Design lift coefficient, dimensionless, finite in (0, 2].<br>`p`: Camber position in chord units, finite in [0.05, 0.4]. | matrix | `naca5_constants` |
| `AEROBASIC.NACA5_CAMBER` | `design_cl`: Design lift coefficient, dimensionless, finite in (0, 2].<br>`p`: Camber position in chord units, finite in [0.05, 0.4].<br>`x`: Position in chord units, finite in [0, 1]. | matrix | `naca5_camber` |
| `AEROBASIC.NACA5_SURFACE` | `design_cl`: Design lift coefficient, dimensionless, finite in (0, 2].<br>`p`: Camber position in chord units, finite in [0.05, 0.4].<br>`t`: Thickness/chord, finite in (0, 1].<br>`x`: Mean-line position in chord units, finite in [0, 1].<br>`te`: Dimensionless trailing edge: 0 (open), 1 (closed). | matrix | `naca5_surface` |
| `AEROBASIC.NACA4_NODES` | `m`: Camber/chord, finite in [0, 0.5].<br>`p`: Camber position in chord units, finite in [0, 1); positive when m > 0.<br>`t`: Thickness/chord, finite in (0, 1].<br>`te`: Dimensionless trailing edge: 0 (open), 1 (closed).<br>`n`: Dimensionless even panel count in [4, 100000]; wrapper allocates the output. | matrix | `naca4_nodes` |
| `AEROBASIC.HESS_SMITH` | `nodes`: Range of x, y node pairs in chord units, row by row, finite.<br>`alpha`: Angle of attack in radians, finite. | matrix | `hess_smith` |
| `AEROBASIC.THIN_NACA4` | `m`: Camber/chord, finite in [0, 0.5].<br>`p`: Camber position in chord units, finite in [0, 1); positive when m > 0.<br>`alpha`: Angle of attack in radians, finite. | matrix | `thin_naca4` |
| `AEROBASIC.THIN_NACA4_FOURIER` | `m`: Camber/chord, finite in [0, 0.5].<br>`p`: Camber position in chord units, finite in [0, 1); positive when m > 0.<br>`n`: Dimensionless integer in [1, 100000]. | scalar | `thin_naca4_fourier` |
| `AEROBASIC.VLM` | `aspect_ratio`: Dimensionless, finite and above 0.<br>`taper`: Tip/root chord ratio, finite in [0, 10].<br>`sweep`: Sweep angle in radians, finite in [-1.4, 1.4].<br>`alpha`: Angle of attack in radians, finite.<br>`n`: Dimensionless even panel count in [2, 500]; wrapper allocates the work space. | matrix | `vlm` |

## Errors

The add-in maps an error of the library to an Excel error:

| Library status | Excel error |
|---|---|
| invalid input, not finite | `#NUM!` |
| any other status (for example a singular system) | `#VALUE!` |

The message of the error is the text of the library: the code, the input name and the reason. Excel
shows it when the user points at the error cell. A wrong value of `te` or `n`, a wrong matrix
shape and a wrong count are `#NUM!` with the argument name in the message.

## How it works

- One shared runtime page (`excel/src/functions.html`) loads the wasm module once and calls
  `setEngine` with it. `excel/src/register.ts` associates every function with its id.
- `excel/generated/functions.json` is generated from the JSDoc by
  `node excel/tools/addin.mjs functions-json`; the gate checks it with `--check`.
- The Rust code is the library in `src/`, reached through the C ABI of `wasm/` and the JavaScript
  wrapper `wasm/js/aero-basic.js` (see `docs/wasm.md`). The add-in does no math of its own.

## Build and sideload

These steps are owner steps. The gate does not run them, except the build.

1. `node excel/tools/addin.mjs build target/excel/dist`
2. Serve `target/excel/dist` over HTTPS on `localhost:3000`.
3. In Excel: Insert > Add-ins > Upload My Add-in, and choose the manifest of the build.

The URLs in `excel/manifest.xml` are placeholders: replace them before real use. The online
`office-addin-manifest validate` check is an owner check; the gate does not run it.

## Lint and tests

The gate runs these steps (`tools/gate.sh`): the check of `functions.json`, `tsc --strict
--noEmit`, eslint with typescript-eslint strict and `prettier --check`, the manifest check, the
Node tests `excel/tests/*.test.ts` over the wasm module (`node:test`; no Excel is needed) and the
add-in build.

The host tools are in a prefix that the gate never installs:

```text
npm install --prefix ~/.local/share/ricemath-js-tools typescript eslint typescript-eslint prettier @types/node
```

A lint exception is written only as `// eslint-disable-next-line <rule> -- <reason>`.

## Example

[`excel/examples/example.ts`](../excel/examples/example.ts) calls formulas of different modules,
as an Excel user sees them, with 12 significant digits, and two error cells. The test
`excel/tests/docs.test.ts` runs it with the module of `RICEMATH_AERO_BASIC_WASM` and compares its
output with the block below.

<!-- expected output of excel/examples/example.ts -->
```text
=AEROBASIC.NACA4_THICKNESS(0.12, 0.3, 0) -> 0.060017266394
=AEROBASIC.NACA5_CAMBER(0.3, 0.15, 0.25) -> 0.016568721374 -0.0220916284986
=AEROBASIC.JOUKOWSKI_LIFT(0.1, 0.1, 0.05) -> 0.96485869199 4.03360419291 1.94592903279
=AEROBASIC.LIFTING_LINE(8, 0.5, 0.05, 0, 6.283185307179586, 4) -> 0.249543773468 0.00251420667176 0.985490953037
=AEROBASIC.THIN_NACA4(0.02, 0.4, 0.05) -> -0.036254684421 0.54195416583 -0.188608054918 -0.0531195134601
=AEROBASIC.NACA4_THICKNESS(0, 0.3, 0) -> #NUM! (invalid_input (t): must be finite and greater than 0)
=AEROBASIC.SOLVE_DENSE(A1:C2, 2) -> #VALUE! (singular: the linear system is singular)
```

The source:

```ts
// Example of docs/excel.md: formulas of different modules as an Excel user sees them.
// Usage: node --experimental-strip-types excel/examples/example.ts <module.wasm>
// Every number comes from the module; excel/tests/docs.test.ts compares the output with the document.
import { readFile } from "node:fs/promises";
import { load } from "../../wasm/js/aero-basic.js";
import { setEngine } from "../src/engine.ts";
import {
  joukowski_lift,
  lifting_line,
  naca4_thickness,
  naca5_camber,
  solve_dense,
  thin_naca4,
} from "../src/functions.ts";

const path = process.argv[2];
if (path === undefined) throw new Error("usage: example.ts <module.wasm>");
setEngine(await load(await readFile(path)));

/** Shows a number with 12 significant digits, as a cell does. */
function cell(value: number): string {
  return String(Number(value.toPrecision(12)));
}
/** Shows a one-row result as spilled cells. */
function spill(rows: number[][]): string {
  return (rows[0] ?? []).map(cell).join(" ");
}
/** Shows the error cell of a failed formula: the code and the hover message. */
function failure(formula: string, run: () => unknown): string {
  try {
    run();
    return `${formula} -> no error`;
  } catch (error: unknown) {
    if (!(error instanceof Error)) throw error;
    const [code = "", ...message] = error.message.split(": ");
    return `${formula} -> ${code} (${message.join(": ")})`;
  }
}

console.log(`=AEROBASIC.NACA4_THICKNESS(0.12, 0.3, 0) -> ${cell(naca4_thickness(0.12, 0.3, 0))}`);
console.log(`=AEROBASIC.NACA5_CAMBER(0.3, 0.15, 0.25) -> ${spill(naca5_camber(0.3, 0.15, 0.25))}`);
console.log(
  `=AEROBASIC.JOUKOWSKI_LIFT(0.1, 0.1, 0.05) -> ${spill(joukowski_lift(0.1, 0.1, 0.05))}`,
);
console.log(
  `=AEROBASIC.LIFTING_LINE(8, 0.5, 0.05, 0, 6.283185307179586, 4) -> ${spill(lifting_line(8, 0.5, 0.05, 0, 6.283185307179586, 4))}`,
);
console.log(`=AEROBASIC.THIN_NACA4(0.02, 0.4, 0.05) -> ${spill(thin_naca4(0.02, 0.4, 0.05))}`);
console.log(failure("=AEROBASIC.NACA4_THICKNESS(0, 0.3, 0)", () => naca4_thickness(0, 0.3, 0)));
const singular = [
  [1, 2, 3],
  [2, 4, 6],
];
console.log(failure("=AEROBASIC.SOLVE_DENSE(A1:C2, 2)", () => solve_dense(singular, 2)));
```
