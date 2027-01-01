# Use ricemath-aero-basic in Excel

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. This page shows how to call the library from Excel. You type a formula in a cell. Excel shows the result in the cell, or in the cells next to it. For the words used in the library (chord, camber, angle of attack and more), see [the function guide](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/functions.md).

## Install

There are two ways to load the functions into Excel. Both ways give the same 28 functions in the namespace `AEROBASIC`.

- **Office.js add-in.** The add-in is a web page and a manifest file. Excel loads it from a web address. It works in Excel for the web, Excel for Windows and Excel for Mac that support custom functions. This page describes this add-in.
- **XLL.** An XLL is a file that desktop Excel for Windows loads as a native add-in. See [the XLL page](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel-xll.md).

Nothing is published yet: there is no AppSource entry. You build the add-in from this repository. You need Node.js 22 or later and the Rust toolchain with the `wasm32-unknown-unknown` target. The build gives a folder `target/excel/dist`.

```sh
node excel/tools/addin.mjs build target/excel/dist
```

Then serve the folder over HTTPS on `localhost:3000`. In Excel, choose Insert > Add-ins > Upload My Add-in, and choose the manifest of the build. The web addresses in `excel/manifest.xml` are placeholders. Replace them before real use. After the add-in loads, type `=AEROBASIC.` in a cell and Excel offers the names.

## Quick start

Type these formulas in cells. Angles are in radians. The result of a formula with many values spills over the cells below or to the right of the formula cell.

- `=AEROBASIC.NACA4_THICKNESS(0.12, 0.3, 0)` gives `0.060017266394`.
- `=AEROBASIC.LIFTING_LINE(8, 0.5, 0.05, 0, 6.283185307179586, 4)` gives three cells: `0.249543773468`, `0.00251420667176` and `0.985490953037`.

