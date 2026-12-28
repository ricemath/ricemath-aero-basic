# ricemath-aero-basic for Swift

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library computes airfoil shapes, wing lift and induced drag. It models incompressible, inviscid flow. It does not predict stall or viscous drag. Boundary-layer, air-speed and atmosphere functions are also in the package. The Swift package calls the C library of this project.

This release is for Swift 6 on Linux. The parts for iPhone and Mac are not in this release.

## Install and run

The package is not in a package index. Build the C library with cargo, then use a path dependency on the `swift/` folder.

Build the C library from the repository folder:

```sh
cargo build --release --offline --locked -p ricemath-aero-basic-capi
```

Add the package to your `Package.swift`:

```swift
dependencies: [
    .package(path: "path/to/ricemath-aero-basic/swift")
],
targets: [
    .executableTarget(
        name: "MyProgram",
        dependencies: [.product(name: "RiceMathAeroBasic", package: "swift")]
    )
]
```

Tell the linker where the C library is. Use the same folder for the run-time search path:

```sh
swift build -Xlinker -L -Xlinker path/to/ricemath-aero-basic/target/release \
    -Xlinker -rpath -Xlinker path/to/ricemath-aero-basic/target/release
```

The package has no other dependency. The tests need the repository, because they read the data files of the repository.

## Example

Save this as `main.swift` of an executable target that uses the library. It is also the program `RiceMathAeroBasicExample` of the package.

```swift
import Foundation
import RiceMathAeroBasic

let half = try naca4Thickness(t: 0.12, x: 0.5, te: 0)
print(String(format: "Half thickness: %.6f chord", half))

let measured = try naca4Thickness(t: Measured(0.12, stdDev: 0.01), x: Measured(0.5), te: 0)
print(String(format: "Measured: %.6f +/- %.6f (%@)", measured.value, measured.stdDev, "\(measured.note)"))

let lattice = try vlmGeneral(
    aspectRatio: 6, taper: 1, sweep: 0, alpha: 0.1, strips: 6, rows: 1,
    spacing: .equal, dihedral: 0)
print(String(format: "Lattice: %.6f %.6f %.6f", lattice[0], lattice[1], lattice[2]))

do {
    _ = try naca4Thickness(t: -0.12, x: 0.5, te: 0)
} catch let error as AeroBasicError {
    print("\(error.kind): \(error.field)")
}
```

<!-- expected output of Swift Example -->
```text
Half thickness: 0.052940 chord
Measured: 0.052940 +/- 0.004412 (none)
Lattice: 0.457438 0.009638 -0.113788
invalidInput: t
```

## Errors

Each call can throw an `AeroBasicError`. Use `do` and `catch`, or `try?`. The error has these values:

- `kind` is an `ErrorKind`: `invalidInput`, `notFinite`, `notConverged`, `singular`, `nullPointer`, `panic`, `unknownError`, `badStdDev`, `badCorrelation` or `unavailable`.
- `field` is the name of the C argument at fault, for example `t`.
- `argument` is the position of that argument, counted from 1. It is 0 when no argument is at fault.
- `reason` explains the error in words.
- `code` is the packed C code.

A call never stops the program for a bad input. A caller that gives the wrong number of values to a call with arrays gets an `invalidInput` error.

## Results with a standard deviation

Each function that has a form with a standard deviation takes `Measured` values (`Measured(value, stdDev:)`) in the same order as the plain call. A `Measured` value with `stdDev` 0 is an exact input. The call returns a `MeasuredOut`, or a struct with one `MeasuredOut` for each output. Use `MeasuredOutF32` and `MeasuredF32` with `Float`.

A `MeasuredOut` has `value`, `stdDev` and `note`. The `note` is one of these:

- `none`: the result is normal.
- `nearLimit`: an input is near the limit of its range. `inputIndex` tells which input, counted from 0.
- `unavailable`: the library cannot give the result for these inputs.

