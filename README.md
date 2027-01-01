# ricemath-aero-basic

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model glider, a drone wing or a wind turbine blade needs to know the outline of the wing and how much lift it gives. This library gives you the outline and the lift from a few numbers. For example, you give the thickness and the curve of a standard wing shape, and the library gives you the points of its top and bottom surface. Then you give the angle of the wing to the air, and the library tells you the lift. All the functions run without a network and without extra packages.

A pure Go port of every function is in `go/` (package `aerobasic`, standard library only, `float32` and `float64`); see [docs/go.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/go.md).

A native Ada 2022 port is in `ada/` (Alire crate `ricemath_aero_basic`); see [docs/ada.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md).

- `no_std`: disable the default `std` feature.
- No allocation: the caller supplies the output and work buffers.
- No unsafe code in the default build (`#![forbid(unsafe_code)]`). The optional feature `simd` uses unsafe code for the processor instructions, in `src/simd/` only.
- Each function accepts `f32` or `f64`. The plain `name` form takes `f64`; `name_f32` takes `f32` and rounds once; `name_u` takes measured numbers; and `name_ratio` takes integers and exact ratios. Ratio results stay exact when the function is made only of addition, subtraction, multiplication, division, or whole powers. For example, `knots_to_ms(3600.0)` gives about `1852.0`, `knots_to_ms_f32(3600.0_f32)` gives about `1852.0_f32`, `knots_to_ms_ratio(3600_i32)` gives the exact fraction `1852/1`, and `knots_to_ms_u` accepts a measured input. A 64-bit integer that `f64` cannot represent exactly is an error. The complete list is in `docs/number-forms.tsv`.
- The same bits on every platform: transcendental functions use `libm`; `ricemath-core` provides measured number types and uncertainty propagation.
- Perl: see [docs/perl.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md).
- [Excel XLL](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel-xll.md)
- [Excel add-in](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md)
- MATLAB/Octave: see [docs/matlab.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md).

## Install

Install the Rust crate with `cargo add ricemath-aero-basic@0.1.2`. If the registry does not have this version, build it from the source: use a copy of this repository with `cargo add ricemath-aero-basic --path <path of the copy>`. Or add `ricemath-aero-basic = "0.1"` to `[dependencies]` in `Cargo.toml`.

Install the Perl module with `cpanm Math::RiceMath::AeroBasic`. If the registry does not have this version, build it from the source: see [docs/perl.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md).

Or add this line to the `[dependencies]` section of your `Cargo.toml`:

```toml
ricemath-aero-basic = "0.1"
```

For `no_std`, disable the default `std` feature:

```toml
ricemath-aero-basic = { version = "0.1", default-features = false }
```

Rust 1.85 or later is required. The crate supports `no_std` targets.
Checks include the host platform, WebAssembly and `thumbv7em-none-eabihf`.
Use this import in your program:

```text
use ricemath_aero_basic::{Error, Float, TrailingEdge};
```

## Quick start

This complete program finds two NACA 2412 surface points.
Lengths are fractions of the chord.

```rust
use ricemath_aero_basic::{Error, TrailingEdge, naca4_surface};

fn main() -> Result<(), Error> {
    // NACA 2412 at 30 percent of the chord.
    let [xu, yu, xl, yl] =
        naca4_surface(0.02_f64, 0.4, 0.12, 0.3, TrailingEdge::Open)?;
    assert!(xu < xl && yu > yl);
    println!("{:.6?}", [xu, yu, xl, yl]);
    Ok(())
}
```

```text
[0.298500, 0.078749, 0.301500, -0.041249]
```

This program shows an input error. Correct the thickness ratio before you call it again.

```rust
use ricemath_aero_basic::{Error, TrailingEdge, naca4_thickness};

fn main() -> Result<(), Error> {
    // A thickness ratio must be positive.
    match naca4_thickness(-0.12_f64, 0.3, TrailingEdge::Open) {
        Err(error) => println!("{error}"),
        Ok(value) => println!("{value}"),
    }
    Ok(())
}
```

```text
invalid input t: must be finite and greater than 0
```

## Functions

All 18 functions below are available at the crate root.
Each function returns `Result<_, Error>`. `T` means either `f32` or `f64`.
The unit `1` means no unit. `rad` means radians.
The free-stream speed is 1. Wing geometry uses span units.
The Joukowski map uses its own length scale: `z = zeta + 1/zeta`.
Its chord is not 1.

