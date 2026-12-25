# @ricemath/aero-basic, for JavaScript and TypeScript

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#perl) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#ada) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#fortran) | [MATLAB and Octave (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#matlab) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#excel) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model glider, a drone wing or a wind turbine blade needs to know the outline of the wing and how much lift it gives. This library gives you the outline and the lift from a few numbers. For example, you give the thickness and the curve of a standard wing shape, and the library gives you the points of its top and bottom surface. Then you give the angle of the wing to the air, and the library tells you the lift. All the functions run without a network and without extra packages.

This package gives the library to JavaScript and TypeScript. It wraps the WebAssembly module of the Rust crate `ricemath-aero-basic`. The JavaScript wrapper computes nothing: every number comes from the packaged `aero-basic.wasm` file. The package has no dependency and includes type declarations.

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

The package exports `load`, `STATUS` and `AeroBasicError`. `load(source?)` gives an object with `version`, `exports`, `functionNames`, `f64` and `f32`. `f64` calculates in double precision and `f32` in single precision. Each function below is a member of both. The examples in the sections below run after `const m = await load();`.

| Function | Content |
|---|---|
| [`naca4Thickness`](#naca4_thickness) | Tells you how thick a NACA 4-digit airfoil is at one place along the chord. |
| [`naca4Camber`](#naca4_camber) | Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. |
| [`naca4Surface`](#naca4_surface) | Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. |
| [`naca4ThicknessMax`](#naca4_thickness_max) | Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. |
| [`naca5ReflexConstants`](#naca5_reflex_constants) | Gives the constants of a reflexed 5-digit mean line. |
| [`naca5ReflexCamber`](#naca5_reflex_camber) | Gives height and slope of a reflexed mean line. |
| [`naca5ReflexSurface`](#naca5_reflex_surface) | Gives upper and lower reflexed section points. |
| [`naca6MeanLine`](#naca6_mean_line) | Gives height and slope of a 6-series mean line. |
| [`naca6MeanLineGH`](#naca6_mean_line_g_h) | Gives the two 6-series mean-line constants. |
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
| [`standardAtmosphere`](#standard_atmosphere) | Gives you the temperature, pressure, density and speed of sound of the standard air at an altitude. |
| [`geopotentialAltitude`](#geopotential_altitude) | Turns a geometric altitude into the geopotential altitude. |
| [`geometricAltitude`](#geometric_altitude) | Turns a geopotential altitude into the geometric altitude. |
| [`pressureAltitude`](#pressure_altitude) | Gives you the altitude of the standard air at a pressure. |
| [`densityAltitude`](#density_altitude) | Gives you the altitude of the standard air at a density. |
| [`prandtlGlauert`](#prandtl_glauert) | Corrects a pressure coefficient or a lift slope for compressibility. |
| [`impactPressureGamma`](#impact_pressure_gamma) | Gives you the impact pressure for a gas with your own ratio of specific heats. |
| [`impactPressure`](#impact_pressure) | Gives you the impact pressure (total minus static pressure) of air at a Mach number. |
| [`machFromImpactPressureGamma`](#mach_from_impact_pressure_gamma) | Gives you the Mach number from the impact pressure for a gas with your own gamma. |
| [`machFromImpactPressure`](#mach_from_impact_pressure) | Gives you the Mach number from the impact pressure and the static pressure. |
| [`casFromMach`](#cas_from_mach) | Gives you the calibrated airspeed from the Mach number and the static pressure. |
| [`machFromCas`](#mach_from_cas) | Gives you the Mach number from the calibrated airspeed and the static pressure. |
| [`tasFromMach`](#tas_from_mach) | Gives you the true airspeed from the Mach number and the static temperature. |
| [`machFromTas`](#mach_from_tas) | Gives you the Mach number from the true airspeed and the static temperature. |
| [`casFromTas`](#cas_from_tas) | Gives you the calibrated airspeed from the true airspeed, static pressure and static temperature. |
| [`tasFromCas`](#tas_from_cas) | Gives you the true airspeed from the calibrated airspeed, static pressure and static temperature. |
| [`easFromMach`](#eas_from_mach) | Gives you the equivalent airspeed from the Mach number and the static pressure. |
| [`easFromTas`](#eas_from_tas) | Gives you the equivalent airspeed from the true airspeed and the air density. |
| [`tasFromEas`](#tas_from_eas) | Gives you the true airspeed from the equivalent airspeed and the air density. |
| [`easFromCas`](#eas_from_cas) | Gives you the equivalent airspeed from the calibrated airspeed and the static pressure. |
| [`dynamicPressureGamma`](#dynamic_pressure_gamma) | Gives you the dynamic pressure for a gas with your own gamma. |
| [`dynamicPressure`](#dynamic_pressure) | Gives you the dynamic pressure, (gamma/2) P M^2, from the Mach number and the static pressure. |
| [`dynamicPressureFromTas`](#dynamic_pressure_from_tas) | Gives you the dynamic pressure, rho V^2 / 2, from the density and the true airspeed. |
| [`compressibilityRatio`](#compressibility_ratio) | Gives you the ratio of the impact pressure to the dynamic pressure at a Mach number. |
| [`totalTemperature`](#total_temperature) | Gives you the total temperature from the static temperature, the Mach number and the recovery factor. |
| [`staticTemperature`](#static_temperature) | Gives you the static temperature from the total temperature, the Mach number and the recovery factor. |
| [`knotsToMs`](#knots_to_ms) | Turns a speed in knots into metres per second (1852/3600). |
| [`feetToM`](#feet_to_m) | Turns a length in feet into metres (0.3048). |
| [`impactPressureAtAltitude`](#impact_pressure_at_altitude) | Gives you the impact pressure at a Mach number and a geopotential altitude of the standard air. |
| [`casFromMachAtAltitude`](#cas_from_mach_at_altitude) | Gives you the calibrated airspeed at a Mach number and an altitude of the standard air. |
| [`machFromCasAtAltitude`](#mach_from_cas_at_altitude) | Gives you the Mach number from the calibrated airspeed at an altitude of the standard air. |
| [`tasFromMachAtAltitude`](#tas_from_mach_at_altitude) | Gives you the true airspeed at a Mach number and an altitude of the standard air. |
| [`tasFromCasAtAltitude`](#tas_from_cas_at_altitude) | Gives you the true airspeed from the calibrated airspeed at an altitude of the standard air. |
| [`casFromTasAtAltitude`](#cas_from_tas_at_altitude) | Gives you the calibrated airspeed from the true airspeed at an altitude of the standard air. |
| [`easFromCasAtAltitude`](#eas_from_cas_at_altitude) | Gives you the equivalent airspeed from the calibrated airspeed at an altitude of the standard air. |
| [`dynamicPressureAtAltitude`](#dynamic_pressure_at_altitude) | Gives you the dynamic pressure at a Mach number and an altitude of the standard air. |
| [`sutherlandViscosity`](#sutherland_viscosity) | Gives you the dynamic viscosity of a gas at a temperature with the law of Sutherland. |
| [`kinematicViscosity`](#kinematic_viscosity) | Gives you the kinematic viscosity, the dynamic viscosity divided by the density. |
| [`reynoldsNumber`](#reynolds_number) | Gives you the Reynolds number from the density, speed, length and dynamic viscosity. |
| [`reynoldsPerLength`](#reynolds_per_length) | Gives you the Reynolds number per metre at a Mach number, static pressure, temperature and dynamic viscosity. |
| [`solveDense`](#solve_dense) | Solves a set of linear equations. |
| `call(name, args)` | Calls a function by its name in `functionNames` and gives a list. |

The argument `te` is 0 (open trailing edge) or 1 (closed). The angle of attack and all angles are in radians. Each section has the name of the Rust function in its heading, because the plain words are the same for every language: the JavaScript name is in the call.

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

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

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
- **Errors:** `AeroBasicError` with `code` as below. `m`, `p`, `t` or `x` is not a finite number or is out of range.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.naca4Surface(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It adds the half thickness to the mean line along the normal of the mean line.
- **Example:**

  ```js
  console.log(m.f64.naca4Surface(0.02, 0.4, 0.12, 0.25, 0));
  console.log(m.f32.naca4Surface(0.02, 0.4, 0.12, 0.25, 0));
  ```

  ```text
  {
    xu: 0.24777359906788016,
    yu: 0.07655819152319547,
    xl: 0.25222640093211984,
    yl: -0.04218319152319547
  }
  {
    xu: 0.24777360260486603,
    yu: 0.0765581876039505,
    xl: 0.25222641229629517,
    yl: -0.04218319058418274
  }
  ```

### `naca4_thickness_max`

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

- **Call:** `m.f64.naca4ThicknessMax(t, te)` gives `{ x: number; value: number }`. TypeScript: `naca4ThicknessMax(t: number, te: 0 | 1): { x: number; value: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `t` | `number` | fraction of chord | Full thickness of the airfoil. | above 0, at most 1 |
  | `te` | `0 | 1` | none | Trailing edge: 0 is open, 1 is closed (sharp). | 0 or 1 |
- **Result:** `{ x: number; value: number }`. two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.
- **Errors:** `AeroBasicError` with `code` as below. `t` is not a finite number or is out of range.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.naca4ThicknessMax(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It finds the place where the slope of the thickness is zero, with a bisection search.
- **Example:**

  ```js
  console.log(m.f64.naca4ThicknessMax(0.12, 0));
  console.log(m.f32.naca4ThicknessMax(0.12, 0));
  ```

  ```text
  { x: 0.2998278780701443, value: 0.06001727308798681 }
  { x: 0.2998278737068176, value: 0.06001727283000946 }
  ```

### `naca5_constants`

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

- **Call:** `m.f64.naca5Constants(design_cl, p)` gives `{ m: number; k1: number }`. TypeScript: `naca5Constants(design_cl: number, p: number): { m: number; k1: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `design_cl` | `number` | none | Lift coefficient that the mean line is made for. | above 0, at most 2 |
  | `p` | `number` | fraction of chord | Place of the largest camber. | 0.05 to 0.4 |
- **Result:** `{ m: number; k1: number }`. two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.
- **Errors:** `AeroBasicError` with `code` as below. `design_cl` or `p` is not a finite number or is out of range, or a result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.naca5Constants(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.
- **Example:**

  ```js
  console.log(m.f64.naca5Constants(0.3, 0.15));
  console.log(m.f32.naca5Constants(0.3, 0.15));
  ```

  ```text
  { m: 0.20268197819238526, k1: 15.919652316758139 }
  { m: 0.20268197357654572, k1: 15.919659614562988 }
  ```

### `naca5_camber`

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

- **Call:** `m.f64.naca5Camber(design_cl, p, x)` gives `{ yc: number; slope: number }`. TypeScript: `naca5Camber(design_cl: number, p: number, x: number): { yc: number; slope: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `design_cl` | `number` | none | Lift coefficient that the mean line is made for. | above 0, at most 2 |
  | `p` | `number` | fraction of chord | Place of the largest camber. | 0.05 to 0.4 |
  | `x` | `number` | fraction of chord | Place along the chord. | 0 to 1 |
- **Result:** `{ yc: number; slope: number }`. two numbers: the height of the mean line and its slope. The slope has no unit.
- **Errors:** `AeroBasicError` with `code` as below. `design_cl`, `p` or `x` is not a finite number or is out of range, or a result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.naca5Camber(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It uses the two cubic parts of the standard mean line.
- **Example:**

  ```js
  console.log(m.f64.naca5Camber(0.3, 0.15, 0.25));
  console.log(m.f32.naca5Camber(0.3, 0.15, 0.25));
  ```

  ```text
  { yc: 0.01656872137395988, slope: -0.02209162849861317 }
  { yc: 0.016568727791309357, slope: -0.022091636434197426 }
  ```

### `naca5_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

- **Call:** `m.f64.naca5Surface(design_cl, p, t, x, te)` gives `{ xu, yu, xl, yl: number }`. TypeScript: `naca5Surface(design_cl: number, p: number, t: number, x: number, te: 0 | 1): { xu, yu, xl, yl: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `design_cl` | `number` | none | Lift coefficient that the mean line is made for. | above 0, at most 2 |
  | `p` | `number` | fraction of chord | Place of the largest camber. | 0.05 to 0.4 |
  | `t` | `number` | fraction of chord | Full thickness of the airfoil. | above 0, at most 1 |
  | `x` | `number` | fraction of chord | Place along the chord. | 0 to 1 |
  | `te` | `0 | 1` | none | Trailing edge: 0 is open, 1 is closed (sharp). | 0 or 1 |
- **Result:** `{ xu, yu, xl, yl: number }`. four numbers in chord units: top x, top y, bottom x and bottom y.
- **Errors:** `AeroBasicError` with `code` as below. `design_cl`, `p`, `t` or `x` is not a finite number or is out of range, or a result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.naca5Surface(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.
- **Example:**

  ```js
  console.log(m.f64.naca5Surface(0.3, 0.15, 0.12, 0.25, 0));
  console.log(m.f32.naca5Surface(0.3, 0.15, 0.12, 0.25, 0));
  ```

  ```text
  {
    xu: 0.2513121969889819,
    yu: 0.07596665073277747,
    xl: 0.24868780301101814,
    yl: -0.04282920798485772
  }
  {
    xu: 0.2513121962547302,
    yu: 0.07596665620803833,
    xl: 0.24868780374526978,
    yl: -0.04282919690012932
  }
  ```

### `thin_naca4`

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

- **Call:** `m.f64.thinNaca4(m, p, alpha)` gives `{ alpha_l0, cl, cm_le, cm_c4: number }`. TypeScript: `thinNaca4(m: number, p: number, alpha: number): { alpha_l0, cl, cm_le, cm_c4: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `m` | `number` | fraction of chord | Largest camber (curve) of the mean line. | 0 to 0.5 |
  | `p` | `number` | fraction of chord | Place of the largest camber. | 0 up to but not 1; above 0 when `m` is above 0 |
  | `alpha` | `number` | radian | Angle of attack. | finite |
- **Result:** `{ alpha_l0, cl, cm_le, cm_c4: number }`. four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.
- **Errors:** `AeroBasicError` with `code` as below. `m`, `p` or `alpha` is not a finite number or is out of range, or a result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.thinNaca4(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.
- **Example:**

  ```js
  console.log(m.f64.thinNaca4(0.02, 0.4, 0.05));
  console.log(m.f32.thinNaca4(0.02, 0.4, 0.05));
  ```

  ```text
  {
    alpha_l0: -0.03625468442103473,
    cl: 0.5419541658296574,
    cm_le: -0.18860805491750557,
    cm_c4: -0.0531195134600912
  }
  {
    alpha_l0: -0.036254677921533585,
    cl: 0.5419541597366333,
    cm_le: -0.18860803544521332,
    cm_c4: -0.05311950668692589
  }
  ```

### `thin_naca4_fourier`

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

- **Call:** `m.f64.thinNaca4Fourier(m, p, n)` gives `number`. TypeScript: `thinNaca4Fourier(m: number, p: number, n: number): number`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `m` | `number` | fraction of chord | Largest camber (curve) of the mean line. | 0 to 0.5 |
  | `p` | `number` | fraction of chord | Place of the largest camber. | 0 up to but not 1; above 0 when `m` is above 0 |
  | `n` | `number` | none | Number of the Fourier term. | whole number, 1 to 100000 |
- **Result:** `number`: the coefficient, with no unit. It is 0 for a flat plate.
- **Errors:** `AeroBasicError` with `code` as below. `m` or `p` is out of range, `n` is 0 or above 100000, or the result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.thinNaca4Fourier(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.
- **Example:**

  ```js
  console.log(m.f64.thinNaca4Fourier(0.02, 0.4, 1));
  console.log(m.f32.thinNaca4Fourier(0.02, 0.4, 1));
  ```

  ```text
  0.08149514160085633
  0.08149513602256775
  ```

### `joukowski_point`

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

- **Call:** `m.f64.joukowskiPoint(mux, muy, theta)` gives `{ x: number; y: number }`. TypeScript: `joukowskiPoint(mux: number, muy: number, theta: number): { x: number; y: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mux` | `number` | map scale | Sideways offset of the circle. It sets the thickness. | 0 to 0.5 |
  | `muy` | `number` | map scale | Up offset of the circle. It sets the camber. | 0 to 0.5 |
  | `theta` | `number` | radian | Angle round the circle. | finite |
- **Result:** `{ x: number; y: number }`. two numbers, x and y. The back edge is at x = 2, so the chord is not 1.
- **Errors:** `AeroBasicError` with `code` as below. `mux`, `muy` or `theta` is not a finite number or is out of range, or a result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.joukowskiPoint(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.
- **Example:**

  ```js
  console.log(m.f64.joukowskiPoint(0.1, 0.1, 1));
  console.log(m.f32.joukowskiPoint(0.1, 0.1, 1));
  ```

  ```text
  { x: 0.8770144536421189, y: 0.24151990385193112 }
  { x: 0.8770143985748291, y: 0.24151980876922607 }
  ```

### `joukowski_lift`

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

- **Call:** `m.f64.joukowskiLift(mux, muy, alpha)` gives `{ cl, chord, gamma: number }`. TypeScript: `joukowskiLift(mux: number, muy: number, alpha: number): { cl, chord, gamma: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mux` | `number` | map scale | Sideways offset of the circle. It sets the thickness. | 0 to 0.5 |
  | `muy` | `number` | map scale | Up offset of the circle. It sets the camber. | 0 to 0.5 |
  | `alpha` | `number` | radian | Angle of attack. | finite |
- **Result:** `{ cl, chord, gamma: number }`. three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.
- **Errors:** `AeroBasicError` with `code` as below. `mux`, `muy` or `alpha` is not a finite number or is out of range, the search for the front edge does not converge, or a result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
  - `not_converged`: An internal search did not converge. Change the inputs, for example move away from the edge of the allowed range.
- **Single precision:** Use `m.f32.joukowskiLift(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.
- **Example:**

  ```js
  console.log(m.f64.joukowskiLift(0.1, 0.1, 0.05));
  console.log(m.f32.joukowskiLift(0.1, 0.1, 0.05));
  ```

  ```text
  {
    cl: 0.9648586919904191,
    chord: 4.033604192910891,
    gamma: 1.9459290327895362
  }
  {
    cl: 0.9648587107658386,
    chord: 4.033604145050049,
    gamma: 1.9459290504455566
  }
  ```

### `joukowski_cp`

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

- **Call:** `m.f64.joukowskiCp(mux, muy, alpha, theta)` gives `number`. TypeScript: `joukowskiCp(mux: number, muy: number, alpha: number, theta: number): number`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mux` | `number` | map scale | Sideways offset of the circle. It sets the thickness. | 0 to 0.5 |
  | `muy` | `number` | map scale | Up offset of the circle. It sets the camber. | 0 to 0.5 |
  | `alpha` | `number` | radian | Angle of attack. | finite |
  | `theta` | `number` | radian | Angle round the circle. | finite |
- **Result:** `number`: the pressure coefficient, with no unit. The air speed is 1.
- **Errors:** `AeroBasicError` with `code` as below. `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range, or the result is not finite (for example at the back edge).
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.joukowskiCp(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.
- **Example:**

  ```js
  console.log(m.f64.joukowskiCp(0.1, 0.1, 0.05, 1));
  console.log(m.f32.joukowskiCp(0.1, 0.1, 0.05, 1));
  ```

  ```text
  -0.43305557558118823
  -0.4330556392669678
  ```

### `naca4_nodes`

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

- **Call:** `m.f64.naca4Nodes(m, p, t, te, n)` gives `[number, number][]`. TypeScript: `naca4Nodes(m: number, p: number, t: number, te: 0 | 1, n: number): [number, number][]`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `m` | `number` | fraction of chord | Largest camber (curve) of the mean line. | 0 to 0.5 |
  | `p` | `number` | fraction of chord | Place of the largest camber. | 0 up to but not 1; above 0 when `m` is above 0 |
  | `t` | `number` | fraction of chord | Full thickness of the airfoil. | above 0, at most 1 |
  | `te` | `0 | 1` | none | Trailing edge: 0 is open, 1 is closed (sharp). | 0 or 1 |
  | `n` | `number` | none | Number of panels. The call makes `n + 1` points. | even whole number, 4 to 100000 |
- **Result:** `[number, number][]`: `n + 1` points as `[x, y]` pairs, in chord units. They run from the back edge along the bottom to the front edge and back along the top.
- **Errors:** `AeroBasicError` with `code` as below. `m`, `p` or `t` is out of range, `out` has a wrong length, or a coordinate is not finite. It writes nothing when an input check fails.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.naca4Nodes(...)` for single precision. It takes the same arguments and gives `f32` values.
- **Method:** It puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.
- **Example:**

  ```js
  const nodes = m.f64.naca4Nodes(0.02, 0.4, 0.12, 0, 8);
  console.log(nodes.length, nodes[0], nodes[4]);
  ```

  ```text
  9 [ 0.99991618604674, -0.0012572092988992882 ] [ 0, 0 ]
  ```

### `hess_smith`

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

- **Call:** `m.f64.hessSmith(alpha, nodes)` gives `{ cl_circulation, cl_pressure, cm_origin: number; cp: number[] }`. TypeScript: `hessSmith(alpha: number, nodes: ArrayLike<Arg>): { cl_circulation, cl_pressure, cm_origin: number; cp: number[] }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `alpha` | `number` | radian | Angle of attack. | finite |
  | `nodes` | `ArrayLike<Arg>` | chord units | Corner points as `[x, y]` pairs, or a flat list. Use the result of `naca4Nodes`, or your own. | at least 4 points; no two next points equal |
- **Result:** `{ cl_circulation, cl_pressure, cm_origin: number; cp: number[] }`. `cl_circulation` is the lift coefficient from the circulation, `cl_pressure` is the lift coefficient from the pressure, `cm_origin` is the moment coefficient about the origin (all no unit). `cp` has one pressure coefficient for each panel (the number of points minus 1). The air speed is 1.
- **Errors:** `AeroBasicError` with `code` as below. There are fewer than 4 points, a coordinate or `alpha` is not finite, a panel has zero length, `work` or `cp` has a wrong size, the equations have no single answer, or a result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
  - `singular`: The linear equations have no single answer. Check the geometry, for example repeated points, a zero chord or a flat wing.
- **Single precision:** Use `m.f32.hessSmith(...)` for single precision. It takes the same arguments and gives `f32` values.
- **Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.
- **Example:**

  ```js
  const nodes = m.f64.naca4Nodes(0.02, 0.4, 0.12, 0, 20);
  const r = m.f64.hessSmith(0.05, nodes);
  console.log(r.cl_circulation, r.cl_pressure, r.cm_origin, r.cp.length);
  ```

  ```text
  0.551876569657533 0.5149644556992274 -0.1672802486735715 20
  ```

### `lifting_line`

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

- **Call:** `m.f64.liftingLine(aspect_ratio, taper, alpha_root, washout, a0, n)` gives `{ CL, CDi, e: number }`. TypeScript: `liftingLine(aspect_ratio: number, taper: number, alpha_root: number, washout: number, a0: number, n: number): { CL, CDi, e: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `aspect_ratio` | `number` | none | Span squared divided by area. | above 0, finite |
  | `taper` | `number` | none | Tip chord divided by root chord. | 0 to 10 |
  | `alpha_root` | `number` | radian | Angle of attack at the wing root. | finite |
  | `washout` | `number` | radian | Twist that lowers the tip angle. A positive value lowers the tip. | finite |
  | `a0` | `number` | per radian | Lift slope of the wing section. A thin airfoil has about 6.28. | above 0, finite |
  | `n` | `number` | none | Number of points along the half span. | whole number, 1 to 500 |
- **Result:** `{ CL, CDi, e: number }`. three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency.
- **Errors:** `AeroBasicError` with `code` as below. An input is not a finite number or is out of range, `work` is too short, the equations have no single answer, or the result is not finite (for example when the lift is zero, so the efficiency has no value).
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
  - `singular`: The linear equations have no single answer. Check the geometry, for example repeated points, a zero chord or a flat wing.
- **Single precision:** Use `m.f32.liftingLine(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.
- **Example:**

  ```js
  console.log(m.f64.liftingLine(8, 0.5, 0.05, 0, 6.2832, 4));
  console.log(m.f32.liftingLine(8, 0.5, 0.05, 0, 6.2832, 4));
  ```

  ```text
  {
    CL: 0.2495442394238129,
    CDi: 0.0025142159602416355,
    e: 0.9854909925186794
  }
  {
    CL: 0.24954424798488617,
    CDi: 0.0025142161175608635,
    e: 0.9854909777641296
  }
  ```

### `elliptic_wing`

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

- **Call:** `m.f64.ellipticWing(aspect_ratio, a0, alpha)` gives `{ CL: number; CDi: number }`. TypeScript: `ellipticWing(aspect_ratio: number, a0: number, alpha: number): { CL: number; CDi: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `aspect_ratio` | `number` | none | Span squared divided by area. | above 0, finite |
  | `a0` | `number` | per radian | Lift slope of the wing section. A thin airfoil has about 6.28. | above 0, finite |
  | `alpha` | `number` | radian | Angle of attack. | finite |
- **Result:** `{ CL: number; CDi: number }`. two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.
- **Errors:** `AeroBasicError` with `code` as below. `aspect_ratio` or `a0` is not a finite number above 0, `alpha` is not finite, or a result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** Use `m.f32.ellipticWing(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.
- **Example:**

  ```js
  console.log(m.f64.ellipticWing(8, 6.2832, 0.05));
  console.log(m.f32.ellipticWing(8, 6.2832, 0.05));
  ```

  ```text
  { CL: 0.2513278824572168, CDi: 0.0025132835262812975 }
  { CL: 0.25132787227630615, CDi: 0.002513283398002386 }
  ```

### `vlm`

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

- **Call:** `m.f64.vlm(aspect_ratio, taper, sweep, alpha, n)` gives `{ CL: number; CDi: number }`. TypeScript: `vlm(aspect_ratio: number, taper: number, sweep: number, alpha: number, n: number): { CL: number; CDi: number }`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `aspect_ratio` | `number` | none | Span squared divided by area. | above 0, finite |
  | `taper` | `number` | none | Tip chord divided by root chord. | 0 to 10 |
  | `sweep` | `number` | radian | Angle at which the wing leans back. | -1.4 to 1.4 |
  | `alpha` | `number` | radian | Angle of attack. | finite |
  | `n` | `number` | none | Number of strips along the span. | even whole number, 2 to 500 |
- **Result:** `{ CL: number; CDi: number }`. two numbers with no unit: the lift coefficient and the induced drag coefficient.
- **Errors:** `AeroBasicError` with `code` as below. An input is not a finite number or is out of range, `n` is odd, `work` is too short, the equations have no single answer, or a result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
  - `singular`: The linear equations have no single answer. Check the geometry, for example repeated points, a zero chord or a flat wing.
- **Single precision:** Use `m.f32.vlm(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.
- **Example:**

  ```js
  console.log(m.f64.vlm(8, 0.5, 0.3, 0.05, 8));
  console.log(m.f32.vlm(8, 0.5, 0.3, 0.05, 8));
  ```

  ```text
  { CL: 0.24371510479121172, CDi: 0.0021077046796609137 }
  { CL: 0.2437151074409485, CDi: 0.002107704756781459 }
  ```

### `thwaites_theta`
**In plain words:** Tells you how thick the boundary layer is along a surface, from the speed of the flow at the edge of the layer. The thickness is the momentum thickness at the last place. You need it to start a laminar boundary-layer estimate.
- **Call:** `m.f64.thwaitesTheta(nu, x, u)` gives `number`. TypeScript: `thwaitesTheta(nu: number, x: ArrayLike<number>, u: ArrayLike<number>): number`. - **Inputs:** nu (above 0, finite); x (at least 2 values); u (above 0, finite).
- **Result:** `number`: the momentum thickness at the last place, in the length unit of `x`. **Errors:** `AeroBasicError`, code `not_finite` or `invalid_input`. `nu` is not above 0, the lists have a different length or fewer than 2 values, the first `x` is not 0, `x` does not increase, or a speed is not above 0. **Method:** It integrates the fifth power of the edge speed with the trapezoid rule, as in the laminar integral method of Thwaites (1949).
- **Example:**
  ```js
  console.log(m.f64.thwaitesTheta(1.5e-5, [0, 0.5, 1], [1, 1, 1]));
  ```

  ```text
  0.002598076211353316
  ```

### `thwaites_lambda`
**In plain words:** Tells you the pressure-gradient parameter of the Thwaites method at one place. A positive value means the flow speeds up, and a negative value means it slows down. You need it to find the shear and the shape of the layer.
- **Call:** `m.f64.thwaitesLambda(theta, nu, dudx)` gives `number`. TypeScript: `thwaitesLambda(theta: number, nu: number, dudx: number): number`. - **Inputs:** theta (0 or above, finite); nu (above 0, finite); dudx (finite).
- **Result:** `number`: the parameter, with no unit. **Errors:** `AeroBasicError`, code `not_finite` or `invalid_input`. `theta` is below 0, `nu` is not above 0, or an input is not finite. **Method:** It is the square of `theta`, divided by `nu`, times `dudx`.
- **Example:**
  ```js
  console.log(m.f64.thwaitesLambda(0.001, 1.5e-5, 10));
  ```

  ```text
  0.6666666666666666
  ```

### `thwaites_l_cb`
**In plain words:** Gives you the shear number of the Thwaites method for a pressure-gradient parameter. You need it to find the wall shear of a laminar layer.
- **Call:** `m.f64.thwaitesLCb(lambda)` gives `number`. TypeScript: `thwaitesLCb(lambda: number): number`. - **Inputs:** lambda (-0.09 to 0.1).
- **Result:** `number`: the shear number, with no unit. **Errors:** `AeroBasicError`, code `not_finite` or `invalid_input`. `lambda` is outside -0.09 to 0.1, or is not finite. **Method:** It uses the curve fit of Cebeci and Bradshaw (1977) to the table of Thwaites.
- **Example:**
  ```js
  console.log(m.f64.thwaitesLCb(0.05));
  ```

  ```text
  0.29583248407643314
  ```

### `thwaites_h_cb`
**In plain words:** Gives you the shape factor of a laminar boundary layer for a pressure-gradient parameter. The shape factor is the displacement thickness divided by the momentum thickness. You need it to see how near the layer is to separation.
- **Call:** `m.f64.thwaitesHCb(lambda)` gives `number`. TypeScript: `thwaitesHCb(lambda: number): number`. - **Inputs:** lambda (-0.09 to 0.1).
- **Result:** `number`: the shape factor, with no unit. It is about 2.59 when `lambda` is 0. **Errors:** `AeroBasicError`, code `not_finite` or `invalid_input`. `lambda` is outside -0.09 to 0.1, or is not finite. **Method:** It uses the polynomial fit of Cebeci and Bradshaw (1977).
- **Example:**
  ```js
  console.log(m.f64.thwaitesHCb(0));
  ```

  ```text
  2.59359375
  ```

### `kp_delta_star_ratio`
**In plain words:** Gives you the displacement thickness divided by the layer thickness for the quartic profile of Karman and Pohlhausen. You need it to size a laminar layer with a simple profile.
- **Call:** `m.f64.kpDeltaStarRatio(lambda)` gives `number`. TypeScript: `kpDeltaStarRatio(lambda: number): number`. - **Inputs:** lambda (-12 to 12).
- **Result:** `number`: the ratio, with no unit. It is 0.3 when `lambda` is 0. **Errors:** `AeroBasicError`, code `not_finite` or `invalid_input`. `lambda` is outside -12 to 12, or is not finite. **Method:** It uses the exact result for the quartic velocity profile of Pohlhausen (1921).
- **Example:**
  ```js
  console.log(m.f64.kpDeltaStarRatio(0));
  ```

  ```text
  0.3
  ```

### `kp_theta_ratio`
**In plain words:** Gives you the momentum thickness divided by the layer thickness for the quartic profile of Karman and Pohlhausen. You need it to size a laminar layer with a simple profile.
- **Call:** `m.f64.kpThetaRatio(lambda)` gives `number`. TypeScript: `kpThetaRatio(lambda: number): number`. - **Inputs:** lambda (-12 to 12).
- **Result:** `number`: the ratio, with no unit. It is 37/315 when `lambda` is 0. **Errors:** `AeroBasicError`, code `not_finite` or `invalid_input`. `lambda` is outside -12 to 12, or is not finite. **Method:** It uses the exact result for the quartic velocity profile of Pohlhausen (1921).
- **Example:**
  ```js
  console.log(m.f64.kpThetaRatio(0));
  ```

  ```text
  0.11746031746031746
  ```

### `kp_wall_shear_parameter`
**In plain words:** Gives you the wall shear of the quartic profile of Karman and Pohlhausen, in a form with no unit. The value is 0 at -12, where the layer separates. You need it to find the shear at the wall.
- **Call:** `m.f64.kpWallShearParameter(lambda)` gives `number`. TypeScript: `kpWallShearParameter(lambda: number): number`. - **Inputs:** lambda (-12 to 12).
- **Result:** `number`: the wall shear times the layer thickness, divided by the viscosity times the edge speed, with no unit. **Errors:** `AeroBasicError`, code `not_finite` or `invalid_input`. `lambda` is outside -12 to 12, or is not finite. **Method:** It uses the exact result for the quartic velocity profile of Pohlhausen (1921): 2 plus `lambda` over 6.
- **Example:**
  ```js
  console.log(m.f64.kpWallShearParameter(-3));
  ```

  ```text
  1.5
  ```

### `head_h1_cb`
**In plain words:** Gives you the entrainment shape parameter of a turbulent boundary layer from its shape factor. You need it with the method of Head.
- **Call:** `m.f64.headH1Cb(h)` gives `number`. TypeScript: `headH1Cb(h: number): number`. - **Inputs:** h (above 1.1, finite).
- **Result:** `number`: the parameter H1, with no unit. **Errors:** `AeroBasicError`, code `not_finite` or `invalid_input`. `h` is 1.1 or below, or is not finite. **Method:** It uses the curve fit of Cebeci and Bradshaw (1977) to the data of Head (1958).
- **Example:**
  ```js
  console.log(m.f64.headH1Cb(1.4));
  ```

  ```text
  7.177535725326997
  ```

### `head_entrainment_f_cb`
**In plain words:** Gives you the entrainment rate of a turbulent boundary layer from its shape parameter H1. You need it to grow the layer step by step with the method of Head.
- **Call:** `m.f64.headEntrainmentFCb(h1)` gives `number`. TypeScript: `headEntrainmentFCb(h1: number): number`. - **Inputs:** h1 (above 3, finite).
- **Result:** `number`: the entrainment function F, with no unit. **Errors:** `AeroBasicError`, code `not_finite` or `invalid_input`. `h1` is 3 or below, or is not finite. **Method:** It uses the curve fit of Head (1958), as in Cebeci and Bradshaw (1977).
- **Example:**
  ```js
  console.log(m.f64.headEntrainmentFCb(4));
  ```

  ```text
  0.0306
  ```

### `ludwieg_tillmann_cf`
**In plain words:** Gives you the skin-friction coefficient of a turbulent boundary layer. You need it to find the drag of the surface.
- **Call:** `m.f64.ludwiegTillmannCf(h, re_theta)` gives `number`. TypeScript: `ludwiegTillmannCf(h: number, re_theta: number): number`. - **Inputs:** h (above 1, finite); re_theta (above 0, finite).
- **Result:** `number`: the skin-friction coefficient, with no unit. The fit is made for `re_theta` from 250 to 10000 and `h` from 1.2 to 2.8, and there is no warning outside that range. **Errors:** `AeroBasicError`, code `not_finite` or `invalid_input`. `h` is 1 or below, `re_theta` is not above 0, or an input is not finite. **Method:** It uses the law of Ludwieg and Tillmann (1949).
- **Example:**
  ```js
  console.log(m.f64.ludwiegTillmannCf(1.4, 1000));
  ```

  ```text
  0.00434245280493329
  ```

### `standard_atmosphere`
**In plain words:** Gives you the temperature, pressure, density and speed of sound of the 1976 standard air at an altitude. You need it for the air state of a flight case.
- **Call:** `m.f64.standardAtmosphere(h)` gives `{ T, P, rho, a: number }`. TypeScript: `standardAtmosphere(h: number): StandardAir`. - **Inputs:** h, the geopotential altitude in m, from -5000 to 84852.
- **Result:** `{ T, P, rho, a }`: the temperature in K, the pressure in Pa, the density in kg/m^3 and the speed of sound in m/s. **Errors:** `AeroBasicError`, code `invalid_input`. `h` is not finite or is outside the range. **Method:** It uses the layers of the 1976 standard atmosphere.
- **Example:**
  ```js
  console.log(m.f64.standardAtmosphere(5000));
  ```

  ```text
  {
    T: 255.64999999999998,
    P: 54019.91210376206,
    rho: 0.7361153551639282,
    a: 320.529507247562
  }
  ```

### `geopotential_altitude`
**In plain words:** Turns a geometric altitude into the geopotential altitude. You need it before you call `standardAtmosphere` when you know the height above the sea.
- **Call:** `m.f64.geopotentialAltitude(z, r0)` gives `number`. TypeScript: `geopotentialAltitude(z: number, r0: number): number`. - **Inputs:** z, the geometric altitude in m (above -r0); r0, the earth radius in m (above 0; the standard uses 6356766).
- **Result:** `number`: the geopotential altitude in m. **Errors:** `AeroBasicError`, code `invalid_input` or `not_finite`. `r0` is not above 0, or `z` is not above -r0. **Method:** It uses H = r0 z / (r0 + z).
- **Example:**
  ```js
  console.log(m.f64.geopotentialAltitude(10000, 6356766));
  ```

  ```text
  9984.293438772525
  ```

### `geometric_altitude`
**In plain words:** Turns a geopotential altitude into the geometric altitude. You need it to get a height above the sea from a result of `pressureAltitude`.
- **Call:** `m.f64.geometricAltitude(h, r0)` gives `number`. TypeScript: `geometricAltitude(h: number, r0: number): number`. - **Inputs:** h, the geopotential altitude in m (below r0); r0, the earth radius in m (above 0).
- **Result:** `number`: the geometric altitude in m. **Errors:** `AeroBasicError`, code `invalid_input` or `not_finite`. `r0` is not above 0, or `h` is not below r0. **Method:** It uses z = r0 h / (r0 - h).
- **Example:**
  ```js
  console.log(m.f64.geometricAltitude(9984.3, 6356766));
  ```

  ```text
  10000.006581887004
  ```

### `pressure_altitude`
**In plain words:** Gives you the geopotential altitude at which the standard pressure is a given value. You need it to turn an altimeter pressure into an altitude.
- **Call:** `m.f64.pressureAltitude(p)` gives `number`. TypeScript: `pressureAltitude(p: number): number`. - **Inputs:** p, the pressure in Pa, from the pressure at 84852 m to the pressure at -5000 m.
- **Result:** `number`: the geopotential altitude in m. **Errors:** `AeroBasicError`, code `invalid_input`. `p` is not above 0 or is outside the range. **Method:** It inverts the pressure law of each layer.
- **Example:**
  ```js
  console.log(m.f64.pressureAltitude(54019.9));
  ```

  ```text
  5000.001676694209
  ```

### `density_altitude`
**In plain words:** Gives you the geopotential altitude at which the standard density is a given value. You need it to find the altitude of the standard air from a measured density.
- **Call:** `m.f64.densityAltitude(rho)` gives `number`. TypeScript: `densityAltitude(rho: number): number`. - **Inputs:** rho, the density in kg/m^3, from the density at 84852 m to the density at -5000 m.
- **Result:** `number`: the geopotential altitude in m. **Errors:** `AeroBasicError`, code `invalid_input`. `rho` is not above 0 or is outside the range. **Method:** It inverts the density law of each layer.
- **Example:**
  ```js
  console.log(m.f64.densityAltitude(0.5));
  ```

  ```text
  8416.810744153723
  ```

### `prandtl_glauert`
**In plain words:** Corrects a pressure coefficient or a lift slope for compressibility. You need it to scale an incompressible result to a subsonic Mach number below the critical Mach number.
- **Call:** `m.f64.prandtlGlauert(value, mach)` gives `number`. TypeScript: `prandtlGlauert(value: number, mach: number): number`. - **Inputs:** value (finite); mach (0 up to but not 1).
- **Result:** `number`: value / sqrt(1 - mach^2), with no unit. It does not hold near Mach 1. **Errors:** `AeroBasicError`, code `invalid_input` or `not_finite`. `mach` is outside 0 to below 1, or `value` is not finite. **Method:** It uses the Prandtl-Glauert rule.
- **Example:**
  ```js
  console.log(m.f64.prandtlGlauert(-0.6, 0.6));
  ```

  ```text
  -0.7499999999999999
  ```

### `impact_pressure_gamma`

**In plain words:** Gives you the impact pressure for a gas with your own ratio of specific heats.

- **Call:** `m.f64.impactPressureGamma(mach, static_pressure, gamma)` gives `number`. TypeScript: `impactPressureGamma(mach: number, static_pressure: number, gamma: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, static_pressure, gamma, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in Pa.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `impact_pressure_gamma`.
- **Example:**

  ```js
  console.log(m.f64.impactPressureGamma(0.8, 26436, 1.4));
  ```

  ```text
  13861.452492692419
  ```

### `impact_pressure`

**In plain words:** Gives you the impact pressure (total minus static pressure) of air at a Mach number.

- **Call:** `m.f64.impactPressure(mach, static_pressure)` gives `number`. TypeScript: `impactPressure(mach: number, static_pressure: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, static_pressure, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in Pa.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `impact_pressure`.
- **Example:**

  ```js
  console.log(m.f64.impactPressure(0.8, 26436));
  ```

  ```text
  13861.452492692419
  ```

### `mach_from_impact_pressure_gamma`

**In plain words:** Gives you the Mach number from the impact pressure for a gas with your own gamma.

- **Call:** `m.f64.machFromImpactPressureGamma(qc, static_pressure, gamma)` gives `number`. TypeScript: `machFromImpactPressureGamma(qc: number, static_pressure: number, gamma: number): number`. Use `m.f32` for single precision.
- **Inputs:** qc, static_pressure, gamma, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in no unit.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `mach_from_impact_pressure_gamma`.
- **Example:**

  ```js
  console.log(m.f64.machFromImpactPressureGamma(13861.452492692433, 26436, 1.4));
  ```

  ```text
  0.8000000000000004
  ```

### `mach_from_impact_pressure`

**In plain words:** Gives you the Mach number from the impact pressure and the static pressure.

- **Call:** `m.f64.machFromImpactPressure(qc, static_pressure)` gives `number`. TypeScript: `machFromImpactPressure(qc: number, static_pressure: number): number`. Use `m.f32` for single precision.
- **Inputs:** qc, static_pressure, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in no unit.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `mach_from_impact_pressure`.
- **Example:**

  ```js
  console.log(m.f64.machFromImpactPressure(13861.452492692433, 26436));
  ```

  ```text
  0.8000000000000004
  ```

### `cas_from_mach`

**In plain words:** Gives you the calibrated airspeed from the Mach number and the static pressure.

- **Call:** `m.f64.casFromMach(mach, static_pressure)` gives `number`. TypeScript: `casFromMach(mach: number, static_pressure: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, static_pressure, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `cas_from_mach`.
- **Example:**

  ```js
  console.log(m.f64.casFromMach(0.8, 26436));
  ```

  ```text
  146.98437733646867
  ```

### `mach_from_cas`

**In plain words:** Gives you the Mach number from the calibrated airspeed and the static pressure.

- **Call:** `m.f64.machFromCas(cas, static_pressure)` gives `number`. TypeScript: `machFromCas(cas: number, static_pressure: number): number`. Use `m.f32` for single precision.
- **Inputs:** cas, static_pressure, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in no unit.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `mach_from_cas`.
- **Example:**

  ```js
  console.log(m.f64.machFromCas(146.98, 26436));
  ```

  ```text
  0.7999784122794985
  ```

### `tas_from_mach`

**In plain words:** Gives you the true airspeed from the Mach number and the static temperature.

- **Call:** `m.f64.tasFromMach(mach, temperature)` gives `number`. TypeScript: `tasFromMach(mach: number, temperature: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, temperature, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `tas_from_mach`.
- **Example:**

  ```js
  console.log(m.f64.tasFromMach(0.8, 288.15));
  ```

  ```text
  272.23528622954825
  ```

### `mach_from_tas`

**In plain words:** Gives you the Mach number from the true airspeed and the static temperature.

- **Call:** `m.f64.machFromTas(tas, temperature)` gives `number`. TypeScript: `machFromTas(tas: number, temperature: number): number`. Use `m.f32` for single precision.
- **Inputs:** tas, temperature, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in no unit.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `mach_from_tas`.
- **Example:**

  ```js
  console.log(m.f64.machFromTas(272.2, 288.15));
  ```

  ```text
  0.7998963066690231
  ```

### `cas_from_tas`

**In plain words:** Gives you the calibrated airspeed from the true airspeed, static pressure and static temperature.

- **Call:** `m.f64.casFromTas(tas, static_pressure, temperature)` gives `number`. TypeScript: `casFromTas(tas: number, static_pressure: number, temperature: number): number`. Use `m.f32` for single precision.
- **Inputs:** tas, static_pressure, temperature, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `cas_from_tas`.
- **Example:**

  ```js
  console.log(m.f64.casFromTas(200, 26436, 223.15));
  ```

  ```text
  120.75444797932758
  ```

### `tas_from_cas`

**In plain words:** Gives you the true airspeed from the calibrated airspeed, static pressure and static temperature.

- **Call:** `m.f64.tasFromCas(cas, static_pressure, temperature)` gives `number`. TypeScript: `tasFromCas(cas: number, static_pressure: number, temperature: number): number`. Use `m.f32` for single precision.
- **Inputs:** cas, static_pressure, temperature, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `tas_from_cas`.
- **Example:**

  ```js
  console.log(m.f64.tasFromCas(150, 26436, 223.15));
  ```

  ```text
  244.01329231093544
  ```

### `eas_from_mach`

**In plain words:** Gives you the equivalent airspeed from the Mach number and the static pressure.

- **Call:** `m.f64.easFromMach(mach, static_pressure)` gives `number`. TypeScript: `easFromMach(mach: number, static_pressure: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, static_pressure, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `eas_from_mach`.
- **Example:**

  ```js
  console.log(m.f64.easFromMach(0.8, 26436));
  ```

  ```text
  139.05415865125426
  ```

### `eas_from_tas`

**In plain words:** Gives you the equivalent airspeed from the true airspeed and the air density.

- **Call:** `m.f64.easFromTas(tas, density)` gives `number`. TypeScript: `easFromTas(tas: number, density: number): number`. Use `m.f32` for single precision.
- **Inputs:** tas, density, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `eas_from_tas`.
- **Example:**

  ```js
  console.log(m.f64.easFromTas(200, 0.4135));
  ```

  ```text
  116.19832236397028
  ```

### `tas_from_eas`

**In plain words:** Gives you the true airspeed from the equivalent airspeed and the air density.

- **Call:** `m.f64.tasFromEas(eas, density)` gives `number`. TypeScript: `tasFromEas(eas: number, density: number): number`. Use `m.f32` for single precision.
- **Inputs:** eas, density, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `tas_from_eas`.
- **Example:**

  ```js
  console.log(m.f64.tasFromEas(130, 0.4135));
  ```

  ```text
  223.75538192849024
  ```

### `eas_from_cas`

**In plain words:** Gives you the equivalent airspeed from the calibrated airspeed and the static pressure.

- **Call:** `m.f64.easFromCas(cas, static_pressure)` gives `number`. TypeScript: `easFromCas(cas: number, static_pressure: number): number`. Use `m.f32` for single precision.
- **Inputs:** cas, static_pressure, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `eas_from_cas`.
- **Example:**

  ```js
  console.log(m.f64.easFromCas(150, 26436));
  ```

  ```text
  141.63282458611295
  ```

### `dynamic_pressure_gamma`

**In plain words:** Gives you the dynamic pressure for a gas with your own gamma.

- **Call:** `m.f64.dynamicPressureGamma(mach, static_pressure, gamma)` gives `number`. TypeScript: `dynamicPressureGamma(mach: number, static_pressure: number, gamma: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, static_pressure, gamma, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in Pa.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `dynamic_pressure_gamma`.
- **Example:**

  ```js
  console.log(m.f64.dynamicPressureGamma(0.8, 26436, 1.4));
  ```

  ```text
  11843.328
  ```

### `dynamic_pressure`

**In plain words:** Gives you the dynamic pressure, (gamma/2) P M^2, from the Mach number and the static pressure.

- **Call:** `m.f64.dynamicPressure(mach, static_pressure)` gives `number`. TypeScript: `dynamicPressure(mach: number, static_pressure: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, static_pressure, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in Pa.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `dynamic_pressure`.
- **Example:**

  ```js
  console.log(m.f64.dynamicPressure(0.8, 26436));
  ```

  ```text
  11843.328
  ```

### `dynamic_pressure_from_tas`

**In plain words:** Gives you the dynamic pressure, rho V^2 / 2, from the density and the true airspeed.

- **Call:** `m.f64.dynamicPressureFromTas(tas, density)` gives `number`. TypeScript: `dynamicPressureFromTas(tas: number, density: number): number`. Use `m.f32` for single precision.
- **Inputs:** tas, density, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in Pa.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `dynamic_pressure_from_tas`.
- **Example:**

  ```js
  console.log(m.f64.dynamicPressureFromTas(200, 0.4135));
  ```

  ```text
  8269.999999999998
  ```

### `compressibility_ratio`

**In plain words:** Gives you the ratio of the impact pressure to the dynamic pressure at a Mach number.

- **Call:** `m.f64.compressibilityRatio(mach)` gives `number`. TypeScript: `compressibilityRatio(mach: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in no unit.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `compressibility_ratio`.
- **Example:**

  ```js
  console.log(m.f64.compressibilityRatio(0.8));
  ```

  ```text
  1.1704018070505537
  ```

### `total_temperature`

**In plain words:** Gives you the total temperature from the static temperature, the Mach number and the recovery factor.

- **Call:** `m.f64.totalTemperature(static_temperature, mach, recovery_factor)` gives `number`. TypeScript: `totalTemperature(static_temperature: number, mach: number, recovery_factor: number): number`. Use `m.f32` for single precision.
- **Inputs:** static_temperature, mach, recovery_factor, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in K.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `total_temperature`.
- **Example:**

  ```js
  console.log(m.f64.totalTemperature(223.15, 0.8, 1));
  ```

  ```text
  251.71319999999997
  ```

### `static_temperature`

**In plain words:** Gives you the static temperature from the total temperature, the Mach number and the recovery factor.

- **Call:** `m.f64.staticTemperature(total_temperature, mach, recovery_factor)` gives `number`. TypeScript: `staticTemperature(total_temperature: number, mach: number, recovery_factor: number): number`. Use `m.f32` for single precision.
- **Inputs:** total_temperature, mach, recovery_factor, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in K.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `static_temperature`.
- **Example:**

  ```js
  console.log(m.f64.staticTemperature(255.2, 0.8, 1));
  ```

  ```text
  226.24113475177307
  ```

### `knots_to_ms`

**In plain words:** Turns a speed in knots into metres per second (1852/3600).

- **Call:** `m.f64.knotsToMs(knots)` gives `number`. TypeScript: `knotsToMs(knots: number): number`. Use `m.f32` for single precision.
- **Inputs:** knots, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `knots_to_ms`.
- **Example:**

  ```js
  console.log(m.f64.knotsToMs(100));
  ```

  ```text
  51.44444444444444
  ```

### `feet_to_m`

**In plain words:** Turns a length in feet into metres (0.3048).

- **Call:** `m.f64.feetToM(feet)` gives `number`. TypeScript: `feetToM(feet: number): number`. Use `m.f32` for single precision.
- **Inputs:** feet, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `feet_to_m`.
- **Example:**

  ```js
  console.log(m.f64.feetToM(10000));
  ```

  ```text
  3048
  ```

### `impact_pressure_at_altitude`

**In plain words:** Gives you the impact pressure at a Mach number and a geopotential altitude of the standard air.

- **Call:** `m.f64.impactPressureAtAltitude(mach, altitude)` gives `number`. TypeScript: `impactPressureAtAltitude(mach: number, altitude: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, altitude, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in Pa.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `impact_pressure_at_altitude`.
- **Example:**

  ```js
  console.log(m.f64.impactPressureAtAltitude(0.8, 10000));
  ```

  ```text
  13861.592802832076
  ```

### `cas_from_mach_at_altitude`

**In plain words:** Gives you the calibrated airspeed at a Mach number and an altitude of the standard air.

- **Call:** `m.f64.casFromMachAtAltitude(mach, altitude)` gives `number`. TypeScript: `casFromMachAtAltitude(mach: number, altitude: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, altitude, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `cas_from_mach_at_altitude`.
- **Example:**

  ```js
  console.log(m.f64.casFromMachAtAltitude(0.8, 10000));
  ```

  ```text
  146.98508839606276
  ```

### `mach_from_cas_at_altitude`

**In plain words:** Gives you the Mach number from the calibrated airspeed at an altitude of the standard air.

- **Call:** `m.f64.machFromCasAtAltitude(cas, altitude)` gives `number`. TypeScript: `machFromCasAtAltitude(cas: number, altitude: number): number`. Use `m.f32` for single precision.
- **Inputs:** cas, altitude, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in no unit.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `mach_from_cas_at_altitude`.
- **Example:**

  ```js
  console.log(m.f64.machFromCasAtAltitude(150, 10000));
  ```

  ```text
  0.8148319078518615
  ```

### `tas_from_mach_at_altitude`

**In plain words:** Gives you the true airspeed at a Mach number and an altitude of the standard air.

- **Call:** `m.f64.tasFromMachAtAltitude(mach, altitude)` gives `number`. TypeScript: `tasFromMachAtAltitude(mach: number, altitude: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, altitude, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `tas_from_mach_at_altitude`.
- **Example:**

  ```js
  console.log(m.f64.tasFromMachAtAltitude(0.8, 10000));
  ```

  ```text
  239.5706162125544
  ```

### `tas_from_cas_at_altitude`

**In plain words:** Gives you the true airspeed from the calibrated airspeed at an altitude of the standard air.

- **Call:** `m.f64.tasFromCasAtAltitude(cas, altitude)` gives `number`. TypeScript: `tasFromCasAtAltitude(cas: number, altitude: number): number`. Use `m.f32` for single precision.
- **Inputs:** cas, altitude, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `tas_from_cas_at_altitude`.
- **Example:**

  ```js
  console.log(m.f64.tasFromCasAtAltitude(150, 10000));
  ```

  ```text
  244.01222784215224
  ```

### `cas_from_tas_at_altitude`

**In plain words:** Gives you the calibrated airspeed from the true airspeed at an altitude of the standard air.

- **Call:** `m.f64.casFromTasAtAltitude(tas, altitude)` gives `number`. TypeScript: `casFromTasAtAltitude(tas: number, altitude: number): number`. Use `m.f32` for single precision.
- **Inputs:** tas, altitude, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `cas_from_tas_at_altitude`.
- **Example:**

  ```js
  console.log(m.f64.casFromTasAtAltitude(200, 10000));
  ```

  ```text
  120.7550405986841
  ```

### `eas_from_cas_at_altitude`

**In plain words:** Gives you the equivalent airspeed from the calibrated airspeed at an altitude of the standard air.

- **Call:** `m.f64.easFromCasAtAltitude(cas, altitude)` gives `number`. TypeScript: `easFromCasAtAltitude(cas: number, altitude: number): number`. Use `m.f32` for single precision.
- **Inputs:** cas, altitude, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `eas_from_cas_at_altitude`.
- **Example:**

  ```js
  console.log(m.f64.easFromCasAtAltitude(150, 10000));
  ```

  ```text
  141.63292355753487
  ```

### `dynamic_pressure_at_altitude`

**In plain words:** Gives you the dynamic pressure at a Mach number and an altitude of the standard air.

- **Call:** `m.f64.dynamicPressureAtAltitude(mach, altitude)` gives `number`. TypeScript: `dynamicPressureAtAltitude(mach: number, altitude: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, altitude, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in Pa.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `dynamic_pressure_at_altitude`.
- **Example:**

  ```js
  console.log(m.f64.dynamicPressureAtAltitude(0.8, 10000));
  ```

  ```text
  11843.447882025825
  ```

### `sutherland_viscosity`

**In plain words:** Gives you the dynamic viscosity of a gas at a temperature with the law of Sutherland.

- **Call:** `m.f64.sutherlandViscosity(t, mu_ref, t_ref, s)` gives `number`. TypeScript: `sutherlandViscosity(t: number, mu_ref: number, t_ref: number, s: number): number`. Use `m.f32` for single precision.
- **Inputs:** t, mu_ref, t_ref, s, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in Pa s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `sutherland_viscosity`.
- **Example:**

  ```js
  console.log(m.f64.sutherlandViscosity(300, 1.716e-5, 273.15, 110.4));
  ```

  ```text
  1.84591625119758e-05
  ```

### `kinematic_viscosity`

**In plain words:** Gives you the kinematic viscosity, the dynamic viscosity divided by the density.

- **Call:** `m.f64.kinematicViscosity(mu, density)` gives `number`. TypeScript: `kinematicViscosity(mu: number, density: number): number`. Use `m.f32` for single precision.
- **Inputs:** mu, density, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in m^2/s.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `kinematic_viscosity`.
- **Example:**

  ```js
  console.log(m.f64.kinematicViscosity(1.8e-5, 1.2));
  ```

  ```text
  1.5e-05
  ```

### `reynolds_number`

**In plain words:** Gives you the Reynolds number from the density, speed, length and dynamic viscosity.

- **Call:** `m.f64.reynoldsNumber(density, speed, length, mu)` gives `number`. TypeScript: `reynoldsNumber(density: number, speed: number, length: number, mu: number): number`. Use `m.f32` for single precision.
- **Inputs:** density, speed, length, mu, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in no unit.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `reynolds_number`.
- **Example:**

  ```js
  console.log(m.f64.reynoldsNumber(1.2, 50, 1.5, 1.8e-5));
  ```

  ```text
  5000000
  ```

### `reynolds_per_length`

**In plain words:** Gives you the Reynolds number per metre at a Mach number, static pressure, temperature and dynamic viscosity.

- **Call:** `m.f64.reynoldsPerLength(mach, static_pressure, temperature, mu)` gives `number`. TypeScript: `reynoldsPerLength(mach: number, static_pressure: number, temperature: number, mu: number): number`. Use `m.f32` for single precision.
- **Inputs:** mach, static_pressure, temperature, mu, all finite numbers in SI units (Pa, K, m/s, kg/m^3, m, Pa s). Mach and ratios have no unit.
- **Result:** `number` in 1/m.
- **Errors:** `AeroBasicError`, code `invalid_input`, when an input is outside its range: pressure, temperature, density, length or viscosity not above 0; Mach, impact pressure or speed below 0; gamma not above 1; recovery factor outside 0 to 1; a Mach number above 10 in an inverse.
- **Method:** The same closed form or bisection as the Rust function `reynolds_per_length`.
- **Example:**

  ```js
  console.log(m.f64.reynoldsPerLength(0.8, 26436, 223.15, 1.45e-5));
  ```

  ```text
  6818709.692299133
  ```

### `solve_dense`

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

- **Call:** `m.f64.solveDense(a)` gives `number[]`. TypeScript: `solveDense(a: ArrayLike<number>): number[]`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `a` | `ArrayLike<number>` | none | The equations: `n` rows, each with `n` coefficients and the right-hand side, in one flat list. `n` comes from the length. | length `n * (n + 1)`, finite numbers |
- **Result:** `number[]`: the `n` unknowns. The input list is not changed.
- **Errors:** `AeroBasicError` with `code` as below. `n` is 0, the length of `a` is not `n * (n + 1)`, a number is not finite, the equations have no single answer, or a result is not finite.
  - `not_finite`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `invalid_input`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
  - `singular`: The linear equations have no single answer. Check the geometry, for example repeated points, a zero chord or a flat wing.
- **Single precision:** Use `m.f32.solveDense(...)` for single precision. It rounds each argument to `f32`, and its results are `f32` values (the second line of the printed result below).
- **Method:** It uses Gaussian elimination with row swaps.
- **Example:**

  ```js
  console.log(m.f64.solveDense([2, 1, 5, 1, 3, 10]));
  console.log(m.f32.solveDense([2, 1, 5, 1, 3, 10]));
  ```

  ```text
  [ 1, 3 ]
  [ 1, 3 ]
  ```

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
- **Inputs:** a in [0,1) and design_cl in (0,2], with no units; x in (0,1] in chord units. All numeric inputs must be finite.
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

## Measured inputs

Plain calls do not change. A call with plain numbers has the same arguments, the same result and the same errors as before.

For when to use uncertain numbers, how a warning looks and which outputs can be unavailable, see the [guide for numbers with an uncertainty](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/numbers-with-an-uncertainty.md).

You can also give a measured number: a record `{ value, stdDev }`. You can mix records and plain numbers in the same call. A plain number is exact. The call below gives the plain result first, then the measured result for the same function:

```js
const plain = m.f64.thwaitesLCb(0.03); // a number
const measured = m.f64.thwaitesLCb({ value: 0.03, stdDev: 0.004 });
// measured.value equals plain. Also: measured.stdDev, measured.gradient (one entry for each input).
```

A function with one result gives `{ value, stdDev, gradient, warnings, unavailable }`. A function with named results gives one such record for each name, for example `r.yc.value`, `r.yc.stdDev` and `r.yc.gradient`, and the lists `warnings` and `unavailable` of the call. Only functions with real-number inputs accept records. Exact arguments (`te`, `n`, `designation`) must be plain numbers.

The call treats the inputs as independent. It uses the full gradient, so one input can change several results. A deviation of 0 gives an exact input. If an input is within two deviations of its limit or of a formula change, the call still gives the result. It adds a `near_limit` entry that names the input to `warnings` and writes a line with `console.warn`. If a result has a jump at a formula change, that result is `null` and `unavailable` gives the reason. If no result is left, the call throws an `AeroBasicError`.

A deviation that is negative, infinite or not a number throws an error with `input` equal to `stdDev`. A RiceMath `Uncertain` object throws an error, because its correlations would be lost. Give `{ value, stdDev }` records instead.

For inputs that are not independent, use the gradient. The variance is the sum over all pairs of inputs of `gradient[i] * gradient[j] * correlation[i][j] * stdDev[i] * stdDev[j]`:

```js
const r = m.f64.naca4Camber({ value: 0.02, stdDev: 0.002 }, { value: 0.4, stdDev: 0.02 }, 0.3);
const sd = [0.002, 0.02, 0];
const corr = [[1, 0.5, 0], [0.5, 1, 0], [0, 0, 1]];
let variance = 0;
for (let i = 0; i < 3; i += 1) {
  for (let j = 0; j < 3; j += 1) variance += r.yc.gradient[i] * r.yc.gradient[j] * corr[i][j] * sd[i] * sd[j];
}
console.log(Math.sqrt(variance)); // the deviation of yc for this correlation
```

Independent inputs (the default) are the same as `corr` equal to the identity matrix.

## Errors

A failed call throws an `AeroBasicError`, which extends `Error`. It has these properties:

- `status`: the status number of the call.
- `code`: the name of the status.
- `input`: the name of the wrong argument.
- `reason`: the reason in words.

For an error of the library, the low byte of `status` is the kind: use `status & 255`. Compare the kind with `STATUS`. For example, `status` 257 has the kind `STATUS.INVALID_INPUT`.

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
| `BAD_STD_DEV` | 8 | `bad_std_dev` |
| `BAD_CORRELATION` | 9 | `bad_correlation` |
| `UNAVAILABLE` | 10 | `unavailable` |
| `BAD_CALL` | 100 | `bad_call` |

`bad_call` means a wrong argument count, an unknown function name, a wrong argument type or a list that is too long. An argument list holds at most 16777216 values. A panic in the module is a `WebAssembly.RuntimeError`, not an `AeroBasicError`. After a panic, call `load` again.

## Number types

All arguments and results are JavaScript numbers. `f64` calculates in double precision. `f32` rounds each float argument to `f32`, and its results are `f32` values. In TypeScript, a list argument has the type `ArrayLike<Arg>`, where `Arg` is a number or a list of `Arg`. The list is flattened in order. An argument list holds at most 16777216 values.

- Angles are in radians.
- Airfoil lengths are in chord units.
- Joukowski lengths are in map-scale units (`z = zeta + 1/zeta`).
- Wing geometry is in span units.
- The free-stream speed is 1.
- Lift, moment, pressure and drag coefficients have no unit.

Use one instance for each thread. In a worker, call `load` again.

## Accuracy

Every result of the library was compared with a reference. The reference evaluates the same formulas or equations with mpmath (a Python library for exact decimal arithmetic) at 60 digits. The checks cover all 18 functions in double precision and in single precision.
The report of the checks gives each function a number called `worst`. It is the largest absolute error, divided by the machine rounding step (`eps`) times a scale of the row. The largest `worst` value over all functions is 170. A value of a few units means that the error is a few rounding steps.
The package tests call the module with 2896 data rows, 1448 for each precision. The status, the error field and the bits of each result are equal to the native Rust build.
These checks measure agreement with the mathematical models. They do not measure agreement with measured airfoil data. The methods assume incompressible, inviscid flow (air that does not change its density and has no friction).

## Release notes

- **Unreleased:** this page. It has a section for each function, with plain words and examples.
- **0.1.0 (2026-12-10, npm):** the first release of `@ricemath/aero-basic`. It has 18 functions, each in `f64` and `f32`, the `load`, `STATUS` and `AeroBasicError` exports, type declarations (`aero-basic.d.ts`) and the packaged `aero-basic.wasm` module.

The full list of changes is in [CHANGELOG.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/CHANGELOG.md).

## Help

Ask a question or report a fault on the [issues page](https://github.com/ricemath/ricemath-aero-basic/issues).

## Technical notes

This section is for maintainers. [docs/wasm.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/wasm.md) describes the wrapper and the module: how the module is built, its exports and the build checks. The `.wasm` file is built by `wasm/build-npm.sh` (target `wasm32-unknown-unknown`, release). The licence files and `NOTICE` of the repository go into the package. The types in `aero-basic.d.ts` are written by hand.

The examples of this page are tested: `wasm/tests/readme.mjs` runs each example block and compares its output with the block after it.

The batch functions and `batch_kernel` are available only in the Rust library.
Not in this language: naca4_thickness_batch, naca4_camber_batch, elliptic_wing_batch, batch_kernel

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