The `Propagate` form takes arrays: `values`, `stdDevs` and an optional `correlation` matrix (row by row, or `nil` for no correlation). It returns the outputs and the `gradient`, one row of numbers for each output. The `value` of a `Measured` call has the same bits as the plain call.

For when to use these numbers, see the [guide for numbers with an uncertainty](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/numbers-with-an-uncertainty.md).

## Types and threads

Use `Double` for 64-bit numbers. Use `Float` to call the 32-bit form of the C function. A function that has no `Float` input has the name with the end `F32` for the `Float` form. Results with one value are numbers. Results with more values are arrays, or Sendable structs. Each call keeps its own buffers, so four threads can call the library at the same time.

## Functions

Angles are radians. Airfoil lengths are fractions of the chord. Wing coefficients and ratios have no units. The free-stream speed is 1. Air-speed and atmosphere functions use SI units. Each function has a `Double` form and a `Float` form, and most have a `Measured` form and a `Propagate` form.

<!-- swift-functions:begin -->

| Function | Inputs, with units | Result, with unit | Forms |
| --- | --- | --- | --- |
| `naca4Thickness` | `t`: full thickness as a fraction of the chord, no unit; `x`: place along the chord, no unit; `te`: `TrailingEdge::Open` keeps a small thickness at the back edge | the half thickness, as a fraction of the chord. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `naca4Camber` | `m`: largest camber as a fraction of the chord, no unit; `p`: place of the largest camber as a fraction of the chord; `x`: place along the chord, from 0 to 1 | two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `naca4Surface` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `t`: full thickness, fraction of the chord, above 0 and at most 1; `x`: place on the mean line, from 0 to 1; `te`: open or closed back edge | four numbers in chord units: top x, top y, bottom x and bottom y. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `naca4ThicknessMax` | `t`: full thickness, fraction of the chord, above 0 and at most 1; `te`: open or closed back edge | two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `naca5Constants` | `designCl`: the lift coefficient that the curve is made for, no unit, above 0 and at most 2; `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4 | two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `naca5Camber` | `designCl`: design lift coefficient, above 0 and at most 2; `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4; `x`: place along the chord, from 0 to 1 | two numbers: the height of the mean line and its slope. The slope has no unit. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `naca5Surface` | `designCl`: design lift coefficient, above 0 and at most 2; `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4; `t`: full thickness, fraction of the chord, above 0 and at most 1; `x`: place on the mean line, from 0 to 1; `te`: open or closed back edge | four numbers in chord units: top x, top y, bottom x and bottom y. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `thinNaca4` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `alpha`: angle of attack in radians | four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `thinNaca4Fourier` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `n`: the number of the term, a whole number from 1 to 100000 | the coefficient, with no unit. It is 0 for a flat plate. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `joukowskiPoint` | `mux`: the sideways offset of the circle, from 0 to 0.5; `muy`: the up offset of the circle, from 0 to 0.5; `theta`: the angle round the circle, in radians | two numbers, x and y. The back edge is at x = 2, so the chord is not 1. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `joukowskiLift` | `mux`: sideways offset of the circle, from 0 to 0.5; `muy`: up offset of the circle, from 0 to 0.5; `alpha`: angle of attack in radians | three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `joukowskiCp` | `mux`: sideways offset of the circle, from 0 to 0.5; `muy`: up offset of the circle, from 0 to 0.5; `alpha`: angle of attack in radians; `theta`: the angle round the circle, in radians | the pressure coefficient, with no unit. The air speed is 1. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `naca4Nodes` | `m`: largest camber, fraction of the chord, from 0 to 0.5; `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1; `t`: full thickness, fraction of the chord, above 0 and at most 1; `te`: open or closed back edge; `out`: your list of points to fill | nothing. The function fills `out` with x and y pairs. They run from the back edge along the bottom to the front edge and back along the top. | `Double`, `Float` |
| `hessSmith` | `nodes`: the corner points as x and y pairs, in one length unit; `alpha`: angle of attack in radians; `work`: a work buffer; `cp`: your list for the pressure coefficients | three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1. | `Double`, `Float` |
| `liftingLine` | `aspectRatio`: span squared divided by area, no unit, above 0; `taper`: tip chord divided by root chord, from 0 to 10; `alphaRoot`: angle of attack at the wing root, in radians; `washout`: twist that lowers the tip angle, in radians; `a0`: lift slope of the wing section, per radian, above 0; `n`: the number of points along the half span, from 1 to 500; `work`: a work buffer of at least `n * (n + 1)` numbers | three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency. | `Double`, `Float` |
| `ellipticWing` | `aspectRatio`: span squared divided by area, no unit, above 0; `a0`: lift slope of the wing section, per radian, above 0; `alpha`: angle of attack in radians | two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `vlm` | `aspectRatio`: span squared divided by area, no unit, above 0; `taper`: tip chord divided by root chord, from 0 to 10; `sweep`: the angle of lean, in radians, from -1.4 to 1.4; `alpha`: angle of attack in radians; `n`: the number of strips along the span, an even number from 2 to 500; `work`: a work buffer of at least `n * (n + 1)` numbers | two numbers with no unit: the lift coefficient and the induced drag coefficient. | `Double`, `Float` |
| `vlmGeneral` | `strips`: an even number from 2 to 100; `options`: `spacing` (`Equal` or `Cosine`), `dihedral` in radians (from -1.2 to 1.2), `camber_slope` (empty, or the slope of the camber line at each control point, `strips * rows` numbers from -1 to 1) and `moment_ref` (the point `[x, z]` of the moment, span is 2); `work`: a work buffer of at least `N * (N + 1)` numbers, `N = strips * rows` | three numbers with no unit: lift coefficient, induced drag coefficient and pitching moment coefficient (nose up is positive, reference chord is area divided by span). | `Double`, `Float` |
| `liftingLineGeneral` | see the section below | `[CL, CDi, Cl]`, three numbers with no units: lift, induced drag and rolling moment divided by dynamic pressure, wing area and span. Zero loading gives three zeros. | `Double`, `Float` |
| `liftingLineNonlinear` | see the section below | `[CL, CDi, Cl]`, with the same units and signs as `lifting_line_general`. | `Double`, `Float` |
| `solveDense` | `a`: the equations as one list of numbers; `n`: the number of unknowns, 1 or more | nothing. On success, the last number of each row holds the answer for that row. The function overwrites the other numbers, so keep a copy if you need them. | `Double`, `Float` |
| `naca4ThicknessBatch` | not in this package | not in this package | none |
| `naca4CamberBatch` | not in this package | not in this package | none |
| `ellipticWingBatch` | not in this package | not in this package | none |
| `batchKernel` | not in this package | not in this package | none |
| `naca5ReflexCamber` | see the section below | two numbers: the height in chord units and the slope. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `naca6MeanLine` | see the section below | two numbers: the height in chord units and the slope. `naca6_mean_line_g_h` gives the constants `g` and `h`. The 6-series thickness forms are `naca6_thickness`, `naca6_thickness_max`, `naca6_leading_edge_radius` and `naca6_surface`; they are in Rust, Go, Ada, JavaScript and Excel. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `kpDeltaStarRatio` | see the section below | one number, the ratio of the displacement thickness to the layer thickness (no unit). | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `kpThetaRatio` | see the section below | one number (no unit). | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `kpWallShearParameter` | see the section below | one number (no unit). | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `ludwiegTillmannCf` | see the section below | one number, the skin-friction coefficient (no unit). | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `thwaitesLambda` | see the section below | one number (no unit). | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `thwaitesTheta` | see the section below | one number, the thickness at the last station, in length. This function has no measured form because its input is a list. | `Double`, `Float` |
| `standardAtmosphere` | `h`: geopotential altitude in metres, from -5000 to 84852 | four numbers: temperature in K, pressure in Pa, density in kg/m^3, speed of sound in m/s. | `Double`, `Float` |
| `geopotentialAltitude` | `z`: geometric altitude in metres, above `-r0`; `r0`: earth radius in metres, above 0 | the geopotential altitude in metres. | `Double`, `Float` |
| `geometricAltitude` | `h`: geopotential altitude in metres, below `r0`; `r0`: earth radius in metres, above 0 | the geometric altitude in metres. | `Double`, `Float` |
| `pressureAltitude` | `p`: pressure in Pa, from the pressure at 84852 m to the pressure at -5000 m | the geopotential altitude in metres. | `Double`, `Float` |
| `densityAltitude` | `rho`: density in kg/m^3, from the density at 84852 m to the density at -5000 m | the geopotential altitude in metres. | `Double`, `Float` |
| `prandtlGlauert` | `value`: a pressure coefficient or a lift slope, no unit; `mach`: Mach number, at least 0 and below 1 | the corrected value, same unit as `value`. | `Double`, `Float` |
| `impactPressureGamma` | see the section below | see the units above. | `Double`, `Float` |
| `impactPressure` | see the section below | see the units above. | `Double`, `Float` |
| `machFromImpactPressureGamma` | see the section below | see the units above. | `Double`, `Float` |
| `machFromImpactPressure` | see the section below | see the units above. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `casFromMach` | see the section below | see the units above. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `machFromCas` | see the section below | see the units above. | `Double`, `Float` |
| `tasFromMach` | see the section below | see the units above. | `Double`, `Float` |
| `machFromTas` | see the section below | see the units above. | `Double`, `Float` |
| `casFromTas` | see the section below | see the units above. | `Double`, `Float` |
| `tasFromCas` | see the section below | see the units above. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `easFromMach` | see the section below | see the units above. | `Double`, `Float` |
| `easFromTas` | see the section below | see the units above. | `Double`, `Float` |
| `tasFromEas` | see the section below | see the units above. | `Double`, `Float` |
| `easFromCas` | see the section below | see the units above. | `Double`, `Float` |
| `dynamicPressureGamma` | see the section below | see the units above. | `Double`, `Float` |
| `dynamicPressure` | see the section below | see the units above. | `Double`, `Float` |
| `dynamicPressureFromTas` | see the section below | see the units above. | `Double`, `Float` |
| `compressibilityRatio` | see the section below | see the units above. | `Double`, `Float` |
| `totalTemperature` | see the section below | see the units above. | `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32` |
| `staticTemperature` | see the section below | see the units above. | `Double`, `Float` |
| `knotsToMs` | see the section below | see the units above. | `Double`, `Float` |
| `feetToM` | see the section below | see the units above. | `Double`, `Float` |
| `impactPressureAtAltitude` | see the section below | see the units above. | `Double`, `Float` |
| `casFromMachAtAltitude` | see the section below | see the units above. | `Double`, `Float` |
| `machFromCasAtAltitude` | see the section below | see the units above. | `Double`, `Float` |
| `tasFromMachAtAltitude` | see the section below | see the units above. | `Double`, `Float` |
| `tasFromCasAtAltitude` | see the section below | see the units above. | `Double`, `Float` |
| `casFromTasAtAltitude` | see the section below | see the units above. | `Double`, `Float` |
| `easFromCasAtAltitude` | see the section below | see the units above. | `Double`, `Float` |
| `dynamicPressureAtAltitude` | see the section below | see the units above. | `Double`, `Float` |
| `sutherlandViscosity` | see the section below | see the units above. | `Double`, `Float` |
| `kinematicViscosity` | see the section below | see the units above. | `Double`, `Float` |
| `reynoldsNumber` | see the section below | see the units above. | `Double`, `Float` |
| `reynoldsPerLength` | see the section below | see the units above. | `Double`, `Float` |
| `naca6Thickness` | see the section below | `[y, slope]`, chord units. Invalid input gives an error. | `Double`, `Float` |
| `naca6ThicknessMax` | see the section below | see the section below | `Double`, `Float` |
| `naca6LeadingEdgeRadius` | see the section below | see the section below | `Double`, `Float` |
| `naca6Surface` | see the section below | see the section below | `Double`, `Float` |

