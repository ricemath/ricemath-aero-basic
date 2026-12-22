# @ricemath/aero-basic, for JavaScript and TypeScript

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github. <<cut 1716 chars by kit>>

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model g <<cut 473 chars by kit>>

This package gives the library to JavaScript and TypeScript. It wraps the WebAssembly module of the Rust crate `ricemath-aero-basic`. The JavaScript wrapper computes nothing: every number comes from the packaged `aero-basic.wasm` file. The  <<cut 57 chars by kit>>

## Install

```sh
npm install @ricemath/aero-basic
```

- Version: 0.1.0, on npm since 2026-12-10.
- Platforms: Node 22 or later, and browsers that run WebAssembly.
- The package is an ES module only. Use `import`, not `require`.

```js
import { load, STATUS, AeroBasicError } from '@ricemath/aero-basic';
```

## Quick start

Node: save this program as `example.mjs` and run `node example.mjs`. Each `// Output:` comment shows one printed line.

```js
import { load } from '@ricemath/aero-basic';

const m = await load(); // no argument: loads the packaged aero-basic.wasm

// Half thickness of a 12 percent section at x = 0.3, open trailing edge (0).
console.log(m.f64.naca4Thickness(0.12, 0.3, 0));
// Output: 0.06001726639397028

// Joukowski airfoil: offsets 0.1 and 0.1, incidence 0.05 rad.
const { cl, chord } = m.f64.joukowskiLift(0.1, 0.1, 0.05);
console.log(cl, chord);
// Output: 0.9648586919904191 4.033604192910891
```

A wrong input throws an `AeroBasicError`:

```js
import { load, AeroBasicError } from '@ricemath/aero-basic';

const m = await load();
try {
  m.f64.naca4Thickness(0, 0.3, 0);
} catch (e) {
  if (!(e instanceof AeroBasicError)) throw e;
  console.log(e.code, e.input, e.reason);
  // Output: invalid_input t must be finite and greater than 0
}
```

Browser: with no argument, `load()` finds `aero-basic.wasm` next to `aero-basic.js`. It makes the address with `new URL('aero-basic.wasm', import.meta.url)` and reads the file with `fetch`. Serve the two files from the same folder.

```js
import { load } from '@ricemath/aero-basic';

const m = await load();
console.log(m.version);
```

A bundler can move the `.wasm` file. Then give `load` the bytes of the file, or a `WebAssembly.Module`. Replace the address with the address that your server uses.

```js
import { load } from '@ricemath/aero-basic';

const response = await fetch('/assets/aero-basic.wasm');
const m = await load(await response.arrayBuffer());
```

```js
import { load } from '@ricemath/aero-basic';

const module = await WebAssembly.compileStreaming(fetch('/assets/aero-basic.wasm'));
const m = await load(module);
```

`compileStreaming` needs the server to send the content type `application/wasm`.

## Functions

The package exports `load`, `STATUS` and `AeroBasicError`. `load(source?)` gives an object with `version`, `exports`, `functionNames`, `f64` and `f32`. `f64` calculates in double precision and `f32` in single precision. Each function below  <<cut 92 chars by kit>>

