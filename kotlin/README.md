# ricemath-aero-basic for Kotlin

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library computes airfoil shapes, wing lift and induced drag, and the air data of an aircraft. This package lets a Kotlin program call it. The package is a thin layer over the Java package: it has named and default arguments, results with field names and KDoc on each name. It does no calculation. The C library does the work.

Use it on the desktop or on a server, with Java 22 or later. It does not run on Android.

## Install and run

The package is not on a package index. Build it from the source folder with `javac` and `kotlinc`. You need Java 22 or later, `kotlinc` with its `kotlin-stdlib.jar`, and a Rust tool chain for the C library.

```sh
cargo build --release --offline --locked -p ricemath-aero-basic-capi
mkdir -p target/kotlin/java target/kotlin/classes
javac --release 22 -d target/kotlin/java java/src/main/java/com/ricemath/aerobasic/*.java
kotlinc -jvm-target 22 -cp target/kotlin/java -d target/kotlin/classes kotlin/src/main/kotlin/com/ricemath/aerobasic/kotlin/*.kt Example.kt
java --enable-native-access=ALL-UNNAMED -Dricemath.aero-basic.lib="$PWD/target/release/libricemath_aero_basic_capi.so" -cp target/kotlin/java:target/kotlin/classes:/path/to/kotlinc/lib/kotlin-stdlib.jar ExampleKt
```

Save the example below as `Example.kt`. On macOS the native file is `libricemath_aero_basic_capi.dylib`. On Windows it is `ricemath_aero_basic_capi.dll`. The Java loader looks for the native file in the same way as the Java package: first the system property `ricemath.aero-basic.lib`, then the environment variable `RICEMATH_AERO_BASIC_LIB`.

The package name is `com.ricemath.aerobasic.kotlin`. Angles are in radians. Lengths of an airfoil are fractions of the chord.

## Example

```kotlin
import com.ricemath.aerobasic.kotlin.AeroBasicException
import com.ricemath.aerobasic.kotlin.Spacing
import com.ricemath.aerobasic.kotlin.measured
import com.ricemath.aerobasic.kotlin.naca4Thickness
import com.ricemath.aerobasic.kotlin.vlmGeneral
import java.util.Locale

fun main() {
    val lattice = vlmGeneral(
        aspectRatio = 6.0, taper = 1.0, sweep = 0.0, alpha = 0.1, strips = 6, rows = 1,
        spacing = Spacing.EQUAL, dihedral = 0.0, camberSlope = DoubleArray(0),
        momentRef = DoubleArray(2), work = DoubleArray(42),
    )
    println(String.format(Locale.ROOT, "Lattice: %.6f %.6f %.6f", lattice.cl, lattice.cdi, lattice.moment))
    val half = naca4Thickness(t = 0.12, x = 0.5, te = 0)
    println(String.format(Locale.ROOT, "Half thickness: %.6f chord", half))
    val uncertain = naca4Thickness(t = measured(0.12, 0.001), x = measured(0.5), te = 0)
    val out = uncertain.output(0)
    println(String.format(Locale.ROOT, "With a standard deviation: %.6f +/- %.6f", out.value(), out.stdDev()))
    try {
        naca4Thickness(t = -0.12, x = 0.5, te = 0)
    } catch (error: AeroBasicException) {
        println("${error.kind()}: ${error.field()}")
    }
}
```

Output:

<!-- expected output of Kotlin Example -->
```text
Lattice: 0.457438 0.009638 -0.113788
Half thickness: 0.052940 chord
With a standard deviation: 0.052940 +/- 0.000441
INVALID_INPUT: t
```

## Errors

A call that fails throws `AeroBasicException`. Read `kind()` for the type of the error (for example `INVALID_INPUT` or `NOT_FINITE`) and `field()` for the name of the input that causes it. `reason()` gives the text. A `Measured` value with a standard deviation that is negative or not a finite number throws the kind `BAD_STD_DEV`.

## Results with a standard deviation

A call with `Measured` inputs gives an `UncertainResult`. Make an input with `measured(value, stdDev)`. The standard deviation of an exact input is 0.0, which is the default. Read an output with `result.output(i)`: it has `value()`, `stdDev()` and `gradient()`. An output can have no standard deviation. Then `result.available(i)` is false, `reason` gives the cause (the note of the output), and a read of its numbers throws the kind `UNAVAILABLE`. `result.warnings` lists the warnings, for example `near_limit` and the input that causes it. A call with the name ending in `Propagate` takes arrays of values and standard deviations. Its argument `correlation` is the optional correlation matrix, row by row; the default `null` means that the inputs are not correlated.