### naca4Thickness

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### naca4Camber

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### naca4Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### naca4ThicknessMax

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### naca5Constants

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### naca5Camber

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### naca5Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### thinNaca4

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### thinNaca4Fourier

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### joukowskiPoint

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### joukowskiLift

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### joukowskiCp

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### naca4Nodes

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Forms:** `Double`, `Float`.

### hessSmith

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Forms:** `Double`, `Float`.

### liftingLine

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Forms:** `Double`, `Float`.

### ellipticWing

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### vlm

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Forms:** `Double`, `Float`.

### vlmGeneral

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**Forms:** `Double`, `Float`.

### liftingLineGeneral

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

**Forms:** `Double`, `Float`.

### liftingLineNonlinear

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

**Forms:** `Double`, `Float`.

### solveDense

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Forms:** `Double`, `Float`.

### naca5ReflexCamber

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### naca6MeanLine

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### kpDeltaStarRatio

**In plain words:** Gives the displacement thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### kpThetaRatio

**In plain words:** Gives the momentum thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### kpWallShearParameter

**In plain words:** Gives the wall shear of the Karman-Pohlhausen profile as a number without unit.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### ludwiegTillmannCf

**In plain words:** Gives the skin-friction coefficient of a turbulent boundary layer from its shape factor and its momentum-thickness Reynolds number.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### thwaitesLambda

