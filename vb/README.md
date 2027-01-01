# ricemath-aero-basic for Visual Basic

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library computes airfoil shapes, wing lift and induced drag. It models incompressible, inviscid flow. It does not predict stall or viscous drag. The boundary-layer functions are included.

This page is for Visual Basic (VB.NET) on .NET 10 or newer. A Visual Basic program calls the assembly `RiceMath.AeroBasic`. This is the C# package of this project. It calls the C library of this project and uses no other package. VBA in Office is not covered. For Excel, read the page [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md).

## Install

`dotnet add package RiceMath.AeroBasic --version 0.1.2`

If the registry does not have this version, build it from the source: do these steps in a copy of this repository:

1. Build the C library: `cargo build --release -p ricemath-aero-basic-capi`.
2. Add a project reference to the C# project in your `.vbproj` file:

```xml
<ItemGroup>
  <ProjectReference Include="csharp/src/RiceMath.AeroBasic.csproj" />
</ItemGroup>
```

3. Set the environment variable `RICEMATH_AERO_BASIC_LIB` to the full path of the built C library file (for example `target/release/libricemath_aero_basic_capi.so`).

The assembly finds the C library in this order: the file named by `RICEMATH_AERO_BASIC_LIB`, the library next to the assembly, then the search path of the system. When none works, the error message names the variable and the file name it expects.

## Example

```vb
Imports System
Imports RiceMath.AeroBasic

Module Program
    Sub Main()
        ' A NACA 2412 section: half thickness and camber at 30% of the chord.
        Dim half As Double = Aero.Naca4Thickness(0.12, 0.3, TrailingEdge.Open)
        Dim camber As Values2(Of Double) = Aero.Naca4Camber(0.02, 0.4, 0.3)
        Console.WriteLine("half thickness: {0:F5}", half)
        Console.WriteLine("camber: {0:F5}, slope: {1:F5}", camber.V0, camber.V1)

        ' An elliptic wing: lift coefficient and induced drag coefficient.
        Dim wing As Values2(Of Double) = Aero.EllipticWing(8.0, 2 * Math.PI, 0.05)
        Console.WriteLine("wing: {0:F5}, {1:F5}", wing.V0, wing.V1)

        ' The plain functions take SI units: change knots and feet with the unit helpers first.
        Dim cas As Double = Aero.KnotsToMs(250.0)
        Dim altitude As Double = Aero.FeetToM(35000.0)
        Console.WriteLine("true airspeed: {0:F5} m/s", Aero.TasFromCasAtAltitude(cas, altitude))

        ' A bad input throws one exception type.
        Try
            Aero.Naca4Camber(-1.0, 0.4, 0.3)
        Catch failure As AeroBasicException
            Console.WriteLine("error kind: {0}, argument {1}, field {2}", failure.Kind, failure.Detail.ArgumentPosition, failure.Detail.Field)
        End Try
    End Sub
End Module
```

<!-- expected output of Visual Basic example -->
```text
half thickness: 0.06002
camber: 0.01875, slope: 0.02500
wing: 0.25133, 0.00251
true airspeed: 219.79122 m/s
error kind: InvalidInput, argument 1, field m
```

The project `vb/example/Example.vbproj` holds this program. The project `vb/tests/RiceMath.AeroBasic.Vb.Tests.vbproj` holds a test program with no test package. Run both with `bash vb/gate.sh`.

## Errors

Every error of the C library is one exception: `AeroBasicException`. Catch it with `Catch failure As AeroBasicException`. Its property `Kind` is the enum `ErrorKind`, for example `InvalidInput`. The property `Detail` holds the field `Field` (the name of the argument), `ArgumentPosition` and the expected and found values. The example above shows a bad input and the text it prints. The process goes on after the exception.

## Numbers with a standard deviation

A call can take a measured number: a `Measured` value with a value and a standard deviation, as `New Measured(0.02, 0.001)`. Use `Measured.Exact(0.4)` for an exact input. Such a call gives a `MeasuredOutput` for each result. Read `Value`, `StdDev` and `Gradient`. The property `Warnings` has the notes of the call, for example a note that an input is near its limit. When the library cannot give a standard deviation for an output, `IsAvailable` is `False` and `UnavailableReason` has the reason. Reading `StdDev` of such an output throws `AeroBasicException` with the kind `Unavailable`. The guide [numbers with an uncertainty](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/numbers-with-an-uncertainty.md) explains the method.

```vb
Dim camber = Aero.Naca4Camber(New Measured(0.02, 0.001), Measured.Exact(0.4), Measured.Exact(0.3))
Console.WriteLine("{0} +- {1}", camber.Yc.Value, camber.Yc.StdDev)
```

## Types and calls

Use `Double` for the 64-bit form and `Single` for the 32-bit form. Names are the same as in the C# package. A result of several numbers is a structure: `Values2(Of Double)`, `Values3(Of Double)` or `Values4(Of Double)`, with the members `V0`, `V1` and so on. A list of numbers is an array or a `ReadOnlySpan(Of Double)`. Edge types are enums (`TrailingEdge`, `Spacing`). Many threads can call the library at once; give each thread its own buffers.

## Table of functions