## Functions

Each function has a `Double` form. Most have a `Float` form with the same name. A function with `Measured` inputs, or with the name ending in `Propagate`, gives an uncertain result. The line of a function in the table shows its forms. The functions that are not in this package are in `kotlin/not-in-this-package.tsv`.

<!-- kotlin-functions:begin -->

| Function | Inputs, with units | Result, with unit | Forms |
| --- | --- | --- | --- |
| `solveDense` | `a`: the equations as one list of numbers; `n`: the number of unknowns, 1 or more | nothing. On success, the last number of each row holds the answer for that row. The function overwrites the other numbers, so keep a copy if you need them. | `Double`, `Float` |
| `naca4Thickness` | `t`: full thickness as a fraction of the chord, no unit; `x`: place along the chord, no unit; `te`: `TrailingEdge::Open` keeps a small thickness at the back edge | the half thickness, as a fraction of the chord. | `Double`, `Float`, `Measured`, `Propagate` |
| `naca4Camber` | `m`: largest camber as a fraction of the chord, no unit; `p`: place of the largest camber as a fraction of the chord; `x`: place along the chord, from 0 to 1 | two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle. | `Double`, `Float`, `Measured`, `Propagate` |
| `naca4Surface` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `t`: full thickness, fraction of the chord, above 0 and at most 1; `x`: place on the mean line, from 0 to 1; `te`: open or closed back edge | four numbers in chord units: top x, top y, bottom x and bottom y. | `Double`, `Float`, `Measured`, `Propagate` |
| `naca4ThicknessMax` | `t`: full thickness, fraction of the chord, above 0 and at most 1; `te`: open or closed back edge | two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place. | `Double`, `Float`, `Measured`, `Propagate` |
| `joukowskiPoint` | `mux`: the sideways offset of the circle, from 0 to 0.5; `muy`: the up offset of the circle, from 0 to 0.5; `theta`: the angle round the circle, in radians | two numbers, x and y. The back edge is at x = 2, so the chord is not 1. | `Double`, `Float`, `Measured`, `Propagate` |
| `joukowskiLift` | `mux`: sideways offset of the circle, from 0 to 0.5; `muy`: up offset of the circle, from 0 to 0.5; `alpha`: angle of attack in radians | three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1. | `Double`, `Float`, `Measured`, `Propagate` |
| `joukowskiCp` | `mux`: sideways offset of the circle, from 0 to 0.5; `muy`: up offset of the circle, from 0 to 0.5; `alpha`: angle of attack in radians; `theta`: the angle round the circle, in radians | the pressure coefficient, with no unit. The air speed is 1. | `Double`, `Float`, `Measured`, `Propagate` |
| `standardAtmosphere` | `h`: geopotential altitude in metres, from -5000 to 84852 | four numbers: temperature in K, pressure in Pa, density in kg/m^3, speed of sound in m/s. | `Double`, `Float` |
| `geopotentialAltitude` | `z`: geometric altitude in metres, above `-r0`; `r0`: earth radius in metres, above 0 | the geopotential altitude in metres. | `Double`, `Float` |
| `geometricAltitude` | `h`: geopotential altitude in metres, below `r0`; `r0`: earth radius in metres, above 0 | the geometric altitude in metres. | `Double`, `Float` |
| `pressureAltitude` | `p`: pressure in Pa, from the pressure at 84852 m to the pressure at -5000 m | the geopotential altitude in metres. | `Double`, `Float` |
| `densityAltitude` | `rho`: density in kg/m^3, from the density at 84852 m to the density at -5000 m | the geopotential altitude in metres. | `Double`, `Float` |
| `prandtlGlauert` | `value`: a pressure coefficient or a lift slope, no unit; `mach`: Mach number, at least 0 and below 1 | the corrected value, same unit as `value`. | `Double`, `Float` |
| `liftingLine` | `aspectRatio`: span squared divided by area, no unit, above 0; `taper`: tip chord divided by root chord, from 0 to 10; `alphaRoot`: angle of attack at the wing root, in radians; `washout`: twist that lowers the tip angle, in radians; `a0`: lift slope of the wing section, per radian, above 0; `n`: the number of points along the half span, from 1 to 500; `work`: a work buffer of at least `n * (n + 1)` numbers | three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency. | `Double`, `Float` |
| `ellipticWing` | `aspectRatio`: span squared divided by area, no unit, above 0; `a0`: lift slope of the wing section, per radian, above 0; `alpha`: angle of attack in radians | two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1. | `Double`, `Float`, `Measured`, `Propagate` |
| `naca5Constants` | `designCl`: the lift coefficient that the curve is made for, no unit, above 0 and at most 2; `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4 | two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height. | `Double`, `Float`, `Measured`, `Propagate` |
| `naca5Camber` | `designCl`: design lift coefficient, above 0 and at most 2; `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4; `x`: place along the chord, from 0 to 1 | two numbers: the height of the mean line and its slope. The slope has no unit. | `Double`, `Float`, `Measured`, `Propagate` |
| `naca5Surface` | `designCl`: design lift coefficient, above 0 and at most 2; `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4; `t`: full thickness, fraction of the chord, above 0 and at most 1; `x`: place on the mean line, from 0 to 1; `te`: open or closed back edge | four numbers in chord units: top x, top y, bottom x and bottom y. | `Double`, `Float`, `Measured`, `Propagate` |
| `naca5ReflexConstants` | `designation`: the C designation argument | the computed result | `Double`, `Float` |
| `naca5ReflexCamber` | `designation`: the C designation argument; `designCl`: the C designCl argument; `x`: the C x argument | two numbers: the height in chord units and the slope. | `Double`, `Float`, `Measured`, `Propagate` |
| `naca5ReflexSurface` | `designation`: the C designation argument; `designCl`: the C designCl argument; `t`: the C t argument; `x`: the C x argument; `te`: the C te argument | the computed result | `Double`, `Float`, `Measured`, `Propagate` |
| `naca6MeanLine` | `a`: the C a argument; `designCl`: the C designCl argument; `x`: the C x argument | two numbers: the height in chord units and the slope. `naca6_mean_line_g_h` gives the constants `g` and `h`. The 6-series thickness forms are `naca6_thickness`, `naca6_thickness_max`, `naca6_leading_edge_radius` and `naca6_surface`; they are in Rust, Go, Ada, JavaScript and Excel. | `Double`, `Float`, `Measured`, `Propagate` |
| `naca6Thickness` | `family`: the C family argument; `t`: the C t argument; `x`: the C x argument | `[y, slope]`, chord units. Invalid input gives an error. | `Double`, `Float` |
| `naca6ThicknessMax` | `family`: the C family argument | the computed result | plain |
| `naca6ThicknessMaxF32` | `family`: the C family argument | the computed result | plain |
| `naca6LeadingEdgeRadius` | `family`: the C family argument; `t`: the C t argument | the computed result | `Double`, `Float` |
| `naca6Surface` | `family`: the C family argument; `t`: the C t argument; `a`: the C a argument; `designCl`: the C designCl argument; `x`: the C x argument | the computed result | `Double`, `Float` |
| `naca6MeanLineGH` | `a`: the C a argument | the computed result | `Double`, `Float`, `Measured`, `Propagate` |
| `naca4Nodes` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `t`: full thickness, fraction of the chord, above 0 and at most 1; `te`: open or closed back edge; `out`: your list of points to fill | nothing. The function fills `out` with x and y pairs. They run from the back edge along the bottom to the front edge and back along the top. | `Double`, `Float` |
| `hessSmith` | `nodes`: the corner points as x and y pairs, in one length unit; `alpha`: angle of attack in radians; `work`: a work buffer; `cp`: your list for the pressure coefficients | three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1. | `Double`, `Float` |
| `thinNaca4` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `alpha`: angle of attack in radians | four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord. | `Double`, `Float`, `Measured`, `Propagate` |
| `thinNaca4Fourier` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `n`: the number of the term, a whole number from 1 to 100000 | the coefficient, with no unit. It is 0 for a flat plate. | `Double`, `Float`, `Measured`, `Propagate` |
| `vlm` | `aspectRatio`: span squared divided by area, no unit, above 0; `taper`: tip chord divided by root chord, from 0 to 10; `sweep`: the angle of lean, in radians, from -1.4 to 1.4; `alpha`: angle of attack in radians; `n`: the number of strips along the span, an even number from 2 to 500; `work`: a work buffer of at least `n * (n + 1)` numbers | two numbers with no unit: the lift coefficient and the induced drag coefficient. | `Double`, `Float` |
| `vlmGeneral` | `strips`: an even number from 2 to 100; `options`: `spacing` (`Equal` or `Cosine`), `dihedral` in radians (from -1.2 to 1.2), `camber_slope` (empty, or the slope of the camber line at each control point, `strips * rows` numbers from -1 to 1) and `moment_ref` (the point `[x, z]` of the moment, span is 2); `work`: a work buffer of at least `N * (N + 1)` numbers, `N = strips * rows` | three numbers with no unit: lift coefficient, induced drag coefficient and pitching moment coefficient (nose up is positive, reference chord is area divided by span). | `Double`, `Float` |
| `liftingLineGeneral` | `aspectRatio`: the C aspectRatio argument; `taper`: the C taper argument; `alpha`: station angles in radians; `a0`: section lift slope per radian; `work`: mutable flat array in C order | `[CL, CDi, Cl]`, three numbers with no units: lift, induced drag and rolling moment divided by dynamic pressure, wing area and span. Zero loading gives three zeros. | `Double`, `Float` |
| `liftingLineNonlinear` | `aspectRatio`: the C aspectRatio argument; `taper`: the C taper argument; `alpha`: station angles in radians; `section`: the section lift curve; `damping`: update damping in (0, 1]; `tolerance`: residual tolerance, above 0; `maxSteps`: the most residual evaluations; `work`: mutable flat array in C order | `[CL, CDi, Cl]`, with the same units and signs as `lifting_line_general`. | `Double`, `Float` |
| `thwaitesTheta` | `x`: mutable flat array in C order; `u`: mutable flat array in C order; `nu`: the C nu argument | one number, the thickness at the last station, in length. This function has no measured form because its input is a list. | `Double`, `Float` |
| `thwaitesLambda` | `theta`: the C theta argument; `nu`: the C nu argument; `dudx`: the C dudx argument | one number (no unit). | `Double`, `Float`, `Measured`, `Propagate` |
| `thwaitesLCb` | `lambda`: the C lambda argument | the computed result | `Double`, `Float`, `Measured`, `Propagate` |
| `thwaitesHCb` | `lambda`: the C lambda argument | the computed result | `Double`, `Float`, `Measured`, `Propagate` |
| `kpDeltaStarRatio` | `lambda`: the C lambda argument | one number, the ratio of the displacement thickness to the layer thickness (no unit). | `Double`, `Float`, `Measured`, `Propagate` |
| `kpThetaRatio` | `lambda`: the C lambda argument | one number (no unit). | `Double`, `Float`, `Measured`, `Propagate` |
| `kpWallShearParameter` | `lambda`: the C lambda argument | one number (no unit). | `Double`, `Float`, `Measured`, `Propagate` |
| `headH1Cb` | `h`: the C h argument | the computed result | `Double`, `Float`, `Measured`, `Propagate` |
| `headEntrainmentFCb` | `h1`: the C h1 argument | the computed result | `Double`, `Float`, `Measured`, `Propagate` |
| `ludwiegTillmannCf` | `h`: the C h argument; `reTheta`: the C reTheta argument | one number, the skin-friction coefficient (no unit). | `Double`, `Float`, `Measured`, `Propagate` |
| `errorKind` | `code`: the packed error code | the error kind | plain |
| `errorKindName` | `code`: a number | no result value | plain |
| `version` |  | no result value | plain |
| `machFromImpactPressure` | `qc`: the measured impact pressure; `staticPressure`: the measured static pressure | see the units above. | `Double`, `Float`, `Measured`, `Propagate` |
| `casFromMach` | `mach`: the measured Mach number; `staticPressure`: the measured static pressure | see the units above. | `Double`, `Float`, `Measured`, `Propagate` |
| `tasFromCas` | `cas`: the measured calibrated airspeed; `staticPressure`: the measured static pressure; `temperature`: the measured static temperature | see the units above. | `Double`, `Float`, `Measured`, `Propagate` |
| `totalTemperature` | `staticTemperature`: the measured static temperature; `mach`: the measured Mach number; `recoveryFactor`: the measured recovery factor | see the units above. | `Double`, `Float`, `Measured`, `Propagate` |
| `casFromMachAtAltitude` | `mach`: the mach input in SI units; `altitude`: the altitude input in SI units | see the units above. | `Double`, `Float` |
| `casFromTas` | `tas`: the tas input in SI units; `staticPressure`: the static pressure input in SI units; `temperature`: the temperature input in SI units | see the units above. | `Double`, `Float` |
| `casFromTasAtAltitude` | `tas`: the tas input in SI units; `altitude`: the altitude input in SI units | see the units above. | `Double`, `Float` |
| `compressibilityRatio` | `mach`: the mach input in SI units | see the units above. | `Double`, `Float` |
| `dynamicPressure` | `mach`: the mach input in SI units; `staticPressure`: the static pressure input in SI units | see the units above. | `Double`, `Float` |
| `dynamicPressureAtAltitude` | `mach`: the mach input in SI units; `altitude`: the altitude input in SI units | see the units above. | `Double`, `Float` |
| `dynamicPressureFromTas` | `tas`: the tas input in SI units; `density`: the density input in SI units | see the units above. | `Double`, `Float` |
| `dynamicPressureGamma` | `mach`: the mach input in SI units; `staticPressure`: the static pressure input in SI units; `gamma`: the gamma input in SI units | see the units above. | `Double`, `Float` |
| `easFromCas` | `cas`: the cas input in SI units; `staticPressure`: the static pressure input in SI units | see the units above. | `Double`, `Float` |
| `easFromCasAtAltitude` | `cas`: the cas input in SI units; `altitude`: the altitude input in SI units | see the units above. | `Double`, `Float` |
| `easFromMach` | `mach`: the mach input in SI units; `staticPressure`: the static pressure input in SI units | see the units above. | `Double`, `Float` |
| `easFromTas` | `tas`: the tas input in SI units; `density`: the density input in SI units | see the units above. | `Double`, `Float` |
| `feetToM` | `feet`: the feet input in SI units | see the units above. | `Double`, `Float` |
| `impactPressure` | `mach`: the mach input in SI units; `staticPressure`: the static pressure input in SI units | see the units above. | `Double`, `Float` |
| `impactPressureAtAltitude` | `mach`: the mach input in SI units; `altitude`: the altitude input in SI units | see the units above. | `Double`, `Float` |
| `impactPressureGamma` | `mach`: the mach input in SI units; `staticPressure`: the static pressure input in SI units; `gamma`: the gamma input in SI units | see the units above. | `Double`, `Float` |
| `kinematicViscosity` | `mu`: the mu input in SI units; `density`: the density input in SI units | see the units above. | `Double`, `Float` |
| `knotsToMs` | `knots`: the knots input in SI units | see the units above. | `Double`, `Float` |
| `machFromCas` | `cas`: the cas input in SI units; `staticPressure`: the static pressure input in SI units | see the units above. | `Double`, `Float` |
| `machFromCasAtAltitude` | `cas`: the cas input in SI units; `altitude`: the altitude input in SI units | see the units above. | `Double`, `Float` |
| `machFromImpactPressureGamma` | `qc`: the qc input in SI units; `staticPressure`: the static pressure input in SI units; `gamma`: the gamma input in SI units | see the units above. | `Double`, `Float` |
| `machFromTas` | `tas`: the tas input in SI units; `temperature`: the temperature input in SI units | see the units above. | `Double`, `Float` |
| `reynoldsNumber` | `density`: the density input in SI units; `speed`: the speed input in SI units; `length`: the length input in SI units; `mu`: the mu input in SI units | see the units above. | `Double`, `Float` |
| `reynoldsPerLength` | `mach`: the mach input in SI units; `staticPressure`: the static pressure input in SI units; `temperature`: the temperature input in SI units; `mu`: the mu input in SI units | see the units above. | `Double`, `Float` |
| `staticTemperature` | `totalTemperature`: the total temperature input in SI units; `mach`: the mach input in SI units; `recoveryFactor`: the recovery factor input in SI units | see the units above. | `Double`, `Float` |
| `sutherlandViscosity` | `t`: the t input in SI units; `muRef`: the mu ref input in SI units; `tRef`: the t ref input in SI units; `s`: the s input in SI units | see the units above. | `Double`, `Float` |
| `tasFromCasAtAltitude` | `cas`: the cas input in SI units; `altitude`: the altitude input in SI units | see the units above. | `Double`, `Float` |
| `tasFromEas` | `eas`: the eas input in SI units; `density`: the density input in SI units | see the units above. | `Double`, `Float` |
| `tasFromMach` | `mach`: the mach input in SI units; `temperature`: the temperature input in SI units | see the units above. | `Double`, `Float` |
| `tasFromMachAtAltitude` | `mach`: the mach input in SI units; `altitude`: the altitude input in SI units | see the units above. | `Double`, `Float` |
| `naca4ThicknessBatch` | not in this package | not in this package | none |
| `naca4CamberBatch` | not in this package | not in this package | none |
| `ellipticWingBatch` | not in this package | not in this package | none |
| `batchKernel` | not in this package | not in this package | none |

### naca4Thickness

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Call:** `fun naca4Thickness(t: Double, x: Double, te: Int)`.

### naca4Camber

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `fun naca4Camber(m: Double, p: Double, x: Double)`.

### naca4Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Call:** `fun naca4Surface(m: Double, p: Double, t: Double, x: Double, te: Int)`.

### naca4ThicknessMax

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Call:** `fun naca4ThicknessMax(t: Double, te: Int)`.

### naca5Constants

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Call:** `fun naca5Constants(designCl: Double, p: Double)`.

### naca5Camber

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `fun naca5Camber(designCl: Double, p: Double, x: Double)`.

### naca5Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:** `fun naca5Surface(designCl: Double, p: Double, t: Double, x: Double, te: Int)`.

### thinNaca4

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:** `fun thinNaca4(m: Double, p: Double, alpha: Double)`.

### thinNaca4Fourier

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Call:** `fun thinNaca4Fourier(m: Double, p: Double, n: Int)`.

### joukowskiPoint

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Call:** `fun joukowskiPoint(mux: Double, muy: Double, theta: Double)`.

### joukowskiLift

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Call:** `fun joukowskiLift(mux: Double, muy: Double, alpha: Double)`.

### joukowskiCp

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Call:** `fun joukowskiCp(mux: Double, muy: Double, alpha: Double, theta: Double)`.

### naca4Nodes

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Call:** `fun naca4Nodes(m: Double, p: Double, t: Double, te: Int, out: DoubleArray)`.

### hessSmith

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Call:** `fun hessSmith(nodes: DoubleArray, alpha: Double, work: DoubleArray, cp: DoubleArray)`.

### liftingLine

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Call:** `fun liftingLine(aspectRatio: Double, taper: Double, alphaRoot: Double, washout: Double, a0: Double, n: Int, work: DoubleArray)`.

### ellipticWing

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Call:** `fun ellipticWing(aspectRatio: Double, a0: Double, alpha: Double)`.

### vlm

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Call:** `fun vlm(aspectRatio: Double, taper: Double, sweep: Double, alpha: Double, n: Int, work: DoubleArray)`.

### vlmGeneral

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**Call:** `fun vlmGeneral(aspectRatio: Double, taper: Double, sweep: Double, alpha: Double, strips: Int, rows: Int, spacing: Spacing, dihedral: Double, camberSlope: DoubleArray, momentRef: DoubleArray, work: DoubleArray)`.

### liftingLineGeneral

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

**Call:** `fun liftingLineGeneral(aspectRatio: Double, taper: Double, alpha: DoubleArray, a0: Double, work: DoubleArray)`.

### liftingLineNonlinear

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

**Call:** `fun liftingLineNonlinear(aspectRatio: Double, taper: Double, alpha: DoubleArray, section: Section, damping: Double, tolerance: Double, maxSteps: Int, work: DoubleArray)`.

### solveDense

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Call:** `fun solveDense(a: DoubleArray, n: Int)`.

### naca5ReflexCamber

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

**Call:** `fun naca5ReflexCamber(designation: Int, designCl: Double, x: Double)`.

### naca6MeanLine

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

**Call:** `fun naca6MeanLine(a: Double, designCl: Double, x: Double)`.

### kpDeltaStarRatio

**In plain words:** Gives the displacement thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `fun kpDeltaStarRatio(lambda: Double)`.

### kpThetaRatio

**In plain words:** Gives the momentum thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `fun kpThetaRatio(lambda: Double)`.

### kpWallShearParameter

**In plain words:** Gives the wall shear of the Karman-Pohlhausen profile as a number without unit.

**Call:** `fun kpWallShearParameter(lambda: Double)`.

### ludwiegTillmannCf

**In plain words:** Gives the skin-friction coefficient of a turbulent boundary layer from its shape factor and its momentum-thickness Reynolds number.

**Call:** `fun ludwiegTillmannCf(h: Double, reTheta: Double)`.

### thwaitesLambda

**In plain words:** Gives the Thwaites pressure-gradient number from the momentum thickness, the viscosity and the change of the edge speed along the wall.

**Call:** `fun thwaitesLambda(theta: Double, nu: Double, dudx: Double)`.

### thwaitesTheta

**In plain words:** Gives the momentum thickness at the last station of a surface from the edge speed at each station.

**Call:** `fun thwaitesTheta(x: DoubleArray, u: DoubleArray, nu: Double)`.

### standardAtmosphere

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**Call:** `fun standardAtmosphere(h: Double)`.

### geopotentialAltitude

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**Call:** `fun geopotentialAltitude(z: Double, r0: Double)`.

### geometricAltitude

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**Call:** `fun geometricAltitude(h: Double, r0: Double)`.

### pressureAltitude

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**Call:** `fun pressureAltitude(p: Double)`.

### densityAltitude

**In plain words:** Tells you at which altitude the standard air has a given density.

**Call:** `fun densityAltitude(rho: Double)`.

### prandtlGlauert

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**Call:** `fun prandtlGlauert(value: Double, mach: Double)`.

### impactPressureGamma

**In plain words:** Gives the impact pressure `qc = Pt - P` for a ratio of specific heats `gamma`.

**Call:** `fun impactPressureGamma(mach: Double, staticPressure: Double, gamma: Double)`.

### impactPressure

**In plain words:** Gives the impact pressure `qc = Pt - P` of air.

**Call:** `fun impactPressure(mach: Double, staticPressure: Double)`.

### machFromImpactPressureGamma

**In plain words:** Gives the Mach number from the impact pressure, for a ratio of specific heats `gamma`.

**Call:** `fun machFromImpactPressureGamma(qc: Double, staticPressure: Double, gamma: Double)`.

### machFromImpactPressure

**In plain words:** Gives the Mach number from the impact pressure of air.

**Call:** `fun machFromImpactPressure(qc: Measured, staticPressure: Measured)`.

### casFromMach

**In plain words:** Gives the calibrated airspeed from the Mach number and the static pressure.

**Call:** `fun casFromMach(mach: Measured, staticPressure: Measured)`.

### machFromCas

**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.

**Call:** `fun machFromCas(cas: Double, staticPressure: Double)`.

### tasFromMach

**In plain words:** Gives the true airspeed `TAS = M sqrt(g R T)`.

**Call:** `fun tasFromMach(mach: Double, temperature: Double)`.

### machFromTas

**In plain words:** Gives the Mach number from the true airspeed.

**Call:** `fun machFromTas(tas: Double, temperature: Double)`.

### casFromTas

**In plain words:** Gives the calibrated airspeed from the true airspeed.

**Call:** `fun casFromTas(tas: Double, staticPressure: Double, temperature: Double)`.

### tasFromCas

**In plain words:** Gives the true airspeed from the calibrated airspeed.

**Call:** `fun tasFromCas(cas: Measured, staticPressure: Measured, temperature: Measured)`.

### easFromMach

**In plain words:** Gives the equivalent airspeed `EAS = a0 M sqrt(P/P0)`.

**Call:** `fun easFromMach(mach: Double, staticPressure: Double)`.

### easFromTas

**In plain words:** Gives the equivalent airspeed `EAS = TAS sqrt(rho/rho0)`.

**Call:** `fun easFromTas(tas: Double, density: Double)`.

### tasFromEas

**In plain words:** Gives the true airspeed from the equivalent airspeed, `TAS = EAS sqrt(rho0/rho)`.

**Call:** `fun tasFromEas(eas: Double, density: Double)`.

### easFromCas

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.

**Call:** `fun easFromCas(cas: Double, staticPressure: Double)`.

### dynamicPressureGamma

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` for a ratio of specific heats `gamma`.