**In plain words:** Gives the Thwaites pressure-gradient number from the momentum thickness, the viscosity and the change of the edge speed along the wall.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### thwaitesTheta

**In plain words:** Gives the momentum thickness at the last station of a surface from the edge speed at each station.

**Forms:** `Double`, `Float`.

### standardAtmosphere

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**Forms:** `Double`, `Float`.

### geopotentialAltitude

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**Forms:** `Double`, `Float`.

### geometricAltitude

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**Forms:** `Double`, `Float`.

### pressureAltitude

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**Forms:** `Double`, `Float`.

### densityAltitude

**In plain words:** Tells you at which altitude the standard air has a given density.

**Forms:** `Double`, `Float`.

### prandtlGlauert

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**Forms:** `Double`, `Float`.

### impactPressureGamma

**In plain words:** Gives the impact pressure `qc = Pt - P` for a ratio of specific heats `gamma`.

**Forms:** `Double`, `Float`.

### impactPressure

**In plain words:** Gives the impact pressure `qc = Pt - P` of air.

**Forms:** `Double`, `Float`.

### machFromImpactPressureGamma

**In plain words:** Gives the Mach number from the impact pressure, for a ratio of specific heats `gamma`.

**Forms:** `Double`, `Float`.

### machFromImpactPressure