| Function | Content |
|---|---|
| [`naca4Thickness`](#naca4_thickness) | Tells you how thick a NACA 4-digit airfoil is at one place along the chord. |
| [`naca4Camber`](#naca4_camber) | Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. |
| [`naca4Surface`](#naca4_surface) | Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. |
| [`naca4ThicknessMax`](#naca4_thickness_max) | Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. |
| [`naca5Constants`](#naca5_constants) | Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. |
| [`naca5Camber`](#naca5_camber) | Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. |
| [`naca5Surface`](#naca5_surface) | Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. |
| [`thinNaca4`](#thin_naca4) | Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. |
| [`thinNaca4Fourier`](#thin_naca4_fourier) | Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. |
| [`joukowskiPoint`](#joukowski_point) | Gives you one point on the outline of a Joukowski airfoil. |
| [`joukowskiLift`](#joukowski_lift) | Tells you the exact lift of a Joukowski airfoil at one angle of attack. |
| [`joukowskiCp`](#joukowski_cp) | Tells you the exact pressure on the surface of a Joukowski airfoil at one point. |
| [`naca4Nodes`](#naca4_nodes) | Makes the list of corner points of a NACA 4-digit airfoil for a panel method. |
| [`hessSmith`](#hess_smith) | Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. |
| [`liftingLine`](#lifting_line) | Tells you the lift and the induced drag of a straight wing with a taper and a twist. |
| [`ellipticWing`](#elliptic_wing) | Tells you the lift and the induced drag of a wing that has an elliptic lift spread. |
| [`vlm`](#vlm) | Tells you the lift and the induced drag of a flat wing that can taper and sweep back. |
| [`thwaitesTheta`](#thwaites_theta) | Tells you how thick the boundary layer is along a surface, from the speed of the flow at the edge of the layer. |
| [`thwaitesLambda`](#thwaites_lambda) | Tells you the pressure-gradient parameter of the Thwaites method at one place. |
| [`thwaitesLCb`](#thwaites_l_cb) | Gives you the shear number of the Thwaites method for a pressure-gradient parameter. |
| [`thwaitesHCb`](#thwaites_h_cb) | Gives you the shape factor of a laminar boundary layer for a pressure-gradient parameter. |
| [`kpDeltaStarRatio`](#kp_delta_star_ratio) | Gives you the displacement thickness divided by the layer thickness for the quartic profile of Karman and Pohlhausen. |
| [`kpThetaRatio`](#kp_theta_ratio) | Gives you the momentum thickness divided by the layer thickness for the quartic profile of Karman and Pohlhausen. |
| [`kpWallShearParameter`](#kp_wall_shear_parameter) | Gives you the wall shear of the quartic profile of Karman and Pohlhausen, in a form with no unit. |
| [`headH1Cb`](#head_h1_cb) | Gives you the entrainment shape parameter of a turbulent boundary layer from its shape factor. |
| [`headEntrainmentFCb`](#head_entrainment_f_cb) | Gives you the entrainment rate of a turbulent boundary layer from its shape parameter H1. |
| [`ludwiegTillmannCf`](#ludwieg_tillmann_cf) | Gives you the skin-friction coefficient of a turbulent boundary layer. |
| [`solveDense`](#solve_dense) | Solves a set of linear equations. |
| `call(name, args)` | Calls a function by its name in `functionNames` and gives a list. |

The argument `te` is 0 (open trailing edge) or 1 (closed). The angle of attack and all angles are in radians. Each section has the name of the Rust function in its heading, because the plain words are the same for every language: the JavaSc <<cut 25 chars by kit>>

### `naca4_thickness`

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

- **Call:** `m.f64.naca4Thickness(t, x, te)` gives `number`. TypeScript: `naca4Thickness(t: number, x: number, te: 0 | 1): number`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `t` | `number` | fraction of chord | Full thickness of the airfoil. | above 0, at most 1 |
  | `x` | `number` | fraction of chord | Place along the chord. | 0 to 1 |
  | `te` | `0 | 1` | none | Trailing edge: 0 is open, 1 is closed (sharp). | 0 or 1 |
- **Result:** `number`: the half thickness, as a fraction of the chord.
- **Errors:** `AeroBasicError` with `code` as below. `t` or `x` is not a finite number or is out of range.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.naca4Thickness(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It uses the polynomial that defines the NACA thickness.
- **Example:**

  ```js
  console.log(m.f64.naca4Thickness(0.12, 0.3, 0));
  console.log(m.f32.naca4Thickness(0.12, 0.3, 0));
  ```

  ```text
  0.06001726639397028
  0.060017265379428864
  ```

### `naca4_camber`

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

- **Call:** `m.f64.naca4Camber(m, p, x)` gives `{ yc: number; slope: number }`. TypeScript: `naca4Camber(m: number, p: number, x: number): { yc: number; slope: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `m` | `number` | fraction of chord | Largest camber (curve) of the mean line. | 0 to 0.5 |
  | `p` | `number` | fraction of chord | Place of the largest camber. | 0 up to but not 1; above 0 when `m` is above 0 |
  | `x` | `number` | fraction of chord | Place along the chord. | 0 to 1 |
- **Result:** `{ yc: number; slope: number }`. two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.
- **Errors:** `AeroBasicError` with `code` as below. `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.naca4Camber(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It uses two parabolas that join at the place of the largest camber.
- **Example:**

  ```js
  console.log(m.f64.naca4Camber(0.02, 0.4, 0.25));
  console.log(m.f32.naca4Camber(0.02, 0.4, 0.25));
  ```

  ```text
  { yc: 0.017187499999999998, slope: 0.0375 }
  { yc: 0.01718749850988388, slope: 0.03749999776482582 }
  ```

### `naca4_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre li <<cut 3 chars by kit>>

- **Call:** `m.f64.naca4Surface(m, p, t, x, te)` gives `{ xu, yu, xl, yl: number }`. TypeScript: `naca4Surface(m: number, p: number, t: number, x: number, te: 0 | 1): { xu, yu, xl, yl: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `m` | `number` | fraction of chord | Largest camber (curve) of the mean line. | 0 to 0.5 |
  | `p` | `number` | fraction of chord | Place of the largest camber. | 0 up to but not 1; above 0 when `m` is above 0 |
  | `t` | `number` | fraction of chord | Full thickness of the airfoil. | above 0, at most 1 |
  | `x` | `number` | fraction of chord | Place along the chord. | 0 to 1 |
  | `te` | `0 | 1` | none | Trailing edge: 0 is open, 1 is closed (sharp). | 0 or 1 |
- **Result:** `{ xu, yu, xl, yl: number }`. four numbers in chord units: top x, top y, bottom x and bottom y.
- **Errors:
KIT NOTE, NOT FILE CONTENT: this output was shortened by the kit; the file on disk is whole; show a part with sed -n A,Bp FILE (kit removed 46996 bytes)