| Function | Call |
|---|---|
| `ImpactPressureGamma` | `Function Aero.ImpactPressureGamma(mach As Double, staticPressure As Double, gamma As Double) As Double` |
| `ImpactPressure` | `Function Aero.ImpactPressure(mach As Double, staticPressure As Double) As Double` |
| `MachFromImpactPressureGamma` | `Function Aero.MachFromImpactPressureGamma(qc As Double, staticPressure As Double, gamma As Double) As Double` |
| `MachFromImpactPressure` | `Function Aero.MachFromImpactPressure(qc As Double, staticPressure As Double) As Double` |
| `CasFromMach` | `Function Aero.CasFromMach(mach As Double, staticPressure As Double) As Double` |
| `MachFromCas` | `Function Aero.MachFromCas(cas As Double, staticPressure As Double) As Double` |
| `TasFromMach` | `Function Aero.TasFromMach(mach As Double, temperature As Double) As Double` |
| `MachFromTas` | `Function Aero.MachFromTas(tas As Double, temperature As Double) As Double` |
| `CasFromTas` | `Function Aero.CasFromTas(tas As Double, staticPressure As Double, temperature As Double) As Double` |
| `TasFromCas` | `Function Aero.TasFromCas(cas As Double, staticPressure As Double, temperature As Double) As Double` |
| `EasFromMach` | `Function Aero.EasFromMach(mach As Double, staticPressure As Double) As Double` |
| `EasFromTas` | `Function Aero.EasFromTas(tas As Double, density As Double) As Double` |
| `TasFromEas` | `Function Aero.TasFromEas(eas As Double, density As Double) As Double` |
| `EasFromCas` | `Function Aero.EasFromCas(cas As Double, staticPressure As Double) As Double` |
| `DynamicPressureGamma` | `Function Aero.DynamicPressureGamma(mach As Double, staticPressure As Double, gamma As Double) As Double` |
| `DynamicPressure` | `Function Aero.DynamicPressure(mach As Double, staticPressure As Double) As Double` |
| `DynamicPressureFromTas` | `Function Aero.DynamicPressureFromTas(tas As Double, density As Double) As Double` |
| `CompressibilityRatio` | `Function Aero.CompressibilityRatio(mach As Double) As Double` |
| `TotalTemperature` | `Function Aero.TotalTemperature(staticTemperature As Double, mach As Double, recoveryFactor As Double) As Double` |
| `StaticTemperature` | `Function Aero.StaticTemperature(totalTemperature As Double, mach As Double, recoveryFactor As Double) As Double` |
| `KnotsToMs` | `Function Aero.KnotsToMs(knots As Double) As Double` |
| `FeetToM` | `Function Aero.FeetToM(feet As Double) As Double` |
| `ImpactPressureAtAltitude` | `Function Aero.ImpactPressureAtAltitude(mach As Double, altitude As Double) As Double` |
| `CasFromMachAtAltitude` | `Function Aero.CasFromMachAtAltitude(mach As Double, altitude As Double) As Double` |
| `MachFromCasAtAltitude` | `Function Aero.MachFromCasAtAltitude(cas As Double, altitude As Double) As Double` |
| `TasFromMachAtAltitude` | `Function Aero.TasFromMachAtAltitude(mach As Double, altitude As Double) As Double` |
| `TasFromCasAtAltitude` | `Function Aero.TasFromCasAtAltitude(cas As Double, altitude As Double) As Double` |
| `CasFromTasAtAltitude` | `Function Aero.CasFromTasAtAltitude(tas As Double, altitude As Double) As Double` |
| `EasFromCasAtAltitude` | `Function Aero.EasFromCasAtAltitude(cas As Double, altitude As Double) As Double` |
| `DynamicPressureAtAltitude` | `Function Aero.DynamicPressureAtAltitude(mach As Double, altitude As Double) As Double` |
| `SutherlandViscosity` | `Function Aero.SutherlandViscosity(t As Double, muRef As Double, tRef As Double, s As Double) As Double` |
| `KinematicViscosity` | `Function Aero.KinematicViscosity(mu As Double, density As Double) As Double` |
| `ReynoldsNumber` | `Function Aero.ReynoldsNumber(density As Double, speed As Double, length As Double, mu As Double) As Double` |
| `ReynoldsPerLength` | `Function Aero.ReynoldsPerLength(mach As Double, staticPressure As Double, temperature As Double, mu As Double) As Double` |
| `Naca4Thickness` | `Function Aero.Naca4Thickness(t As Double, x As Double, te As TrailingEdge) As Double` |
| `Naca4Camber` | `Function Aero.Naca4Camber(m As Double, p As Double, x As Double) As Values2(Of Double)` |
| `Naca4Surface` | `Function Aero.Naca4Surface(m As Double, p As Double, t As Double, x As Double, te As TrailingEdge) As Values4(Of Double)` |
| `Naca4ThicknessMax` | `Function Aero.Naca4ThicknessMax(t As Double, te As TrailingEdge) As Values2(Of Double)` |
| `Naca5Constants` | `Function Aero.Naca5Constants(designCl As Double, p As Double) As Values2(Of Double)` |
| `Naca5Camber` | `Function Aero.Naca5Camber(designCl As Double, p As Double, x As Double) As Values2(Of Double)` |
| `Naca5Surface` | `Function Aero.Naca5Surface(designCl As Double, p As Double, t As Double, x As Double, te As TrailingEdge) As Values4(Of Double)` |
| `ThinNaca4` | `Function Aero.ThinNaca4(m As Double, p As Double, alpha As Double) As Values4(Of Double)` |
| `ThinNaca4Fourier` | `Function Aero.ThinNaca4Fourier(m As Double, p As Double, n As UInteger) As Double` |
| `JoukowskiPoint` | `Function Aero.JoukowskiPoint(mux As Double, muy As Double, theta As Double) As Values2(Of Double)` |
| `JoukowskiLift` | `Function Aero.JoukowskiLift(mux As Double, muy As Double, alpha As Double) As Values3(Of Double)` |
| `JoukowskiCp` | `Function Aero.JoukowskiCp(mux As Double, muy As Double, alpha As Double, theta As Double) As Double` |
| `StandardAtmosphere` | `Function Aero.StandardAtmosphere(h As Double) As Values4(Of Double)` |
| `GeopotentialAltitude` | `Function Aero.GeopotentialAltitude(z As Double, r0 As Double) As Double` |
| `GeometricAltitude` | `Function Aero.GeometricAltitude(h As Double, r0 As Double) As Double` |
| `PressureAltitude` | `Function Aero.PressureAltitude(p As Double) As Double` |
| `DensityAltitude` | `Function Aero.DensityAltitude(rho As Double) As Double` |
| `PrandtlGlauert` | `Function Aero.PrandtlGlauert(value As Double, mach As Double) As Double` |
| `Naca4Nodes` | `Sub Aero.Naca4Nodes(m As Double, p As Double, t As Double, te As TrailingEdge, output As Span(Of Double))` |
| `HessSmith` | `Function Aero.HessSmith(nodes As ReadOnlySpan(Of Double), alpha As Double, work As Span(Of Double), cp As Span(Of Double)) As Values3(Of Double)` |
| `LiftingLine` | `Function Aero.LiftingLine(aspectRatio As Double, taper As Double, alphaRoot As Double, washout As Double, a0 As Double, n As Integer, work As Span(Of Double)) As Values3(Of Double)` |
| `EllipticWing` | `Function Aero.EllipticWing(aspectRatio As Double, a0 As Double, alpha As Double) As Values2(Of Double)` |
| `Vlm` | `Function Aero.Vlm(aspectRatio As Double, taper As Double, sweep As Double, alpha As Double, n As Integer, work As Span(Of Double)) As Values2(Of Double)` |
| `SolveDense` | `Function Aero.SolveDense(a As Span(Of Double), n As Integer) As Double()` |
| `ThwaitesTheta` | `Function Aero.ThwaitesTheta(x As ReadOnlySpan(Of Double), u As ReadOnlySpan(Of Double), len As Integer, nu As Double) As Double` |
| `ThwaitesLambda` | `Function Aero.ThwaitesLambda(theta As Double, nu As Double, dudx As Double) As Double` |
| `ThwaitesLCb` | `Function Aero.ThwaitesLCb(lambda As Double) As Double` |
| `ThwaitesHCb` | `Function Aero.ThwaitesHCb(lambda As Double) As Double` |
| `KpDeltaStarRatio` | `Function Aero.KpDeltaStarRatio(lambda As Double) As Double` |
| `KpThetaRatio` | `Function Aero.KpThetaRatio(lambda As Double) As Double` |
| `KpWallShearParameter` | `Function Aero.KpWallShearParameter(lambda As Double) As Double` |
| `HeadH1Cb` | `Function Aero.HeadH1Cb(h As Double) As Double` |
| `HeadEntrainmentFCb` | `Function Aero.HeadEntrainmentFCb(h1 As Double) As Double` |
| `LudwiegTillmannCf` | `Function Aero.LudwiegTillmannCf(h As Double, reTheta As Double) As Double` |
| `VlmGeneral` | `Function Aero.VlmGeneral(aspectRatio As Double, taper As Double, sweep As Double, alpha As Double, strips As Integer, rows As Integer, spacing As Spacing, dihedral As Double, camberSlope As ReadOnlySpan(Of Double), momentRef As ReadOnlySpan(Of Double), work As Span(Of Double)) As Values3(Of Double)` |
| `LiftingLineGeneral` | `Function Aero.LiftingLineGeneral(aspectRatio As Double, taper As Double, alpha As ReadOnlySpan(Of Double), a0 As Double, work As Span(Of Double)) As Values3(Of Double)` |
| `LiftingLineNonlinear` | `Function Aero.LiftingLineNonlinear(aspectRatio As Double, taper As Double, alpha As ReadOnlySpan(Of Double), section As Func(Of int, double, double), damping As Double, tolerance As Double, maxSteps As UInteger, work As Span(Of Double)) As Values3(Of Double)` |
| `Naca5ReflexConstants` | see the section below |
| `Naca5ReflexCamber` | `Function Aero.Naca5ReflexCamber(designation As Integer, designCl As Double, x As Double) As Values2(Of Double)` |
| `Naca5ReflexSurface` | `Function Aero.Naca5ReflexSurface(designation As Integer, designCl As Double, t As Double, x As Double, te As TrailingEdge) As Values4(Of Double)` |
| `Naca6MeanLine` | `Function Aero.Naca6MeanLine(a As Double, designCl As Double, x As Double) As Values2(Of Double)` |
| `Naca6MeanLineGH` | `Function Aero.Naca6MeanLineGH(a As Double) As Values2(Of Double)` |
| `Naca6Thickness` | `Function Aero.Naca6Thickness(family As Integer, t As Double, x As Double) As Values2(Of Double)` |
| `Naca6ThicknessMax` | `Function Aero.Naca6ThicknessMax(family As Integer) As Double` |
| `Naca6LeadingEdgeRadius` | `Function Aero.Naca6LeadingEdgeRadius(family As Integer, t As Double) As Double` |
| `Naca6Surface` | `Function Aero.Naca6Surface(family As Integer, t As Double, a As Double, designCl As Double, x As Double) As Values4(Of Double)` |