**In plain words:** Gives the Mach number from the impact pressure of air.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### casFromMach

**In plain words:** Gives the calibrated airspeed from the Mach number and the static pressure.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### machFromCas

**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.

**Forms:** `Double`, `Float`.

### tasFromMach

**In plain words:** Gives the true airspeed `TAS = M sqrt(g R T)`.

**Forms:** `Double`, `Float`.

### machFromTas

**In plain words:** Gives the Mach number from the true airspeed.

**Forms:** `Double`, `Float`.

### casFromTas

**In plain words:** Gives the calibrated airspeed from the true airspeed.

**Forms:** `Double`, `Float`.

### tasFromCas

**In plain words:** Gives the true airspeed from the calibrated airspeed.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### easFromMach

**In plain words:** Gives the equivalent airspeed `EAS = a0 M sqrt(P/P0)`.

**Forms:** `Double`, `Float`.

### easFromTas

**In plain words:** Gives the equivalent airspeed `EAS = TAS sqrt(rho/rho0)`.

**Forms:** `Double`, `Float`.

### tasFromEas

**In plain words:** Gives the true airspeed from the equivalent airspeed, `TAS = EAS sqrt(rho0/rho)`.

**Forms:** `Double`, `Float`.

### easFromCas

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.

**Forms:** `Double`, `Float`.

