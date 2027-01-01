# ricemath-aero-basic for PHP

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

## What it does

This package lets a PHP program call the ricemath-aero-basic library. The library works out the shape of a wing section (an airfoil) and the lift of a wing. You give a few numbers, such as thickness and angle. You get outline points, lift and drag.

The package is a thin layer over the C library of this project. It uses the FFI extension of PHP. It needs PHP 8.2 or later and no other package. Each C function has one static method of the class `RiceMath\AeroBasic\AeroBasic`. A call with a number and its standard deviation is also there.

## Install

1. Copy the `php/` folder of this project into your project.
2. Build the C library with cargo: `cargo build --release -p ricemath-aero-basic-capi`. This makes `target/release/libricemath_aero_basic_capi.so` (`.dylib` on macOS, `ricemath_aero_basic_capi.dll` on Windows).
3. Add the folder as a Composer path repository. In your `composer.json`:

```json
{
    "repositories": [{ "type": "path", "url": "php" }],
    "require": { "ricemath/aero-basic": "*@dev" }
}
```

Then run `composer update`. Without Composer, load the classes with your own autoloader. The namespace `RiceMath\AeroBasic` maps to `php/src/`.

The package looks for the C library in this order:

1. The file that the environment variable `RICEMATH_AERO_BASIC_LIB` names.
2. The folder `php/lib/`.
3. The system search of your operating system (for example `LD_LIBRARY_PATH`).

When no place has the library, the call throws an exception. Its text names each place that was tried.

## The ffi.enable setting

PHP lets a script load a C library only when the setting `ffi.enable` allows it. The default is `preload`. In the default setting, the command line works, but a web server does not.

- Command line: run `php -d ffi.enable=1 script.php`, or set `ffi.enable=1` in `php.ini`.
- Web server (PHP-FPM or Apache): the default `preload` setting does not allow `FFI::cdef` in a request. Use a preload script. In `php.ini` set `ffi.enable=preload` and `opcache.preload=/path/to/preload.php`. In `preload.php`, call `RiceMath\AeroBasic\Library::ffi()` one time. The library then stays loaded for all requests.
- Do not set `ffi.enable=1` on a web server that runs code you do not trust.

## Example

The example below uses a plain call, a call with a standard deviation and an error. Run it with `php -d ffi.enable=1`.

<!-- example of PHP Example -->
```php
<?php

declare(strict_types=1);

use RiceMath\AeroBasic\AeroBasic;
use RiceMath\AeroBasic\AeroBasicException;
use RiceMath\AeroBasic\Measured;

// The half thickness of a NACA 0012 at 30 percent of the chord.
$half = AeroBasic::naca4Thickness(0.12, 0.3, 0)->values[0];
printf("half thickness: %.7f\n", $half);

// The same, with a standard deviation for each input.
$r = AeroBasic::naca4ThicknessU(new Measured(0.12, 0.001), new Measured(0.3, 0.01), 0);
printf("with deviation: %.7f, std dev %.7f, note kind %d\n", $r->value, $r->stdDev, $r->noteKind());

// A wrong input throws an exception.
try {
    AeroBasic::naca4Thickness(-1.0, 0.3, 0);
} catch (AeroBasicException $e) {
    printf("error: %s, argument %d, field %s\n", $e->kind->name, $e->argument, $e->field);
}
```

<!-- expected output of PHP Example -->
```text
half thickness: 0.0600173
with deviation: 0.0600173, std dev 0.0005001, note kind 0
error: InvalidInput, argument 1, field t
```

## Errors

A call that fails throws `RiceMath\AeroBasic\AeroBasicException`. The class has these fields:

- `kind`: a value of the enum `ErrorKind`: `InvalidInput`, `NotFinite`, `NotConverged`, `Singular`, `NullPointer`, `Panic`, `UnknownError`, `BadStdDev`, `BadCorrelation`, `Unavailable` or `Loader` (the C library did not load).
- `argument`: the one-based place of the input at fault, or 0.
- `field`: the name of the input at fault, and `reason`: a short text.
- `expected`, `found`, `index`, `expectedValue`, `foundValue`: numbers that the library gives when it has them, or `null`.

## Results with a standard deviation

A method with the suffix `U` takes one `Measured` (a value and a standard deviation) for each real input. Use a standard deviation of 0 for an exact input. It returns a `MeasuredOut` (one result) or a `MeasuredResult` (several results, by name). A method with `Propagate` in its name takes lists of values and standard deviations. It can also give the gradient.