## Functions

Angles are radians. Airfoil lengths are fractions of the chord. Wing coefficients and ratios have no units. The free-stream speed is 1. Each function has an overload for `Single`.


### `ImpactPressureGamma`

**In plain words:** Gives the impact pressure `qc = Pt - P` for a ratio of specific heats `gamma`.

**Call:** `Function Aero.ImpactPressureGamma(mach As Double, staticPressure As Double, gamma As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument; [`Error::NotFinite`] for an overflow.

### `ImpactPressure`

**In plain words:** Gives the impact pressure `qc = Pt - P` of air.

**Call:** `Function Aero.ImpactPressure(mach As Double, staticPressure As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `MachFromImpactPressureGamma`

**In plain words:** Gives the Mach number from the impact pressure, for a ratio of specific heats `gamma`.

**Call:** `Function Aero.MachFromImpactPressureGamma(qc As Double, staticPressure As Double, gamma As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

### `MachFromImpactPressure`

**In plain words:** Gives the Mach number from the impact pressure of air.

**Call:** `Function Aero.MachFromImpactPressure(qc As Double, staticPressure As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

### `CasFromMach`

**In plain words:** Gives the calibrated airspeed from the Mach number and the static pressure.

**Call:** `Function Aero.CasFromMach(mach As Double, staticPressure As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a result above `10 a0`.

### `MachFromCas`

**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.

**Call:** `Function Aero.MachFromCas(cas As Double, staticPressure As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

### `TasFromMach`

**In plain words:** Gives the true airspeed `TAS = M sqrt(g R T)`.

**Call:** `Function Aero.TasFromMach(mach As Double, temperature As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `MachFromTas`

**In plain words:** Gives the Mach number from the true airspeed.

**Call:** `Function Aero.MachFromTas(tas As Double, temperature As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `CasFromTas`

**In plain words:** Gives the calibrated airspeed from the true airspeed.

**Call:** `Function Aero.CasFromTas(tas As Double, staticPressure As Double, temperature As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a result above `10 a0`.

### `TasFromCas`

**In plain words:** Gives the true airspeed from the calibrated airspeed.

**Call:** `Function Aero.TasFromCas(cas As Double, staticPressure As Double, temperature As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

### `EasFromMach`

**In plain words:** Gives the equivalent airspeed `EAS = a0 M sqrt(P/P0)`.

**Call:** `Function Aero.EasFromMach(mach As Double, staticPressure As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `EasFromTas`

**In plain words:** Gives the equivalent airspeed `EAS = TAS sqrt(rho/rho0)`.

**Call:** `Function Aero.EasFromTas(tas As Double, density As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `TasFromEas`

**In plain words:** Gives the true airspeed from the equivalent airspeed, `TAS = EAS sqrt(rho0/rho)`.

**Call:** `Function Aero.TasFromEas(eas As Double, density As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `EasFromCas`

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.

**Call:** `Function Aero.EasFromCas(cas As Double, staticPressure As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

### `DynamicPressureGamma`

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` for a ratio of specific heats `gamma`.

**Call:** `Function Aero.DynamicPressureGamma(mach As Double, staticPressure As Double, gamma As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `DynamicPressure`

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` of air.

**Call:** `Function Aero.DynamicPressure(mach As Double, staticPressure As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `DynamicPressureFromTas`

**In plain words:** Gives the dynamic pressure `q = rho V^2 / 2`.

**Call:** `Function Aero.DynamicPressureFromTas(tas As Double, density As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `CompressibilityRatio`

**In plain words:** Gives the compressibility ratio `qc / q` of air (1 at Mach 0).

**Call:** `Function Aero.CompressibilityRatio(mach As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach`.

### `TotalTemperature`

**In plain words:** Gives the total temperature `T (1 + r (g-1)/2 M^2)` of air.

**Call:** `Function Aero.TotalTemperature(staticTemperature As Double, mach As Double, recoveryFactor As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `StaticTemperature`

**In plain words:** Gives the static temperature from the total temperature, `T = Tt / (1 + r (g-1)/2 M^2)`.

**Call:** `Function Aero.StaticTemperature(totalTemperature As Double, mach As Double, recoveryFactor As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `KnotsToMs`

**In plain words:** Gives metres per second from knots (1852/3600, exact).

**Call:** `Function Aero.KnotsToMs(knots As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] when `knots` is not finite.

### `FeetToM`

**In plain words:** Gives metres from feet (0.3048, exact).

**Call:** `Function Aero.FeetToM(feet As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] when `feet` is not finite.

### `ImpactPressureAtAltitude`

**In plain words:** Gives the impact pressure of air at a standard altitude. See [`impact_pressure`].

**Call:** `Function Aero.ImpactPressureAtAltitude(mach As Double, altitude As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

### `CasFromMachAtAltitude`

**In plain words:** Gives the calibrated airspeed of air at a standard altitude. See [`cas_from_mach`].

**Call:** `Function Aero.CasFromMachAtAltitude(mach As Double, altitude As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range, or a result above `10 a0`.

### `MachFromCasAtAltitude`

**In plain words:** Gives the Mach number from the calibrated airspeed at a standard altitude.

**Call:** `Function Aero.MachFromCasAtAltitude(cas As Double, altitude As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

### `TasFromMachAtAltitude`

**In plain words:** Gives the true airspeed from the Mach number at a standard altitude.

**Call:** `Function Aero.TasFromMachAtAltitude(mach As Double, altitude As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

### `TasFromCasAtAltitude`

**In plain words:** Gives the true airspeed from the calibrated airspeed at a standard altitude.

**Call:** `Function Aero.TasFromCasAtAltitude(cas As Double, altitude As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

### `CasFromTasAtAltitude`

**In plain words:** Gives the calibrated airspeed from the true airspeed at a standard altitude.

**Call:** `Function Aero.CasFromTasAtAltitude(tas As Double, altitude As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `tas`, an altitude out of range or a result above `10 a0`.

### `EasFromCasAtAltitude`

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed at a standard altitude.

**Call:** `Function Aero.EasFromCasAtAltitude(cas As Double, altitude As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

### `DynamicPressureAtAltitude`

**In plain words:** Gives the dynamic pressure of air at a standard altitude. See [`dynamic_pressure`].

**Call:** `Function Aero.DynamicPressureAtAltitude(mach As Double, altitude As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

### `SutherlandViscosity`

**In plain words:** Gives the dynamic viscosity from Sutherland's law.

**Call:** `Function Aero.SutherlandViscosity(t As Double, muRef As Double, tRef As Double, s As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `KinematicViscosity`

**In plain words:** Gives the kinematic viscosity `nu = mu / rho`.

**Call:** `Function Aero.KinematicViscosity(mu As Double, density As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `ReynoldsNumber`

**In plain words:** Gives the Reynolds number `rho V L / mu`.

**Call:** `Function Aero.ReynoldsNumber(density As Double, speed As Double, length As Double, mu As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### `ReynoldsPerLength`

**In plain words:** Gives the Reynolds number per metre of air, `rho V / mu`, from the Mach number.

**Call:** `Function Aero.ReynoldsPerLength(mach As Double, staticPressure As Double, temperature As Double, mu As Double) As Double`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

### Naca4Thickness

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Inputs:**
- `t`: full thickness as a fraction of the chord, no unit. Use 0.12 for a NACA 0012. It must be above 0 and at most 1.
- `x`: place along the chord, no unit. It runs from 0 at the front to 1 at the back. It must be from 0 to 1.
- `te`: `0 (open)` keeps a small thickness at the back edge. `1 (closed)` makes the back edge sharp.

**Result:** the half thickness, as a fraction of the chord.

**Errors:** `t` or `x` is not a finite number or is out of range.

**Method:** It uses the polynomial that defines the NACA thickness.

**Call:** `Function Aero.Naca4Thickness(t As Double, x As Double, te As TrailingEdge) As Double`.

### Naca4Camber

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Inputs:**
- `m`: largest camber as a fraction of the chord, no unit. It must be from 0 to 0.5. Use 0.02 for a NACA 2412.
- `p`: place of the largest camber as a fraction of the chord. It must be from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.

**Errors:** `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0.

**Method:** It uses two parabolas that join at the place of the largest camber.

**Call:** `Function Aero.Naca4Camber(m As Double, p As Double, x As Double) As Values2(Of Double)`.

### Naca4Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `x`: place on the mean line, from 0 to 1.
- `te`: open or closed back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**Errors:** `m`, `p`, `t` or `x` is not a finite number or is out of range.

**Method:** It adds the half thickness to the mean line along the normal of the mean line.

**Call:** `Function Aero.Naca4Surface(m As Double, p As Double, t As Double, x As Double, te As TrailingEdge) As Values4(Of Double)`.

### Naca4ThicknessMax

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Inputs:**
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `te`: open or closed back edge.

**Result:** two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.

**Errors:** `t` is not a finite number or is out of range.

**Method:** It finds the place where the slope of the thickness is zero, with a bisection search.

**Call:** `Function Aero.Naca4ThicknessMax(t As Double, te As TrailingEdge) As Values2(Of Double)`.

### Naca5Constants

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Inputs:**
- `design_cl`: the lift coefficient that the curve is made for, no unit, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.

**Result:** two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.

**Errors:** `design_cl` or `p` is not a finite number or is out of range, or a result is not finite.

**Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.

**Call:** `Function Aero.Naca5Constants(designCl As Double, p As Double) As Values2(Of Double)`.

### Naca5Camber

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Inputs:**
- `design_cl`: design lift coefficient, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit.

**Errors:** `design_cl`, `p` or `x` is not a finite number or is out of range, or a result is not finite.

**Method:** It uses the two cubic parts of the standard mean line.

**Call:** `Function Aero.Naca5Camber(designCl As Double, p As Double, x As Double) As Values2(Of Double)`.

### Naca5Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Inputs:**
- `design_cl`: design lift coefficient, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `x`: place on the mean line, from 0 to 1.
- `te`: open or closed back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**Errors:** `design_cl`, `p`, `t` or `x` is not a finite number or is out of range, or a result is not finite.

**Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.

**Call:** `Function Aero.Naca5Surface(designCl As Double, p As Double, t As Double, x As Double, te As TrailingEdge) As Values4(Of Double)`.

### ThinNaca4

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.

**Errors:** `m`, `p` or `alpha` is not a finite number or is out of range, or a result is not finite.

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

**Call:** `Function Aero.ThinNaca4(m As Double, p As Double, alpha As Double) As Values4(Of Double)`.

### ThinNaca4Fourier

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `n`: the number of the term, a whole number from 1 to 100000.

**Result:** the coefficient, with no unit. It is 0 for a flat plate.

**Errors:** `m` or `p` is out of range, `n` is 0 or above 100000, or the result is not finite.

**Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.

**Call:** `Function Aero.ThinNaca4Fourier(m As Double, p As Double, n As UInteger) As Double`.

### JoukowskiPoint

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Inputs:**
- `mux`: the sideways offset of the circle, from 0 to 0.5. It sets the thickness.
- `muy`: the up offset of the circle, from 0 to 0.5. It sets the camber.
- `theta`: the angle round the circle, in radians. It must be a finite number.

**Result:** two numbers, x and y. The back edge is at x = 2, so the chord is not 1.

**Errors:** `mux`, `muy` or `theta` is not a finite number or is out of range, or a result is not finite.

**Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

**Call:** `Function Aero.JoukowskiPoint(mux As Double, muy As Double, theta As Double) As Values2(Of Double)`.

### JoukowskiLift

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Inputs:**
- `mux`: sideways offset of the circle, from 0 to 0.5.
- `muy`: up offset of the circle, from 0 to 0.5.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.

**Errors:** `mux`, `muy` or `alpha` is not a finite number or is out of range, the search for the front edge does not converge, or a result is not finite.

**Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.

**Call:** `Function Aero.JoukowskiLift(mux As Double, muy As Double, alpha As Double) As Values3(Of Double)`.

### JoukowskiCp

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Inputs:**
- `mux`: sideways offset of the circle, from 0 to 0.5.
- `muy`: up offset of the circle, from 0 to 0.5.
- `alpha`: angle of attack in radians. It must be a finite number.
- `theta`: the angle round the circle, in radians. Do not use the back edge angle, where the formula has no value.

**Result:** the pressure coefficient, with no unit. The air speed is 1.

**Errors:** `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range, or the result is not finite (for example at the back edge).

**Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

**Call:** `Function Aero.JoukowskiCp(mux As Double, muy As Double, alpha As Double, theta As Double) As Double`.

### StandardAtmosphere

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**Inputs:** `h`, the geopotential altitude in m, from -5000 to 84852.

**Result:** four values: temperature (K), pressure (Pa), density (kg/m^3) and speed of sound (m/s). Visual Basic names them `temperature`, `pressure`, `density` and `speedOfSound`. The `Single` call gives the same fields in single precision.

**Errors:** `h` is not finite or is out of range (kind `INVALID_INPUT`).

**Call:** `Function Aero.StandardAtmosphere(h As Double) As Values4(Of Double)`. Example: at `h` 0 the pressure is 101325 Pa.

### GeopotentialAltitude

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**Call:** `Function Aero.GeopotentialAltitude(z As Double, r0 As Double) As Double`.

### GeometricAltitude

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**Call:** `Function Aero.GeometricAltitude(h As Double, r0 As Double) As Double`.

### PressureAltitude

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**Call:** `Function Aero.PressureAltitude(p As Double) As Double`.

### DensityAltitude

**In plain words:** Tells you at which altitude the standard air has a given density.

**Call:** `Function Aero.DensityAltitude(rho As Double) As Double`.

### PrandtlGlauert

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**Call:** `Function Aero.PrandtlGlauert(value As Double, mach As Double) As Double`. Example: a value of -0.6 at Mach 0.6 gives -0.75.

### Naca4Nodes

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `te`: open or closed back edge.
- `out`: your list of points to fill. It needs one more point than the number of panels. The number of panels is the length of `out` minus 1. It must be even and from 4 to 100000.

**Result:** nothing. The function fills `out` with x and y pairs. They run from the back edge along the bottom to the front edge and back along the top.

**Errors:** `m`, `p` or `t` is out of range, `out` has a wrong length, or a coordinate is not finite. It writes nothing when an input check fails.

**Method:** It puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.

**Call:** `Sub Aero.Naca4Nodes(m As Double, p As Double, t As Double, te As TrailingEdge, output As Span(Of Double))`.
The `out` array holds twice the node count. On success it contains x, y pairs.

### HessSmith

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Inputs:**
- `nodes`: the corner points as x and y pairs, in one length unit. You need at least 4 points. They run from the back edge along the bottom to the front edge and back along the top. No two next points may be the same.
- `alpha`: angle of attack in radians. It must be a finite number.
- `work`: a work buffer. With `n` panels (the number of points minus 1), it needs at least `(n + 1) * (n + 2)` numbers.
- `cp`: your list for the pressure coefficients. It must have exactly `n` entries.

**Result:** three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1.

**Errors:** there are fewer than 4 points, a coordinate or `alpha` is not finite, a panel has zero length, `work` or `cp` has a wrong size, the equations have no single answer, or a result is not finite.

**Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

**Call:** `Function Aero.HessSmith(nodes As ReadOnlySpan(Of Double), alpha As Double, work As Span(Of Double), cp As Span(Of Double)) As Values3(Of Double)`.
The node array holds x, y pairs. For N panels, work needs `(N + 1) * (N + 2)` entries and cp needs N entries. The returned Panel record holds the three force and moment values.

### LiftingLine

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Inputs:**
- `aspect_ratio`: span squared divided by area, no unit, above 0.
- `taper`: tip chord divided by root chord, from 0 to 10.
- `alpha_root`: angle of attack at the wing root, in radians.
- `washout`: twist that lowers the tip angle, in radians. A positive value lowers the tip.
- `a0`: lift slope of the wing section, per radian, above 0. A thin airfoil has about 6.28.
- `n`: the number of points along the half span, from 1 to 500.
- `work`: a work buffer of at least `n * (n + 1)` numbers.

**Result:** three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency.

**Errors:** an input is not a finite number or is out of range, `work` is too short, the equations have no single answer, or the result is not finite (for example when the lift is zero, so the efficiency has no value).

**Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.

**Call:** `Function Aero.LiftingLine(aspectRatio As Double, taper As Double, alphaRoot As Double, washout As Double, a0 As Double, n As Integer, work As Span(Of Double)) As Values3(Of Double)`.
The work array needs `n * (n + 1)` entries.

### EllipticWing

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Inputs:**
- `aspect_ratio`: span squared divided by area, no unit, above 0.
- `a0`: lift slope of the wing section, per radian, above 0.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.

**Errors:** `aspect_ratio` or `a0` is not a finite number above 0, `alpha` is not finite, or a result is not finite.

**Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

**Call:** `Function Aero.EllipticWing(aspectRatio As Double, a0 As Double, alpha As Double) As Values2(Of Double)`.

### Vlm

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Inputs:**
- `aspect_ratio`: span squared divided by area, no unit, above 0. The span is 2.
- `taper`: tip chord divided by root chord, from 0 to 10.
- `sweep`: the angle of lean, in radians, from -1.4 to 1.4.
- `alpha`: angle of attack in radians. It must be a finite number.
- `n`: the number of strips along the span, an even number from 2 to 500.
- `work`: a work buffer of at least `n * (n + 1)` numbers.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient.

**Errors:** an input is not a finite number or is out of range, `n` is odd, `work` is too short, the equations have no single answer, or a result is not finite.

**Method:** It puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.

**Call:** `Function Aero.Vlm(aspectRatio As Double, taper As Double, sweep As Double, alpha As Double, n As Integer, work As Span(Of Double)) As Values2(Of Double)`.
The work array needs `n * (n + 1)` entries.

### SolveDense

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Inputs:**
- `a`: the equations as one list of numbers. Each of the `n` rows holds the `n` coefficients and then the right-hand side, so the list has `n * (n + 1)` finite numbers.
- `n`: the number of unknowns, 1 or more.

**Result:** the solution array; the augmented matrix is overwritten on success.

**Errors:** `n` is 0, the length of `a` is not `n * (n + 1)`, a number is not finite, the equations have no single answer, or a result is not finite.

**Method:** It uses Gaussian elimination with row swaps.

**Call:** `Function Aero.SolveDense(a As Span(Of Double), n As Integer) As Double()`.

Not in this language: naca4_thickness_batch — not exported by the C header.

Not in this language: naca4_camber_batch — not exported by the C header.

Not in this language: elliptic_wing_batch — not exported by the C header.

Not in this language: batch_kernel — not exported by the C header.

### ThwaitesTheta

**Call:** `Function Aero.ThwaitesTheta(x As ReadOnlySpan(Of Double), u As ReadOnlySpan(Of Double), len As Integer, nu As Double) As Double`.

**In plain words:** Gives the momentum thickness at the last station of a surface from the edge speed at each station.

**Inputs and units:** x stations and theta are lengths; u is speed; nu is kinematic viscosity. x and u need equal lengths.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### ThwaitesLambda

**Call:** `Function Aero.ThwaitesLambda(theta As Double, nu As Double, dudx As Double) As Double`.

**In plain words:** Gives the Thwaites pressure-gradient number from the momentum thickness, the viscosity and the change of the edge speed along the wall.

**Inputs and units:** theta is momentum thickness, nu is kinematic viscosity, dudx is the speed gradient. The result has no unit.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### ThwaitesLCb

**Call:** `Function Aero.ThwaitesLCb(lambda As Double) As Double`.

**In plain words:** Writes the Thwaites shear correlation l.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### ThwaitesHCb

**Call:** `Function Aero.ThwaitesHCb(lambda As Double) As Double`.

**In plain words:** Writes the shape factor H of the Thwaites method.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### KpDeltaStarRatio

**Call:** `Function Aero.KpDeltaStarRatio(lambda As Double) As Double`.

**In plain words:** Gives the displacement thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### KpThetaRatio

**Call:** `Function Aero.KpThetaRatio(lambda As Double) As Double`.

**In plain words:** Gives the momentum thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### KpWallShearParameter

**Call:** `Function Aero.KpWallShearParameter(lambda As Double) As Double`.

**In plain words:** Gives the wall shear of the Karman-Pohlhausen profile as a number without unit.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### HeadH1Cb

**Call:** `Function Aero.HeadH1Cb(h As Double) As Double`.

**In plain words:** Writes the Head entrainment shape parameter H1.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### HeadEntrainmentFCb

**Call:** `Function Aero.HeadEntrainmentFCb(h1 As Double) As Double`.

**In plain words:** Writes the Head entrainment function F.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### LudwiegTillmannCf

**Call:** `Function Aero.LudwiegTillmannCf(h As Double, reTheta As Double) As Double`.

**In plain words:** Gives the skin-friction coefficient of a turbulent boundary layer from its shape factor and its momentum-thickness Reynolds number.

**Inputs and units:** h is the dimensionless shape factor; reTheta is the dimensionless momentum-thickness Reynolds number.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### VlmGeneral

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**Call:** `Function Aero.VlmGeneral(aspectRatio As Double, taper As Double, sweep As Double, alpha As Double, strips As Integer, rows As Integer, spacing As Spacing, dihedral As Double, camberSlope As ReadOnlySpan(Of Double), momentRef As ReadOnlySpan(Of Double), work As Span(Of Double)) As Values3(Of Double)`.

Computes wing lift, induced drag and pitching moment. The example above prints `Lattice: 0.457438 0.009638 -0.113788`.
Aspect ratio must be positive, taper is in [0, 10], and sweep and incidence are radians with |sweep| at most 1.4.
Use an even strip count from 2 to 100 and 1 to 8 chordwise rows, with at most 200 panels.
`Spacing.EQUAL` gives equal strips; `Spacing.COSINE` narrows them near the tips.
Dihedral is radians with magnitude at most 1.2. Pass an empty slope array for a flat camber line, or one slope per panel in [-1, 1].
`momentRef` holds x and z in wing length units (span 2). Work needs N*(N+1) values, where N is strips*rows.
The `WingMoment` record contains dimensionless `cl`, `cdi` and `moment`.
Invalid counts, ranges or buffers raise `AeroBasicException`; nonfinite results and singular systems also raise it.
Use float arguments and arrays for `WingMomentF`.

### LiftingLineGeneral

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

**Call:** `Function Aero.LiftingLineGeneral(aspectRatio As Double, taper As Double, alpha As ReadOnlySpan(Of Double), a0 As Double, work As Span(Of Double)) As Values3(Of Double)`.

Computes full-span wing lift, induced drag and rolling moment. The example above prints `Full span: 0.530973 0.011218 -0.000000`.
Aspect ratio and section slope `a0` (per radian) must be positive. Taper is in [0, 10].
`alpha` contains 1 to 500 finite station angles in radians, ordered from the negative-span tip to the positive-span tip.
For n stations, work needs n*(n+1) values. The `WingMoment` record holds dimensionless `cl`, `cdi` and rolling `moment`.
Invalid inputs or short work raise `AeroBasicException`; nonfinite results and singular systems also raise it.
Float arguments and arrays select `WingMomentF`.

### LiftingLineNonlinear

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

**Call:** `Function Aero.LiftingLineNonlinear(aspectRatio As Double, taper As Double, alpha As ReadOnlySpan(Of Double), section As Func(Of int, double, double), damping As Double, tolerance As Double, maxSteps As UInteger, work As Span(Of Double)) As Values3(Of Double)`.

Computes wing lift from a caller section curve. The example above prints `Section curve: 0.530973 0.011218 -0.000000`.
Geometry and station angles have the same units and ranges as `liftingLineGeneral`.
The section function receives a zero-based station index and effective angle in radians, and returns dimensionless section lift.
Damping is in (0, 1], tolerance is positive, and maxSteps is a positive residual-evaluation count. Work needs 2*n values.
The result is a `WingMoment` with dimensionless lift, induced drag and rolling moment.
Invalid inputs, nonfinite curve results and failure to converge raise `AeroBasicException`.
A callback exception or Error is retained and rethrown after the C call returns.
Float arguments and a `SectionF` callback select `WingMomentF`.

### Naca5ReflexConstants

**In plain words:** Gives the constants of a reflexed NACA 5-digit mean line.

**Inputs:** `designation`: 221, 231, 241 or 251 (the four that Report 537 prints).

**Result:** three numbers: `m`, `k1` and `k2/k1`. Call `AeroBasic.naca5ReflexConstants(221)` for the record `Naca5ReflexConstants`. With `(int designation, double[] out)` or `(int designation, float[] out)` the three numbers go into your array.

**Errors:** a designation that is not printed raises `AeroBasicException` (INVALID_INPUT, field `designation`).

**Example:** `AeroBasic.naca5ReflexConstants(221)` gives `m = 0.13` and `k1 = 51.99` (the reference file `tests/data/naca5_reflexed.tsv`; `ReplayTest` checks it).

### Naca5ReflexCamber

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

**Inputs:** `designation` (221, 231, 241 or 251), `designCl` (above 0, at most 2), `x` (0 to 1, fraction of the chord).

**Result:** two numbers: height and slope. **Errors:** a value out of range raises `AeroBasicException`.

**Call:** `Function Aero.Naca5ReflexCamber(designation As Integer, designCl As Double, x As Double) As Values2(Of Double)`.

### Naca5ReflexSurface

**In plain words:** Upper and lower surface points of a reflexed NACA 5-digit section at one place along the chord.

**Inputs:** `designation`, `designCl`, `t` (thickness, fraction of the chord), `x`, `te` (0 open, 1 closed trailing edge).

**Result:** four numbers: `xu`, `yu`, `xl`, `yl`. **Errors:** a value out of range raises `AeroBasicException`.

**Call:** `Function Aero.Naca5ReflexSurface(designation As Integer, designCl As Double, t As Double, x As Double, te As TrailingEdge) As Values4(Of Double)`.

### Naca6MeanLine

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

**Inputs:** `a` (from 0 up to but not including 1), `designCl` (above 0, at most 2), `x` (above 0, at most 1; the slope at 0 is infinite).

**Result:** two numbers: height `yc` and slope. **Errors:** a value out of range raises `AeroBasicException`.

**Call:** `Function Aero.Naca6MeanLine(a As Double, designCl As Double, x As Double) As Values2(Of Double)`.

### Naca6MeanLineGH

**In plain words:** The two constants `g` and `h` of a NACA 6-series mean line.

**Inputs:** `a` (from 0 up to but not including 1).

**Result:** two numbers, `g` and `h`. **Errors:** `a` out of range raises `AeroBasicException`.

**Example:** `AeroBasic.naca6MeanLineGH(0.0)` gives `g = -0.25` and `h = -0.5` (reference file `tests/data/naca6.tsv`; `ReplayTest` checks it).

**Call:** `Function Aero.Naca6MeanLineGH(a As Double) As Values2(Of Double)`.

### Naca6Thickness

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Call:** `Function Aero.Naca6Thickness(family As Integer, t As Double, x As Double) As Values2(Of Double)`. The single precision twin has `Single` in place of `Double` (`Naca6ThicknessMaxF32` for the maximum).

**Inputs:** `family` (63, 64, 65 or 66), `t` (0.06 to 0.21, thickness over chord), `x` (0 to 1, fraction of the chord).

**Result:** two numbers: `y` and the slope. **Errors:** a value out of range, such as the family 62, raises `AeroBasicException`.

**Example:** `Aero.Naca6Thickness(64, 0.12, 0.4).V0` gives about 0.0598 (reference file `tests/data/naca6_thickness.tsv`; the test program checks it).

### Naca6ThicknessMax

**In plain words:** Gives the chord place of the largest thickness of a 6-series family.

**Call:** `Function Aero.Naca6ThicknessMax(family As Integer) As Double`. The single precision twin has `Single` in place of `Double` (`Naca6ThicknessMaxF32` for the maximum).

**Inputs:** `family` (63, 64, 65 or 66).

**Result:** one number. **Errors:** a value out of range, such as the family 62, raises `AeroBasicException`.

**Example:** `Aero.Naca6ThicknessMax(64)` gives about 0.377 (reference file `tests/data/naca6_thickness.tsv`; the test program checks it).

### Naca6LeadingEdgeRadius

**In plain words:** Gives the leading edge radius (chord units) of a 6-series section of thickness `t` (0.06 to 0.21).

**Call:** `Function Aero.Naca6LeadingEdgeRadius(family As Integer, t As Double) As Double`. The single precision twin has `Single` in place of `Double` (`Naca6ThicknessMaxF32` for the maximum).

**Inputs:** `family` (63, 64, 65 or 66), `t` (0.06 to 0.21).

**Result:** one number, the radius in chord units. **Errors:** a value out of range, such as the family 62, raises `AeroBasicException`.

**Example:** `Aero.Naca6LeadingEdgeRadius(63, 0.09)` gives about 0.0060 (reference file `tests/data/naca6_thickness.tsv`; the test program checks it).

### Naca6Surface

**In plain words:** Gives upper and lower surface points `[xu, yu, xl, yl]` of a 6-series section with the mean line of `naca6_mean_line`.

**Call:** `Function Aero.Naca6Surface(family As Integer, t As Double, a As Double, designCl As Double, x As Double) As Values4(Of Double)`. The single precision twin has `Single` in place of `Double` (`Naca6ThicknessMaxF32` for the maximum).

**Inputs:** `family`, `t` (0.06 to 0.21), `a` (0 to 1), `designCl` (above 0, at most 2), `x` (above 0, at most 1).

**Result:** four numbers: `xu`, `yu`, `xl`, `yl`. **Errors:** a value out of range, such as the family 62, raises `AeroBasicException`.

**Example:** `Aero.Naca6Surface(64, 0.12, 1.0, 0.4, 0.3).V1` gives about 0.0779 (reference file `tests/data/naca6_thickness.tsv`; the test program checks it).

Not offered: the 16-series, because Rust does not have it.

## Release notes

No release yet.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