### dynamicPressureGamma

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` for a ratio of specific heats `gamma`.

**Forms:** `Double`, `Float`.

### dynamicPressure

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` of air.

**Forms:** `Double`, `Float`.

### dynamicPressureFromTas

**In plain words:** Gives the dynamic pressure `q = rho V^2 / 2`.

**Forms:** `Double`, `Float`.

### compressibilityRatio

**In plain words:** Gives the compressibility ratio `qc / q` of air (1 at Mach 0).

**Forms:** `Double`, `Float`.

### totalTemperature

**In plain words:** Gives the total temperature `T (1 + r (g-1)/2 M^2)` of air.

**Forms:** `Double`, `Float`, `Measured`, `MeasuredF32`, `Propagate`, `PropagateF32`.

### staticTemperature

**In plain words:** Gives the static temperature from the total temperature, `T = Tt / (1 + r (g-1)/2 M^2)`.

**Forms:** `Double`, `Float`.

### knotsToMs

**In plain words:** Gives metres per second from knots (1852/3600, exact).

**Forms:** `Double`, `Float`.

### feetToM

**In plain words:** Gives metres from feet (0.3048, exact).

**Forms:** `Double`, `Float`.

### impactPressureAtAltitude

**In plain words:** Gives the impact pressure of air at a standard altitude. See [`impact_pressure`].

**Forms:** `Double`, `Float`.

### casFromMachAtAltitude

**In plain words:** Gives the calibrated airspeed of air at a standard altitude. See [`cas_from_mach`].

**Forms:** `Double`, `Float`.

### machFromCasAtAltitude

**In plain words:** Gives the Mach number from the calibrated airspeed at a standard altitude.

**Forms:** `Double`, `Float`.

### tasFromMachAtAltitude

**In plain words:** Gives the true airspeed from the Mach number at a standard altitude.

**Forms:** `Double`, `Float`.

### tasFromCasAtAltitude

**In plain words:** Gives the true airspeed from the calibrated airspeed at a standard altitude.

**Forms:** `Double`, `Float`.

### casFromTasAtAltitude

**In plain words:** Gives the calibrated airspeed from the true airspeed at a standard altitude.

**Forms:** `Double`, `Float`.

### easFromCasAtAltitude

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed at a standard altitude.

**Forms:** `Double`, `Float`.

### dynamicPressureAtAltitude

**In plain words:** Gives the dynamic pressure of air at a standard altitude. See [`dynamic_pressure`].

**Forms:** `Double`, `Float`.

### sutherlandViscosity

**In plain words:** Gives the dynamic viscosity from Sutherland's law.

**Forms:** `Double`, `Float`.

### kinematicViscosity

**In plain words:** Gives the kinematic viscosity `nu = mu / rho`.

**Forms:** `Double`, `Float`.

### reynoldsNumber

**In plain words:** Gives the Reynolds number `rho V L / mu`.

**Forms:** `Double`, `Float`.

### reynoldsPerLength

**In plain words:** Gives the Reynolds number per metre of air, `rho V / mu`, from the Mach number.

**Forms:** `Double`, `Float`.

### naca6Thickness

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Forms:** `Double`, `Float`.

### naca6ThicknessMax

**In plain words:** Gives the chord place of the largest thickness of a 6-series family.

**Forms:** `Double`, `Float`.

### naca6LeadingEdgeRadius

**In plain words:** Gives the leading edge radius (chord units) of a 6-series section of thickness `t` (0.06 to 0.21).

**Forms:** `Double`, `Float`.

### naca6Surface

**In plain words:** Gives upper and lower surface points `[xu, yu, xl, yl]` of a 6-series section with the mean line of `naca6_mean_line`.

**Forms:** `Double`, `Float`.

Not in this language: batch_kernel, elliptic_wing_batch, naca4_camber_batch, naca4_thickness_batch

<!-- swift-functions:end -->

## Release notes

No release yet. The first release has Swift 6 on Linux. The parts for iPhone and Mac are not in it.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
