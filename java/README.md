# ricemath-aero-basic for Java

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library computes airfoil shapes, wing lift and induced drag. It models incompressible, inviscid flow. It does not predict stall or viscous drag. Boundary-layer functions are also available through the C library.

## Install and run

Maven: add `com.ricemath:ricemath-aero-basic:0.1.2` to your dependencies. Gradle: `implementation 'com.ricemath:ricemath-aero-basic:0.1.2'`.

If the registry does not have this version, build it from the source:

Use Java 22 or later. The package is `com.ricemath.aerobasic`. It uses the final Foreign Function and Memory API. No JNI or third-party Java library is needed.

Get the [Java source and examples](https://github.com/ricemath/ricemath-aero-basic/tree/main/java). Build the C library and compile the Java sources from the repository folder:

```sh
cargo build --offline --locked --release -j 2 --manifest-path capi/Cargo.toml
mkdir -p target/java
javac --release 22 -Xlint:all -Werror -d target/java java/src/main/java/com/ricemath/aerobasic/*.java java/src/test/java/com/ricemath/aerobasic/Example.java
java --enable-native-access=ALL-UNNAMED -Dricemath.aero-basic.lib="$PWD/target/release/libricemath_aero_basic_capi.so" -cp target/java com.ricemath.aerobasic.Example
```

To make a jar of the classes, run `jar --create --file target/ricemath-aero-basic.jar -C target/java .` after `javac`. To use the C library, set the system property `ricemath.aero-basic.lib` to its full path (the example above does it with `-Dricemath.aero-basic.lib`). The environment variable `RICEMATH_AERO_BASIC_LIB` also works.

On macOS the native file is `libricemath_aero_basic_capi.dylib`. On Windows it is `ricemath_aero_basic_capi.dll`. The Java classes work on each platform with its matching native library.

The loader tries the file named by `ricemath.aero-basic.lib`, then `RICEMATH_AERO_BASIC_LIB`, then the jar resource `/native/<os>-<arch>/<native file name>`, then `java.library.path`. An unavailable candidate allows the next choice. Packaged native files are extracted to a private temporary directory and deleted on process exit. If loading fails, the error names the property and the expected file.

## Maven and Gradle

One dependency holds the Java classes and the native library for each platform. No C library is needed.

```xml
<dependency>
  <groupId>com.ricemath</groupId>
  <artifactId>ricemath-aero-basic</artifactId>
  <version>0.1.2</version>
</dependency>
```

```groovy
implementation 'com.ricemath:ricemath-aero-basic:0.1.2'
```

Run Java with `--enable-native-access=ALL-UNNAMED`. The jar holds `native/<os>-<arch>/<file>` for these platforms:

- linux-x86_64 and linux-aarch64
- macos-x86_64 and macos-aarch64
- windows-x86_64

On another platform the loader error names the platform and the `ricemath.aero-basic.lib` property. Set that property to your own library file to use it.

## Example

Save this as `Example.java` in the package folder. The commands above compile and run it.

```java
package com.ricemath.aerobasic;

import java.util.Locale;

/** A complete example of thickness and error handling. */
public final class Example {
    private Example() {}

    /** Prints the example results.
     * @param args unused
     */
    public static void main(String[] args) {
        var lattice = AeroBasic.vlmGeneral(6.0, 1.0, 0.0, 0.1, 6, 1,
            AeroBasic.Spacing.EQUAL, 0.0, new double[0], new double[2], new double[42]);
        System.out.printf(Locale.ROOT, "Lattice: %.6f %.6f %.6f%n", lattice.cl(), lattice.cdi(), lattice.moment());
        var linear = AeroBasic.liftingLineGeneral(8.0, 0.4, new double[] {0.1}, 6.0, new double[2]);
        System.out.printf(Locale.ROOT, "Full span: %.6f %.6f %.6f%n", linear.cl(), linear.cdi(), linear.moment());
        var nonlinear = AeroBasic.liftingLineNonlinear(8.0, 0.4, new double[] {0.1},
            (station, angle) -> 6.0 * angle, 0.1, 1e-12, 1000, new double[2]);
        System.out.printf(Locale.ROOT, "Section curve: %.6f %.6f %.6f%n", nonlinear.cl(), nonlinear.cdi(), nonlinear.moment());
        double half = AeroBasic.naca4Thickness(0.12, 0.5, 0);
        System.out.printf(Locale.ROOT, "Half thickness: %.6f chord%n", half);
        try {
            AeroBasic.naca4Thickness(-0.12, 0.5, 0);
        } catch (AeroBasicException error) {
            System.out.println(error.kind() + ": " + error.field());
        }
    }
}
```

Output:

<!-- expected output of Java Example -->
```text
Lattice: 0.457438 0.009638 -0.113788
Full span: 0.530973 0.011218 -0.000000
Section curve: 0.530973 0.011218 -0.000000
Half thickness: 0.052940 chord
INVALID_INPUT: t
```

## Number types

The plain Java methods use `double`; their `float` overloads call the C `_f32` forms.
The C forms ending in `_ratio` and `_i64` are not exposed here:
the forms of this language come with its own task. This applies only when the C
header also declares the plain function. Functions such as `compressibility_ratio`
keep their existing Java methods.

## Uncertainty

Every in-scope method has two more forms next to the plain call. The first takes `Measured` values (a value and a standard deviation) in the same argument order. The second, named with a `Propagate` suffix, takes arrays of values and standard deviations and an optional correlation matrix. Exact choices such as the trailing edge stay plain `int` values. The scope is in `docs/uncertainty-scope.md`.

Plain and measured calls side by side:

```java
double plain = AeroBasic.naca4Thickness(0.12, 0.5, 0);
UncertainResult measured = AeroBasic.naca4Thickness(new Measured(0.12, 0.01), new Measured(0.5, 0.0), 0);
UncertainResult arrays = AeroBasic.naca4ThicknessPropagate(
    new double[] {0.12, 0.5}, new double[] {0.01, 0.0}, null, 0);
double nominal = measured.output(0).value();
double stdDev = measured.output(0).stdDev();
double[] gradient = measured.output(0).gradient();
```

`nominal` has the same bits as `plain`. The uncertainty is in `stdDev()` and `gradient()`. A warning named `near_limit` in `warnings()` says an input is near a limit of its range. Plain calls do not change: they keep their types, results and errors, and they need no `Measured` value.

For when to use uncertain numbers, how a warning looks and which outputs can be unavailable, see the [guide for numbers with an uncertainty](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/numbers-with-an-uncertainty.md).


## Errors and memory

Catch `AeroBasicException` to handle C input and solver errors. `kind()` is an enum: `INVALID_INPUT`, `NOT_FINITE`, `NOT_CONVERGED`, `SINGULAR`, `NULL_POINTER`, `PANIC` or `UNKNOWN_ERROR`. The exception message includes the kind, field and reason. No solver status is returned as a number.

`field()` names the C argument, and `reason()` explains the error. `code()` holds the packed diagnostic code. `set()` says which numeric fields are present: bit 1 for `expected()`, 2 for `found()`, 4 for `index()`, 8 for `expectedValue()` and 16 for `foundValue()`. Integer counts are unsigned C values stored in Java `long` bits. The example catches an invalid thickness and then the process continues.

Each call uses a confined arena. Native buffers are released before the method returns. Java arrays are copied into native memory and copied back only on success. Keep separate mutable arrays for concurrent calls. Four or more threads can call the stateless library at the same time. Do not pass the same array for separate C buffers.

Use `double` for f64. Pass `float` arguments and `float[]` arrays to select f32. Names are lowerCamelCase. Scalar outputs are numbers; multiple outputs are records, with an `F` suffix for float records. Flat node arrays contain x, y pairs. Trailing-edge arguments are `int`: 0 is open, 1 is closed. Counts are Java `int`; the binding converts them to the platform C size type. The Fourier order uses the C unsigned 32-bit bits of the Java `int`.

## Functions

Angles are radians. Airfoil lengths are fractions of the chord. Wing coefficients and ratios have no units. The free-stream speed is 1. Work arrays and pressure arrays are caller-owned. The reference below applies to both float overloads.

### naca4Thickness

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Inputs:**
- `t`: full thickness as a fraction of the chord, no unit. Use 0.12 for a NACA 0012. It must be above 0 and at most 1.
- `x`: place along the chord, no unit. It runs from 0 at the front to 1 at the back. It must be from 0 to 1.
- `te`: `0 (open)` keeps a small thickness at the back edge. `1 (closed)` makes the back edge sharp.

**Result:** the half thickness, as a fraction of the chord.

**Errors:** `t` or `x` is not a finite number or is out of range.

**Method:** It uses the polynomial that defines the NACA thickness.

**Call:** `double AeroBasic.naca4Thickness(double t, double x, int te)`.

### naca4Camber

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Inputs:**
- `m`: largest camber as a fraction of the chord, no unit. It must be from 0 to 0.5. Use 0.02 for a NACA 2412.
- `p`: place of the largest camber as a fraction of the chord. It must be from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.

**Errors:** `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0.

**Method:** It uses two parabolas that join at the place of the largest camber.

**Call:** `Camber AeroBasic.naca4Camber(double m, double p, double x)`.

### naca4Surface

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

**Call:** `Surface AeroBasic.naca4Surface(double m, double p, double t, double x, int te)`.

### naca4ThicknessMax

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Inputs:**
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `te`: open or closed back edge.

**Result:** two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.

**Errors:** `t` is not a finite number or is out of range.

**Method:** It finds the place where the slope of the thickness is zero, with a bisection search.

**Call:** `ThicknessMax AeroBasic.naca4ThicknessMax(double t, int te)`.

### naca5Constants

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Inputs:**
- `design_cl`: the lift coefficient that the curve is made for, no unit, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.

**Result:** two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.

**Errors:** `design_cl` or `p` is not a finite number or is out of range, or a result is not finite.

**Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.

**Call:** `Naca5Constants AeroBasic.naca5Constants(double designCl, double p)`.

### naca5Camber

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Inputs:**
- `design_cl`: design lift coefficient, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit.

**Errors:** `design_cl`, `p` or `x` is not a finite number or is out of range, or a result is not finite.

**Method:** It uses the two cubic parts of the standard mean line.

**Call:** `Camber AeroBasic.naca5Camber(double designCl, double p, double x)`.

### naca5Surface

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

**Call:** `Surface AeroBasic.naca5Surface(double designCl, double p, double t, double x, int te)`.

### thinNaca4

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.

**Errors:** `m`, `p` or `alpha` is not a finite number or is out of range, or a result is not finite.

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

**Call:** `ThinAirfoil AeroBasic.thinNaca4(double m, double p, double alpha)`.

### thinNaca4Fourier

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `n`: the number of the term, a whole number from 1 to 100000.

**Result:** the coefficient, with no unit. It is 0 for a flat plate.

**Errors:** `m` or `p` is out of range, `n` is 0 or above 100000, or the result is not finite.

**Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.

**Call:** `double AeroBasic.thinNaca4Fourier(double m, double p, int n)`.

### joukowskiPoint

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Inputs:**
- `mux`: the sideways offset of the circle, from 0 to 0.5. It sets the thickness.
- `muy`: the up offset of the circle, from 0 to 0.5. It sets the camber.
- `theta`: the angle round the circle, in radians. It must be a finite number.

**Result:** two numbers, x and y. The back edge is at x = 2, so the chord is not 1.

**Errors:** `mux`, `muy` or `theta` is not a finite number or is out of range, or a result is not finite.

**Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

**Call:** `Point AeroBasic.joukowskiPoint(double mux, double muy, double theta)`.

### joukowskiLift

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Inputs:**
- `mux`: sideways offset of the circle, from 0 to 0.5.
- `muy`: up offset of the circle, from 0 to 0.5.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.

**Errors:** `mux`, `muy` or `alpha` is not a finite number or is out of range, the search for the front edge does not converge, or a result is not finite.

**Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.

**Call:** `JoukowskiLift AeroBasic.joukowskiLift(double mux, double muy, double alpha)`.

### joukowskiCp

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Inputs:**
- `mux`: sideways offset of the circle, from 0 to 0.5.
- `muy`: up offset of the circle, from 0 to 0.5.
- `alpha`: angle of attack in radians. It must be a finite number.
- `theta`: the angle round the circle, in radians. Do not use the back edge angle, where the formula has no value.

**Result:** the pressure coefficient, with no unit. The air speed is 1.

**Errors:** `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range, or the result is not finite (for example at the back edge).

**Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

**Call:** `double AeroBasic.joukowskiCp(double mux, double muy, double alpha, double theta)`.

### standardAtmosphere

**In plain words:** Gives the air temperature, pressure, density and speed of sound of the 1976 standard atmosphere at one altitude.

**Inputs:** `h`, the geopotential altitude in m, from -5000 to 84852.

**Result:** four values: temperature (K), pressure (Pa), density (kg/m^3) and speed of sound (m/s). Java names them `temperature`, `pressure`, `density` and `speedOfSound`. The `float` call gives the same fields in single precision.

**Errors:** `h` is not finite or is out of range (kind `INVALID_INPUT`).

**Call:** `Atmosphere AeroBasic.standardAtmosphere(double h)`. Example: at `h` 0 the pressure is 101325 Pa.

### geopotentialAltitude

**In plain words:** Turns a geometric altitude into a geopotential altitude. **Inputs:** `z` (m) and the earth radius `r0` (m). **Result:** metres. **Errors:** an input is not finite or `z` is out of range.

**Call:** `double AeroBasic.geopotentialAltitude(double z, double r0)`.

### geometricAltitude

**In plain words:** Turns a geopotential altitude into a geometric altitude; it is the inverse of `geopotentialAltitude`. **Inputs:** `h` (m) and `r0` (m). **Result:** metres. **Errors:** an input is not finite or out of range.

**Call:** `double AeroBasic.geometricAltitude(double h, double r0)`.

### pressureAltitude

**In plain words:** Gives the altitude where the standard atmosphere has a given pressure. **Inputs:** `p` in Pa, above 0. **Result:** geopotential altitude in m. **Errors:** `p` is not finite or is out of the range of the model.

**Call:** `double AeroBasic.pressureAltitude(double p)`.

### densityAltitude

**In plain words:** Gives the altitude where the standard atmosphere has a given density. **Inputs:** `rho` in kg/m^3, above 0. **Result:** geopotential altitude in m. **Errors:** `rho` is not finite or is out of the range of the model.

**Call:** `double AeroBasic.densityAltitude(double rho)`.

### prandtlGlauert

**In plain words:** Corrects a low-speed coefficient for compressibility. It holds for thin bodies below the critical Mach number, not near Mach 1. **Inputs:** `value` (no unit) and `mach`, from 0 up to but not including 1. **Result:** the corrected value, same unit as `value`. **Errors:** `value` is not finite or `mach` is out of range.

**Call:** `double AeroBasic.prandtlGlauert(double value, double mach)`. Example: a value of -0.6 at Mach 0.6 gives -0.75.

### naca4Nodes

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

**Call:** `void AeroBasic.naca4Nodes(double m, double p, double t, int te, double[] out)`.
The `out` array holds twice the node count. On success it contains x, y pairs.

### hessSmith

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Inputs:**
- `nodes`: the corner points as x and y pairs, in one length unit. You need at least 4 points. They run from the back edge along the bottom to the front edge and back along the top. No two next points may be the same.
- `alpha`: angle of attack in radians. It must be a finite number.
- `work`: a work buffer. With `n` panels (the number of points minus 1), it needs at least `(n + 1) * (n + 2)` numbers.
- `cp`: your list for the pressure coefficients. It must have exactly `n` entries.

**Result:** three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1.

**Errors:** there are fewer than 4 points, a coordinate or `alpha` is not finite, a panel has zero length, `work` or `cp` has a wrong size, the equations have no single answer, or a result is not finite.

**Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

**Call:** `Panel AeroBasic.hessSmith(double[] nodes, double alpha, double[] work, double[] cp)`.
The node array holds x, y pairs. For N panels, work needs `(N + 1) * (N + 2)` entries and cp needs N entries. The returned Panel record holds the three force and moment values.

### liftingLine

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

**Call:** `LiftingLine AeroBasic.liftingLine(double aspectRatio, double taper, double alphaRoot, double washout, double a0, int n, double[] work)`.
The work array needs `n * (n + 1)` entries.

### ellipticWing

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Inputs:**
- `aspect_ratio`: span squared divided by area, no unit, above 0.
- `a0`: lift slope of the wing section, per radian, above 0.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.

**Errors:** `aspect_ratio` or `a0` is not a finite number above 0, `alpha` is not finite, or a result is not finite.

**Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

**Call:** `WingLift AeroBasic.ellipticWing(double aspectRatio, double a0, double alpha)`.

### vlm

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

**Call:** `WingLift AeroBasic.vlm(double aspectRatio, double taper, double sweep, double alpha, int n, double[] work)`.
The work array needs `n * (n + 1)` entries.

### solveDense

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Inputs:**
- `a`: the equations as one list of numbers. Each of the `n` rows holds the `n` coefficients and then the right-hand side, so the list has `n * (n + 1)` finite numbers.
- `n`: the number of unknowns, 1 or more.

**Result:** the solution array; the augmented matrix is overwritten on success.

**Errors:** `n` is 0, the length of `a` is not `n * (n + 1)`, a number is not finite, the equations have no single answer, or a result is not finite.

**Method:** It uses Gaussian elimination with row swaps.

**Call:** `double[] AeroBasic.solveDense(double[] a, int n)`.

Not in this language: naca4_thickness_batch — not exported by the C header.

Not in this language: naca4_camber_batch — not exported by the C header.

Not in this language: elliptic_wing_batch — not exported by the C header.

Not in this language: batch_kernel — not exported by the C header.

### thwaitesTheta

**Call:** `double AeroBasic.thwaitesTheta(double[] x, double[] u, double nu)`.

**In plain words:** Writes the momentum thickness at the last station; x and u have `len` entries.

**Inputs and units:** x stations and theta are lengths; u is speed; nu is kinematic viscosity. x and u need equal lengths.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### thwaitesLambda

**Call:** `double AeroBasic.thwaitesLambda(double theta, double nu, double dudx)`.

**In plain words:** Writes the Thwaites pressure-gradient parameter.

**Inputs and units:** theta is momentum thickness, nu is kinematic viscosity, dudx is the speed gradient. The result has no unit.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### thwaitesLCb

**Call:** `double AeroBasic.thwaitesLCb(double lambda)`.

**In plain words:** Writes the Thwaites shear correlation l.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### thwaitesHCb

**Call:** `double AeroBasic.thwaitesHCb(double lambda)`.

**In plain words:** Writes the shape factor H of the Thwaites method.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### kpDeltaStarRatio

**Call:** `double AeroBasic.kpDeltaStarRatio(double lambda)`.

**In plain words:** Writes the displacement thickness ratio of the quartic profile.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### kpThetaRatio

**Call:** `double AeroBasic.kpThetaRatio(double lambda)`.

**In plain words:** Writes the momentum thickness ratio of the quartic profile.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### kpWallShearParameter

**Call:** `double AeroBasic.kpWallShearParameter(double lambda)`.

**In plain words:** Writes the wall shear parameter of the quartic profile.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### headH1Cb

**Call:** `double AeroBasic.headH1Cb(double h)`.

**In plain words:** Writes the Head entrainment shape parameter H1.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### headEntrainmentFCb

**Call:** `double AeroBasic.headEntrainmentFCb(double h1)`.

**In plain words:** Writes the Head entrainment function F.

**Inputs and units:** The arguments and result are dimensionless boundary-layer correlation values.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### ludwiegTillmannCf

**Call:** `double AeroBasic.ludwiegTillmannCf(double h, double reTheta)`.

**In plain words:** Writes the Ludwieg-Tillmann skin-friction coefficient.

**Inputs and units:** h is the dimensionless shape factor; reTheta is the dimensionless momentum-thickness Reynolds number.

**Result:** a scalar correlation value. **Errors:** invalid or nonfinite inputs raise AeroBasicException.

### vlmGeneral

**Call:** `AeroBasic.vlmGeneral(aspectRatio, taper, sweep, alpha, strips, rows, spacing, dihedral, camberSlope, momentRef, work)`.

Computes wing lift, induced drag and pitching moment. The example above prints `Lattice: 0.457438 0.009638 -0.113788`.
Aspect ratio must be positive, taper is in [0, 10], and sweep and incidence are radians with |sweep| at most 1.4.
Use an even strip count from 2 to 100 and 1 to 8 chordwise rows, with at most 200 panels.
`Spacing.EQUAL` gives equal strips; `Spacing.COSINE` narrows them near the tips.
Dihedral is radians with magnitude at most 1.2. Pass an empty slope array for a flat camber line, or one slope per panel in [-1, 1].
`momentRef` holds x and z in wing length units (span 2). Work needs N*(N+1) values, where N is strips*rows.
The `WingMoment` record contains dimensionless `cl`, `cdi` and `moment`.
Invalid counts, ranges or buffers raise `AeroBasicException`; nonfinite results and singular systems also raise it.
Use float arguments and arrays for `WingMomentF`.

### liftingLineGeneral

**Call:** `AeroBasic.liftingLineGeneral(aspectRatio, taper, alpha, a0, work)`.

Computes full-span wing lift, induced drag and rolling moment. The example above prints `Full span: 0.530973 0.011218 -0.000000`.
Aspect ratio and section slope `a0` (per radian) must be positive. Taper is in [0, 10].
`alpha` contains 1 to 500 finite station angles in radians, ordered from the negative-span tip to the positive-span tip.
For n stations, work needs n*(n+1) values. The `WingMoment` record holds dimensionless `cl`, `cdi` and rolling `moment`.
Invalid inputs or short work raise `AeroBasicException`; nonfinite results and singular systems also raise it.
Float arguments and arrays select `WingMomentF`.

### liftingLineNonlinear

**Call:** `AeroBasic.liftingLineNonlinear(aspectRatio, taper, alpha, section, damping, tolerance, maxSteps, work)`.

Computes wing lift from a caller section curve. The example above prints `Section curve: 0.530973 0.011218 -0.000000`.
Geometry and station angles have the same units and ranges as `liftingLineGeneral`.
The section function receives a zero-based station index and effective angle in radians, and returns dimensionless section lift.
Damping is in (0, 1], tolerance is positive, and maxSteps is a positive residual-evaluation count. Work needs 2*n values.
The result is a `WingMoment` with dimensionless lift, induced drag and rolling moment.
Invalid inputs, nonfinite curve results and failure to converge raise `AeroBasicException`.
A callback exception or Error is retained and rethrown after the C call returns.
Float arguments and a `SectionF` callback select `WingMomentF`.

### naca5ReflexConstants

**In plain words:** Gives the constants of a reflexed NACA 5-digit mean line.

**Inputs:** `designation`: 221, 231, 241 or 251 (the four that Report 537 prints).

**Result:** three numbers: `m`, `k1` and `k2/k1`. Call `AeroBasic.naca5ReflexConstants(221)` for the record `Naca5ReflexConstants`. With `(int designation, double[] out)` or `(int designation, float[] out)` the three numbers go into your array.

**Errors:** a designation that is not printed raises `AeroBasicException` (INVALID_INPUT, field `designation`).

**Example:** `AeroBasic.naca5ReflexConstants(221)` gives `m = 0.13` and `k1 = 51.99` (the reference file `tests/data/naca5_reflexed.tsv`; `ReplayTest` checks it).

### naca5ReflexCamber

**In plain words:** Height and slope of a reflexed NACA 5-digit mean line at one place along the chord.

**Inputs:** `designation` (221, 231, 241 or 251), `designCl` (above 0, at most 2), `x` (0 to 1, fraction of the chord).

**Result:** two numbers: height and slope. **Errors:** a value out of range raises `AeroBasicException`.

**Call:** `Camber AeroBasic.naca5ReflexCamber(int designation, double designCl, double x)`.

### naca5ReflexSurface

**In plain words:** Upper and lower surface points of a reflexed NACA 5-digit section at one place along the chord.

**Inputs:** `designation`, `designCl`, `t` (thickness, fraction of the chord), `x`, `te` (0 open, 1 closed trailing edge).

**Result:** four numbers: `xu`, `yu`, `xl`, `yl`. **Errors:** a value out of range raises `AeroBasicException`.

**Call:** `Surface AeroBasic.naca5ReflexSurface(int designation, double designCl, double t, double x, int te)`.

### naca6MeanLine

**In plain words:** Height and slope of a NACA 6-series mean line (type `a`) at one place along the chord.

**Inputs:** `a` (from 0 up to but not including 1), `designCl` (above 0, at most 2), `x` (above 0, at most 1; the slope at 0 is infinite).

**Result:** two numbers: height `yc` and slope. **Errors:** a value out of range raises `AeroBasicException`.

**Call:** `Camber AeroBasic.naca6MeanLine(double a, double designCl, double x)`.

### naca6MeanLineGH

**In plain words:** The two constants `g` and `h` of a NACA 6-series mean line.

**Inputs:** `a` (from 0 up to but not including 1).

**Result:** two numbers, `g` and `h`. **Errors:** `a` out of range raises `AeroBasicException`.

**Example:** `AeroBasic.naca6MeanLineGH(0.0)` gives `g = -0.25` and `h = -0.5` (reference file `tests/data/naca6.tsv`; `ReplayTest` checks it).

**Call:** `Naca6GH AeroBasic.naca6MeanLineGH(double a)`.

### naca6Thickness

**In plain words:** Half thickness and slope of a NACA 6-series section at one place along the chord.

**Inputs:** `family` (63, 64, 65 or 66), `t` (thickness, fraction of the chord), `x` (fraction of the chord).

**Result:** two numbers: half thickness `y` and `slope`. **Errors:** a family or value out of range raises `AeroBasicException`.

**Example:** `AeroBasic.naca6Thickness(64, 0.12, 0.5).y()` is checked against the reference file `tests/data/naca6_thickness.tsv` by `ReplayTest`.

**Call:** `Thickness6 AeroBasic.naca6Thickness(int family, double t, double x)`. A `float` form exists.

### naca6ThicknessMax

**In plain words:** The place of the largest thickness of a NACA 6-series family at t = 0.12.

**Inputs:** `family` (63, 64, 65 or 66).

**Result:** one number, x as a fraction of the chord. **Errors:** a wrong family raises `AeroBasicException`.

**Call:** `double AeroBasic.naca6ThicknessMax(int family)`. The `float` form is `naca6ThicknessMaxF32`.

### naca6LeadingEdgeRadius

**In plain words:** The leading edge radius of a NACA 6-series section.

**Inputs:** `family` (63, 64, 65 or 66), `t` (thickness, fraction of the chord).

**Result:** one number, as a fraction of the chord. **Errors:** a value out of range raises `AeroBasicException`.

**Call:** `double AeroBasic.naca6LeadingEdgeRadius(int family, double t)`. A `float` form exists.

### naca6Surface

**In plain words:** Upper and lower surface points of a NACA 6-series section at one place along the chord.

**Inputs:** `family` (63, 64, 65 or 66), `t`, `a` (mean line type a), `designCl`, `x`.

**Result:** four numbers: `xu`, `yu`, `xl`, `yl`. **Errors:** a value out of range raises `AeroBasicException`.

**Call:** `Surface AeroBasic.naca6Surface(int family, double t, double a, double designCl, double x)`. A `float` form exists.

Not offered: the 16-series, because Rust does not have it.

### errorKind

`AeroBasic.errorKind(int code)` returns the Kind enum for a packed diagnostic code.

### errorKindName

`AeroBasic.errorKindName(int code)` returns the C kind name as a String.

### version

`AeroBasic.version()` returns the native library version as a String.

### Airspeed, temperature, unit and viscosity functions

These 34 functions take plain numbers in SI units (m/s, Pa, K, kg/m^3, m) and return one number. Each has a `double` form and a `float` form. They have no form with an uncertainty in the C library, so Java has none. An input that is not finite or is out of range throws `AeroBasicException` with kind `INVALID_INPUT`. The calls are checked against the reference values of `airspeed.tsv` by `AirspeedTest`. The `_at_altitude` forms take a geopotential altitude in m and read the standard atmosphere.

#### casFromMach

**In plain words:** Calls the C function `cas_from_mach`. **Inputs:** `mach`, `staticPressure`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.casFromMach(double mach, double staticPressure)`; the `float` form has the same name.

#### casFromMachAtAltitude

**In plain words:** Calls the C function `cas_from_mach_at_altitude`. **Inputs:** `mach`, `altitude`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.casFromMachAtAltitude(double mach, double altitude)`; the `float` form has the same name.

#### casFromTas

**In plain words:** Calls the C function `cas_from_tas`. **Inputs:** `tas`, `staticPressure`, `temperature`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.casFromTas(double tas, double staticPressure, double temperature)`; the `float` form has the same name.

#### casFromTasAtAltitude

**In plain words:** Calls the C function `cas_from_tas_at_altitude`. **Inputs:** `tas`, `altitude`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.casFromTasAtAltitude(double tas, double altitude)`; the `float` form has the same name.

#### compressibilityRatio

**In plain words:** Calls the C function `compressibility_ratio`. **Inputs:** `mach`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.compressibilityRatio(double mach)`; the `float` form has the same name.

#### dynamicPressure

**In plain words:** Calls the C function `dynamic_pressure`. **Inputs:** `mach`, `staticPressure`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.dynamicPressure(double mach, double staticPressure)`; the `float` form has the same name.

#### dynamicPressureAtAltitude

**In plain words:** Calls the C function `dynamic_pressure_at_altitude`. **Inputs:** `mach`, `altitude`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.dynamicPressureAtAltitude(double mach, double altitude)`; the `float` form has the same name.

#### dynamicPressureFromTas

**In plain words:** Calls the C function `dynamic_pressure_from_tas`. **Inputs:** `tas`, `density`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.dynamicPressureFromTas(double tas, double density)`; the `float` form has the same name.

#### dynamicPressureGamma

**In plain words:** Calls the C function `dynamic_pressure_gamma`. **Inputs:** `mach`, `staticPressure`, `gamma`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.dynamicPressureGamma(double mach, double staticPressure, double gamma)`; the `float` form has the same name.

#### easFromCas

**In plain words:** Calls the C function `eas_from_cas`. **Inputs:** `cas`, `staticPressure`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.easFromCas(double cas, double staticPressure)`; the `float` form has the same name.

#### easFromCasAtAltitude

**In plain words:** Calls the C function `eas_from_cas_at_altitude`. **Inputs:** `cas`, `altitude`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.easFromCasAtAltitude(double cas, double altitude)`; the `float` form has the same name.

#### easFromMach

**In plain words:** Calls the C function `eas_from_mach`. **Inputs:** `mach`, `staticPressure`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.easFromMach(double mach, double staticPressure)`; the `float` form has the same name.

#### easFromTas

**In plain words:** Calls the C function `eas_from_tas`. **Inputs:** `tas`, `density`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.easFromTas(double tas, double density)`; the `float` form has the same name.

#### feetToM

**In plain words:** Calls the C function `feet_to_m`. **Inputs:** `feet`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.feetToM(double feet)`; the `float` form has the same name.

#### impactPressure

**In plain words:** Calls the C function `impact_pressure`. **Inputs:** `mach`, `staticPressure`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.impactPressure(double mach, double staticPressure)`; the `float` form has the same name.

#### impactPressureAtAltitude

**In plain words:** Calls the C function `impact_pressure_at_altitude`. **Inputs:** `mach`, `altitude`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.impactPressureAtAltitude(double mach, double altitude)`; the `float` form has the same name.

#### impactPressureGamma

**In plain words:** Calls the C function `impact_pressure_gamma`. **Inputs:** `mach`, `staticPressure`, `gamma`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.impactPressureGamma(double mach, double staticPressure, double gamma)`; the `float` form has the same name.

#### kinematicViscosity

**In plain words:** Calls the C function `kinematic_viscosity`. **Inputs:** `mu`, `density`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.kinematicViscosity(double mu, double density)`; the `float` form has the same name.

#### knotsToMs

**In plain words:** Calls the C function `knots_to_ms`. **Inputs:** `knots`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.knotsToMs(double knots)`; the `float` form has the same name.

#### machFromCas

**In plain words:** Calls the C function `mach_from_cas`. **Inputs:** `cas`, `staticPressure`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.machFromCas(double cas, double staticPressure)`; the `float` form has the same name.

#### machFromCasAtAltitude

**In plain words:** Calls the C function `mach_from_cas_at_altitude`. **Inputs:** `cas`, `altitude`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.machFromCasAtAltitude(double cas, double altitude)`; the `float` form has the same name.

#### machFromImpactPressure

**In plain words:** Calls the C function `mach_from_impact_pressure`. **Inputs:** `qc`, `staticPressure`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.machFromImpactPressure(double qc, double staticPressure)`; the `float` form has the same name.

#### machFromImpactPressureGamma

**In plain words:** Calls the C function `mach_from_impact_pressure_gamma`. **Inputs:** `qc`, `staticPressure`, `gamma`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.machFromImpactPressureGamma(double qc, double staticPressure, double gamma)`; the `float` form has the same name.

#### machFromTas

**In plain words:** Calls the C function `mach_from_tas`. **Inputs:** `tas`, `temperature`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.machFromTas(double tas, double temperature)`; the `float` form has the same name.

#### reynoldsNumber

**In plain words:** Calls the C function `reynolds_number`. **Inputs:** `density`, `speed`, `length`, `mu`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.reynoldsNumber(double density, double speed, double length, double mu)`; the `float` form has the same name.

#### reynoldsPerLength

**In plain words:** Calls the C function `reynolds_per_length`. **Inputs:** `mach`, `staticPressure`, `temperature`, `mu`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.reynoldsPerLength(double mach, double staticPressure, double temperature, double mu)`; the `float` form has the same name.

#### staticTemperature

**In plain words:** Calls the C function `static_temperature`. **Inputs:** `totalTemperature`, `mach`, `recoveryFactor`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.staticTemperature(double totalTemperature, double mach, double recoveryFactor)`; the `float` form has the same name.

#### sutherlandViscosity

**In plain words:** Calls the C function `sutherland_viscosity`. **Inputs:** `t`, `muRef`, `tRef`, `s`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.sutherlandViscosity(double t, double muRef, double tRef, double s)`; the `float` form has the same name.

#### tasFromCas

**In plain words:** Calls the C function `tas_from_cas`. **Inputs:** `cas`, `staticPressure`, `temperature`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.tasFromCas(double cas, double staticPressure, double temperature)`; the `float` form has the same name.

#### tasFromCasAtAltitude

**In plain words:** Calls the C function `tas_from_cas_at_altitude`. **Inputs:** `cas`, `altitude`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.tasFromCasAtAltitude(double cas, double altitude)`; the `float` form has the same name.

#### tasFromEas

**In plain words:** Calls the C function `tas_from_eas`. **Inputs:** `eas`, `density`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.tasFromEas(double eas, double density)`; the `float` form has the same name.

#### tasFromMach

**In plain words:** Calls the C function `tas_from_mach`. **Inputs:** `mach`, `temperature`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.tasFromMach(double mach, double temperature)`; the `float` form has the same name.

#### tasFromMachAtAltitude

**In plain words:** Calls the C function `tas_from_mach_at_altitude`. **Inputs:** `mach`, `altitude`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.tasFromMachAtAltitude(double mach, double altitude)`; the `float` form has the same name.

#### totalTemperature

**In plain words:** Calls the C function `total_temperature`. **Inputs:** `staticTemperature`, `mach`, `recoveryFactor`. **Result:** one number in SI units. **Errors:** an input is not finite or is out of range.

**Call:** `double AeroBasic.totalTemperature(double staticTemperature, double mach, double recoveryFactor)`; the `float` form has the same name.

## C coverage and exceptions

Every function in `ricemath_aerobasic.h`, including every `_f32` form, has a Java method. There are no excluded C functions. The nonlinear lifting-line function accepts a section callback. C outputs are caller buffers. The `cb` suffix on boundary-layer names identifies a correlation, not a callback. Multi-value out buffers are returned as records.

## Release notes

The first Java binding includes both precisions, structured errors and the native library loader. It requires Java 22 or later. Native jar packaging is a separate distribution option; source compilation works with the C library shown above.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