- [`naca4_thickness`](#naca4_thickness)
- [`naca4_camber`](#naca4_camber)
- [`naca4_surface`](#naca4_surface)
- [`naca4_thickness_max`](#naca4_thickness_max)
- [`solve_dense`](#solve_dense)
- [`thin_naca4`](#thin_naca4)
- [`thin_naca4_fourier`](#thin_naca4_fourier)
- [`naca5_constants`](#naca5_constants)
- [`naca5_camber`](#naca5_camber)
- [`naca5_surface`](#naca5_surface)
- [`joukowski_point`](#joukowski_point)
- [`joukowski_lift`](#joukowski_lift)
- [`joukowski_cp`](#joukowski_cp)
- [`hess_smith`](#hess_smith)
- [`naca4_nodes`](#naca4_nodes)
- [`lifting_line`](#lifting_line)
- [`elliptic_wing`](#elliptic_wing)
- [`vlm`](#vlm)

- **Airfoil:** the shape of a wing, cut across and seen from the side.
- **Chord:** the straight line from the front edge of an airfoil to the back edge. All lengths in the airfoil functions are fractions of the chord, so the chord is 1.
- **Leading edge and trailing edge:** the front edge and the back edge of an airfoil.
- **Camber:** how much the airfoil curves. A flat plate has no camber.
- **Mean line:** the curved line half way between the top surface and the bottom surface.
- **Half thickness:** the distance from the mean line to the top surface at one point.
- **NACA airfoil:** a standard airfoil family from the old US research group NACA. The 4-digit and 5-digit families have simple rules for their shape.
- **Angle of attack:** the angle between the chord and the direction of the air. This library takes it in radians.
- **Radian:** a unit of angle. A half turn is about 3.14159 radians. To change degrees to radians, multiply by 0.0174533.
- **Lift coefficient (CL):** lift as a number with no unit. It does not depend on the size of the wing or the speed of the air.
- **Induced drag (CDi):** the drag that comes from making lift on a wing of finite span. It is also given as a number with no unit.
- **Moment coefficient:** a number with no unit that tells how much the lift tries to turn the airfoil.
- **Pressure coefficient (cp):** a number with no unit that tells how much the air pressure on the surface is above or below the pressure of the free air.
- **Aspect ratio:** the span of a wing squared, divided by its area. A long thin wing has a high aspect ratio.
- **Taper:** the tip chord divided by the root chord of a wing.
- **Sweep:** the angle at which the wing leans back, in radians.
- **Washout:** a twist that gives the wing tip a lower angle than the wing root.
- **Span efficiency:** a number up to 1 that tells how close a wing is to the best possible induced drag. A value of 1 is the best.
- **Panel method:** a way to find the flow around an airfoil. It cuts the outline into short straight panels.
- **Work buffer:** a block of numbers that you give to a function so that it has room to do its work. The library never asks the system for memory.

### What you can calculate

The [guide index](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/index.md) maps common questions to functions and task pages.

The [worked examples](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/examples.md) show three daily tasks in Rust and Python, with printed results.

- [Compute NACA 4-digit and 5-digit airfoil coordinates](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/naca-airfoil-coordinates.md): thickness, camber, surface points and cosine-spaced nodes.
- [Compute lift and moment with thin-airfoil theory](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/thin-airfoil-lift-and-moment.md): zero-lift angle, lift, pitching moment and Fourier coefficients.
- [Compute Joukowski airfoil lift and pressure](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/joukowski-airfoil-lift-and-pressure.md): mapped surface points and exact potential flow.
- [Compute airfoil pressure with Hess-Smith panels](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/hess-smith-airfoil-pressure.md): circulation lift, pressure lift and moment from caller-supplied nodes.
- [Compute wing lift and induced drag](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/wing-lift-and-induced-drag.md): Prandtl lifting-line theory, elliptic wings and swept-wing vortex lattices.
- [Solve a dense linear system](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/solve-dense-linear-system.md): Gaussian elimination with partial pivoting in a caller buffer.

### `naca4_thickness`

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Call:**

```text
pub fn naca4_thickness<T: Float>(
    t: T,
    x: T,
    te: TrailingEdge,
) -> Result<T, Error>
```

**Inputs:**

- `t`: type `T`; unit 1; limits (0, 1]. Full thickness divided by chord.
- `x`: type `T`; unit chord; limits [0, 1]. Position along the mean line.
- `te`: type `TrailingEdge`; unit —; limits Open or Closed. Back-edge shape.

`Error` is an enum that describes a failed call. It is non-exhaustive: a `match` needs a fallback arm.
`InvalidInput` has `name` and `reason` fields of type `&'static str`.
They name the argument and explain the problem.
`NotFinite` and `Singular` have no fields.
`NotConverged` has a `steps: u32` field that gives the search step count.
These fields have no physical unit. See [Errors](#errors) for all variants.

`TrailingEdge` is an enum with two choices. `Open` keeps the original back-edge thickness.
`Closed` uses the closed-edge polynomial. It has no fields.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `T` on success. The half thickness, as a fraction of the chord.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.

**Example:**

```rust
use ricemath_aero_basic::{Error, naca4_thickness, TrailingEdge};

fn main() -> Result<(), Error> {
    let result = naca4_thickness(0.12_f64, 0.3, TrailingEdge::Open)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
0.060017
```

**Method:** It uses the polynomial that defines the NACA thickness.

### `naca4_camber`

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:**

```text
pub fn naca4_camber<T: Float>(m: T, p: T, x: T) -> Result<[T; 2], Error>
```

**Inputs:**

- `m`: type `T`; unit 1; limits [0, 0.5]. Maximum camber divided by chord.
- `p`: type `T`; unit chord; limits [0, 1); positive if m > 0. Position of maximum camber.
- `x`: type `T`; unit chord; limits [0, 1]. Position along the mean line.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `[T; 2]` on success. `[yc, slope]`: mean-line height in chord units and slope with unit 1. The slope has no unit and is not an angle.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.

**Example:**

```rust
use ricemath_aero_basic::{Error, naca4_camber};

fn main() -> Result<(), Error> {
    let result = naca4_camber(0.02_f64, 0.4, 0.3)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.018750, 0.025000]
```

**Method:** It uses two parabolas that join at the place of the largest camber.

### `naca4_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Call:**

```text
pub fn naca4_surface<T: Float>(
    m: T,
    p: T,
    t: T,
    x: T,
    te: TrailingEdge,
) -> Result<[T; 4], Error>
```

**Inputs:**

- `m`: type `T`; unit 1; limits [0, 0.5]. Maximum camber divided by chord.
- `p`: type `T`; unit chord; limits [0, 1); positive if m > 0. Position of maximum camber.
- `t`: type `T`; unit 1; limits (0, 1]. Full thickness divided by chord.
- `x`: type `T`; unit chord; limits [0, 1]. Position along the mean line.
- `te`: type `TrailingEdge`; unit —; limits Open or Closed. Back-edge shape.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `[T; 4]` on success. `[xu, yu, xl, yl]`: top x, top y, bottom x and bottom y. All four values use chord units.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.

**Example:**

```rust
use ricemath_aero_basic::{Error, naca4_surface, TrailingEdge};

fn main() -> Result<(), Error> {
    let result =
        naca4_surface(0.02_f64, 0.4, 0.12, 0.3, TrailingEdge::Open)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.298500, 0.078749, 0.301500, -0.041249]
```

**Method:** It adds the half thickness to the mean line along the normal of the mean line.

### `naca4_thickness_max`

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Call:**

```text
pub fn naca4_thickness_max<T: Float>(
    t: T,
    te: TrailingEdge,
) -> Result<[T; 2], Error>
```

**Inputs:**

- `t`: type `T`; unit 1; limits (0, 1]. Full thickness divided by chord.
- `te`: type `TrailingEdge`; unit —; limits Open or Closed. Back-edge shape.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `[T; 2]` on success. `[x, yt]`: position of the largest thickness and half thickness there. Both use chord units. The position is about 0.3 of the chord.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotConverged { steps }`: a root search did not finish. Recheck the input geometry. The fixed bracket guarantees convergence for valid inputs.

**Example:**

```rust
use ricemath_aero_basic::{Error, naca4_thickness_max, TrailingEdge};

fn main() -> Result<(), Error> {
    let result = naca4_thickness_max(0.12_f64, TrailingEdge::Open)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.299828, 0.060017]
```

**Method:** It finds the place where the slope of the thickness is zero, with a bisection search.

### `vlm_general`

**Availability:** Rust only.

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**Inputs:**

- `aspect_ratio`: type `T`; unit 1; limits > 0. Span squared divided by area.
- `taper`: type `T`; unit 1; limits [0, 10]. Tip chord divided by root chord.
- `sweep`: type `T`; unit rad; limits [-1.4, 1.4]. Leading-edge sweep.
- `alpha`: type `T`; unit rad; limits finite. Angle of attack.
- `strips`: type `usize`; unit count; limits even, 2..=100. Spanwise strips.
- `rows`: type `usize`; unit count; limits 1..=8 and strips * rows <= 200. Chordwise rows.
- `options`: type `&VlmOptions<T>`; unit mixed; limits below. Wing and moment options.
- `work`: type `&mut [T]`; unit internal; limits at least N * (N + 1), N = strips * rows. Workspace.

Options: `spacing` is `Equal` or `Cosine`; `dihedral` is finite and in [-1.2, 1.2] radians;
`camber_slope` is empty or has N finite slopes in [-1, 1]; `moment_ref` is a finite point
`[x, z]` in wing length units (span 2). All scalar geometry inputs are finite.

**Result:** three numbers with no unit: lift coefficient, induced drag coefficient and pitching moment coefficient (nose up is positive, reference chord is area divided by span).

**Errors:** an input is out of range (the error names it), the equations have no single answer, or a result is not finite.

**Method:** One horseshoe vortex on each panel; the Biot-Savart law gives the influence; the flow must not pass through the surface at each control point. The derivation is in the module doc.

**Call:** `vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, &options, &mut work)`.

**Example:**

```rust
use ricemath_aero_basic::Error;
use ricemath_aero_basic::vlm_general::{VlmOptions, vlm_general};

fn main() -> Result<(), Error> {
    let mut work = [0.0_f64; 8 * 9];
    let result = vlm_general(
        6.0, 0.5, 0.3, 0.05, 8, 1,
        &VlmOptions::plain(), &mut work,
    )?;
    println!("positive lift: {}", result[0] > 0.0);
    Ok(())
}
```

```text
positive lift: true
```

For cosine spacing, set `spacing: Spacing::Cosine` in `VlmOptions`; add chordwise rows with
`rows`, caller camber slopes with `camber_slope`, and a dihedral angle with `dihedral`.

### `solve_dense`

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Call:**

```text
pub fn solve_dense<T: Float>(a: &mut [T], n: usize) -> Result<(), Error>
```

**Inputs:**

- `a`: type `&mut [T]`; unit caller units; limits exactly n * (n + 1) finite entries. Row-major augmented matrix: n coefficients then right-hand side per row.
- `n`: type `usize`; unit count; limits >= 1. Number of unknowns.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `()` on success. No value is returned. The last number of each row holds the answer for that row. The function overwrites the other numbers, so keep a copy if you need them. Matrix entries and solutions use caller-defined units.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.
- `Singular`: the equations have a zero pivot and no unique computed solution. Change the equations or geometry.

**Example:**

```rust
use ricemath_aero_basic::{Error, solve_dense};

fn main() -> Result<(), Error> {
    let mut a = [2.0_f64, 1.0, 3.0, 1.0, 3.0, 5.0];
    solve_dense(&mut a, 2)?;
    let result = [a[2], a[5]];
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.800000, 1.400000]
```

**Method:** It uses Gaussian elimination with row swaps.

### `thin_naca4`

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:**

```text
pub fn thin_naca4<T: Float>(
    m: T,
    p: T,
    alpha: T,
) -> Result<[T; 4], Error>
```

**Inputs:**

- `m`: type `T`; unit 1; limits [0, 0.5]. Maximum camber divided by chord.
- `p`: type `T`; unit chord; limits [0, 1); positive if m > 0. Position of maximum camber.
- `alpha`: type `T`; unit rad; limits finite. Angle of attack.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `[T; 4]` on success. `[alpha_l0, cl, cm_le, cm_c4]`: zero-lift angle in rad, lift coefficient, moment about the leading edge and moment about quarter chord. All coefficients have unit 1.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.

**Example:**

```rust
use ricemath_aero_basic::{Error, thin_naca4};

fn main() -> Result<(), Error> {
    let result = thin_naca4(0.02_f64, 0.4, 0.0698)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[-0.036255, 0.666361, -0.219710, -0.053120]
```

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

### `thin_naca4_fourier`

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Call:**

```text
pub fn thin_naca4_fourier<T: Float>(
    m: T,
    p: T,
    n: u32,
) -> Result<T, Error>
```

**Inputs:**

- `m`: type `T`; unit 1; limits [0, 0.5]. Maximum camber divided by chord.
- `p`: type `T`; unit chord; limits [0, 1); positive if m > 0. Position of maximum camber.
- `n`: type `u32`; unit count; limits 1..=100000. Fourier term number; starts at 1.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `T` on success. The coefficient, with no unit. It is 0 for a flat plate.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.

**Example:**

```rust
use ricemath_aero_basic::{Error, thin_naca4_fourier};

fn main() -> Result<(), Error> {
    let result = thin_naca4_fourier(0.02_f64, 0.4, 2)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
0.013861
```

**Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.

### `naca5_constants`

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Call:**

```text
pub fn naca5_constants<T: Float>(
    design_cl: T,
    p: T,
) -> Result<[T; 2], Error>
```

**Inputs:**

- `design_cl`: type `T`; unit 1; limits (0, 2]. Design lift coefficient.
- `p`: type `T`; unit chord; limits [0.05, 0.4]. Position of maximum camber.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `[T; 2]` on success. Two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height. `k1` sets the mean-line scale. Both values have unit 1.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.
- `NotConverged { steps }`: a root search did not finish. Recheck the input geometry. The fixed bracket guarantees convergence for valid inputs.

**Example:**

```rust
use ricemath_aero_basic::{Error, naca5_constants};

fn main() -> Result<(), Error> {
    let result = naca5_constants(0.3_f64, 0.15)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.202682, 15.919652]
```

**Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.

### `naca5_camber`

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:**

```text
pub fn naca5_camber<T: Float>(
    design_cl: T,
    p: T,
    x: T,
) -> Result<[T; 2], Error>
```

**Inputs:**

- `design_cl`: type `T`; unit 1; limits (0, 2]. Design lift coefficient.
- `p`: type `T`; unit chord; limits [0.05, 0.4]. Position of maximum camber.
- `x`: type `T`; unit chord; limits [0, 1]. Position along the mean line.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `[T; 2]` on success. `[yc, slope]`: mean-line height in chord units and slope with unit 1. The slope has no unit.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.
- `NotConverged { steps }`: a root search did not finish. Recheck the input geometry. The fixed bracket guarantees convergence for valid inputs.

**Example:**

```rust
use ricemath_aero_basic::{Error, naca5_camber};

fn main() -> Result<(), Error> {
    let result = naca5_camber(0.3_f64, 0.15, 0.3)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.015464, -0.022092]
```

**Method:** It uses the two cubic parts of the standard mean line.

### `naca5_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:**

```text
pub fn naca5_surface<T: Float>(
    design_cl: T,
    p: T,
    t: T,
    x: T,
    te: TrailingEdge,
) -> Result<[T; 4], Error>
```

**Inputs:**

- `design_cl`: type `T`; unit 1; limits (0, 2]. Design lift coefficient.
- `p`: type `T`; unit chord; limits [0.05, 0.4]. Position of maximum camber.
- `t`: type `T`; unit 1; limits (0, 1]. Full thickness divided by chord.
- `x`: type `T`; unit chord; limits [0, 1]. Position along the mean line.
- `te`: type `TrailingEdge`; unit —; limits Open or Closed. Back-edge shape.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `[T; 4]` on success. `[xu, yu, xl, yl]`: top x, top y, bottom x and bottom y. All four values use chord units.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.
- `NotConverged { steps }`: a root search did not finish. Recheck the input geometry. The fixed bracket guarantees convergence for valid inputs.

**Example:**

```rust
use ricemath_aero_basic::{Error, naca5_surface, TrailingEdge};

fn main() -> Result<(), Error> {
    let result =
        naca5_surface(0.3_f64, 0.15, 0.12, 0.3, TrailingEdge::Open)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.301326, 0.075467, 0.298674, -0.044538]
```

**Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.

### `joukowski_point`

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Call:**

```text
pub fn joukowski_point<T: Float>(
    mux: T,
    muy: T,
    theta: T,
) -> Result<[T; 2], Error>
```

**Inputs:**

- `mux`: type `T`; unit map length; limits [0, 0.5]. Sideways offset of the circle.
- `muy`: type `T`; unit map length; limits [0, 0.5]. Upward offset of the circle.
- `theta`: type `T`; unit rad; limits finite. Angle around the circle.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `[T; 2]` on success. `[x, y]`: surface coordinates in map-length units. The back edge is at x = 2, so the chord is not 1.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.

**Example:**

```rust
use ricemath_aero_basic::{Error, joukowski_point};

fn main() -> Result<(), Error> {
    let result = joukowski_point(0.1_f64, 0.05, 1.0)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.907860, 0.161858]
```

**Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

### `joukowski_lift`

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Call:**

```text
pub fn joukowski_lift<T: Float>(
    mux: T,
    muy: T,
    alpha: T,
) -> Result<[T; 3], Error>
```

**Inputs:**

- `mux`: type `T`; unit map length; limits [0, 0.5]. Sideways offset of the circle.
- `muy`: type `T`; unit map length; limits [0, 0.5]. Upward offset of the circle.
- `alpha`: type `T`; unit rad; limits finite. Angle of attack.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `[T; 3]` on success. Three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1. The order is `[cl, chord, gamma]`. Circulation is positive clockwise. Its unit is map length times unit speed.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.
- `NotConverged { steps }`: a root search did not finish. Recheck the input geometry. Try less extreme offsets.

**Example:**

```rust
use ricemath_aero_basic::{Error, joukowski_lift};

fn main() -> Result<(), Error> {
    let result = joukowski_lift(0.1_f64, 0.05, 0.0698)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.788839, 4.033401, 1.590851]
```

**Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.

### `joukowski_cp`

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Call:**

```text
pub fn joukowski_cp<T: Float>(
    mux: T,
    muy: T,
    alpha: T,
    theta: T,
) -> Result<T, Error>
```

**Inputs:**

- `mux`: type `T`; unit map length; limits [0, 0.5]. Sideways offset of the circle.
- `muy`: type `T`; unit map length; limits [0, 0.5]. Upward offset of the circle.
- `alpha`: type `T`; unit rad; limits finite. Angle of attack.
- `theta`: type `T`; unit rad; limits finite. Angle around the circle.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `T` on success. The pressure coefficient, with no unit. The air speed is 1.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.

Do not use the trailing-edge angle `theta = -atan2(muy, 1 + mux)`.
The formula has no limiting value there. A nonfinite evaluation returns `NotFinite`.

**Example:**

```rust
use ricemath_aero_basic::{Error, joukowski_cp};

fn main() -> Result<(), Error> {
    let result = joukowski_cp(0.1_f64, 0.05, 0.0698, 1.0)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
-0.253082
```

**Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

### `hess_smith`

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Call:**

```text
pub fn hess_smith<T: Float>(
    nodes: &[[T; 2]],
    alpha: T,
    work: &mut [T],
    cp: &mut [T],
) -> Result<[T; 3], Error>
```

**Inputs:**

- `nodes`: type `&[[T; 2]]`; unit chord; limits n + 1 clockwise points; n >= 3; nonzero panel lengths. Input [x, y] points from lower back edge to front edge to upper back edge.
- `alpha`: type `T`; unit rad; limits finite. Angle of attack.
- `work`: type `&mut [T]`; unit internal; limits at least (n + 1) * (n + 2) entries. Caller work storage; overwritten.
- `cp`: type `&mut [T]`; unit 1; limits exactly n entries. Output pressure coefficient for each panel.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.
The initial contents of output and work buffers do not matter.

**Result:** `[T; 3]` on success. `[cl_circulation, cl_pressure, cm_origin]`: lift from circulation, lift from pressure and moment about the origin. All three coefficients have unit 1. The function also fills `cp` with the pressure on each panel. The air speed is 1. The moment is positive nose-up. The chord is the x extent of the nodes.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.
- `Singular`: the equations have a zero pivot and no unique computed solution. Change the equations or geometry.

**Example:**

```rust
use ricemath_aero_basic::{Error, hess_smith, TrailingEdge, naca4_nodes};

fn main() -> Result<(), Error> {
    let mut nodes = [[0.0_f64; 2]; 25];
    naca4_nodes(0.02, 0.4, 0.12, TrailingEdge::Closed, &mut nodes)?;
    let mut work = [0.0; 25 * 26];
    let mut cp = [0.0; 24];
    let result = hess_smith(&nodes, 0.0698, &mut work, &mut cp)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.742820, 0.706972, -0.227244]
```

**Method:** The Hess-Smith method solves linear equations with constant panel sources and one shared vortex strength.

### `naca4_nodes`

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Call:**

```text
pub fn naca4_nodes<T: Float>(
    m: T,
    p: T,
    t: T,
    te: TrailingEdge,
    out: &mut [[T; 2]],
) -> Result<(), Error>
```

**Inputs:**

- `m`: type `T`; unit 1; limits [0, 0.5]. Maximum camber divided by chord.
- `p`: type `T`; unit chord; limits [0, 1); positive if m > 0. Position of maximum camber.
- `t`: type `T`; unit 1; limits (0, 1]. Full thickness divided by chord.
- `te`: type `TrailingEdge`; unit —; limits Open or Closed. Back-edge shape.
- `out`: type `&mut [[T; 2]]`; unit chord; limits n + 1 points; n even in 4..=100000. Output surface points.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.
The initial contents of output and work buffers do not matter.

**Result:** `()` on success. The function fills `out` with `[x, y]` pairs in chord units. They run from the back edge along the bottom to the front edge and back along the top.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.

**Example:**

```rust
use ricemath_aero_basic::{Error, naca4_nodes, TrailingEdge};

fn main() -> Result<(), Error> {
    let mut out = [[0.0_f64; 2]; 25];
    naca4_nodes(0.02, 0.4, 0.12, TrailingEdge::Closed, &mut out)?;
    let result = out[6];
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.499413, -0.033414]
```

**Method:** It puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.

### `lifting_line`

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Call:**

```text
pub fn lifting_line<T: Float>(
    aspect_ratio: T,
    taper: T,
    alpha_root: T,
    washout: T,
    a0: T,
    n: usize,
    work: &mut [T],
) -> Result<[T; 3], Error>
```

**Inputs:**

- `aspect_ratio`: type `T`; unit 1; limits > 0. Span squared divided by wing area.
- `taper`: type `T`; unit 1; limits [0, 10]. Tip chord divided by root chord.
- `alpha_root`: type `T`; unit rad; limits finite. Angle of attack at the root.
- `washout`: type `T`; unit rad; limits finite. Twist; positive values lower the tip angle.
- `a0`: type `T`; unit rad⁻¹; limits > 0. Section lift slope per radian.
- `n`: type `usize`; unit count; limits 1..=500. Collocation points along the half span.
- `work`: type `&mut [T]`; unit internal; limits at least n * (n + 1) entries. Caller work storage; overwritten.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.
The initial contents of output and work buffers do not matter.

**Result:** `[T; 3]` on success. `[CL, CDi, e]`: lift coefficient, induced drag coefficient and span efficiency. All three values have unit 1.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.
- `Singular`: the equations have a zero pivot and no unique computed solution. Change the equations or geometry.

At zero loading, span efficiency has no value. The function returns `NotFinite`.

**Example:**

```rust
use ricemath_aero_basic::{Error, lifting_line};

fn main() -> Result<(), Error> {
    let mut work = [0.0_f64; 12 * 13];
    let result = lifting_line(
        8.0,
        0.5,
        0.0698,
        0.01,
        core::f64::consts::TAU,
        12,
        &mut work,
    )?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.325335, 0.004270, 0.986293]
```

**Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.

### `elliptic_wing`

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Call:**

```text
pub fn elliptic_wing<T: Float>(
    aspect_ratio: T,
    a0: T,
    alpha: T,
) -> Result<[T; 2], Error>
```

**Inputs:**

- `aspect_ratio`: type `T`; unit 1; limits > 0. Span squared divided by wing area.
- `a0`: type `T`; unit rad⁻¹; limits > 0. Section lift slope per radian.
- `alpha`: type `T`; unit rad; limits finite. Angle of attack.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.

**Result:** `[T; 2]` on success. `[CL, CDi]`: lift coefficient and induced drag coefficient. Both values have unit 1. The span efficiency is exactly 1.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.

**Example:**

```rust
use ricemath_aero_basic::{Error, elliptic_wing};

fn main() -> Result<(), Error> {
    let result =
        elliptic_wing(8.0_f64, core::f64::consts::TAU, 0.0698)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.350853, 0.004898]
```

**Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

### `vlm`

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Call:**

```text
pub fn vlm<T: Float>(
    aspect_ratio: T,
    taper: T,
    sweep: T,
    alpha: T,
    n: usize,
    work: &mut [T],
) -> Result<[T; 2], Error>
```

**Inputs:**

- `aspect_ratio`: type `T`; unit 1; limits > 0. Span squared divided by wing area.
- `taper`: type `T`; unit 1; limits [0, 10]. Tip chord divided by root chord.
- `sweep`: type `T`; unit rad; limits [-1.4, 1.4] rad. Leading-edge sweep angle.
- `alpha`: type `T`; unit rad; limits finite. Angle of attack.
- `n`: type `usize`; unit count; limits even; 2..=500. Strips along the full span.
- `work`: type `&mut [T]`; unit internal; limits at least n * (n + 1) entries. Caller work storage; overwritten.

Scalar geometry inputs and input coordinates must be finite. NaN means “not a number.” Infinity is not finite.
The initial contents of output and work buffers do not matter.

**Result:** `[T; 2]` on success. `[CL, CDi]`: lift coefficient and induced drag coefficient. Both values have unit 1.

**Errors:**

- `InvalidInput { name, reason }`: an input breaks a limit in the table. Correct the named input or buffer size.
- `NotFinite`: a calculated value is NaN or infinity. Use less extreme inputs or a better-conditioned geometry or system.
- `Singular`: the equations have a zero pivot and no unique computed solution. Change the equations or geometry.

**Example:**

```rust
use ricemath_aero_basic::{Error, vlm};

fn main() -> Result<(), Error> {
    let mut work = [0.0_f64; 24 * 25];
    let result = vlm(8.0, 0.5, 0.2, 0.0698, 24, &mut work)?;
    println!("{result:.6?}");
    Ok(())
}
```

```text
[0.333681, 0.004277]
```

**Method:** It puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.

## Errors

[`Error`](https://github.com/ricemath/ricemath-aero-basic/blob/main/src/error.rs) is non-exhaustive. A `match` on its variants must have a fallback arm.

- `InvalidInput { name, reason }` identifies an invalid argument: NaN, infinity, an out-of-range value or a wrong buffer length.
- `NotFinite`: a calculated result is not finite.
- `Singular`: a linear solve found a zero pivot.
- `NotConverged { steps }`: a root search did not finish. Root searches occur in thickness maxima, NACA 5-digit constants and Joukowski lift.

The functions check inputs in argument order. `solve_dense` checks `n` before `a`.
See the [contract of each module](https://github.com/ricemath/ricemath-aero-basic/blob/main/src/lib.rs) for details.

- NACA 4-digit inputs: `t` in `(0, 1]`, `m` in `[0, 0.5]`, `p` in `[0, 1)`
  (positive when `m > 0`), and `x` in `[0, 1]`. `TrailingEdge::Open` uses the
  original thickness polynomial. `Closed` selects its closed-edge form.
- NACA 5-digit inputs: `design_cl` in `(0, 2]`, `p` in `[0.05, 0.4]`, and the
  same thickness and chord-position rules. Only standard, non-reflexed mean lines exist.
- Joukowski offsets are in `[0, 0.5]`. Angles must be finite radians. The surface
  pressure expression is singular at the trailing edge (`theta = -beta`, with
  `beta = atan2(muy, 1 + mux)`). A nonfinite evaluation returns `NotFinite`.
- Wing aspect ratio and section lift slope must be positive. Taper is in `[0, 10]`.
  Vortex-lattice sweep satisfies `|sweep| <= 1.4` rad. These are API input limits.
  They do not guarantee that the physical model suits every admitted input.
- `solve_dense` needs exactly `n * (n + 1)` values with `n > 0`.
- Hess-Smith needs `n + 1` clockwise nodes for `n >= 3` nonzero-length panels,
  at least `(n + 1) * (n + 2)` work values and exactly `n` pressure values.
- NACA nodes need `n + 1` output points for an even `n` in `4..=100_000`.
- Lifting line uses `n` in `1..=500`. The lattice uses even `n` in `2..=500`.
  Both wing solvers need at least `n * (n + 1)` work values.
- Fourier order is in `1..=100_000`.
- At zero loading, lifting-line efficiency is undefined and returns `NotFinite`.

## Number types

All functions accept `f32` or `f64` through the sealed `Float` trait.
To use single precision, change `0.02_f64` in the example to `0.02_f32`.
The crate allocates nothing. The caller supplies the output and work buffers.
Solvers overwrite their working storage.
The crate has two dependencies: `libm` for elementary functions and `ricemath-core` for measured number types and uncertainty propagation.
These include square roots, trigonometric functions and logarithms.

The methods assume incompressible, inviscid flow.
They do not model viscosity, boundary layers, stall or compressibility.
Density, speed and measured section data are caller inputs. The crate has no standard-atmosphere table.
Only standard, non-reflexed NACA 5-digit mean lines are supported.
Lifting-line theory uses an unswept, symmetric trapezoidal wing with linear twist.
The lattice uses a flat wing, one chordwise row, equal-width strips and a planar wake.

## Accuracy

The tests compare all 18 functions with high-precision reference calculations.
Each number type has 1,448 test cases, including 79 input-error cases.
There are 1,109 comparisons per type with numpy and scipy calculations.
The formulas and discrete equations were evaluated with mpmath at 60 decimal digits.
A second independent mpmath calculation checked them before the Rust comparisons.
Rust tests also check symmetry, linearity and limit cases.

The largest scaled error is 105.6 for `f64` and 170.0 for `f32`.
It is the absolute error divided by the number type’s epsilon times the case scale.
Epsilon is the gap from 1 to the next number that the type can store.
The scale is the reference magnitude or a stated floor near zero.
These numbers are not percentages. Each case has its own error bound.
See the [validation report](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/validation-report.json) and [detailed comparisons](https://github.com/ricemath/ricemath-aero-basic/blob/main/PROVENANCE.md#detailed-rust-validation-results).
The results measure agreement with the mathematical models.
They do not measure agreement with measured airfoil data.
They do not give one accuracy guarantee for all inputs.

## Sources

The methods use the defining NACA shape formulas, thin-airfoil integrals,
the Joukowski map, Hess-Smith source panels, Prandtl lifting-line theory
and the Biot-Savart law for the horseshoe vortex lattice.
The dense solver uses Gaussian elimination with partial pivoting (row swaps).
Recorded attributions include NACA reports, Abbott and von Doenhoff,
Katz and Plotkin, Anderson, Joukowski, Hess and Smith, Prandtl and Falkner.
No source text was read to write these methods. No upstream code was copied.
mpmath, numpy and scipy supplied reference values only.
They are not library dependencies.
The code was written from the mathematics and independently checked values.
The [bibliography](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/bibliography.md) names the source of each function.
See [PROVENANCE.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/PROVENANCE.md) for sources, licences and read status.
See [NOTICE](https://github.com/ricemath/ricemath-aero-basic/blob/main/NOTICE) for attribution notices.

## Full-span lifting line in Rust

The module `ricemath_aero_basic::lifting_line_general` provides
`lifting_line_general` for unequal station angles and `lifting_line_nonlinear`
for a caller-supplied section curve. Both return lift, induced drag and rolling moment.
See the [calls, units and examples](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/functions.md#lifting_line_general).
The functions are available through that Rust module; language bindings follow separately.

## Numbers with an uncertainty

The measured-value types of the `_u` functions are shared by the ricemath libraries (they come from the `ricemath-core` crate and are re-exported in `uncertain`).

This section is optional. Everything above works without it. If you measured your inputs and want a standard deviation for the answer, give a measured number (value and standard deviation) for each input, in the same order. The plain call is on the first line and the uncertain call is on the second line:

```rust,ignore
let plain = naca4_thickness(0.12_f64, 0.3, TrailingEdge::Open).unwrap();
let uncertain = naca4_thickness_u(Measured::new(0.12, 0.01).unwrap(), Measured::new(0.3, 0.0).unwrap(), TrailingEdge::Open).unwrap();
// uncertain.value has the bits of plain; uncertain.std_dev is the standard deviation; uncertain.warning may be near_limit.
```

Plain calls do not change. See the [guide for numbers with an uncertainty](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/numbers-with-an-uncertainty.md) for the warnings, the unavailable outputs and the correlated inputs.

## Additional measured forms

These independent-input forms use the units and valid ranges of their plain functions.
Each takes measured inputs and returns the unchanged nominal value with its standard deviation.
The generated forms are in `uncertain_rest`; their rustdoc includes executable examples.

| Measured form | Plain function |
| --- | --- |
| `impact_pressure_gamma_u` | `impact_pressure_gamma` |
| `impact_pressure_u` | `impact_pressure` |
| `mach_from_impact_pressure_gamma_u` | `mach_from_impact_pressure_gamma` |
| `mach_from_cas_u` | `mach_from_cas` |
| `tas_from_mach_u` | `tas_from_mach` |
| `mach_from_tas_u` | `mach_from_tas` |
| `cas_from_tas_u` | `cas_from_tas` |
| `eas_from_mach_u` | `eas_from_mach` |
| `eas_from_tas_u` | `eas_from_tas` |
| `tas_from_eas_u` | `tas_from_eas` |
| `eas_from_cas_u` | `eas_from_cas` |
| `dynamic_pressure_gamma_u` | `dynamic_pressure_gamma` |
| `dynamic_pressure_u` | `dynamic_pressure` |
| `dynamic_pressure_from_tas_u` | `dynamic_pressure_from_tas` |
| `compressibility_ratio_u` | `compressibility_ratio` |
| `static_temperature_u` | `static_temperature` |
| `knots_to_ms_u` | `knots_to_ms` |
| `feet_to_m_u` | `feet_to_m` |
| `impact_pressure_at_altitude_u` | `impact_pressure_at_altitude` |
| `cas_from_mach_at_altitude_u` | `cas_from_mach_at_altitude` |
| `mach_from_cas_at_altitude_u` | `mach_from_cas_at_altitude` |
| `tas_from_mach_at_altitude_u` | `tas_from_mach_at_altitude` |
| `tas_from_cas_at_altitude_u` | `tas_from_cas_at_altitude` |
| `cas_from_tas_at_altitude_u` | `cas_from_tas_at_altitude` |
| `eas_from_cas_at_altitude_u` | `eas_from_cas_at_altitude` |
| `dynamic_pressure_at_altitude_u` | `dynamic_pressure_at_altitude` |
| `standard_atmosphere_u` | `standard_atmosphere` |
| `geopotential_altitude_u` | `geopotential_altitude` |
| `geometric_altitude_u` | `geometric_altitude` |
| `pressure_altitude_u` | `pressure_altitude` |
| `density_altitude_u` | `density_altitude` |
| `prandtl_glauert_u` | `prandtl_glauert` |
| `naca6_thickness_u` | `naca6_thickness` |
| `naca6_leading_edge_radius_u` | `naca6_leading_edge_radius` |
| `naca6_surface_u` | `naca6_surface` |
| `sutherland_viscosity_u` | `sutherland_viscosity` |
| `kinematic_viscosity_u` | `kinematic_viscosity` |
| `reynolds_number_u` | `reynolds_number` |
| `reynolds_per_length_u` | `reynolds_per_length` |
| `lifting_line::lifting_line_u` | `lifting_line` |
| `vlm::vlm_u` | `vlm` |

Precision: short algebraic gradients use the analytic propagation helper. Other slopes
use checked central differences in f64. The nominal result keeps its original bits.
Solver forms require caller-owned nominal and f64 slope scratch buffers. Output fields
carry marginal standard deviations; they do not describe output correlations.
List-input solvers and sampled Thwaites integration require caller Monte Carlo; see
the reasons in `docs/number-forms/` and [propagation method](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/uncertain.md#independent-numeric-propagation).

## Release notes

### 0.1.1 (2026-12-08)

- The Rust crate version is 0.1.1 on crates.io.

### 0.1.0 (2026-12-07)

- First Rust release on crates.io with all 18 functions listed above.
- Both `f32` and `f64` are supported. `no_std` is supported.
- Wrong inputs return an error. Functions do not panic.
- The validation report gives the largest error of each function.

See the full [CHANGELOG.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/CHANGELOG.md).

## Help

Report a problem on the [issues page](https://github.com/ricemath/ricemath-aero-basic/issues).


## Batch functions

Input and result slices have equal lengths, including zero. Lanes keep scalar bits or errors. A `BatchError` reports a wrong length before any write. The trailing edge is shared.

### naca4_thickness_batch

**In plain words:** Finds the half thickness at each point in a list of airfoil inputs.

### naca4_camber_batch

**In plain words:** Finds the mean line height and slope at each point in a list of airfoil inputs.

### elliptic_wing_batch

**In plain words:** Finds the lift and induced drag for each elliptic wing in a list of wing inputs.

### Feature `simd`

The feature `simd` is off by default. It adds vector kernels (AVX2 on x86-64, NEON on ARM64) for the batch functions. To turn it on:

```toml
ricemath-aero-basic = { version = "0.1", features = ["simd"] }
```

It makes some batch calls faster. The gain is small: see `docs/benchmarks.md` for the measured table. Results do not change: each lane has the same bits as the scalar function. Without the feature the crate has no `unsafe` code.

### batch_kernel

**In plain words:** Tells you which method the batch functions use to process the list. It returns `"scalar"` without the feature `simd`, or with it on x86-64 when the processor has no AVX2. It returns `"avx2"` with the feature `simd` on x86-64 when the processor has AVX2. It returns `"neon"` with the feature `simd` on ARM64.

Expanded VLM and full-span linear/nonlinear lifting line are available as native Go and Ada calls. WebAssembly/JavaScript and the Excel add-in offer the general linear and lattice calls; their pages explain the callback limit for nonlinear lifting line.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
