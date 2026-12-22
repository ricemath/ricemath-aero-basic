# Use ricemath-aero-basic in Excel

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github. <<cut 1670 chars by kit>>

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. This page shows how to call th <<cut 301 chars by kit>>

## Install

There are two ways to load the functions into Excel. Both ways give the same 28 functions in the namespace `AEROBASIC`.

- **Office.js add-in.** The add-in is a web page and a manifest file. Excel loads it from a web address. It works in Excel for the web, Excel for Windows and Excel for Mac that support custom functions. This page describes this add-in.
- **XLL.** An XLL is a file that desktop Excel for Windows loads as a native add-in. See [the XLL page](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel-xll.md).

Nothing is published yet: there is no AppSource entry. You build the add-in from this repository. You need Node.js 22 or later and the Rust toolchain with the `wasm32-unknown-unknown` target. The build gives a folder `target/excel/dist`.

```sh
node excel/tools/addin.mjs build target/excel/dist
```

Then serve the folder over HTTPS on `localhost:3000`. In Excel, choose Insert > Add-ins > Upload My Add-in, and choose the manifest of the build. The web addresses in `excel/manifest.xml` are placeholders. Replace them before real use. Afte <<cut 76 chars by kit>>

## Quick start

Type these formulas in cells. Angles are in radians. The result of a formula with many values spills over the cells below or to the right of the formula cell.

- `=AEROBASIC.NACA4_THICKNESS(0.12, 0.3, 0)` gives `0.060017266394`.
- `=AEROBASIC.LIFTING_LINE(8, 0.5, 0.05, 0, 6.283185307179586, 4)` gives three cells: `0.249543773468`, `0.00251420667176` and `0.985490953037`.