Each result has a note. Read the note of every result, also when the call did not fail:

- `noteKind()` is 0: normal.
- `noteKind()` is 1 (`isWarning()`): the value is valid, but an input is near its limit.
- `noteKind()` is 2 (`isUnavailable()`): the result has no standard deviation. The value and the standard deviation are NaN.
- `text()` gives the text of the note.

The methods with the suffix `F32` use the 32-bit `float` of the C library. All other methods use `double`.

## Functions

Each row of the table is one function. The plain call, the `F32` call and the calls with a standard deviation are on one row. The units are in the text of the inputs and of the result.

<!-- functions: begin (made by tools/gen_php.py) -->

| PHP calls | Inputs, with unit | Result, with unit |
|---|---|---|
| `solveDense`, `solveDenseF32` | `a`: the equations as one list of numbers; `n`: the number of unknowns, 1 or more | nothing. On success, the last number of each row holds the answer for that row. The function overwrites the other numbers, so keep a copy if you need them. |
| `naca4Thickness`, `naca4ThicknessF32`, `naca4ThicknessPropagate`, `naca4ThicknessPropagateF32`, `naca4ThicknessU`, `naca4ThicknessF32U` | `t`: full thickness as a fraction of the chord, no unit; `x`: place along the chord, no unit; `te`: `TrailingEdge::Open` keeps a small thickness at the back edge | the half thickness, as a fraction of the chord. |
| `naca4Camber`, `naca4CamberF32`, `naca4CamberPropagate`, `naca4CamberPropagateF32`, `naca4CamberU`, `naca4CamberF32U` | `m`: largest camber as a fraction of the chord, no unit; `p`: place of the largest camber as a fraction of the chord; `x`: place along the chord, from 0 to 1 | two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle. |
| `naca4Surface`, `naca4SurfaceF32`, `naca4SurfacePropagate`, `naca4SurfacePropagateF32`, `naca4SurfaceU`, `naca4SurfaceF32U` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `t`: full thickness, fraction of the chord, above 0 and at most 1; `x`: place on the mean line, from 0 to 1; `te`: open or closed back edge | four numbers in chord units: top x, top y, bottom x and bottom y. |
| `naca4ThicknessMax`, `naca4ThicknessMaxF32`, `naca4ThicknessMaxPropagate`, `naca4ThicknessMaxPropagateF32`, `naca4ThicknessMaxU`, `naca4ThicknessMaxF32U` | `t`: full thickness, fraction of the chord, above 0 and at most 1; `te`: open or closed back edge | two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place. |
| `joukowskiPoint`, `joukowskiPointF32`, `joukowskiPointPropagate`, `joukowskiPointPropagateF32`, `joukowskiPointU`, `joukowskiPointF32U` | `mux`: the sideways offset of the circle, from 0 to 0.5; `muy`: the up offset of the circle, from 0 to 0.5; `theta`: the angle round the circle, in radians | two numbers, x and y. The back edge is at x = 2, so the chord is not 1. |
| `joukowskiLift`, `joukowskiLiftF32`, `joukowskiLiftPropagate`, `joukowskiLiftPropagateF32`, `joukowskiLiftU`, `joukowskiLiftF32U` | `mux`: sideways offset of the circle, from 0 to 0.5; `muy`: up offset of the circle, from 0 to 0.5; `alpha`: angle of attack in radians | three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1. |
| `joukowskiCp`, `joukowskiCpF32`, `joukowskiCpPropagate`, `joukowskiCpPropagateF32`, `joukowskiCpU`, `joukowskiCpF32U` | `mux`: sideways offset of the circle, from 0 to 0.5; `muy`: up offset of the circle, from 0 to 0.5; `alpha`: angle of attack in radians; `theta`: the angle round the circle, in radians | the pressure coefficient, with no unit. The air speed is 1. |
| `liftingLine`, `liftingLineF32` | `aspect_ratio`: span squared divided by area, no unit, above 0; `taper`: tip chord divided by root chord, from 0 to 10; `alpha_root`: angle of attack at the wing root, in radians; `washout`: twist that lowers the tip angle, in radians; `a0`: lift slope of the wing section, per radian, above 0; `n`: the number of points along the half span, from 1 to 500; `work`: a work buffer of at least `n * (n + 1)` numbers | three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency. |
| `ellipticWing`, `ellipticWingF32`, `ellipticWingPropagate`, `ellipticWingPropagateF32`, `ellipticWingU`, `ellipticWingF32U` | `aspect_ratio`: span squared divided by area, no unit, above 0; `a0`: lift slope of the wing section, per radian, above 0; `alpha`: angle of attack in radians | two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1. |
| `naca5Constants`, `naca5ConstantsF32`, `naca5ConstantsPropagate`, `naca5ConstantsPropagateF32`, `naca5ConstantsU`, `naca5ConstantsF32U` | `design_cl`: the lift coefficient that the curve is made for, no unit, above 0 and at most 2; `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4 | two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height. |
| `naca5Camber`, `naca5CamberF32`, `naca5CamberPropagate`, `naca5CamberPropagateF32`, `naca5CamberU`, `naca5CamberF32U` | `design_cl`: design lift coefficient, above 0 and at most 2; `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4; `x`: place along the chord, from 0 to 1 | two numbers: the height of the mean line and its slope. The slope has no unit. |
| `naca5Surface`, `naca5SurfaceF32`, `naca5SurfacePropagate`, `naca5SurfacePropagateF32`, `naca5SurfaceU`, `naca5SurfaceF32U` | `design_cl`: design lift coefficient, above 0 and at most 2; `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4; `t`: full thickness, fraction of the chord, above 0 and at most 1; `x`: place on the mean line, from 0 to 1; `te`: open or closed back edge | four numbers in chord units: top x, top y, bottom x and bottom y. |
| `naca4Nodes`, `naca4NodesF32` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `t`: full thickness, fraction of the chord, above 0 and at most 1; `te`: open or closed back edge; `out`: your list of points to fill | nothing. The function fills `out` with x and y pairs. They run from the back edge along the bottom to the front edge and back along the top. |
| `hessSmith`, `hessSmithF32` | `nodes`: the corner points as x and y pairs, in one length unit; `alpha`: angle of attack in radians; `work`: a work buffer; `cp`: your list for the pressure coefficients | three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1. |
| `naca5ReflexConstants`, `naca5ReflexConstantsF32` | see the section | see the section |
| `naca5ReflexCamber`, `naca5ReflexCamberF32`, `naca5ReflexCamberPropagate`, `naca5ReflexCamberPropagateF32`, `naca5ReflexCamberU`, `naca5ReflexCamberF32U` | `designation` (221, 231, 241 or 251), `design_cl` (no unit, above 0, at most 2), `x` (fraction of the chord, 0 to 1) | two numbers: the height in chord units and the slope. |
| `naca5ReflexSurface`, `naca5ReflexSurfaceF32`, `naca5ReflexSurfacePropagate`, `naca5ReflexSurfacePropagateF32`, `naca5ReflexSurfaceU`, `naca5ReflexSurfaceF32U` | see the section | see the section |
| `naca6MeanLine`, `naca6MeanLineF32`, `naca6MeanLinePropagate`, `naca6MeanLinePropagateF32`, `naca6MeanLineU`, `naca6MeanLineF32U` | `a` (0 up to but not 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1, fraction of the chord) | two numbers: the height in chord units and the slope. `naca6_mean_line_g_h` gives the constants `g` and `h`. The 6-series thickness forms are `naca6_thickness`, `naca6_thickness_max`, `naca6_leading_edge_radius` and `naca6_surface`; they are in Rust, Go, Ada, JavaScript and Excel. |
| `naca6MeanLineGH`, `naca6MeanLineGHF32`, `naca6MeanLineGHPropagate`, `naca6MeanLineGHPropagateF32`, `naca6MeanLineGHU`, `naca6MeanLineGHF32U` | see the section | see the section |
| `naca6Thickness`, `naca6ThicknessF32` | `family` (`Naca6Family`), `t` (0.06 to 0.21, thickness over chord), `x` (0 to 1, fraction of the chord) | `[y, slope]`, chord units. Invalid input gives an error. |
| `naca6ThicknessMax`, `naca6ThicknessMaxF32` | see the section | see the section |
| `naca6LeadingEdgeRadius`, `naca6LeadingEdgeRadiusF32` | see the section | see the section |
| `naca6Surface`, `naca6SurfaceF32` | `family`, `t` (0.06 to 0.21), `a` (0 to 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1) | see the section |
| `thinNaca4`, `thinNaca4F32`, `thinNaca4Propagate`, `thinNaca4PropagateF32`, `thinNaca4U`, `thinNaca4F32U` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `alpha`: angle of attack in radians | four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord. |
| `thinNaca4Fourier`, `thinNaca4FourierF32`, `thinNaca4FourierPropagate`, `thinNaca4FourierPropagateF32`, `thinNaca4FourierU`, `thinNaca4FourierF32U` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `n`: the number of the term, a whole number from 1 to 100000 | the coefficient, with no unit. It is 0 for a flat plate. |
| `vlm`, `vlmF32` | `aspect_ratio`: span squared divided by area, no unit, above 0; `taper`: tip chord divided by root chord, from 0 to 10; `sweep`: the angle of lean, in radians, from -1.4 to 1.4; `alpha`: angle of attack in radians; `n`: the number of strips along the span, an even number from 2 to 500; `work`: a work buffer of at least `n * (n + 1)` numbers | two numbers with no unit: the lift coefficient and the induced drag coefficient. |
| `thwaitesTheta`, `thwaitesThetaF32` | `x` in length (first value 0, strictly increasing), `u` in length per time (above 0, same count as `x`, at least 2), `nu` in length squared per time (above 0) | one number, the thickness at the last station, in length. This function has no measured form because its input is a list. |
| `thwaitesLambda`, `thwaitesLambdaF32`, `thwaitesLambdaPropagate`, `thwaitesLambdaPropagateF32`, `thwaitesLambdaU`, `thwaitesLambdaF32U` | `theta` in length (not negative), `nu` in length squared per time (above 0), `dudx` in 1 per time | one number (no unit). |
| `thwaitesLCb`, `thwaitesLCbF32`, `thwaitesLCbPropagate`, `thwaitesLCbPropagateF32`, `thwaitesLCbU`, `thwaitesLCbF32U` | see the section | see the section |
| `thwaitesHCb`, `thwaitesHCbF32`, `thwaitesHCbPropagate`, `thwaitesHCbPropagateF32`, `thwaitesHCbU`, `thwaitesHCbF32U` | see the section | see the section |
| `kpDeltaStarRatio`, `kpDeltaStarRatioF32`, `kpDeltaStarRatioPropagate`, `kpDeltaStarRatioPropagateF32`, `kpDeltaStarRatioU`, `kpDeltaStarRatioF32U` | `lambda`, the pressure-gradient number, from -12 to 12 (no unit) | one number, the ratio of the displacement thickness to the layer thickness (no unit). |
| `kpThetaRatio`, `kpThetaRatioF32`, `kpThetaRatioPropagate`, `kpThetaRatioPropagateF32`, `kpThetaRatioU`, `kpThetaRatioF32U` | `lambda`, from -12 to 12 (no unit) | one number (no unit). |
| `kpWallShearParameter`, `kpWallShearParameterF32`, `kpWallShearParameterPropagate`, `kpWallShearParameterPropagateF32`, `kpWallShearParameterU`, `kpWallShearParameterF32U` | `lambda`, from -12 to 12 (no unit) | one number (no unit). |
| `headH1Cb`, `headH1CbF32`, `headH1CbPropagate`, `headH1CbPropagateF32`, `headH1CbU`, `headH1CbF32U` | see the section | see the section |
| `headEntrainmentFCb`, `headEntrainmentFCbF32`, `headEntrainmentFCbPropagate`, `headEntrainmentFCbPropagateF32`, `headEntrainmentFCbU`, `headEntrainmentFCbF32U` | see the section | see the section |
| `ludwiegTillmannCf`, `ludwiegTillmannCfF32`, `ludwiegTillmannCfPropagate`, `ludwiegTillmannCfPropagateF32`, `ludwiegTillmannCfU`, `ludwiegTillmannCfF32U` | `h`, the shape factor, from 1.2 to 2.8 (no unit); `re_theta`, the Reynolds number from 250 to 10000 (no unit) | one number, the skin-friction coefficient (no unit). |
| `vlmGeneral`, `vlmGeneralF32` | `aspect_ratio`, `taper`, `sweep`, `alpha`: as in `vlm`; `strips`: an even number from 2 to 100; `options`: `spacing` (`Equal` or `Cosine`), `dihedral` in radians (from -1.2 to 1.2), `camber_slope` (empty, or the slope of the camber line at each control point, `strips * rows` numbers from -1 to 1) and `moment_ref` (the point `[x, z]` of the moment, span is 2); `work`: a work buffer of at least `N * (N + 1)` numbers, `N = strips * rows` | three numbers with no unit: lift coefficient, induced drag coefficient and pitching moment coefficient (nose up is positive, reference chord is area divided by span). |
| `liftingLineGeneral`, `liftingLineGeneralF32` | Finite aspect ratio greater than zero; tip/root chord ratio from 0 to 10; 1 to 500 finite angles in radians; finite section lift slope greater than zero per radian | `[CL, CDi, Cl]`, three numbers with no units: lift, induced drag and rolling moment divided by dynamic pressure, wing area and span. Zero loading gives three zeros. |
| `liftingLineNonlinear`, `liftingLineNonlinearF32` | The wing and angle inputs follow `lifting_line_general` | `[CL, CDi, Cl]`, with the same units and signs as `lifting_line_general`. |
| `standardAtmosphere`, `standardAtmosphereF32` | `h`: geopotential altitude in metres, from -5000 to 84852 | four numbers: temperature in K, pressure in Pa, density in kg/m^3, speed of sound in m/s. |
| `geopotentialAltitude`, `geopotentialAltitudeF32` | `z`: geometric altitude in metres, above `-r0`; `r0`: earth radius in metres, above 0 | the geopotential altitude in metres. |
| `geometricAltitude`, `geometricAltitudeF32` | `h`: geopotential altitude in metres, below `r0`; `r0`: earth radius in metres, above 0 | the geometric altitude in metres. |
| `pressureAltitude`, `pressureAltitudeF32` | `p`: pressure in Pa, from the pressure at 84852 m to the pressure at -5000 m | the geopotential altitude in metres. |
| `densityAltitude`, `densityAltitudeF32` | `rho`: density in kg/m^3, from the density at 84852 m to the density at -5000 m | the geopotential altitude in metres. |
| `prandtlGlauert`, `prandtlGlauertF32` | `value`: a pressure coefficient or a lift slope, no unit; `mach`: Mach number, at least 0 and below 1 | the corrected value, same unit as `value`. |
| `impactPressureGamma`, `impactPressureGammaF32` | see the section | see the units above. |
| `impactPressure`, `impactPressureF32` | see the section | see the units above. |
| `machFromImpactPressureGamma`, `machFromImpactPressureGammaF32` | see the section | see the units above. |
| `machFromImpactPressure`, `machFromImpactPressureF32`, `machFromImpactPressurePropagate`, `machFromImpactPressurePropagateF32`, `machFromImpactPressureU`, `machFromImpactPressureF32U` | see the section | see the units above. |
| `casFromMach`, `casFromMachF32`, `casFromMachPropagate`, `casFromMachPropagateF32`, `casFromMachU`, `casFromMachF32U` | see the section | see the units above. |
| `machFromCas`, `machFromCasF32` | see the section | see the units above. |
| `tasFromMach`, `tasFromMachF32` | see the section | see the units above. |
| `machFromTas`, `machFromTasF32` | see the section | see the units above. |
| `casFromTas`, `casFromTasF32` | see the section | see the units above. |
| `tasFromCas`, `tasFromCasF32`, `tasFromCasPropagate`, `tasFromCasPropagateF32`, `tasFromCasU`, `tasFromCasF32U` | see the section | see the units above. |
| `easFromMach`, `easFromMachF32` | see the section | see the units above. |
| `easFromTas`, `easFromTasF32` | see the section | see the units above. |
| `tasFromEas`, `tasFromEasF32` | see the section | see the units above. |
| `easFromCas`, `easFromCasF32` | see the section | see the units above. |
| `dynamicPressureGamma`, `dynamicPressureGammaF32` | see the section | see the units above. |
| `dynamicPressure`, `dynamicPressureF32` | see the section | see the units above. |
| `dynamicPressureFromTas`, `dynamicPressureFromTasF32` | see the section | see the units above. |
| `compressibilityRatio`, `compressibilityRatioF32` | see the section | see the units above. |
| `totalTemperature`, `totalTemperatureF32`, `totalTemperaturePropagate`, `totalTemperaturePropagateF32`, `totalTemperatureU`, `totalTemperatureF32U` | see the section | see the units above. |
| `staticTemperature`, `staticTemperatureF32` | see the section | see the units above. |
| `knotsToMs`, `knotsToMsF32` | see the section | see the units above. |
| `feetToM`, `feetToMF32` | see the section | see the units above. |
| `impactPressureAtAltitude`, `impactPressureAtAltitudeF32` | see the section | see the units above. |
| `casFromMachAtAltitude`, `casFromMachAtAltitudeF32` | see the section | see the units above. |
| `machFromCasAtAltitude`, `machFromCasAtAltitudeF32` | see the section | see the units above. |
| `tasFromMachAtAltitude`, `tasFromMachAtAltitudeF32` | see the section | see the units above. |
| `tasFromCasAtAltitude`, `tasFromCasAtAltitudeF32` | see the section | see the units above. |
| `casFromTasAtAltitude`, `casFromTasAtAltitudeF32` | see the section | see the units above. |
| `easFromCasAtAltitude`, `easFromCasAtAltitudeF32` | see the section | see the units above. |
| `dynamicPressureAtAltitude`, `dynamicPressureAtAltitudeF32` | see the section | see the units above. |
| `sutherlandViscosity`, `sutherlandViscosityF32` | see the section | see the units above. |
| `kinematicViscosity`, `kinematicViscosityF32` | see the section | see the units above. |
| `reynoldsNumber`, `reynoldsNumberF32` | see the section | see the units above. |
| `reynoldsPerLength`, `reynoldsPerLengthF32` | see the section | see the units above. |
| `errorKind` | see the section | see the section |
| `errorKindName` | see the section | see the section |
| `version` | see the section | see the section |
| `noteText` | see the section | see the section |

Not in this language: batch_kernel, elliptic_wing_batch, naca4_camber_batch, naca4_thickness_batch.

## Each function

### solveDense

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Call:** `AeroBasic::solveDense(array $a, int $n)`

### naca4Thickness

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Call:** `AeroBasic::naca4Thickness(float $t, float $x, int $te)`

### naca4Camber

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `AeroBasic::naca4Camber(float $m, float $p, float $x)`

### naca4Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Call:** `AeroBasic::naca4Surface(float $m, float $p, float $t, float $x, int $te)`

### naca4ThicknessMax

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Call:** `AeroBasic::naca4ThicknessMax(float $t, int $te)`

### joukowskiPoint

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Call:** `AeroBasic::joukowskiPoint(float $mux, float $muy, float $theta)`

### joukowskiLift

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Call:** `AeroBasic::joukowskiLift(float $mux, float $muy, float $alpha)`

### joukowskiCp

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Call:** `AeroBasic::joukowskiCp(float $mux, float $muy, float $alpha, float $theta)`

### liftingLine

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Call:** `AeroBasic::liftingLine(float $aspectRatio, float $taper, float $alphaRoot, float $washout, float $a0, int $n, array $work)`

### ellipticWing

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Call:** `AeroBasic::ellipticWing(float $aspectRatio, float $a0, float $alpha)`

### naca5Constants

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Call:** `AeroBasic::naca5Constants(float $designCl, float $p)`

### naca5Camber

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `AeroBasic::naca5Camber(float $designCl, float $p, float $x)`

### naca5Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:** `AeroBasic::naca5Surface(float $designCl, float $p, float $t, float $x, int $te)`

### naca4Nodes

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Call:** `AeroBasic::naca4Nodes(float $m, float $p, float $t, int $te)`

### hessSmith

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Call:** `AeroBasic::hessSmith(array $nodes, float $alpha, array $work, array $cp)`

### naca5ReflexCamber

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

**Call:** `AeroBasic::naca5ReflexCamber(int $designation, float $designCl, float $x)`

### naca6MeanLine

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

**Call:** `AeroBasic::naca6MeanLine(float $a, float $designCl, float $x)`

### naca6Thickness

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Call:** `AeroBasic::naca6Thickness(int $family, float $t, float $x)`

### naca6ThicknessMax

**In plain words:** Gives the chord place of the largest thickness of a 6-series family.

**Call:** `AeroBasic::naca6ThicknessMax(int $family)`

### naca6LeadingEdgeRadius

**In plain words:** Gives the leading edge radius (chord units) of a 6-series section of thickness `t` (0.06 to 0.21).

**Call:** `AeroBasic::naca6LeadingEdgeRadius(int $family, float $t)`

### naca6Surface

**In plain words:** Gives upper and lower surface points `[xu, yu, xl, yl]` of a 6-series section with the mean line of `naca6_mean_line`.

**Call:** `AeroBasic::naca6Surface(int $family, float $t, float $a, float $designCl, float $x)`

### thinNaca4

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:** `AeroBasic::thinNaca4(float $m, float $p, float $alpha)`

### thinNaca4Fourier

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Call:** `AeroBasic::thinNaca4Fourier(float $m, float $p, int $n)`

### vlm

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Call:** `AeroBasic::vlm(float $aspectRatio, float $taper, float $sweep, float $alpha, int $n, array $work)`

### thwaitesTheta

**In plain words:** Gives the momentum thickness at the last station of a surface from the edge speed at each station.

**Call:** `AeroBasic::thwaitesTheta(array $x, array $u, float $nu)`

### thwaitesLambda

**In plain words:** Gives the Thwaites pressure-gradient number from the momentum thickness, the viscosity and the change of the edge speed along the wall.

**Call:** `AeroBasic::thwaitesLambda(float $theta, float $nu, float $dudx)`

### kpDeltaStarRatio

**In plain words:** Gives the displacement thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `AeroBasic::kpDeltaStarRatio(float $lambda)`

### kpThetaRatio

**In plain words:** Gives the momentum thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `AeroBasic::kpThetaRatio(float $lambda)`

### kpWallShearParameter

**In plain words:** Gives the wall shear of the Karman-Pohlhausen profile as a number without unit.

**Call:** `AeroBasic::kpWallShearParameter(float $lambda)`

### ludwiegTillmannCf

**In plain words:** Gives the skin-friction coefficient of a turbulent boundary layer from its shape factor and its momentum-thickness Reynolds number.

**Call:** `AeroBasic::ludwiegTillmannCf(float $h, float $reTheta)`

### vlmGeneral

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**Call:** `AeroBasic::vlmGeneral(float $aspectRatio, float $taper, float $sweep, float $alpha, int $strips, int $rows, int $spacing, float $dihedral, array $camberSlope, array $momentRef, array $work)`

### liftingLineGeneral

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

**Call:** `AeroBasic::liftingLineGeneral(float $aspectRatio, float $taper, array $alpha, float $a0, array $work)`

### liftingLineNonlinear

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

**Call:** `AeroBasic::liftingLineNonlinear(float $aspectRatio, float $taper, array $alpha, callable $section, float $damping, float $tolerance, int $maxSteps, array $work)`

### standardAtmosphere

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**Call:** `AeroBasic::standardAtmosphere(float $h)`

### geopotentialAltitude

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**Call:** `AeroBasic::geopotentialAltitude(float $z, float $r0)`

### geometricAltitude

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**Call:** `AeroBasic::geometricAltitude(float $h, float $r0)`

### pressureAltitude

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**Call:** `AeroBasic::pressureAltitude(float $p)`

### densityAltitude

**In plain words:** Tells you at which altitude the standard air has a given density.

**Call:** `AeroBasic::densityAltitude(float $rho)`

### prandtlGlauert

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**Call:** `AeroBasic::prandtlGlauert(float $value, float $mach)`

### impactPressureGamma

**In plain words:** Gives the impact pressure `qc = Pt - P` for a ratio of specific heats `gamma`.

**Call:** `AeroBasic::impactPressureGamma(float $mach, float $staticPressure, float $gamma)`

### impactPressure

**In plain words:** Gives the impact pressure `qc = Pt - P` of air.

**Call:** `AeroBasic::impactPressure(float $mach, float $staticPressure)`

### machFromImpactPressureGamma

**In plain words:** Gives the Mach number from the impact pressure, for a ratio of specific heats `gamma`.

**Call:** `AeroBasic::machFromImpactPressureGamma(float $qc, float $staticPressure, float $gamma)`

### machFromImpactPressure

**In plain words:** Gives the Mach number from the impact pressure of air.

**Call:** `AeroBasic::machFromImpactPressure(float $qc, float $staticPressure)`

### casFromMach

**In plain words:** Gives the calibrated airspeed from the Mach number and the static pressure.

**Call:** `AeroBasic::casFromMach(float $mach, float $staticPressure)`

### machFromCas

**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.

**Call:** `AeroBasic::machFromCas(float $cas, float $staticPressure)`

### tasFromMach

**In plain words:** Gives the true airspeed `TAS = M sqrt(g R T)`.

**Call:** `AeroBasic::tasFromMach(float $mach, float $temperature)`

### machFromTas

**In plain words:** Gives the Mach number from the true airspeed.

**Call:** `AeroBasic::machFromTas(float $tas, float $temperature)`

### casFromTas

**In plain words:** Gives the calibrated airspeed from the true airspeed.

**Call:** `AeroBasic::casFromTas(float $tas, float $staticPressure, float $temperature)`

### tasFromCas

**In plain words:** Gives the true airspeed from the calibrated airspeed.

**Call:** `AeroBasic::tasFromCas(float $cas, float $staticPressure, float $temperature)`

### easFromMach

**In plain words:** Gives the equivalent airspeed `EAS = a0 M sqrt(P/P0)`.

**Call:** `AeroBasic::easFromMach(float $mach, float $staticPressure)`

### easFromTas

**In plain words:** Gives the equivalent airspeed `EAS = TAS sqrt(rho/rho0)`.

**Call:** `AeroBasic::easFromTas(float $tas, float $density)`

### tasFromEas

**In plain words:** Gives the true airspeed from the equivalent airspeed, `TAS = EAS sqrt(rho0/rho)`.

**Call:** `AeroBasic::tasFromEas(float $eas, float $density)`

### easFromCas

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.

**Call:** `AeroBasic::easFromCas(float $cas, float $staticPressure)`

### dynamicPressureGamma

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` for a ratio of specific heats `gamma`.