**Call:** `fun dynamicPressureGamma(mach: Double, staticPressure: Double, gamma: Double)`.

### dynamicPressure

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` of air.

**Call:** `fun dynamicPressure(mach: Double, staticPressure: Double)`.

### dynamicPressureFromTas

**In plain words:** Gives the dynamic pressure `q = rho V^2 / 2`.

**Call:** `fun dynamicPressureFromTas(tas: Double, density: Double)`.

### compressibilityRatio

**In plain words:** Gives the compressibility ratio `qc / q` of air (1 at Mach 0).

**Call:** `fun compressibilityRatio(mach: Double)`.

### totalTemperature

**In plain words:** Gives the total temperature `T (1 + r (g-1)/2 M^2)` of air.

**Call:** `fun totalTemperature(staticTemperature: Measured, mach: Measured, recoveryFactor: Measured)`.

### staticTemperature

**In plain words:** Gives the static temperature from the total temperature, `T = Tt / (1 + r (g-1)/2 M^2)`.

**Call:** `fun staticTemperature(totalTemperature: Double, mach: Double, recoveryFactor: Double)`.

### knotsToMs

**In plain words:** Gives metres per second from knots (1852/3600, exact).

**Call:** `fun knotsToMs(knots: Double)`.

### feetToM

**In plain words:** Gives metres from feet (0.3048, exact).

**Call:** `fun feetToM(feet: Double)`.

### impactPressureAtAltitude

**In plain words:** Gives the impact pressure of air at a standard altitude. See [`impact_pressure`].

**Call:** `fun impactPressureAtAltitude(mach: Double, altitude: Double)`.

### casFromMachAtAltitude

**In plain words:** Gives the calibrated airspeed of air at a standard altitude. See [`cas_from_mach`].

**Call:** `fun casFromMachAtAltitude(mach: Double, altitude: Double)`.

### machFromCasAtAltitude

**In plain words:** Gives the Mach number from the calibrated airspeed at a standard altitude.

**Call:** `fun machFromCasAtAltitude(cas: Double, altitude: Double)`.

### tasFromMachAtAltitude

**In plain words:** Gives the true airspeed from the Mach number at a standard altitude.

**Call:** `fun tasFromMachAtAltitude(mach: Double, altitude: Double)`.

### tasFromCasAtAltitude

**In plain words:** Gives the true airspeed from the calibrated airspeed at a standard altitude.

**Call:** `fun tasFromCasAtAltitude(cas: Double, altitude: Double)`.

### casFromTasAtAltitude

**In plain words:** Gives the calibrated airspeed from the true airspeed at a standard altitude.

**Call:** `fun casFromTasAtAltitude(tas: Double, altitude: Double)`.

### easFromCasAtAltitude

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed at a standard altitude.

**Call:** `fun easFromCasAtAltitude(cas: Double, altitude: Double)`.

### dynamicPressureAtAltitude

**In plain words:** Gives the dynamic pressure of air at a standard altitude. See [`dynamic_pressure`].

**Call:** `fun dynamicPressureAtAltitude(mach: Double, altitude: Double)`.

### sutherlandViscosity

**In plain words:** Gives the dynamic viscosity from Sutherland's law.

**Call:** `fun sutherlandViscosity(t: Double, muRef: Double, tRef: Double, s: Double)`.

### kinematicViscosity

**In plain words:** Gives the kinematic viscosity `nu = mu / rho`.

**Call:** `fun kinematicViscosity(mu: Double, density: Double)`.

### reynoldsNumber

**In plain words:** Gives the Reynolds number `rho V L / mu`.

**Call:** `fun reynoldsNumber(density: Double, speed: Double, length: Double, mu: Double)`.

### reynoldsPerLength

**In plain words:** Gives the Reynolds number per metre of air, `rho V / mu`, from the Mach number.

**Call:** `fun reynoldsPerLength(mach: Double, staticPressure: Double, temperature: Double, mu: Double)`.

### naca6Thickness

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Call:** `fun naca6Thickness(family: Int, t: Double, x: Double)`.

### naca6ThicknessMax

**In plain words:** Gives the chord place of the largest thickness of a 6-series family.

**Call:** `fun naca6ThicknessMax(family: Int)`.

### naca6LeadingEdgeRadius

**In plain words:** Gives the leading edge radius (chord units) of a 6-series section of thickness `t` (0.06 to 0.21).

**Call:** `fun naca6LeadingEdgeRadius(family: Int, t: Double)`.

### naca6Surface

**In plain words:** Gives upper and lower surface points `[xu, yu, xl, yl]` of a 6-series section with the mean line of `naca6_mean_line`.

**Call:** `fun naca6Surface(family: Int, t: Double, a: Double, designCl: Double, x: Double)`.

Not in this language: batch_kernel, elliptic_wing_batch, naca4_camber_batch, naca4_thickness_batch

<!-- kotlin-functions:end -->

## Release notes

The first Kotlin package is a layer over the Java package. It needs Java 22 or later and does not run on Android. You build it from the source with `javac` and `kotlinc`.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