The Node program [`excel/examples/example.ts`](https://github.com/ricemath/ricemath-aero-basic/blob/main/excel/examples/example.ts) calls the same functions as an Excel user sees them, with 12 significant digits. It also shows two error cel <<cut 186 chars by kit>>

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

To catch an error in a sheet, wrap the formula in `IFERROR`. This formula shows the text `bad input` when the thickness is wrong:

```text
=IFERROR(AEROBASIC.NACA4_THICKNESS(0, 0.3, 0), "bad input")
```

The formula gives `bad input`, because a thickness of 0 is `#NUM!`. To tell the two error kinds apart, use `ISNA` and `ERROR.TYPE`, or point at the error cell: Excel shows the message of the library.

## Functions

| Excel formula | Rust function |
|---|---|
| [`AEROBASIC.SOLVE_DENSE`](#solve_dense) | `solve_dense` |
| [`AEROBASIC.NACA4_THICKNESS`](#naca4_thickness) | `naca4_thickness` |
| [`AEROBASIC.NACA4_CAMBER`](#naca4_camber) | `naca4_camber` |
| [`AEROBASIC.NACA4_SURFACE`](#naca4_surface) | `naca4_surface` |
| [`AEROBASIC.NACA4_THICKNESS_MAX`](#naca4_thickness_max) | `naca4_thickness_max` |
| [`AEROBASIC.JOUKOWSKI_POINT`](#joukowski_point) | `joukowski_point` |
| [`AEROBASIC.JOUKOWSKI_LIFT`](#joukowski_lift) | `joukowski_lift` |
| [`AEROBASIC.JOUKOWSKI_CP`](#joukowski_cp) | `joukowski_cp` |
| [`AEROBASIC.LIFTING_LINE`](#lifting_line) | `lifting_line` |
| [`AEROBASIC.ELLIPTIC_WING`](#elliptic_wing) | `elliptic_wing` |
| [`AEROBASIC.NACA5_CONSTANTS`](#naca5_constants) | `naca5_constants` |
| [`AEROBASIC.NACA5_CAMBER`](#naca5_camber) | `naca5_camber` |
| [`AEROBASIC.NACA5_SURFACE`](#naca5_surface) | `naca5_surface` |
| [`AEROBASIC.NACA4_NODES`](#naca4_nodes) | `naca4_nodes` |
| [`AEROBASIC.HESS_SMITH`](#hess_smith) | `hess_smith` |
| [`AEROBASIC.THIN_NACA4`](#thin_naca4) | `thin_naca4` |
| [`AEROBASIC.THIN_NACA4_FOURIER`](#thin_naca4_fourier) | `thin_naca4_fourier` |
| [`AEROBASIC.VLM`](#vlm) | `vlm` |

A matrix argument is a range of cells, such as `A1:C2`. A scalar argument is one cell or one number. Every number is a double (64 bits).

### `SOLVE_DENSE`

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Call:** `=AEROBASIC.SOLVE_DENSE(a, n)`. Solves a dense linear system from an augmented matrix. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `a` | range of numbers | your own | the equations as one list of numbers. Each of the n rows holds the n coefficients and then the right-hand side, so the list has n * (n + 1) finite numbers. | Finite augmented matrix, n rows of n+1 colum <<cut 28 chars by kit>>
| `n` | number | none | the number of unknowns, 1 or more. | Dimensionless integer, at least 1, at most 2^53-1. |

**Result:** A column of n numbers: the answer for each unknown, in the units of your equations.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `n` is 0, the <<cut 261 chars by kit>>

**Example:**

```text
=AEROBASIC.SOLVE_DENSE(A1:C2, 2)
```

Cells A1:C2 hold `2 1 5` in row 1 and `1 3 10` in row 2. That means 2x + y = 5 and x + 3y = 10. The answer is x = 1 and y = 3, in two cells below the formula cell.

The result, row by row:

```text
1
3
```

**Method:** It uses Gaussian elimination with row swaps.

### `NACA4_THICKNESS`

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Call:** `=AEROBASIC.NACA4_THICKNESS(t, x, te)`. Returns the NACA 4-digit half thickness. The result is one number in the cell.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `t` | number | fraction of chord | full thickness as a fraction of the chord, no unit. Use 0.12 for a NACA 0012. It must be above 0 and at most 1. | Thickness/chord, finite in (0, 1]. |
| `x` | number | fraction of chord | place along the chord, no unit. It runs from 0 at the front to 1 at the back. It must be from 0 to 1. | Position in chord units, finite in [0, 1]. |
| `te` | number | none | Back edge of the airfoil: 0 is open, 1 is closed (sharp). | Dimensionless trailing edge: 0 (open), 1 (closed). |

**Result:** the half thickness, as a fraction of the chord.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `t` or `x` is <<cut 164 chars by kit>>

**Example:**

```text
=AEROBASIC.NACA4_THICKNESS(0.12, 0.3, 0)
```

The result, row by row:

```text
0.060017266394
```

**Method:** It uses the polynomial that defines the NACA thickness.

### `NACA4_CAMBER`

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `=AEROBASIC.NACA4_CAMBER(m, p, x)`. Returns the NACA 4-digit mean line and slope. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | number | fraction of chord | largest camber as a fraction of the chord, no unit. It must be from 0 to 0.5. Use 0.02 for a NACA 2412. | Camber/chord, finite in [0, 0.5]. |
| `p` | number | fraction of chord | place of the largest camber as a fraction of the chord. It must be from 0 up to but not including 1. It must be above 0 when m is above 0. | Camber position in chord units, finite in [0, 1); positive whe <<cut 10 chars by kit>>
| `x` | number | fraction of chord | place along the chord, from 0 to 1. | Position in chord units, finite in [0, 1]. |

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `m`, `p` or ` <<cut 203 chars by kit>>

**Example:**

```text
=AEROBASIC.NACA4_CAMBER(0.02, 0.4, 0.3)
```

The result, row by row:

```text
0.01875  0.025
```

**Method:** It uses two parabolas that join at the place of the largest camber.

### `NACA4_SURFACE`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre li <<cut 3 chars by kit>>

**Call:** `=AEROBASIC.NACA4_SURFACE(m, p, t, x, te)`. Returns the upper and lower NACA 4-digit surface points. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | number | fraction of chord | largest camber, fraction of the chord, from 0 to 0.5. | Ca
KIT NOTE, NOT FILE CONTENT: this output was shortened by the kit; the file on disk is whole; show a part with sed -n A,Bp FILE (kit removed 40075 bytes)