**Call:** `AeroBasic::dynamicPressureGamma(float $mach, float $staticPressure, float $gamma)`

### dynamicPressure

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` of air.

**Call:** `AeroBasic::dynamicPressure(float $mach, float $staticPressure)`

### dynamicPressureFromTas

**In plain words:** Gives the dynamic pressure `q = rho V^2 / 2`.

**Call:** `AeroBasic::dynamicPressureFromTas(float $tas, float $density)`

### compressibilityRatio

**In plain words:** Gives the compressibility ratio `qc / q` of air (1 at Mach 0).

**Call:** `AeroBasic::compressibilityRatio(float $mach)`

### totalTemperature

**In plain words:** Gives the total temperature `T (1 + r (g-1)/2 M^2)` of air.

**Call:** `AeroBasic::totalTemperature(float $staticTemperature, float $mach, float $recoveryFactor)`

### staticTemperature

**In plain words:** Gives the static temperature from the total temperature, `T = Tt / (1 + r (g-1)/2 M^2)`.

**Call:** `AeroBasic::staticTemperature(float $totalTemperature, float $mach, float $recoveryFactor)`

### knotsToMs

**In plain words:** Gives metres per second from knots (1852/3600, exact).

**Call:** `AeroBasic::knotsToMs(float $knots)`

### feetToM

**In plain words:** Gives metres from feet (0.3048, exact).

**Call:** `AeroBasic::feetToM(float $feet)`

### impactPressureAtAltitude

**In plain words:** Gives the impact pressure of air at a standard altitude. See [`impact_pressure`].

**Call:** `AeroBasic::impactPressureAtAltitude(float $mach, float $altitude)`

### casFromMachAtAltitude

**In plain words:** Gives the calibrated airspeed of air at a standard altitude. See [`cas_from_mach`].

**Call:** `AeroBasic::casFromMachAtAltitude(float $mach, float $altitude)`

### machFromCasAtAltitude

**In plain words:** Gives the Mach number from the calibrated airspeed at a standard altitude.

**Call:** `AeroBasic::machFromCasAtAltitude(float $cas, float $altitude)`

### tasFromMachAtAltitude

**In plain words:** Gives the true airspeed from the Mach number at a standard altitude.

**Call:** `AeroBasic::tasFromMachAtAltitude(float $mach, float $altitude)`

### tasFromCasAtAltitude

**In plain words:** Gives the true airspeed from the calibrated airspeed at a standard altitude.

**Call:** `AeroBasic::tasFromCasAtAltitude(float $cas, float $altitude)`

### casFromTasAtAltitude

**In plain words:** Gives the calibrated airspeed from the true airspeed at a standard altitude.

**Call:** `AeroBasic::casFromTasAtAltitude(float $tas, float $altitude)`

### easFromCasAtAltitude

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed at a standard altitude.

**Call:** `AeroBasic::easFromCasAtAltitude(float $cas, float $altitude)`

### dynamicPressureAtAltitude

**In plain words:** Gives the dynamic pressure of air at a standard altitude. See [`dynamic_pressure`].

**Call:** `AeroBasic::dynamicPressureAtAltitude(float $mach, float $altitude)`

### sutherlandViscosity

**In plain words:** Gives the dynamic viscosity from Sutherland's law.

**Call:** `AeroBasic::sutherlandViscosity(float $t, float $muRef, float $tRef, float $s)`

### kinematicViscosity

**In plain words:** Gives the kinematic viscosity `nu = mu / rho`.

**Call:** `AeroBasic::kinematicViscosity(float $mu, float $density)`

### reynoldsNumber

**In plain words:** Gives the Reynolds number `rho V L / mu`.

**Call:** `AeroBasic::reynoldsNumber(float $density, float $speed, float $length, float $mu)`

### reynoldsPerLength

**In plain words:** Gives the Reynolds number per metre of air, `rho V / mu`, from the Mach number.

**Call:** `AeroBasic::reynoldsPerLength(float $mach, float $staticPressure, float $temperature, float $mu)`

<!-- functions: end -->

## Release notes

No release yet.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