The Node program [`excel/examples/example.ts`](https://github.com/ricemath/ricemath-aero-basic/blob/main/excel/examples/example.ts) calls the same functions as an Excel user sees them, with 12 significant digits. It also shows two error cells: a thickness of 0 gives `#NUM!`, and a singular system of equations gives `#VALUE!`. The test `excel/tests/docs.test.ts` runs the program and compares its output with the block below.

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
| `a` | range of numbers | your own | the equations as one list of numbers. Each of the n rows holds the n coefficients and then the right-hand side, so the list has n * (n + 1) finite numbers. | Finite augmented matrix, n rows of n+1 columns; caller equation units. |
| `n` | number | none | the number of unknowns, 1 or more. | Dimensionless integer, at least 1, at most 2^53-1. |

**Result:** A column of n numbers: the answer for each unknown, in the units of your equations.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `n` is 0, the range does not have `n` rows of `n + 1` columns, a number is not finite, the equations have no single answer, or a result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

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

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `t` or `x` is not a finite number or is out of range. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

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
| `p` | number | fraction of chord | place of the largest camber as a fraction of the chord. It must be from 0 up to but not including 1. It must be above 0 when m is above 0. | Camber position in chord units, finite in [0, 1); positive when m > 0. |
| `x` | number | fraction of chord | place along the chord, from 0 to 1. | Position in chord units, finite in [0, 1]. |

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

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

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Call:** `=AEROBASIC.NACA4_SURFACE(m, p, t, x, te)`. Returns the upper and lower NACA 4-digit surface points. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | number | fraction of chord | largest camber, fraction of the chord, from 0 to 0.5. | Camber/chord, finite in [0, 0.5]. |
| `p` | number | fraction of chord | place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when m is above 0. | Camber position in chord units, finite in [0, 1); positive when m > 0. |
| `t` | number | fraction of chord | full thickness, fraction of the chord, above 0 and at most 1. | Thickness/chord, finite in (0, 1]. |
| `x` | number | fraction of chord | place on the mean line, from 0 to 1. | Mean-line position in chord units, finite in [0, 1]. |
| `te` | number | none | Back edge of the airfoil: 0 is open, 1 is closed (sharp). | Dimensionless trailing edge: 0 (open), 1 (closed). |

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `m`, `p`, `t` or `x` is not a finite number or is out of range. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.NACA4_SURFACE(0.02, 0.4, 0.12, 0.3, 0)
```

The result, row by row:

```text
0.298500037005  0.0787485197852  0.301499962995  -0.0412485197852
```

**Method:** It adds the half thickness to the mean line along the normal of the mean line.

### `NACA4_THICKNESS_MAX`

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Call:** `=AEROBASIC.NACA4_THICKNESS_MAX(t, te)`. Returns the maximum half thickness of a NACA 4-digit section. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `t` | number | fraction of chord | full thickness, fraction of the chord, above 0 and at most 1. | Thickness/chord, finite in (0, 1]. |
| `te` | number | none | Back edge of the airfoil: 0 is open, 1 is closed (sharp). | Dimensionless trailing edge: 0 (open), 1 (closed). |

**Result:** two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `t` is not a finite number or is out of range. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.NACA4_THICKNESS_MAX(0.12, 0)
```

The result, row by row:

```text
0.29982787807  0.060017273088
```

**Method:** It finds the place where the slope of the thickness is zero, with a bisection search.

### `JOUKOWSKI_POINT`

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Call:** `=AEROBASIC.JOUKOWSKI_POINT(mux, muy, theta)`. Returns a point of the Joukowski airfoil. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mux` | number | mapping units | the sideways offset of the circle, from 0 to 0.5. It sets the thickness. | Circle offset in mapping units, finite in [0, 0.5]. |
| `muy` | number | mapping units | the up offset of the circle, from 0 to 0.5. It sets the camber. | Circle offset in mapping units, finite in [0, 0.5]. |
| `theta` | number | radian | the angle round the circle, in radians. It must be a finite number. | Circle angle in radians, finite. |

**Result:** two numbers, x and y. The back edge is at x = 2, so the chord is not 1.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `mux`, `muy` or `theta` is not a finite number or is out of range, or a result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.JOUKOWSKI_POINT(0.1, 0.1, 1)
```

The result, row by row:

```text
0.877014453642  0.241519903852
```

**Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

### `JOUKOWSKI_LIFT`

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Call:** `=AEROBASIC.JOUKOWSKI_LIFT(mux, muy, alpha)`. Returns the lift of the Joukowski airfoil. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mux` | number | mapping units | sideways offset of the circle, from 0 to 0.5. | Circle offset in mapping units, finite in [0, 0.5]. |
| `muy` | number | mapping units | up offset of the circle, from 0 to 0.5. | Circle offset in mapping units, finite in [0, 0.5]. |
| `alpha` | number | radian | angle of attack in radians. It must be a finite number. | Angle of attack in radians, finite. |

**Result:** three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `mux`, `muy` or `alpha` is not a finite number or is out of range, the search for the front edge does not converge, or a result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.JOUKOWSKI_LIFT(0.1, 0.1, 0.05)
```

The result, row by row:

```text
0.96485869199  4.03360419291  1.94592903279
```

**Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.

### `JOUKOWSKI_CP`

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Call:** `=AEROBASIC.JOUKOWSKI_CP(mux, muy, alpha, theta)`. Returns the pressure coefficient on the Joukowski airfoil. The result is one number in the cell.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mux` | number | mapping units | sideways offset of the circle, from 0 to 0.5. | Circle offset in mapping units, finite in [0, 0.5]. |
| `muy` | number | mapping units | up offset of the circle, from 0 to 0.5. | Circle offset in mapping units, finite in [0, 0.5]. |
| `alpha` | number | radian | angle of attack in radians. It must be a finite number. | Angle of attack in radians, finite. |
| `theta` | number | radian | the angle round the circle, in radians. Do not use the back edge angle, where the formula has no value. | Circle angle in radians, finite. |

**Result:** the pressure coefficient, with no unit. The air speed is 1.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range, or the result is not finite (for example at the back edge). To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.JOUKOWSKI_CP(0.1, 0.1, 0.05, 1)
```

The result, row by row:

```text
-0.433055575581
```

**Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

### `LIFTING_LINE`

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Call:** `=AEROBASIC.LIFTING_LINE(aspect_ratio, taper, alpha_root, washout, a0, n)`. Solves the lifting line of a tapered wing. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `aspect_ratio` | number | none | span squared divided by area, no unit, above 0. | Dimensionless, finite and above 0. |
| `taper` | number | fraction of chord | tip chord divided by root chord, from 0 to 10. | Tip/root chord ratio, finite in [0, 10]. |
| `alpha_root` | number | radian | angle of attack at the wing root, in radians. | Root angle in radians, finite. |
| `washout` | number | radian | twist that lowers the tip angle, in radians. A positive value lowers the tip. | Tip washout in radians, finite. |
| `a0` | number | radian | lift slope of the wing section, per radian, above 0. A thin airfoil has about 6.28. | Section lift slope per radian, finite and above 0. |
| `n` | number | none | the number of points along the half span, from 1 to 500. | Dimensionless integer, in [1, 500]. The wrapper allocates the work space. |

**Result:** three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: an input is not a finite number or is out of range, `work` is too short, the equations have no single answer, or the result is not finite (for example when the lift is zero, so the efficiency has no value). To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.LIFTING_LINE(8, 0.5, 0.05, 0, 6.283185307179586, 4)
```

The result, row by row:

```text
0.249543773468  0.00251420667176  0.985490953037
```

**Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.

### `ELLIPTIC_WING`

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Call:** `=AEROBASIC.ELLIPTIC_WING(aspect_ratio, a0, alpha)`. Returns the lift of an elliptic wing. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `aspect_ratio` | number | none | span squared divided by area, no unit, above 0. | Dimensionless, finite and above 0. |
| `a0` | number | radian | lift slope of the wing section, per radian, above 0. | Section lift slope per radian, finite and above 0. |
| `alpha` | number | radian | angle of attack in radians. It must be a finite number. | Angle of attack in radians, finite. |

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `aspect_ratio` or `a0` is not a finite number above 0, `alpha` is not finite, or a result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.ELLIPTIC_WING(8, 6.283185307179586, 0.05)
```

The result, row by row:

```text
0.251327412287  0.00251327412287
```

**Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

### `NACA5_CONSTANTS`

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Call:** `=AEROBASIC.NACA5_CONSTANTS(design_cl, p)`. Returns the constants of a NACA 5-digit mean line. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `design_cl` | number | none | the lift coefficient that the curve is made for, no unit, above 0 and at most 2. | Design lift coefficient, dimensionless, finite in (0, 2]. |
| `p` | number | fraction of chord | place of the largest camber, fraction of the chord, from 0.05 to 0.4. | Camber position in chord units, finite in [0.05, 0.4]. |

**Result:** two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `design_cl` or `p` is not a finite number or is out of range, or a result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.NACA5_CONSTANTS(0.3, 0.15)
```

The result, row by row:

```text
0.202681978192  15.9196523168
```

**Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.

### `NACA5_CAMBER`

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `=AEROBASIC.NACA5_CAMBER(design_cl, p, x)`. Returns the NACA 5-digit mean line and slope. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `design_cl` | number | none | design lift coefficient, above 0 and at most 2. | Design lift coefficient, dimensionless, finite in (0, 2]. |
| `p` | number | fraction of chord | place of the largest camber, fraction of the chord, from 0.05 to 0.4. | Camber position in chord units, finite in [0.05, 0.4]. |
| `x` | number | fraction of chord | place along the chord, from 0 to 1. | Position in chord units, finite in [0, 1]. |

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `design_cl`, `p` or `x` is not a finite number or is out of range, or a result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.NACA5_CAMBER(0.3, 0.15, 0.25)
```

The result, row by row:

```text
0.016568721374  -0.0220916284986
```

**Method:** It uses the two cubic parts of the standard mean line.

### `NACA5_SURFACE`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:** `=AEROBASIC.NACA5_SURFACE(design_cl, p, t, x, te)`. Returns the upper and lower NACA 5-digit surface points. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `design_cl` | number | none | design lift coefficient, above 0 and at most 2. | Design lift coefficient, dimensionless, finite in (0, 2]. |
| `p` | number | fraction of chord | place of the largest camber, fraction of the chord, from 0.05 to 0.4. | Camber position in chord units, finite in [0.05, 0.4]. |
| `t` | number | fraction of chord | full thickness, fraction of the chord, above 0 and at most 1. | Thickness/chord, finite in (0, 1]. |
| `x` | number | fraction of chord | place on the mean line, from 0 to 1. | Mean-line position in chord units, finite in [0, 1]. |
| `te` | number | none | Back edge of the airfoil: 0 is open, 1 is closed (sharp). | Dimensionless trailing edge: 0 (open), 1 (closed). |

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `design_cl`, `p`, `t` or `x` is not a finite number or is out of range, or a result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.NACA5_SURFACE(0.3, 0.15, 0.12, 0.25, 0)
```

The result, row by row:

```text
0.251312196989  0.0759666507328  0.248687803011  -0.0428292079849
```

**Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.

### `NACA4_NODES`

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Call:** `=AEROBASIC.NACA4_NODES(m, p, t, te, n)`. Returns the nodes of a NACA 4-digit section. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | number | fraction of chord | largest camber, fraction of the chord, from 0 to 0.5. | Camber/chord, finite in [0, 0.5]. |
| `p` | number | fraction of chord | place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when m is above 0. | Camber position in chord units, finite in [0, 1); positive when m > 0. |
| `t` | number | fraction of chord | full thickness, fraction of the chord, above 0 and at most 1. | Thickness/chord, finite in (0, 1]. |
| `te` | number | none | Back edge of the airfoil: 0 is open, 1 is closed (sharp). | Dimensionless trailing edge: 0 (open), 1 (closed). |
| `n` | number | none | Dimensionless even panel count in [4, 100000]; wrapper allocates the output. | Dimensionless even panel count in [4, 100000]; wrapper allocates the output. |

**Result:** A block of x and y values with 9 rows when n is 8 (n + 1 rows, 2 columns). The points run from the back edge along the bottom to the front edge and back along the top. All values are fractions of the chord.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `m`, `p` or `t` is out of range, `n` is odd or not from 4 to 100000, or a coordinate is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.NACA4_NODES(0, 0, 0.12, 1, 8)
```

The result has 9 rows of 2 columns: an x value and a y value for each point.

The result, row by row:

```text
1  3.33066907388e-17
0.853553390593  -0.0194384764402
0.5  -0.0528615020006
0.146446609407  -0.0530826501229
0  0
0.146446609407  0.0530826501229
0.5  0.0528615020006
0.853553390593  0.0194384764402
1  -3.33066907388e-17
```

**Method:** It puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.

### `HESS_SMITH`

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Call:** `=AEROBASIC.HESS_SMITH(nodes, alpha)`. Solves the Hess-Smith panel method for a section given as nodes. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `nodes` | range of numbers | fraction of chord | the corner points as x and y pairs, in one length unit. You need at least 4 points. They run from the back edge along the bottom to the front edge and back along the top. No two next points may be the same. | Range of x, y node pairs in chord units, row by row, finite. |
| `alpha` | number | radian | angle of attack in radians. It must be a finite number. | Angle of attack in radians, finite. |

**Result:** One row of numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure, the moment coefficient about the origin, and then the pressure coefficient of each panel.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `nodes` has fewer than 4 points or a bad shape, a coordinate or `alpha` is not finite, a panel has zero length, the equations have no single answer, or a result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.HESS_SMITH(A1:B9, 0.05)
```

Cells A1:B9 hold the 9 points that the `AEROBASIC.NACA4_NODES` example above gives (`0, 0, 0.12, 1, 8`). The result has 3 coefficients and then the pressure on each of the 8 panels.

The result, row by row:

```text
0.354618014633  0.366811766754  -0.0869952960695  0.0639312065213  -0.0650348579027  -0.102096678031  0.460849887815  -0.841454734672  -0.483385663904  -0.181083464276  0.0639312065213
```

**Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

### `THIN_NACA4`

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:** `=AEROBASIC.THIN_NACA4(m, p, alpha)`. Returns the thin-airfoil results of a NACA 4-digit mean line. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | number | fraction of chord | largest camber, fraction of the chord, from 0 to 0.5. | Camber/chord, finite in [0, 0.5]. |
| `p` | number | fraction of chord | place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when m is above 0. | Camber position in chord units, finite in [0, 1); positive when m > 0. |
| `alpha` | number | radian | angle of attack in radians. It must be a finite number. | Angle of attack in radians, finite. |

**Result:** four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `m`, `p` or `alpha` is not a finite number or is out of range, or a result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.THIN_NACA4(0.02, 0.4, 0.05)
```

The result, row by row:

```text
-0.036254684421  0.54195416583  -0.188608054918  -0.0531195134601
```

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

### `THIN_NACA4_FOURIER`

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Call:** `=AEROBASIC.THIN_NACA4_FOURIER(m, p, n)`. Returns a Fourier coefficient of a NACA 4-digit mean line. The result is one number in the cell.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | number | fraction of chord | largest camber, fraction of the chord, from 0 to 0.5. | Camber/chord, finite in [0, 0.5]. |
| `p` | number | fraction of chord | place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when m is above 0. | Camber position in chord units, finite in [0, 1); positive when m > 0. |
| `n` | number | none | the number of the term, a whole number from 1 to 100000. | Dimensionless integer in [1, 100000]. |

**Result:** the coefficient, with no unit. It is 0 for a flat plate.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: `m` or `p` is out of range, `n` is 0 or above 100000, or the result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.THIN_NACA4_FOURIER(0.02, 0.4, 4)
```

The result, row by row:

```text
-0.00210691402289
```

**Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.

### `VLM`

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Call:** `=AEROBASIC.VLM(aspect_ratio, taper, sweep, alpha, n)`. Solves the vortex lattice method for a tapered, swept wing. The result spills over several cells.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `aspect_ratio` | number | none | span squared divided by area, no unit, above 0. The span is 2. | Dimensionless, finite and above 0. |
| `taper` | number | fraction of chord | tip chord divided by root chord, from 0 to 10. | Tip/root chord ratio, finite in [0, 10]. |
| `sweep` | number | radian | the angle of lean, in radians, from -1.4 to 1.4. | Sweep angle in radians, finite in [-1.4, 1.4]. |
| `alpha` | number | radian | angle of attack in radians. It must be a finite number. | Angle of attack in radians, finite. |
| `n` | number | none | the number of strips along the span, an even number from 2 to 500. | Dimensionless even panel count in [2, 500]; wrapper allocates the work space. |

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient.

**Errors:** The cell shows `#NUM!` when the library finds an input that is not finite or is out of range. The cell shows `#VALUE!` for any other failure of the library, for example a singular system. The cause is one of these: an input is not a finite number or is out of range, `n` is odd, `work` is too short, the equations have no single answer, or a result is not finite. To fix it, change the input so that it meets the Limits column. Point at the error cell to read the message of the library.

**Example:**

```text
=AEROBASIC.VLM(8, 0.5, 0.3, 0.05, 4)
```

The result, row by row:

```text
0.250603302306  0.00199931395577
```

**Method:** It puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.

Not in this language: naca4_thickness_batch, naca4_camber_batch, elliptic_wing_batch, batch_kernel

### `THWAITES_THETA`

**In plain words:** Gives the momentum thickness at the last flow station.

**Call:** `=AEROBASIC.THWAITES_THETA(x, u, nu)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `x` | numeric vector | length | Station positions | Starts at zero, strictly increasing, at least two stations |
| `u` | numeric vector | length/time | Edge speeds | Positive, finite; same length as x |
| `nu` | number | length²/time | Kinematic viscosity | Positive, finite |

**Result:** Momentum thickness in length units.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`=AEROBASIC.THWAITES_THETA(A1:A3,B1:B3,0.000015)`.

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `THWAITES_LAMBDA`

**In plain words:** Gives the pressure-gradient parameter from momentum thickness.

**Call:** `=AEROBASIC.THWAITES_LAMBDA(theta, nu, dudx)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `theta` | number | length | Momentum thickness | Nonnegative, finite |
| `nu` | number | length²/time | Kinematic viscosity | Positive, finite |
| `dudx` | number | 1/time | Edge speed gradient | Finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`=AEROBASIC.THWAITES_LAMBDA(0.001, 1.5e-5, 10)`.

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `THWAITES_L_CB`

**In plain words:** Gives the laminar shear correlation.

**Call:** `=AEROBASIC.THWAITES_L_CB(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`=AEROBASIC.THWAITES_L_CB(0.05)`.

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `THWAITES_H_CB`

**In plain words:** Gives the laminar shape factor.

**Call:** `=AEROBASIC.THWAITES_H_CB(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`=AEROBASIC.THWAITES_H_CB(0)`.

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `KP_DELTA_STAR_RATIO`

**In plain words:** Gives the displacement thickness divided by layer thickness.

**Call:** `=AEROBASIC.KP_DELTA_STAR_RATIO(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`=AEROBASIC.KP_DELTA_STAR_RATIO(0)`.

**Method:** Karman-Pohlhausen quartic profile. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `KP_THETA_RATIO`

**In plain words:** Gives the momentum thickness divided by layer thickness.

**Call:** `=AEROBASIC.KP_THETA_RATIO(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`=AEROBASIC.KP_THETA_RATIO(0)`.

**Method:** Karman-Pohlhausen quartic profile. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `KP_WALL_SHEAR_PARAMETER`

**In plain words:** Gives the wall shear parameter of the quartic profile.

**Call:** `=AEROBASIC.KP_WALL_SHEAR_PARAMETER(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`=AEROBASIC.KP_WALL_SHEAR_PARAMETER(-12)`.

**Method:** Karman-Pohlhausen quartic profile. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `HEAD_H1_CB`

**In plain words:** Gives the turbulent entrainment shape parameter.

**Call:** `=AEROBASIC.HEAD_H1_CB(h)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h` | number | 1 | Shape factor | Above 1.1 for Head; above 1 for skin friction, finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`=AEROBASIC.HEAD_H1_CB(1.4)`.

**Method:** Head entrainment fit of Cebeci and Bradshaw. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `HEAD_ENTRAINMENT_F_CB`

**In plain words:** Gives the turbulent entrainment function.

**Call:** `=AEROBASIC.HEAD_ENTRAINMENT_F_CB(h1)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h1` | number | 1 | Entrainment shape parameter | Above 3, finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`=AEROBASIC.HEAD_ENTRAINMENT_F_CB(4)`.

**Method:** Head entrainment fit of Cebeci and Bradshaw. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `LUDWIEG_TILLMANN_CF`

**In plain words:** Gives the turbulent skin-friction coefficient.

**Call:** `=AEROBASIC.LUDWIEG_TILLMANN_CF(h, re_theta)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h` | number | 1 | Shape factor | Above 1.1 for Head; above 1 for skin friction, finite |
| `re_theta` | number | 1 | Momentum-thickness Reynolds number | Positive, finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`=AEROBASIC.LUDWIEG_TILLMANN_CF(1.4, 1000)`.

**Method:** Ludwieg-Tillmann skin-friction law. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.


### `LIFTING_LINE_GENERAL`

**In plain words:** Finds lift, induced drag and roll for a straight wing with a different angle at each span station.

**Call:** `=AEROBASIC.LIFTING_LINE_GENERAL(8,0.4,6,{0.06,0.1,0.12})`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| ar, taper, a0 | number | none, none, per radian | aspect ratio, tip/root chord ratio, section slope | ar and a0 > 0; taper in [0,10] |
| alpha | range | radians | full-span station angles | 1..500 finite values |
| work | range | none | overwritten scratch space | at least n*(n+1) values; tail preserved |

**Result:** One row of [CL, CDi, Cl] with no units.

**Errors:** Invalid inputs and nonfinite arithmetic give #NUM!; singular systems give #VALUE!. The message names the bad argument.

**Example:** `=AEROBASIC.LIFTING_LINE_GENERAL(8,0.4,6,{0.06,0.1,0.12})` gives, rounded to six decimal places:

```text
0.466521 0.009426 0.020240
```

**Method:** Full-span Fourier collocation with every integer sine order.

### `VLM_GENERAL`

**In plain words:** Finds lift, induced drag and pitch for a wing with several chord rows, camber slopes and dihedral.

**Call:** `=AEROBASIC.VLM_GENERAL(6,1,0,0.1,10,1)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| ar, taper, sweep, alpha | number | none, none, radians, radians | wing geometry and incidence | ar>0; taper in [0,10]; absolute sweep<=1.4; finite alpha |
| strips, rows | int | none | span strips and chord rows | even strips in 2..100; rows in 1..8; product<=200 |
| options | VlmOptions[T] | radians and half-span units | spacing, dihedral, slopes, moment reference | see options below |
| work | range | none | overwritten scratch space | at least N*(N+1); tail preserved |

**Result:** One row of [CL, CDi, CM] with no units.

**Errors:** Invalid inputs and nonfinite arithmetic give #NUM!; singular systems give #VALUE!. The message names the bad argument.

**Example:** `=AEROBASIC.VLM_GENERAL(6,1,0,0.1,10,1)` gives, rounded to six decimal places:

```text
0.443139 0.009611 -0.110231
```

**Method:** Three-dimensional horseshoe influences, a dense solve and Trefftz-plane induced drag.

Station angles are read across rows at theta=pi*(j+1)/(n+1), y/b=-cos(theta)/2, relative to section zero lift. Positive Cl means more lift at positive y. The plain VLM call uses equal spacing and a flat wing. Optional arguments follow rows: spacing (0 equal or 1 cosine), dihedral in [-1.2,1.2] radians, xref, zref in half-span units, and a range with N slopes in [-1,1], ordered by strip then chord row. All default to zero or no slopes.

Not in this language: lifting_line_nonlinear

`lifting_line_nonlinear` requires an arbitrary section callback. Worksheet custom functions and the import-free WebAssembly module have no callback channel. Use native Go, Ada or Rust for caller curves.

### `NACA5_REFLEX_CONSTANTS`

**In plain words:** Gives the reflexed mean-line constants.

**Call:** `=AEROBASIC.NACA5_REFLEX_CONSTANTS(221)`.

**Inputs:** All numeric inputs must be finite.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `designation` | number | none | Reflexed designation | 221, 231, 241 or 251 |

**Result:** One row of values. Coordinates use chord units; slopes and constants have no units.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.NACA5_REFLEX_CONSTANTS(221)` gives:

```text
0.130000000000 51.990000000000 0.000763853771
```

**Method:** The Rust NACA section equations through WebAssembly.

### `NACA5_REFLEX_CAMBER`

**In plain words:** Gives the mean-line height and slope.

**Call:** `=AEROBASIC.NACA5_REFLEX_CAMBER(221, 0.3, 0.5)`.

**Inputs:** All numeric inputs must be finite.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `designation` | number | none | Reflexed designation | 221, 231, 241 or 251 |
| `design_cl` | number | none | Design lift | (0,2] |
| `x` | number | chord | Position | [0,1] for reflexed; (0,1] for 6-series |

**Result:** One row of values. Coordinates use chord units; slopes and constants have no units.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.NACA5_REFLEX_CAMBER(221, 0.3, 0.5)` gives:

```text
0.007674516718 -0.020677161744
```

**Method:** The Rust NACA section equations through WebAssembly.

### `NACA5_REFLEX_SURFACE`

**In plain words:** Gives the reflexed surface points.

**Call:** `=AEROBASIC.NACA5_REFLEX_SURFACE(221, 0.3, 0.12, 0.5, 0)`.

**Inputs:** All numeric inputs must be finite.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `designation` | number | none | Reflexed designation | 221, 231, 241 or 251 |
| `design_cl` | number | none | Design lift | (0,2] |
| `t` | number | chord | Thickness ratio | (0,1] |
| `x` | number | chord | Position | [0,1] for reflexed; (0,1] for 6-series |
| `te` | number | none | Trailing edge | 0 open or 1 closed |

**Result:** One row of values. Coordinates use chord units; slopes and constants have no units.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.NACA5_REFLEX_SURFACE(221, 0.3, 0.12, 0.5, 0)` gives:

```text
0.501094420221 0.060603455176 0.498905579779 -0.045254421740
```

**Method:** The Rust NACA section equations through WebAssembly.

### `NACA6_MEAN_LINE`

**In plain words:** Gives the mean-line height and slope.

**Call:** `=AEROBASIC.NACA6_MEAN_LINE(0.5, 0.3, 0.5)`.

**Inputs:** All numeric inputs must be finite.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `a` | number | none | Loaded chord fraction | [0,1) |
| `design_cl` | number | none | Design lift | (0,2] |
| `x` | number | chord | Position | [0,1] for reflexed; (0,1] for 6-series |

**Result:** One row of values. Coordinates use chord units; slopes and constants have no units.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.NACA6_MEAN_LINE(0.5, 0.3, 0.5)` gives:

```text
0.022063560015 -0.015915494309
```

**Method:** The Rust NACA section equations through WebAssembly.

### `NACA6_MEAN_LINE_G_H`

**In plain words:** Gives the 6-series constants.

**Call:** `=AEROBASIC.NACA6_MEAN_LINE_G_H(0.5)`.

**Inputs:** All numeric inputs must be finite.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `a` | number | none | Loaded chord fraction | [0,1) |

**Result:** One row of values. Coordinates use chord units; slopes and constants have no units.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.NACA6_MEAN_LINE_G_H(0.5)` gives:

```text
-0.201713204860 -0.500000000000
```

**Method:** The Rust NACA section equations through WebAssembly.

### `NACA6_THICKNESS`

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Call:** `=AEROBASIC.NACA6_THICKNESS(64, 0.12, 0.4)`.

**Inputs:** All numeric inputs must be finite. `family` is the number 63, 64, 65 or 66.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `family` | number | none | Family number | 63, 64, 65 or 66 |
| `t` | number | chord | Thickness over chord | [0.06,0.21] |
| `x` | number | chord | Position | [0,1] |

**Result:** One row: the half thickness in chord units and the slope.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.NACA6_THICKNESS(64, 0.12, 0.4)` gives:

```text
0.059817098195 -0.016580628246
```

**Method:** The Rust NACA section equations through WebAssembly.

### `NACA6_THICKNESS_MAX`

**In plain words:** Gives the chord place of the largest thickness of a 6-series family at t = 0.12.

**Call:** `=AEROBASIC.NACA6_THICKNESS_MAX(64)`.

**Inputs:** All numeric inputs must be finite. `family` is the number 63, 64, 65 or 66.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `family` | number | none | Family number | 63, 64, 65 or 66 |

**Result:** One number: the place in chord units.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.NACA6_THICKNESS_MAX(64)` gives:

```text
0.376997296376
```

**Method:** The Rust NACA section equations through WebAssembly.

### `NACA6_LEADING_EDGE_RADIUS`

**In plain words:** Gives the leading edge radius of a 6-series section.

**Call:** `=AEROBASIC.NACA6_LEADING_EDGE_RADIUS(63, 0.09)`.

**Inputs:** All numeric inputs must be finite. `family` is the number 63, 64, 65 or 66.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `family` | number | none | Family number | 63, 64, 65 or 66 |
| `t` | number | chord | Thickness over chord | [0.06,0.21] |

**Result:** One number: the radius in chord units.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.NACA6_LEADING_EDGE_RADIUS(63, 0.09)` gives:

```text
0.005994615953
```

**Method:** The Rust NACA section equations through WebAssembly.

### `NACA6_SURFACE`

**In plain words:** Gives upper and lower surface points of a 6-series section with the mean line of `NACA6_MEAN_LINE`.

**Call:** `=AEROBASIC.NACA6_SURFACE(64, 0.12, 1, 0.4, 0.3)`.

**Inputs:** All numeric inputs must be finite. `family` is the number 63, 64, 65 or 66.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `family` | number | none | Family number | 63, 64, 65 or 66 |
| `t` | number | chord | Thickness over chord | [0.06,0.21] |
| `a` | number | none | Loaded chord fraction | [0,1] |
| `design_cl` | number | none | Design lift coefficient | (0,2] |
| `x` | number | chord | Position | (0,1] |

**Result:** One row: xu, yu, xl, yl in chord units.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.NACA6_SURFACE(64, 0.12, 1, 0.4, 0.3)` gives:

```text
0.298424447685 0.077862402094 0.301575552315 -0.038973572801
```

**Method:** The Rust NACA section equations through WebAssembly.

### `STANDARD_ATMOSPHERE`

**In plain words:** Gives the 1976 standard atmosphere at a geopotential altitude.

**Call:** `=AEROBASIC.STANDARD_ATMOSPHERE(h)`.

**Inputs:** All inputs must be finite numbers.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `h` | number | m | Geopotential altitude | [-5000, 84852] |

**Result:** One row: temperature in K, pressure in Pa, density in kg/m^3, speed of sound in m/s.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.STANDARD_ATMOSPHERE(11000)` gives:

```text
216.650000000000 22632.063973462919 0.363917775912 295.069597353904
```

**Method:** The Rust atmosphere module through WebAssembly. See [the note](expansion/standard-atmosphere.md).

### `GEOPOTENTIAL_ALTITUDE`

**In plain words:** Turns a geometric altitude into a geopotential altitude.

**Call:** `=AEROBASIC.GEOPOTENTIAL_ALTITUDE(z, r0)`.

**Inputs:** All inputs must be finite numbers.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `z` | number | m | Geometric altitude | Above -r0 |
| `r0` | number | m | Earth radius | Above 0 |

**Result:** A scalar in m.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.GEOPOTENTIAL_ALTITUDE(10000, 6356766)` gives:

```text
9984.293438772525
```

**Method:** The Rust atmosphere module through WebAssembly. See [the note](expansion/standard-atmosphere.md).

### `GEOMETRIC_ALTITUDE`

**In plain words:** Turns a geopotential altitude into a geometric altitude.

**Call:** `=AEROBASIC.GEOMETRIC_ALTITUDE(h, r0)`.

**Inputs:** All inputs must be finite numbers.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `h` | number | m | Geopotential altitude | Below r0 |
| `r0` | number | m | Earth radius | Above 0 |

**Result:** A scalar in m.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.GEOMETRIC_ALTITUDE(9984, 6356766)` gives:

```text
9999.705637282012
```

**Method:** The Rust atmosphere module through WebAssembly. See [the note](expansion/standard-atmosphere.md).

### `PRESSURE_ALTITUDE`

**In plain words:** Gives the standard altitude of a static pressure.

**Call:** `=AEROBASIC.PRESSURE_ALTITUDE(p)`.

**Inputs:** All inputs must be finite numbers.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `p` | number | Pa | Static pressure | Inside the model range |

**Result:** A scalar in m.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.PRESSURE_ALTITUDE(50000)` gives:

```text
5574.437474514709
```

**Method:** The Rust atmosphere module through WebAssembly. See [the note](expansion/standard-atmosphere.md).

### `DENSITY_ALTITUDE`

**In plain words:** Gives the standard altitude of an air density.

**Call:** `=AEROBASIC.DENSITY_ALTITUDE(rho)`.

**Inputs:** All inputs must be finite numbers.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `rho` | number | kg/m^3 | Air density | Inside the model range |

**Result:** A scalar in m.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.DENSITY_ALTITUDE(0.5)` gives:

```text
8416.810744153723
```

**Method:** The Rust atmosphere module through WebAssembly. See [the note](expansion/standard-atmosphere.md).

### `PRANDTL_GLAUERT`

**In plain words:** Corrects an incompressible coefficient for Mach number.

**Call:** `=AEROBASIC.PRANDTL_GLAUERT(value, mach)`.

**Inputs:** All inputs must be finite numbers.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `value` | number | 1 | Incompressible coefficient | Finite |
| `mach` | number | 1 | Mach number | Below 1 |

**Result:** A dimensionless scalar.

**Errors:** Invalid inputs give `#NUM!`; other failures give `#VALUE!`.

**Example:** `=AEROBASIC.PRANDTL_GLAUERT(0.5, 0.6)` gives:

```text
0.625000000000
```

**Method:** The Rust atmosphere module through WebAssembly. See [the note](expansion/standard-atmosphere.md).

### `IMPACT_PRESSURE_GAMMA`
**In plain words:** Gives the impact pressure for a gas with your own ratio of specific heats.
**Call:** `=AEROBASIC.IMPACT_PRESSURE_GAMMA(mach, static_pressure, gamma)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |
| `gamma` | number | 1 | Ratio of specific heats | Above 1 |

**Result:** A number in Pa scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.IMPACT_PRESSURE_GAMMA(0.8, 26436, 1.4)` gives `13861.452492692419`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `IMPACT_PRESSURE`
**In plain words:** Gives the impact pressure (total minus static pressure) of air at a Mach number.
**Call:** `=AEROBASIC.IMPACT_PRESSURE(mach, static_pressure)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |

**Result:** A number in Pa scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.IMPACT_PRESSURE(0.8, 26436)` gives `13861.452492692419`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `MACH_FROM_IMPACT_PRESSURE_GAMMA`
**In plain words:** Gives the Mach number from the impact pressure for a gas with your own gamma.
**Call:** `=AEROBASIC.MACH_FROM_IMPACT_PRESSURE_GAMMA(qc, static_pressure, gamma)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `qc` | number | Pa | Impact pressure | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |
| `gamma` | number | 1 | Ratio of specific heats | Above 1 |

**Result:** A dimensionless scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.MACH_FROM_IMPACT_PRESSURE_GAMMA(13861.452492692433, 26436, 1.4)` gives `0.800000000000`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `MACH_FROM_IMPACT_PRESSURE`
**In plain words:** Gives the Mach number from the impact pressure and the static pressure.
**Call:** `=AEROBASIC.MACH_FROM_IMPACT_PRESSURE(qc, static_pressure)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `qc` | number | Pa | Impact pressure | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |

**Result:** A dimensionless scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.MACH_FROM_IMPACT_PRESSURE(13861.452492692433, 26436)` gives `0.800000000000`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `CAS_FROM_MACH`
**In plain words:** Gives the calibrated airspeed from the Mach number and the static pressure.
**Call:** `=AEROBASIC.CAS_FROM_MACH(mach, static_pressure, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.CAS_FROM_MACH(0.8, 26436)` gives `146.984377336469`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `MACH_FROM_CAS`
**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.
**Call:** `=AEROBASIC.MACH_FROM_CAS(cas, static_pressure, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | number | m/s | Calibrated airspeed | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A dimensionless scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.MACH_FROM_CAS(146.98, 26436)` gives `0.799978412279`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `TAS_FROM_MACH`
**In plain words:** Gives the true airspeed from the Mach number and the static temperature.
**Call:** `=AEROBASIC.TAS_FROM_MACH(mach, temperature, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `temperature` | number | K | Static temperature | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.TAS_FROM_MACH(0.8, 288.15)` gives `272.235286229548`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `MACH_FROM_TAS`
**In plain words:** Gives the Mach number from the true airspeed and the static temperature.
**Call:** `=AEROBASIC.MACH_FROM_TAS(tas, temperature, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `tas` | number | m/s | True airspeed | At least 0 |
| `temperature` | number | K | Static temperature | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A dimensionless scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.MACH_FROM_TAS(272.2, 288.15)` gives `0.799896306669`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `CAS_FROM_TAS`
**In plain words:** Gives the calibrated airspeed from the true airspeed, static pressure and static temperature.
**Call:** `=AEROBASIC.CAS_FROM_TAS(tas, static_pressure, temperature, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `tas` | number | m/s | True airspeed | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |
| `temperature` | number | K | Static temperature | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.CAS_FROM_TAS(200, 26436, 223.15)` gives `120.754447979328`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `TAS_FROM_CAS`
**In plain words:** Gives the true airspeed from the calibrated airspeed, static pressure and static temperature.
**Call:** `=AEROBASIC.TAS_FROM_CAS(cas, static_pressure, temperature, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | number | m/s | Calibrated airspeed | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |
| `temperature` | number | K | Static temperature | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.TAS_FROM_CAS(150, 26436, 223.15)` gives `244.013292310935`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `EAS_FROM_MACH`
**In plain words:** Gives the equivalent airspeed from the Mach number and the static pressure.
**Call:** `=AEROBASIC.EAS_FROM_MACH(mach, static_pressure, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.EAS_FROM_MACH(0.8, 26436)` gives `139.054158651254`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `EAS_FROM_TAS`
**In plain words:** Gives the equivalent airspeed from the true airspeed and the air density.
**Call:** `=AEROBASIC.EAS_FROM_TAS(tas, density, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `tas` | number | m/s | True airspeed | At least 0 |
| `density` | number | kg/m^3 | Air density | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.EAS_FROM_TAS(200, 0.4135)` gives `116.198322363970`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `TAS_FROM_EAS`
**In plain words:** Gives the true airspeed from the equivalent airspeed and the air density.
**Call:** `=AEROBASIC.TAS_FROM_EAS(eas, density, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `eas` | number | m/s | Equivalent airspeed | At least 0 |
| `density` | number | kg/m^3 | Air density | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.TAS_FROM_EAS(130, 0.4135)` gives `223.755381928490`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `EAS_FROM_CAS`
**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.
**Call:** `=AEROBASIC.EAS_FROM_CAS(cas, static_pressure, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | number | m/s | Calibrated airspeed | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.EAS_FROM_CAS(150, 26436)` gives `141.632824586113`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `DYNAMIC_PRESSURE_GAMMA`
**In plain words:** Gives the dynamic pressure for a gas with your own gamma.
**Call:** `=AEROBASIC.DYNAMIC_PRESSURE_GAMMA(mach, static_pressure, gamma)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |
| `gamma` | number | 1 | Ratio of specific heats | Above 1 |

**Result:** A number in Pa scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.DYNAMIC_PRESSURE_GAMMA(0.8, 26436, 1.4)` gives `11843.328000000000`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `DYNAMIC_PRESSURE`
**In plain words:** Gives the dynamic pressure, (gamma/2) P M^2, from the Mach number and the static pressure.
**Call:** `=AEROBASIC.DYNAMIC_PRESSURE(mach, static_pressure)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |

**Result:** A number in Pa scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.DYNAMIC_PRESSURE(0.8, 26436)` gives `11843.328000000000`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `DYNAMIC_PRESSURE_FROM_TAS`
**In plain words:** Gives the dynamic pressure, rho V^2 / 2, from the density and the true airspeed.
**Call:** `=AEROBASIC.DYNAMIC_PRESSURE_FROM_TAS(tas, density, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `tas` | number | m/s | True airspeed | At least 0 |
| `density` | number | kg/m^3 | Air density | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in Pa scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.DYNAMIC_PRESSURE_FROM_TAS(200, 0.4135)` gives `8269.999999999998`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `COMPRESSIBILITY_RATIO`
**In plain words:** Gives the ratio of the impact pressure to the dynamic pressure at a Mach number.
**Call:** `=AEROBASIC.COMPRESSIBILITY_RATIO(mach)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |

**Result:** A dimensionless scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.COMPRESSIBILITY_RATIO(0.8)` gives `1.170401807051`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `TOTAL_TEMPERATURE`
**In plain words:** Gives the total temperature from the static temperature, the Mach number and the recovery factor.
**Call:** `=AEROBASIC.TOTAL_TEMPERATURE(static_temperature, mach, recovery_factor)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `static_temperature` | number | K | Static temperature | Above 0 |
| `mach` | number | 1 | Mach number | At least 0 |
| `recovery_factor` | number | 1 | Recovery factor | 0 to 1 |

**Result:** A number in K scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.TOTAL_TEMPERATURE(223.15, 0.8, 1)` gives `251.713200000000`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `STATIC_TEMPERATURE`
**In plain words:** Gives the static temperature from the total temperature, the Mach number and the recovery factor.
**Call:** `=AEROBASIC.STATIC_TEMPERATURE(total_temperature, mach, recovery_factor)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `total_temperature` | number | K | Total temperature | Above 0 |
| `mach` | number | 1 | Mach number | At least 0 |
| `recovery_factor` | number | 1 | Recovery factor | 0 to 1 |

**Result:** A number in K scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.STATIC_TEMPERATURE(255.2, 0.8, 1)` gives `226.241134751773`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `KNOTS_TO_MS`
**In plain words:** Turns a speed in knots into metres per second (1852/3600).
**Call:** `=AEROBASIC.KNOTS_TO_MS(knots)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `knots` | number | kt | Speed | At least 0 |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.KNOTS_TO_MS(100)` gives `51.444444444444`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `FEET_TO_M`
**In plain words:** Turns a length in feet into metres (0.3048).
**Call:** `=AEROBASIC.FEET_TO_M(feet)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `feet` | number | ft | Length | Finite |

**Result:** A number in m scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.FEET_TO_M(10000)` gives `3048.000000000000`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `IMPACT_PRESSURE_AT_ALTITUDE`
**In plain words:** Gives the impact pressure at a Mach number and a geopotential altitude of the standard air.
**Call:** `=AEROBASIC.IMPACT_PRESSURE_AT_ALTITUDE(mach, altitude)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `altitude` | number | m | Geopotential altitude | Inside the standard air |

**Result:** A number in Pa scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.IMPACT_PRESSURE_AT_ALTITUDE(0.8, 10000)` gives `13861.592802832076`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `CAS_FROM_MACH_AT_ALTITUDE`
**In plain words:** Gives the calibrated airspeed at a Mach number and an altitude of the standard air.
**Call:** `=AEROBASIC.CAS_FROM_MACH_AT_ALTITUDE(mach, altitude, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `altitude` | number | m | Geopotential altitude | Inside the standard air |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.CAS_FROM_MACH_AT_ALTITUDE(0.8, 10000)` gives `146.985088396063`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `MACH_FROM_CAS_AT_ALTITUDE`
**In plain words:** Gives the Mach number from the calibrated airspeed at an altitude of the standard air.
**Call:** `=AEROBASIC.MACH_FROM_CAS_AT_ALTITUDE(cas, altitude, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | number | m/s | Calibrated airspeed | At least 0 |
| `altitude` | number | m | Geopotential altitude | Inside the standard air |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A dimensionless scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.MACH_FROM_CAS_AT_ALTITUDE(150, 10000)` gives `0.814831907852`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `TAS_FROM_MACH_AT_ALTITUDE`
**In plain words:** Gives the true airspeed at a Mach number and an altitude of the standard air.
**Call:** `=AEROBASIC.TAS_FROM_MACH_AT_ALTITUDE(mach, altitude, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `altitude` | number | m | Geopotential altitude | Inside the standard air |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.TAS_FROM_MACH_AT_ALTITUDE(0.8, 10000)` gives `239.570616212554`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `TAS_FROM_CAS_AT_ALTITUDE`
**In plain words:** Gives the true airspeed from the calibrated airspeed at an altitude of the standard air.
**Call:** `=AEROBASIC.TAS_FROM_CAS_AT_ALTITUDE(cas, altitude, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | number | m/s | Calibrated airspeed | At least 0 |
| `altitude` | number | m | Geopotential altitude | Inside the standard air |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.TAS_FROM_CAS_AT_ALTITUDE(150, 10000)` gives `244.012227842152`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `CAS_FROM_TAS_AT_ALTITUDE`
**In plain words:** Gives the calibrated airspeed from the true airspeed at an altitude of the standard air.
**Call:** `=AEROBASIC.CAS_FROM_TAS_AT_ALTITUDE(tas, altitude, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `tas` | number | m/s | True airspeed | At least 0 |
| `altitude` | number | m | Geopotential altitude | Inside the standard air |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.CAS_FROM_TAS_AT_ALTITUDE(200, 10000)` gives `120.755040598684`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `EAS_FROM_CAS_AT_ALTITUDE`
**In plain words:** Gives the equivalent airspeed from the calibrated airspeed at an altitude of the standard air.
**Call:** `=AEROBASIC.EAS_FROM_CAS_AT_ALTITUDE(cas, altitude, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | number | m/s | Calibrated airspeed | At least 0 |
| `altitude` | number | m | Geopotential altitude | Inside the standard air |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A number in m/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.EAS_FROM_CAS_AT_ALTITUDE(150, 10000)` gives `141.632923557535`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `DYNAMIC_PRESSURE_AT_ALTITUDE`
**In plain words:** Gives the dynamic pressure at a Mach number and an altitude of the standard air.
**Call:** `=AEROBASIC.DYNAMIC_PRESSURE_AT_ALTITUDE(mach, altitude)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `altitude` | number | m | Geopotential altitude | Inside the standard air |

**Result:** A number in Pa scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.DYNAMIC_PRESSURE_AT_ALTITUDE(0.8, 10000)` gives `11843.447882025825`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `SUTHERLAND_VISCOSITY`
**In plain words:** Gives the dynamic viscosity of a gas at a temperature with the law of Sutherland.
**Call:** `=AEROBASIC.SUTHERLAND_VISCOSITY(t, mu_ref, t_ref, s)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `t` | number | K | Temperature | Above 0 |
| `mu_ref` | number | Pa s | Reference viscosity | Above 0 |
| `t_ref` | number | K | Reference temperature | Above 0 |
| `s` | number | K | Sutherland temperature | Above 0 |

**Result:** A number in Pa s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.SUTHERLAND_VISCOSITY(300, 1.716e-5, 273.15, 110.4)` gives `0.000018459163`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `KINEMATIC_VISCOSITY`
**In plain words:** Gives the kinematic viscosity, the dynamic viscosity divided by the density.
**Call:** `=AEROBASIC.KINEMATIC_VISCOSITY(mu, density)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mu` | number | Pa s | Dynamic viscosity | Above 0 |
| `density` | number | kg/m^3 | Air density | Above 0 |

**Result:** A number in m^2/s scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.KINEMATIC_VISCOSITY(1.8e-5, 1.2)` gives `0.000015000000`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `REYNOLDS_NUMBER`
**In plain words:** Gives the Reynolds number from the density, speed, length and dynamic viscosity.
**Call:** `=AEROBASIC.REYNOLDS_NUMBER(density, speed, length, mu, [unit])`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `density` | number | kg/m^3 | Air density | Above 0 |
| `speed` | number | m/s | Airspeed | At least 0 |
| `length` | number | m | Length | Above 0 |
| `mu` | number | Pa s | Dynamic viscosity | Above 0 |
| `unit` | text | | Speed unit text kt, m/s, km/h or mph; empty means m/s | Optional |

**Result:** A dimensionless scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.REYNOLDS_NUMBER(1.2, 50, 1.5, 1.8e-5)` gives `5000000.000000000000`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### `REYNOLDS_PER_LENGTH`
**In plain words:** Gives the Reynolds number per metre at a Mach number, static pressure, temperature and dynamic viscosity.
**Call:** `=AEROBASIC.REYNOLDS_PER_LENGTH(mach, static_pressure, temperature, mu)`. **Inputs:** finite numbers in SI units.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | number | 1 | Mach number | At least 0 |
| `static_pressure` | number | Pa | Static pressure | Above 0 |
| `temperature` | number | K | Static temperature | Above 0 |
| `mu` | number | Pa s | Dynamic viscosity | Above 0 |

**Result:** A number in 1/m scalar. **Errors:** An input outside its limits gives `#NUM!`. **Example:** `=AEROBASIC.REYNOLDS_PER_LENGTH(0.8, 26436, 223.15, 1.45e-5)` gives `6818709.692299133167`. **Method:** The Rust airspeed and viscosity modules through WebAssembly. See [the note](expansion/airspeed-conversions-and-viscosity-rs.md).

### Speed unit text
A speed form takes the last argument `unit`: `kt` (1852/3600 m/s), `m/s`, `km/h` (1/3.6 m/s) or `mph` (0.44704 m/s). An empty `unit` means m/s. An unknown text gives `#NUM!`. Example: `=AEROBASIC.CAS_FROM_MACH(0.8, 26436, "kt")` gives `285.714772360306`.

## Errors

The add-in maps an error of the library to an Excel error:

| Library status | Excel error |
|---|---|
| invalid input, not finite | `#NUM!` |
| any other status (for example a singular system) | `#VALUE!` |

The message of the error is the text of the library: the code, the input name and the reason. Excel shows it when you point at the error cell. A wrong value of `te` or `n`, a wrong range shape and a wrong count are `#NUM!` with the argument name in the message.

## Number types

The C `_ratio` and `_i64` forms are not worksheet functions: the forms of this language come with its own task. This applies only when the C header also has the plain function.

All functions use double precision (64 bits). There is no single-precision function in Excel. Angles are in radians. All lengths of airfoil shapes are fractions of the chord.

## Accuracy

The add-in does no math of its own. It calls the library through WebAssembly, so a result is the same as the result of the library in other languages. The examples on this page show 12 significant digits.

## Uncertainty

Use this section when your inputs are measured numbers. The formulas above do not change: an existing formula gives the same result as before.

A cell holds one number, so the name of a function cannot accept a number with a standard deviation. For each function that takes real inputs there is a second function with `_U` at the end. It takes the inputs in the same order as the plain function, then one standard deviation for each input in the same order. An exact choice (`te`, `n`, `designation`) has no standard deviation. An empty standard deviation cell counts as 0, and a standard deviation of 0 means an exact input. A standard deviation has the unit of its input; for a temperature it is a difference.

| Plain formula | Formula with standard deviations |
|---|---|
| `=AEROBASIC.NACA4_THICKNESS(0.12, 0.3, 0)` gives `0.060017266394` | `=AEROBASIC.NACA4_THICKNESS_U(0.12, 0.3, 0, 0.001, 0.01)` gives one row: `0.060017266394`, `0.000500144491`, and an empty note |

The result of a `_U` function is one row for each output with three cells: value, std_dev and note. The value has the same bits as the result of the plain function. The note cell is empty, or it holds `near_limit: ` and the name of the input, when the nominal value plus or minus 2 standard deviations leaves the range of that input. A nominal value outside the range is an error, as in the plain call. When an output has no reliable standard deviation, its first two cells are `#N/A` and its note cell holds the reason; the other outputs are normal. A refused call, for example a negative or not finite standard deviation, shows `#NUM!` and the message names `std_dev`.

The `_U` functions are: `NACA4_THICKNESS_U`, `NACA4_CAMBER_U`, `NACA4_SURFACE_U`, `NACA4_THICKNESS_MAX_U`, `JOUKOWSKI_POINT_U`, `JOUKOWSKI_LIFT_U`, `JOUKOWSKI_CP_U`, `ELLIPTIC_WING_U`, `NACA5_CONSTANTS_U`, `NACA5_CAMBER_U`, `NACA5_SURFACE_U`, `NACA5_REFLEX_CAMBER_U`, `NACA5_REFLEX_SURFACE_U`, `NACA6_MEAN_LINE_U`, `NACA6_MEAN_LINE_G_H_U`, `THIN_NACA4_U`, `THIN_NACA4_FOURIER_U`, `THWAITES_LAMBDA_U`, `THWAITES_L_CB_U`, `THWAITES_H_CB_U`, `KP_DELTA_STAR_RATIO_U`, `KP_THETA_RATIO_U`, `KP_WALL_SHEAR_PARAMETER_U`, `HEAD_H1_CB_U`, `HEAD_ENTRAINMENT_F_CB_U`, `LUDWIEG_TILLMANN_CF_U`, `MACH_FROM_IMPACT_PRESSURE_U`, `CAS_FROM_MACH_U`, `TAS_FROM_CAS_U` and `TOTAL_TEMPERATURE_U`. The four airspeed `_U` functions work in SI units (m/s, Pa, K) and have no unit text argument. Each function that the uncertainty scope marks as in scope exists in Excel, so no function is left out. Functions with ranges or work counts (for example `LIFTING_LINE`, `VLM` and `SOLVE_DENSE`) have no `_U` form.

## Release notes

Version 0.1: the first release of the Excel add-in, with 18 functions. Nothing is published yet.

## Help

If a function gives an error you do not expect, point at the error cell and read the message. Then check the inputs against the Limits column of the function. For other questions, see [justanyone.com](https://justanyone.com).

## Technical notes

- One shared runtime page (`excel/src/functions.html`) loads the wasm module once and calls `setEngine` with it. `excel/src/register.ts` associates every function with its id.
- `excel/generated/functions.json` is generated from the JSDoc of `excel/src/functions.ts` by `node excel/tools/addin.mjs functions-json`. The gate checks it with `--check`.
- The Rust code is the library in `src/`, reached through the C ABI of `wasm/` and the JavaScript wrapper `wasm/js/aero-basic.js` (see `docs/wasm.md`).
- These steps are owner steps. The gate does not run them, except the build: build, serve over HTTPS on `localhost:3000`, and upload the manifest. The online `office-addin-manifest validate` check is an owner check.
- The gate runs these steps: the check of `functions.json`, `tsc --strict --noEmit`, eslint with typescript-eslint strict and `prettier --check`, the manifest check, the Node tests `excel/tests/*.test.ts` over the wasm module and the add-in build. The host tools are in a prefix that the gate never installs:

```text
npm install --prefix ~/.local/share/ricemath-js-tools typescript eslint typescript-eslint prettier @types/node
```

A lint exception is written only as `// eslint-disable-next-line <rule> -- <reason>`.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
