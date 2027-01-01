# ricemath-aero-basic for C# and .NET

@LANGUAGES@

This library computes airfoil shapes, wing lift and induced drag. It models incompressible, inviscid flow. It does not predict stall or viscous drag. The boundary-layer functions are included. The package is the assembly `RiceMath.AeroBasic` for `net10.0`. It calls the C library of this project and uses no other package.

## Number types

The C forms ending in `_ratio` and `_i64` are not exposed here: the forms of this language come with its own task. This applies only when the C header also declares the plain function.

## Install

`dotnet add package RiceMath.AeroBasic --version 0.1.2`

If the registry does not have this version, build it from the source: do these steps in a copy of this repository:

1. Build the C library: `cargo build --release -p ricemath-aero-basic-capi`.
2. Build the assembly, and add a reference to it in your project:

```text
dotnet build csharp/src/RiceMath.AeroBasic.csproj -c Release
dotnet add reference csharp/src/RiceMath.AeroBasic.csproj
```

3. Set the environment variable `RICEMATH_AERO_BASIC_LIB` to the full path of the C library file (for example `target/release/libricemath_aero_basic_capi.so`).

The package will have `runtimes/<rid>/native/` for these platforms: linux-x64, linux-arm64, osx-x64, osx-arm64 and win-x64. The platform win-arm64 is not built, because the C archive workflow does not build it. On win-arm64 build the C library yourself and set the variable above.

The assembly finds the C library in this order:

1. The file named by the environment variable `RICEMATH_AERO_BASIC_LIB`.
2. The library that sits next to the assembly.
3. The search path of the system.

When none works, the error message names the variable and the file name it expects (`libricemath_aero_basic_capi.so` on Linux, `libricemath_aero_basic_capi.dylib` on macOS, `ricemath_aero_basic_capi.dll` on Windows).

## Example

```csharp
using RiceMath.AeroBasic;

// A NACA 2412 section: half thickness and camber at 30% of the chord.
double half = Aero.Naca4Thickness(0.12, 0.3, TrailingEdge.Open);
Values2<double> camber = Aero.Naca4Camber(0.02, 0.4, 0.3);
Console.WriteLine($"half thickness: {half:F5}");
Console.WriteLine($"camber: {camber.V0:F5}, slope: {camber.V1:F5}");

// An elliptic wing: lift coefficient and induced drag coefficient.
Values2<double> wing = Aero.EllipticWing(8.0, 2 * Math.PI, 0.05);
Console.WriteLine($"wing: {wing.V0:F5}, {wing.V1:F5}");

// Convert the units before passing values to the airspeed function.
double cas = Aero.KnotsToMs(250.0);
double altitude = Aero.FeetToM(35000.0);
Console.WriteLine($"true airspeed: {Aero.TasFromCasAtAltitude(cas, altitude):F5} m/s");

// A bad input throws one exception type.
try
{
    Aero.Naca4Camber(-1.0, 0.4, 0.3);
}
catch (AeroBasicException error)
{
    Console.WriteLine($"error kind: {error.Kind}, argument {error.Detail.ArgumentPosition}, field {error.Detail.Field}");
}
```

<!-- expected output of C# example -->
```text
@OUTPUT@```

### F# and Visual Basic

Both languages call the same assembly. F#:

```fsharp
open RiceMath.AeroBasic

let half = Aero.Naca4Thickness(0.12, 0.3, TrailingEdge.Open)
let camber = Aero.Naca4Camber(0.02, 0.4, 0.3)
printfn "half thickness: %.5f" half
printfn "camber: %.5f, slope: %.5f" camber.V0 camber.V1
```

Visual Basic:

```vb
Imports RiceMath.AeroBasic

Module Program
    Sub Main()
        Dim half As Double = Aero.Naca4Thickness(0.12, 0.3, TrailingEdge.Open)
        Dim camber = Aero.Naca4Camber(0.02, 0.4, 0.3)
        Console.WriteLine("half thickness: {0:F5}", half)
        Console.WriteLine("camber: {0:F5}, slope: {1:F5}", camber.V0, camber.V1)
    End Sub
End Module
```

## Errors

Every error of the C library is one exception: `AeroBasicException`. Its property `Kind` is the enum `ErrorKind`: `InvalidInput`, `NotFinite`, `NotConverged`, `Singular`, `NullPointer`, `Panic` or `UnknownError`. The exception also holds the fields of the C error detail in `Detail`, such as `Field` (the name of the argument), `ArgumentPosition` and the expected and found values. A status code of the C library never reaches your code as a number. The process goes on after the exception. The example above shows a bad input and the text it prints.

## Types and calls

Use `double` for the 64-bit form and `float` for the 32-bit form. Names are PascalCase. A result of several numbers is a `readonly record struct`: `Values2<T>`, `Values3<T>` or `Values4<T>`. A list of numbers is a `ReadOnlySpan<double>` or a `Span<double>` for a buffer that the call fills. Edge types are enums (`TrailingEdge`, `Spacing`). Many threads can call the library at once; give each thread its own buffers.

A function that takes a callback (`LiftingLineNonlinear`) takes a delegate. An exception in your delegate stops the solve. It does not cross the C call. The call throws it again in C#.

Not called from C#: `rm_aerobasic_error_kind`, `rm_aerobasic_error_kind_name`. They turn a status code into a kind and a name. The exception already holds the kind as the enum `ErrorKind`, and a status code never goes back to you as a number, so these two have no method. Every other function of `ricemath_aerobasic.h` has a method.

## Functions

Angles are radians. Airfoil lengths are fractions of the chord. Wing coefficients and ratios have no units. The free-stream speed is 1. Each function has an overload for `float`.

@FUNCTIONS@
## Release notes

The first C# and .NET binding has both precisions, one exception type with the error kind, a loader with an environment variable, and a test program that replays results of the C library. It needs .NET 10 or later.

Link to this page in the repository: https://github.com/ricemath/ricemath-aero-basic/tree/main/csharp

@FOOTER@
