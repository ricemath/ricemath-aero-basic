# C library of ricemath-aero-basic, for C

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model glider, a drone wing or a wind turbine blade needs to know the outline of the wing and how much lift it gives. This library gives you the outline and the lift from a few numbers. For example, you give the thickness and the curve of a standard wing shape, and the library gives you the points of its top and bottom surface. Then you give the angle of the wing to the air, and the library tells you the lift. All the functions run without a network and without extra packages.

The crate `capi/` (package `ricemath-aero-basic-capi`) gives 39 C functions: 18 calculation functions, each with a `double` form and a `float` form (suffix `_f32`), and three fixed functions (`rm_aerobasic_error_kind`, `rm_aerobasic_error_kind_name`, `rm_aerobasic_version`). The library is thin: each calculation function checks its pointers, calls one function of the Rust crate `ricemath-aero-basic` and writes the result to your memory. The header `capi/include/ricemath_aerobasic.h` is valid C99 and also works in C++ (C++11 and later).

## Install

The library is in no package registry. Use a prebuilt archive from a release, or build it from a checkout. You need a Rust toolchain (`cargo`) and a C compiler. It works on Linux, macOS and Windows; the commands below are for Linux.

```sh
cargo build --release -p ricemath-aero-basic-capi
```

The build writes two libraries to `target/release/`:

- `libricemath_aero_basic_capi.a`, the static library;
- `libricemath_aero_basic_capi.so` (`.dylib` on macOS, `.dll` on Windows), the shared library.

The include line is:

```c
#include "ricemath_aerobasic.h"
```

With the static library (Linux), add the system libraries that the Rust standard library uses:

```sh
cc -std=c99 -I capi/include my_program.c target/release/libricemath_aero_basic_capi.a \
  -ldl -lpthread -lm -o my_program
```

With the shared library (Linux):

```sh
cc -std=c99 -I capi/include my_program.c -L target/release -l:libricemath_aero_basic_capi.so \
  -Wl,-rpath,"$PWD/target/release" -o my_program
```

The shared library names itself by its file name, not by the build folder (SONAME on Linux, install name `@rpath/...` on macOS). A program finds it through the rpath above, or through a standard folder such as `/usr/local/lib` after installation.

## Prebuilt archives

Get the archives from [GitHub Releases](https://github.com/ricemath/ricemath-aero-basic/releases).
Each archive has the name `ricemath-aero-basic-capi-<version>-<target>.tar.gz`.
Windows archives use `ricemath-aero-basic-capi-<version>-<target>.zip`.

| Target | System | Archive |
|---|---|---|
| `x86_64-unknown-linux-gnu` | Linux, x86-64, glibc | `.tar.gz` |
| `aarch64-unknown-linux-gnu` | Linux, ARM64, glibc | `.tar.gz` |
| `x86_64-apple-darwin` | macOS, Intel | `.tar.gz` |
| `aarch64-apple-darwin` | macOS, Apple silicon | `.tar.gz` |
| `x86_64-pc-windows-msvc` | Windows, x86-64, MSVC | `.zip` |
| `aarch64-pc-windows-msvc` | Windows, ARM64, MSVC | `.zip` |

The archives above are the normal archives. They run on every processor of their target. Use them unless you need a build for a fixed processor level.

For x86-64 Linux and Windows there are four more archives. Their name has the level at the end:
`ricemath-aero-basic-capi-<version>-<target>-<level>`. The level is `x86-64-v3` or `x86-64-v4`.

| Target | Level | Archive name ends with |
|---|---|---|
| `x86_64-unknown-linux-gnu` | x86-64-v3 | `-x86-64-v3.tar.gz` |
| `x86_64-unknown-linux-gnu` | x86-64-v4 | `-x86-64-v4.tar.gz` |
| `x86_64-pc-windows-msvc` | x86-64-v3 | `-x86-64-v3.zip` |
| `x86_64-pc-windows-msvc` | x86-64-v4 | `-x86-64-v4.zip` |

A level archive is built with `-C target-feature=-fma`, so that no fused multiply-add changes a result bit.
The results have the same bits as the normal archive.
A program that uses a level archive stops on a processor below that level.
On Linux, see the level of your processor with `/lib64/ld-linux-x86-64.so.2 --help`:
the output lists `x86-64-v3 (supported, searched)` for each level that the processor has.
If the release text says `<target> <level>: built and not run`, the build machine had no processor of that level, so the archive was built and was not run.

Each archive contains one folder with the same name as the archive, without its extension.
The C99 header is in `include/ricemath_aerobasic.h`.
The libraries are in `lib/`.
Linux has a shared `.so` library and a static `.a` library.
macOS has a shared `.dylib` library and a static `.a` library.
Windows has a `.dll` library and its `.dll.lib` import library.
The Windows archive also includes the static `.lib` library if the build produces it.
The folder includes `LICENSE-MIT`, `LICENSE-APACHE` and `NOTICE`.

Download all ten archives and `SHA256SUMS.txt` from the same release.
Put them in one folder.
Run this command in that folder with a SHA-256 tool:

```sh
sha256sum -c SHA256SUMS.txt
```

Each archive must show `OK`.
Then extract the archive for your system.
Use its `include/` and `lib/` paths in your compiler and linker commands.
On Windows, link with the `.dll.lib` file to use the shared library.
Put the `.dll` file beside your program.

A `v<version>` or `c-v<version>` tag starts the archive workflow.
The tag version must match `capi/Cargo.toml` and the root `Cargo.toml`.
A manual workflow run builds archives for review.
It does not create or update a GitHub Release.
The workflow fixes the Rust version and uses the lockfile.
It also fixes the archive entry order and metadata.

## Quick start

One complete program that gets a result:

```c
#include <stdio.h>
#include "ricemath_aerobasic.h"

int main(void)
{
  double out[1];
  int32_t code = rm_aerobasic_naca4_thickness(0.12, 0.3, 0, out, NULL);
  if (code != 0) {
    return 1;
  }
  printf("half thickness %.15g\n", out[0]);
  return 0;
}
```

```text
half thickness 0.0600172663939703
```

One complete program that shows an error. A wrong input gives a code that is not 0. The detail record says which argument is wrong:

```c
#include <stdio.h>
#include "ricemath_aerobasic.h"

int main(void)
{
  double out[1];
  RmAerobasicErrorDetail detail;
  int32_t code = rm_aerobasic_naca4_thickness(0.0, 0.3, 0, out, &detail);
  printf("code %d kind %s\n", (int)code, rm_aerobasic_error_kind_name(code));
  printf("field %s reason %s\n", detail.field, detail.reason);
  return 0;
}
```

```text
code 257 kind invalid_input
field t reason must be finite and greater than 0
```

## Functions

Every name starts with `rm_aerobasic_` (functions) or `RM_AEROBASIC_` (constants). The part after the prefix is the name of the Rust function. The `double` form has no suffix. The `float` form has the suffix `_f32`. The last argument of every calculation function is `RmAerobasicErrorDetail *detail`, or null. A trailing-edge argument `te` is an `int32_t`: 0 open, 1 closed. Every calculation function returns an `int32_t` code: zero is success.

The examples in the sections below go inside `main` of a program that starts with `#include <stdio.h>` and `#include "ricemath_aerobasic.h"`.

| C function | What it does |
|---|---|
| [`rm_aerobasic_naca4_thickness`](#naca4_thickness) | Tells you how thick a NACA 4-digit airfoil is at one place along the chord. |
| [`rm_aerobasic_naca4_camber`](#naca4_camber) | Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. |
| [`rm_aerobasic_naca4_surface`](#naca4_surface) | Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. |
| [`rm_aerobasic_naca4_thickness_max`](#naca4_thickness_max) | Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. |
| [`rm_aerobasic_naca5_constants`](#naca5_constants) | Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. |
| [`rm_aerobasic_naca5_camber`](#naca5_camber) | Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. |
| [`rm_aerobasic_naca5_surface`](#naca5_surface) | Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. |
| [`rm_aerobasic_thin_naca4`](#thin_naca4) | Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. |
| [`rm_aerobasic_thin_naca4_fourier`](#thin_naca4_fourier) | Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. |
| [`rm_aerobasic_joukowski_point`](#joukowski_point) | Gives you one point on the outline of a Joukowski airfoil. |
| [`rm_aerobasic_joukowski_lift`](#joukowski_lift) | Tells you the exact lift of a Joukowski airfoil at one angle of attack. |
| [`rm_aerobasic_joukowski_cp`](#joukowski_cp) | Tells you the exact pressure on the surface of a Joukowski airfoil at one point. |
| [`rm_aerobasic_naca4_nodes`](#naca4_nodes) | Makes the list of corner points of a NACA 4-digit airfoil for a panel method. |
| [`rm_aerobasic_hess_smith`](#hess_smith) | Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. |
| [`rm_aerobasic_lifting_line`](#lifting_line) | Tells you the lift and the induced drag of a straight wing with a taper and a twist. |
| [`rm_aerobasic_elliptic_wing`](#elliptic_wing) | Tells you the lift and the induced drag of a wing that has an elliptic lift spread. |
| [`rm_aerobasic_vlm`](#vlm) | Tells you the lift and the induced drag of a flat wing that can taper and sweep back. |
| [`rm_aerobasic_solve_dense`](#solve_dense) | Solves a set of linear equations. |
| [`rm_aerobasic_impact_pressure_gamma`](#impact_pressure_gamma) | Tells you the pressure that a pitot probe reads above the static pressure, for a gas with any ratio of specific heats. |
| [`rm_aerobasic_impact_pressure`](#impact_pressure) | Tells you the pressure that a pitot probe reads above the static pressure, for air. |
| [`rm_aerobasic_mach_from_impact_pressure_gamma`](#mach_from_impact_pressure_gamma) | Tells you the Mach number from the impact pressure, for a gas with any ratio of specific heats. |
| [`rm_aerobasic_mach_from_impact_pressure`](#mach_from_impact_pressure) | Tells you the Mach number from the impact pressure, for air. |
| [`rm_aerobasic_cas_from_mach`](#cas_from_mach) | Tells you the calibrated airspeed for a Mach number and a static pressure. |
| [`rm_aerobasic_mach_from_cas`](#mach_from_cas) | Tells you the Mach number for a calibrated airspeed and a static pressure. |
| [`rm_aerobasic_tas_from_mach`](#tas_from_mach) | Tells you the true airspeed for a Mach number and a temperature. |
| [`rm_aerobasic_mach_from_tas`](#mach_from_tas) | Tells you the Mach number for a true airspeed and a temperature. |
| [`rm_aerobasic_cas_from_tas`](#cas_from_tas) | Tells you the calibrated airspeed for a true airspeed, a static pressure and a temperature. |
| [`rm_aerobasic_tas_from_cas`](#tas_from_cas) | Tells you the true airspeed for a calibrated airspeed, a static pressure and a temperature. |
| [`rm_aerobasic_eas_from_mach`](#eas_from_mach) | Tells you the equivalent airspeed for a Mach number and a static pressure. |
| [`rm_aerobasic_eas_from_tas`](#eas_from_tas) | Tells you the equivalent airspeed for a true airspeed and a density. |
| [`rm_aerobasic_tas_from_eas`](#tas_from_eas) | Tells you the true airspeed for an equivalent airspeed and a density. |
| [`rm_aerobasic_eas_from_cas`](#eas_from_cas) | Tells you the equivalent airspeed for a calibrated airspeed and a static pressure. |
| [`rm_aerobasic_dynamic_pressure_gamma`](#dynamic_pressure_gamma) | Tells you the dynamic pressure for a Mach number, a static pressure and a ratio of specific heats. |
| [`rm_aerobasic_dynamic_pressure`](#dynamic_pressure) | Tells you the dynamic pressure for a Mach number and a static pressure, for air. |
| [`rm_aerobasic_dynamic_pressure_from_tas`](#dynamic_pressure_from_tas) | Tells you the dynamic pressure for a true airspeed and a density. |
| [`rm_aerobasic_compressibility_ratio`](#compressibility_ratio) | Tells you the ratio of the impact pressure to the dynamic pressure at a Mach number. |
| [`rm_aerobasic_total_temperature`](#total_temperature) | Tells you the total temperature that a probe reads for a static temperature and a Mach number. |
| [`rm_aerobasic_static_temperature`](#static_temperature) | Tells you the static temperature for a total temperature and a Mach number. |
| [`rm_aerobasic_knots_to_ms`](#knots_to_ms) | Changes a speed from knots to metres per second. |
| [`rm_aerobasic_feet_to_m`](#feet_to_m) | Changes a length from feet to metres. |
| [`rm_aerobasic_impact_pressure_at_altitude`](#impact_pressure_at_altitude) | Tells you the impact pressure for a Mach number at an altitude of the standard atmosphere. |
| [`rm_aerobasic_cas_from_mach_at_altitude`](#cas_from_mach_at_altitude) | Tells you the calibrated airspeed for a Mach number at an altitude of the standard atmosphere. |
| [`rm_aerobasic_mach_from_cas_at_altitude`](#mach_from_cas_at_altitude) | Tells you the Mach number for a calibrated airspeed at an altitude of the standard atmosphere. |
| [`rm_aerobasic_tas_from_mach_at_altitude`](#tas_from_mach_at_altitude) | Tells you the true airspeed for a Mach number at an altitude of the standard atmosphere. |
| [`rm_aerobasic_tas_from_cas_at_altitude`](#tas_from_cas_at_altitude) | Tells you the true airspeed for a calibrated airspeed at an altitude of the standard atmosphere. |
| [`rm_aerobasic_cas_from_tas_at_altitude`](#cas_from_tas_at_altitude) | Tells you the calibrated airspeed for a true airspeed at an altitude of the standard atmosphere. |
| [`rm_aerobasic_eas_from_cas_at_altitude`](#eas_from_cas_at_altitude) | Tells you the equivalent airspeed for a calibrated airspeed at an altitude of the standard atmosphere. |
| [`rm_aerobasic_dynamic_pressure_at_altitude`](#dynamic_pressure_at_altitude) | Tells you the dynamic pressure for a Mach number at an altitude of the standard atmosphere. |
| [`rm_aerobasic_sutherland_viscosity`](#sutherland_viscosity) | Tells you the dynamic viscosity of a gas at a temperature, by the law of Sutherland. |
| [`rm_aerobasic_kinematic_viscosity`](#kinematic_viscosity) | Tells you the kinematic viscosity from the dynamic viscosity and the density. |
| [`rm_aerobasic_reynolds_number`](#reynolds_number) | Tells you the Reynolds number for a density, a speed, a length and a dynamic viscosity. |
| [`rm_aerobasic_reynolds_per_length`](#reynolds_per_length) | Tells you the Reynolds number for each metre of length, from a Mach number, a static pressure, a temperature and a viscosity. |

| Fixed function | Result |
|---|---|
| `int32_t rm_aerobasic_error_kind(int32_t code)` | The kind of a code |
| `const char *rm_aerobasic_error_kind_name(int32_t code)` | Static name of the kind |
| `const char *rm_aerobasic_version(void)` | Static crate version |

### `naca4_thickness`

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

- **Call:**

  ```c
  int32_t rm_aerobasic_naca4_thickness(double t, double x, int32_t te, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_naca4_thickness_f32(float t, float x, int32_t te, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `t` | `double` | fraction of chord | Full thickness of the airfoil. | above 0, at most 1 |
  | `x` | `double` | fraction of chord | Place along the chord. | 0 to 1 |
  | `te` | `int32_t` | none | Trailing edge: 0 is open, 1 is closed (sharp). | 0 or 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = half thickness. the half thickness, as a fraction of the chord.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `t` or `x` is not a finite number or is out of range.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It uses the polynomial that defines the NACA thickness.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_naca4_thickness(0.12, 0.3, 0, out, NULL);
  printf("code %d, half thickness %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, half thickness 0.0600172663939703
  ```

### `naca4_camber`

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

- **Call:**

  ```c
  int32_t rm_aerobasic_naca4_camber(double m, double p, double x, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_naca4_camber_f32(float m, float p, float x, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `m` | `double` | fraction of chord | Largest camber (curve) of the mean line. | 0 to 0.5 |
  | `p` | `double` | fraction of chord | Place of the largest camber. | 0 up to but not 1; above 0 when `m` is above 0 |
  | `x` | `double` | fraction of chord | Place along the chord. | 0 to 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 2 value(s) to `out`, in this order: `out[0]` = yc, `out[1]` = slope. two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It uses two parabolas that join at the place of the largest camber.
- **Example:**

  ```c
  double out[2];
  int32_t code = rm_aerobasic_naca4_camber(0.02, 0.4, 0.25, out, NULL);
  printf("code %d, yc %.15g slope %.15g\n", (int)code, out[0], out[1]);
  ```

  ```text
  code 0, yc 0.0171875 slope 0.0375
  ```

### `naca4_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

- **Call:**

  ```c
  int32_t rm_aerobasic_naca4_surface(double m, double p, double t, double x, int32_t te, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_naca4_surface_f32(float m, float p, float t, float x, int32_t te, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `m` | `double` | fraction of chord | Largest camber (curve) of the mean line. | 0 to 0.5 |
  | `p` | `double` | fraction of chord | Place of the largest camber. | 0 up to but not 1; above 0 when `m` is above 0 |
  | `t` | `double` | fraction of chord | Full thickness of the airfoil. | above 0, at most 1 |
  | `x` | `double` | fraction of chord | Place along the chord. | 0 to 1 |
  | `te` | `int32_t` | none | Trailing edge: 0 is open, 1 is closed (sharp). | 0 or 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 4 value(s) to `out`, in this order: `out[0]` = xu, `out[1]` = yu, `out[2]` = xl, `out[3]` = yl. four numbers in chord units: top x, top y, bottom x and bottom y.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `m`, `p`, `t` or `x` is not a finite number or is out of range.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It adds the half thickness to the mean line along the normal of the mean line.
- **Example:**

  ```c
  double out[4];
  int32_t code = rm_aerobasic_naca4_surface(0.02, 0.4, 0.12, 0.25, 0, out, NULL);
  printf("code %d, xu %.15g yu %.15g xl %.15g yl %.15g\n", (int)code, out[0], out[1], out[2], out[3]);
  ```

  ```text
  code 0, xu 0.24777359906788 yu 0.0765581915231955 xl 0.25222640093212 yl -0.0421831915231955
  ```

### `naca4_thickness_max`

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

- **Call:**

  ```c
  int32_t rm_aerobasic_naca4_thickness_max(double t, int32_t te, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_naca4_thickness_max_f32(float t, int32_t te, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `t` | `double` | fraction of chord | Full thickness of the airfoil. | above 0, at most 1 |
  | `te` | `int32_t` | none | Trailing edge: 0 is open, 1 is closed (sharp). | 0 or 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 2 value(s) to `out`, in this order: `out[0]` = x, `out[1]` = value. two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `t` is not a finite number or is out of range.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It finds the place where the slope of the thickness is zero, with a bisection search.
- **Example:**

  ```c
  double out[2];
  int32_t code = rm_aerobasic_naca4_thickness_max(0.12, 0, out, NULL);
  printf("code %d, x %.15g value %.15g\n", (int)code, out[0], out[1]);
  ```

  ```text
  code 0, x 0.299827878070144 value 0.0600172730879868
  ```

### `naca5_constants`

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

- **Call:**

  ```c
  int32_t rm_aerobasic_naca5_constants(double design_cl, double p, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_naca5_constants_f32(float design_cl, float p, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `design_cl` | `double` | none | Lift coefficient that the mean line is made for. | above 0, at most 2 |
  | `p` | `double` | fraction of chord | Place of the largest camber. | 0.05 to 0.4 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 2 value(s) to `out`, in this order: `out[0]` = m, `out[1]` = k1. two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `design_cl` or `p` is not a finite number or is out of range, or a result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.
- **Example:**

  ```c
  double out[2];
  int32_t code = rm_aerobasic_naca5_constants(0.3, 0.15, out, NULL);
  printf("code %d, m %.15g k1 %.15g\n", (int)code, out[0], out[1]);
  ```

  ```text
  code 0, m 0.202681978192385 k1 15.9196523167581
  ```

### `naca5_camber`

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

- **Call:**

  ```c
  int32_t rm_aerobasic_naca5_camber(double design_cl, double p, double x, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_naca5_camber_f32(float design_cl, float p, float x, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `design_cl` | `double` | none | Lift coefficient that the mean line is made for. | above 0, at most 2 |
  | `p` | `double` | fraction of chord | Place of the largest camber. | 0.05 to 0.4 |
  | `x` | `double` | fraction of chord | Place along the chord. | 0 to 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 2 value(s) to `out`, in this order: `out[0]` = yc, `out[1]` = slope. two numbers: the height of the mean line and its slope. The slope has no unit.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `design_cl`, `p` or `x` is not a finite number or is out of range, or a result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It uses the two cubic parts of the standard mean line.
- **Example:**

  ```c
  double out[2];
  int32_t code = rm_aerobasic_naca5_camber(0.3, 0.15, 0.25, out, NULL);
  printf("code %d, yc %.15g slope %.15g\n", (int)code, out[0], out[1]);
  ```

  ```text
  code 0, yc 0.0165687213739599 slope -0.0220916284986132
  ```

### `naca5_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

- **Call:**

  ```c
  int32_t rm_aerobasic_naca5_surface(double design_cl, double p, double t, double x, int32_t te, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_naca5_surface_f32(float design_cl, float p, float t, float x, int32_t te, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `design_cl` | `double` | none | Lift coefficient that the mean line is made for. | above 0, at most 2 |
  | `p` | `double` | fraction of chord | Place of the largest camber. | 0.05 to 0.4 |
  | `t` | `double` | fraction of chord | Full thickness of the airfoil. | above 0, at most 1 |
  | `x` | `double` | fraction of chord | Place along the chord. | 0 to 1 |
  | `te` | `int32_t` | none | Trailing edge: 0 is open, 1 is closed (sharp). | 0 or 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 4 value(s) to `out`, in this order: `out[0]` = xu, `out[1]` = yu, `out[2]` = xl, `out[3]` = yl. four numbers in chord units: top x, top y, bottom x and bottom y.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `design_cl`, `p`, `t` or `x` is not a finite number or is out of range, or a result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.
- **Example:**

  ```c
  double out[4];
  int32_t code = rm_aerobasic_naca5_surface(0.3, 0.15, 0.12, 0.25, 0, out, NULL);
  printf("code %d, xu %.15g yu %.15g xl %.15g yl %.15g\n", (int)code, out[0], out[1], out[2], out[3]);
  ```

  ```text
  code 0, xu 0.251312196988982 yu 0.0759666507327775 xl 0.248687803011018 yl -0.0428292079848577
  ```

### `thin_naca4`

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

- **Call:**

  ```c
  int32_t rm_aerobasic_thin_naca4(double m, double p, double alpha, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_thin_naca4_f32(float m, float p, float alpha, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `m` | `double` | fraction of chord | Largest camber (curve) of the mean line. | 0 to 0.5 |
  | `p` | `double` | fraction of chord | Place of the largest camber. | 0 up to but not 1; above 0 when `m` is above 0 |
  | `alpha` | `double` | radian | Angle of attack. | finite |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 4 value(s) to `out`, in this order: `out[0]` = alpha_l0, `out[1]` = cl, `out[2]` = cm_le, `out[3]` = cm_c4. four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `m`, `p` or `alpha` is not a finite number or is out of range, or a result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.
- **Example:**

  ```c
  double out[4];
  int32_t code = rm_aerobasic_thin_naca4(0.02, 0.4, 0.05, out, NULL);
  printf("code %d, alpha_l0 %.15g cl %.15g cm_le %.15g cm_c4 %.15g\n", (int)code, out[0], out[1], out[2], out[3]);
  ```

  ```text
  code 0, alpha_l0 -0.0362546844210347 cl 0.541954165829657 cm_le -0.188608054917506 cm_c4 -0.0531195134600912
  ```

### `thin_naca4_fourier`

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

- **Call:**

  ```c
  int32_t rm_aerobasic_thin_naca4_fourier(double m, double p, uint32_t n, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_thin_naca4_fourier_f32(float m, float p, uint32_t n, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `m` | `double` | fraction of chord | Largest camber (curve) of the mean line. | 0 to 0.5 |
  | `p` | `double` | fraction of chord | Place of the largest camber. | 0 up to but not 1; above 0 when `m` is above 0 |
  | `n` | `size_t` | none | Number of the Fourier term. | whole number, 1 to 100000 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = coefficient. the coefficient, with no unit. It is 0 for a flat plate.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `m` or `p` is out of range, `n` is 0 or above 100000, or the result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_thin_naca4_fourier(0.02, 0.4, 1, out, NULL);
  printf("code %d, coefficient %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, coefficient 0.0814951416008563
  ```

### `joukowski_point`

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

- **Call:**

  ```c
  int32_t rm_aerobasic_joukowski_point(double mux, double muy, double theta, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_joukowski_point_f32(float mux, float muy, float theta, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mux` | `double` | map scale | Sideways offset of the circle. It sets the thickness. | 0 to 0.5 |
  | `muy` | `double` | map scale | Up offset of the circle. It sets the camber. | 0 to 0.5 |
  | `theta` | `double` | radian | Angle round the circle. | finite |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 2 value(s) to `out`, in this order: `out[0]` = x, `out[1]` = y. two numbers, x and y. The back edge is at x = 2, so the chord is not 1.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `mux`, `muy` or `theta` is not a finite number or is out of range, or a result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.
- **Example:**

  ```c
  double out[2];
  int32_t code = rm_aerobasic_joukowski_point(0.1, 0.1, 1, out, NULL);
  printf("code %d, x %.15g y %.15g\n", (int)code, out[0], out[1]);
  ```

  ```text
  code 0, x 0.877014453642119 y 0.241519903851931
  ```

### `joukowski_lift`

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

- **Call:**

  ```c
  int32_t rm_aerobasic_joukowski_lift(double mux, double muy, double alpha, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_joukowski_lift_f32(float mux, float muy, float alpha, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mux` | `double` | map scale | Sideways offset of the circle. It sets the thickness. | 0 to 0.5 |
  | `muy` | `double` | map scale | Up offset of the circle. It sets the camber. | 0 to 0.5 |
  | `alpha` | `double` | radian | Angle of attack. | finite |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 3 value(s) to `out`, in this order: `out[0]` = cl, `out[1]` = chord, `out[2]` = gamma. three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `mux`, `muy` or `alpha` is not a finite number or is out of range, the search for the front edge does not converge, or a result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
  - `RM_AEROBASIC_NOT_CONVERGED`: An internal search did not converge. Change the inputs, for example move away from the edge of the allowed range.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.
- **Example:**

  ```c
  double out[3];
  int32_t code = rm_aerobasic_joukowski_lift(0.1, 0.1, 0.05, out, NULL);
  printf("code %d, cl %.15g chord %.15g gamma %.15g\n", (int)code, out[0], out[1], out[2]);
  ```

  ```text
  code 0, cl 0.964858691990419 chord 4.03360419291089 gamma 1.94592903278954
  ```

### `joukowski_cp`

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

- **Call:**

  ```c
  int32_t rm_aerobasic_joukowski_cp(double mux, double muy, double alpha, double theta, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_joukowski_cp_f32(float mux, float muy, float alpha, float theta, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mux` | `double` | map scale | Sideways offset of the circle. It sets the thickness. | 0 to 0.5 |
  | `muy` | `double` | map scale | Up offset of the circle. It sets the camber. | 0 to 0.5 |
  | `alpha` | `double` | radian | Angle of attack. | finite |
  | `theta` | `double` | radian | Angle round the circle. | finite |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = cp. the pressure coefficient, with no unit. The air speed is 1.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range, or the result is not finite (for example at the back edge).
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_joukowski_cp(0.1, 0.1, 0.05, 1, out, NULL);
  printf("code %d, cp %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, cp -0.433055575581188
  ```

### `naca4_nodes`

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

- **Call:**

  ```c
  int32_t rm_aerobasic_naca4_nodes(double m, double p, double t, int32_t te, double *out, size_t out_len, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_naca4_nodes_f32(float m, float p, float t, int32_t te, float *out, size_t out_len, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `m` | `double` | fraction of chord | Largest camber (curve) of the mean line. | 0 to 0.5 |
  | `p` | `double` | fraction of chord | Place of the largest camber. | 0 up to but not 1; above 0 when `m` is above 0 |
  | `t` | `double` | fraction of chord | Full thickness of the airfoil. | above 0, at most 1 |
  | `te` | `int32_t` | none | Trailing edge: 0 is open, 1 is closed (sharp). | 0 or 1 |
  | `out` | `double *` | none | Your buffer for the points. Not null. The caller owns it. | `2 * out_len` values |
  | `out_len` | `size_t` | none | Number of points that `out` can hold. | odd, from 5 to 100001 (panels = `out_len - 1`) |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes `2 * out_len` values to `out`: x, y pairs in chord units, from the back edge along the bottom to the front edge and back along the top.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `m`, `p` or `t` is out of range, `out` has a wrong length, or a coordinate is not finite. It writes nothing when an input check fails.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.
- **Example:**

  ```c
  double out[18];
  int32_t code = rm_aerobasic_naca4_nodes(0.02, 0.4, 0.12, 0, out, 9, NULL);
  printf("code %d, first x y %.15g %.15g, middle x y %.15g %.15g\n", (int)code, out[0], out[1], out[8], out[9]);
  ```

  ```text
  code 0, first x y 0.99991618604674 -0.00125720929889929, middle x y 0 0
  ```

### `hess_smith`

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

- **Call:**

  ```c
  int32_t rm_aerobasic_hess_smith(const double *nodes, size_t nodes_len, double alpha, double *work, size_t work_len, double *cp, size_t cp_len, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_hess_smith_f32(const float *nodes, size_t nodes_len, float alpha, float *work, size_t work_len, float *cp, size_t cp_len, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `nodes` | `const double *` | none | Corner points as x, y pairs. Not null. The call only reads them. | at least 4 points |
  | `nodes_len` | `size_t` | none | Number of points in `nodes`. | 4 or more |
  | `alpha` | `double` | radian | Angle of attack. | finite |
  | `work` | `double *` | none | Work buffer. Not null. The caller owns it. The call overwrites it. | see `work_len` |
  | `work_len` | `size_t` | none | Number of values in `work`. | at least `(nodes_len) * (nodes_len + 1)` |
  | `cp` | `double *` | none | Your buffer for the pressure on each panel. Not null. The caller owns it. | `cp_len` is `nodes_len - 1` |
  | `cp_len` | `size_t` | none | Number of values in `cp`. | exactly `nodes_len - 1` |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. `out[0]` is the lift coefficient from the circulation, `out[1]` the lift coefficient from the pressure, `out[2]` the moment coefficient about the origin (no unit). The call also fills `cp` with the pressure coefficient of each panel. The air speed is 1.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. There are fewer than 4 points, a coordinate or `alpha` is not finite, a panel has zero length, `work` or `cp` has a wrong size, the equations have no single answer, or a result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
  - `RM_AEROBASIC_SINGULAR`: The linear equations have no single answer. Check the geometry, for example repeated points, a zero chord or a flat wing.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.
- **Example:**

  ```c
  double nodes[42], work[462], cp[20], out[3];
  int32_t code = rm_aerobasic_naca4_nodes(0.02, 0.4, 0.12, 0, nodes, 21, NULL);
  if (code == 0) {
    code = rm_aerobasic_hess_smith(nodes, 21, 0.05, work, 462, cp, 20, out, NULL);
  }
  printf("code %d, cl_circulation %.15g cl_pressure %.15g cm_origin %.15g cp[0] %.15g\n",
         (int)code, out[0], out[1], out[2], cp[0]);
  ```

  ```text
  code 0, cl_circulation 0.551876569657533 cl_pressure 0.514964455699227 cm_origin -0.167280248673571 cp[0] 0.230920060754886
  ```

### `lifting_line`

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

- **Call:**

  ```c
  int32_t rm_aerobasic_lifting_line(double aspect_ratio, double taper, double alpha_root, double washout, double a0, size_t n, double *work, size_t work_len, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_lifting_line_f32(float aspect_ratio, float taper, float alpha_root, float washout, float a0, size_t n, float *work, size_t work_len, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `aspect_ratio` | `double` | none | Span squared divided by area. | above 0, finite |
  | `taper` | `double` | none | Tip chord divided by root chord. | 0 to 10 |
  | `alpha_root` | `double` | radian | Angle of attack at the wing root. | finite |
  | `washout` | `double` | radian | Twist that lowers the tip angle. A positive value lowers the tip. | finite |
  | `a0` | `double` | per radian | Lift slope of the wing section. A thin airfoil has about 6.28. | above 0, finite |
  | `n` | `size_t` | none | Number of points along the half span. | whole number, 1 to 500 |
  | `work` | `double *` | none | Work buffer. Not null. The caller owns it. The call overwrites it. | see `work_len` |
  | `work_len` | `size_t` | none | Number of values in `work`. | at least `n * (n + 1)` |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 3 value(s) to `out`, in this order: `out[0]` = CL, `out[1]` = CDi, `out[2]` = e. three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is not a finite number or is out of range, `work` is too short, the equations have no single answer, or the result is not finite (for example when the lift is zero, so the efficiency has no value).
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
  - `RM_AEROBASIC_SINGULAR`: The linear equations have no single answer. Check the geometry, for example repeated points, a zero chord or a flat wing.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.
- **Example:**

  ```c
  double work[20];
  double out[3];
  int32_t code = rm_aerobasic_lifting_line(8, 0.5, 0.05, 0, 6.2832, 4, work, 20, out, NULL);
  printf("code %d, CL %.15g CDi %.15g e %.15g\n", (int)code, out[0], out[1], out[2]);
  ```

  ```text
  code 0, CL 0.249544239423813 CDi 0.00251421596024164 e 0.985490992518679
  ```

### `elliptic_wing`

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

- **Call:**

  ```c
  int32_t rm_aerobasic_elliptic_wing(double aspect_ratio, double a0, double alpha, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_elliptic_wing_f32(float aspect_ratio, float a0, float alpha, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `aspect_ratio` | `double` | none | Span squared divided by area. | above 0, finite |
  | `a0` | `double` | per radian | Lift slope of the wing section. A thin airfoil has about 6.28. | above 0, finite |
  | `alpha` | `double` | radian | Angle of attack. | finite |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 2 value(s) to `out`, in this order: `out[0]` = CL, `out[1]` = CDi. two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `aspect_ratio` or `a0` is not a finite number above 0, `alpha` is not finite, or a result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.
- **Example:**

  ```c
  double out[2];
  int32_t code = rm_aerobasic_elliptic_wing(8, 6.2832, 0.05, out, NULL);
  printf("code %d, CL %.15g CDi %.15g\n", (int)code, out[0], out[1]);
  ```

  ```text
  code 0, CL 0.251327882457217 CDi 0.0025132835262813
  ```

### `vlm`

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

- **Call:**

  ```c
  int32_t rm_aerobasic_vlm(double aspect_ratio, double taper, double sweep, double alpha, size_t n, double *work, size_t work_len, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_vlm_f32(float aspect_ratio, float taper, float sweep, float alpha, size_t n, float *work, size_t work_len, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `aspect_ratio` | `double` | none | Span squared divided by area. | above 0, finite |
  | `taper` | `double` | none | Tip chord divided by root chord. | 0 to 10 |
  | `sweep` | `double` | radian | Angle at which the wing leans back. | -1.4 to 1.4 |
  | `alpha` | `double` | radian | Angle of attack. | finite |
  | `n` | `size_t` | none | Number of strips along the span. | even whole number, 2 to 500 |
  | `work` | `double *` | none | Work buffer. Not null. The caller owns it. The call overwrites it. | see `work_len` |
  | `work_len` | `size_t` | none | Number of values in `work`. | at least `n * (n + 1)` |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 2 value(s) to `out`, in this order: `out[0]` = CL, `out[1]` = CDi. two numbers with no unit: the lift coefficient and the induced drag coefficient.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is not a finite number or is out of range, `n` is odd, `work` is too short, the equations have no single answer, or a result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
  - `RM_AEROBASIC_SINGULAR`: The linear equations have no single answer. Check the geometry, for example repeated points, a zero chord or a flat wing.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.
- **Example:**

  ```c
  double work[72];
  double out[2];
  int32_t code = rm_aerobasic_vlm(8, 0.5, 0.3, 0.05, 8, work, 72, out, NULL);
  printf("code %d, CL %.15g CDi %.15g\n", (int)code, out[0], out[1]);
  ```

  ```text
  code 0, CL 0.243715104791212 CDi 0.00210770467966091
  ```

### `solve_dense`

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

- **Call:**

  ```c
  int32_t rm_aerobasic_solve_dense(double *a, size_t a_len, size_t n, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_solve_dense_f32(float *a, size_t a_len, size_t n, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `a` | `double *` | none | Equations: `n` rows of `n` coefficients and the right-hand side. Not null. The call overwrites it. | `a_len` is `n * (n + 1)` |
  | `a_len` | `size_t` | none | Number of values in `a`. | equal to `n * (n + 1)` |
  | `n` | `size_t` | none | Number of unknowns. | whole number, 1 or more |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | `n` values |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. `out[0]` to `out[n - 1]` are the unknowns. The call overwrites `a`.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. `n` is 0, the length of `a` is not `n * (n + 1)`, a number is not finite, the equations have no single answer, or a result is not finite.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
  - `RM_AEROBASIC_SINGULAR`: The linear equations have no single answer. Check the geometry, for example repeated points, a zero chord or a flat wing.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It uses Gaussian elimination with row swaps.
- **Example:**

  ```c
  double a[6] = {2.0, 1.0, 5.0, 1.0, 3.0, 10.0};
  double out[2];
  int32_t code = rm_aerobasic_solve_dense(a, 6, 2, out, NULL);
  printf("code %d, solution %.15g %.15g\n", (int)code, out[0], out[1]);
  ```

  ```text
  code 0, solution 1 3
  ```

### `impact_pressure_gamma`

**In plain words:** Gives the impact pressure `qc = Pt - P` for a ratio of specific heats `gamma`.

- **Call:**

  ```c
  int32_t rm_aerobasic_impact_pressure_gamma(double mach, double static_pressure, double gamma, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_impact_pressure_gamma_f32(float mach, float static_pressure, float gamma, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `gamma` | `double` | none | Ratio of specific heats of the gas. | above 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the impact pressure in Pa.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Isentropic stagnation in the subsonic case and the normal shock in the supersonic case.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_impact_pressure_gamma(0.8, 26436.0, 1.4, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 13861.4524926924
  ```

### `impact_pressure`

**In plain words:** Gives the impact pressure `qc = Pt - P` of air.

- **Call:**

  ```c
  int32_t rm_aerobasic_impact_pressure(double mach, double static_pressure, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_impact_pressure_f32(float mach, float static_pressure, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the impact pressure in Pa.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** The same as the gamma form with gamma 1.4.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_impact_pressure(0.8, 26436.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 13861.4524926924
  ```

### `mach_from_impact_pressure_gamma`

**In plain words:** Gives the Mach number from the impact pressure, for a ratio of specific heats `gamma`.

- **Call:**

  ```c
  int32_t rm_aerobasic_mach_from_impact_pressure_gamma(double qc, double static_pressure, double gamma, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_mach_from_impact_pressure_gamma_f32(float qc, float static_pressure, float gamma, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `qc` | `double` | Pa | Impact pressure (pitot pressure minus static pressure). | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `gamma` | `double` | none | Ratio of specific heats of the gas. | above 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Mach number.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** A closed form in the subsonic case and a bisection in the supersonic case.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_mach_from_impact_pressure_gamma(9000.0, 26436.0, 1.4, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 0.660752086389986
  ```

### `mach_from_impact_pressure`

**In plain words:** Gives the Mach number from the impact pressure of air.

- **Call:**

  ```c
  int32_t rm_aerobasic_mach_from_impact_pressure(double qc, double static_pressure, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_mach_from_impact_pressure_f32(float qc, float static_pressure, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `qc` | `double` | Pa | Impact pressure (pitot pressure minus static pressure). | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Mach number.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** The same as the gamma form with gamma 1.4.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_mach_from_impact_pressure(9000.0, 26436.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 0.660752086389986
  ```

### `cas_from_mach`

**In plain words:** Gives the calibrated airspeed from the Mach number and the static pressure.

- **Call:**

  ```c
  int32_t rm_aerobasic_cas_from_mach(double mach, double static_pressure, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_cas_from_mach_f32(float mach, float static_pressure, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the calibrated airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** The speed at sea level that gives the same impact pressure.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_cas_from_mach(0.8, 26436.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 146.984377336469
  ```

### `mach_from_cas`

**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.

- **Call:**

  ```c
  int32_t rm_aerobasic_mach_from_cas(double cas, double static_pressure, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_mach_from_cas_f32(float cas, float static_pressure, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `cas` | `double` | m/s | Calibrated airspeed. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Mach number.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** The inverse of cas_from_mach.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_mach_from_cas(200.0, 26436.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 1.05055470351109
  ```

### `tas_from_mach`

**In plain words:** Gives the true airspeed `TAS = M sqrt(g R T)`.

- **Call:**

  ```c
  int32_t rm_aerobasic_tas_from_mach(double mach, double temperature, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_tas_from_mach_f32(float mach, float temperature, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `temperature` | `double` | K | Static air temperature. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the true airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Mach number times the speed of sound.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_tas_from_mach(0.8, 223.15, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 239.570616212554
  ```

### `mach_from_tas`

**In plain words:** Gives the Mach number from the true airspeed.

- **Call:**

  ```c
  int32_t rm_aerobasic_mach_from_tas(double tas, double temperature, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_mach_from_tas_f32(float tas, float temperature, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `tas` | `double` | m/s | True airspeed. | 0 or more |
  | `temperature` | `double` | K | Static air temperature. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Mach number.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** The inverse of tas_from_mach.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_mach_from_tas(240.0, 223.15, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 0.801433844581556
  ```

### `cas_from_tas`

**In plain words:** Gives the calibrated airspeed from the true airspeed.

- **Call:**

  ```c
  int32_t rm_aerobasic_cas_from_tas(double tas, double static_pressure, double temperature, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_cas_from_tas_f32(float tas, float static_pressure, float temperature, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `tas` | `double` | m/s | True airspeed. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `temperature` | `double` | K | Static air temperature. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the calibrated airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** True airspeed to Mach number, then to calibrated airspeed.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_cas_from_tas(240.0, 26436.0, 223.15, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 147.275187808473
  ```

### `tas_from_cas`

**In plain words:** Gives the true airspeed from the calibrated airspeed.

- **Call:**

  ```c
  int32_t rm_aerobasic_tas_from_cas(double cas, double static_pressure, double temperature, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_tas_from_cas_f32(float cas, float static_pressure, float temperature, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `cas` | `double` | m/s | Calibrated airspeed. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `temperature` | `double` | K | Static air temperature. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the true airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Calibrated airspeed to Mach number, then to true airspeed.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_tas_from_cas(200.0, 26436.0, 223.15, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 314.602547106435
  ```

### `eas_from_mach`

**In plain words:** Gives the equivalent airspeed `EAS = a0 M sqrt(P/P0)`.

- **Call:**

  ```c
  int32_t rm_aerobasic_eas_from_mach(double mach, double static_pressure, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_eas_from_mach_f32(float mach, float static_pressure, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the equivalent airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Sea-level speed of sound times Mach times the square root of the pressure ratio.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_eas_from_mach(0.8, 26436.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 139.054158651254
  ```

### `eas_from_tas`

**In plain words:** Gives the equivalent airspeed `EAS = TAS sqrt(rho/rho0)`.

- **Call:**

  ```c
  int32_t rm_aerobasic_eas_from_tas(double tas, double density, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_eas_from_tas_f32(float tas, float density, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `tas` | `double` | m/s | True airspeed. | 0 or more |
  | `density` | `double` | kg/m^3 | Air density. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the equivalent airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** True airspeed times the square root of the density ratio.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_eas_from_tas(240.0, 0.4135, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 139.437986836764
  ```

### `tas_from_eas`

**In plain words:** Gives the true airspeed from the equivalent airspeed, `TAS = EAS sqrt(rho0/rho)`.

- **Call:**

  ```c
  int32_t rm_aerobasic_tas_from_eas(double eas, double density, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_tas_from_eas_f32(float eas, float density, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `eas` | `double` | m/s | Equivalent airspeed. | 0 or more |
  | `density` | `double` | kg/m^3 | Air density. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the true airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** The inverse of eas_from_tas.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_tas_from_eas(150.0, 0.4135, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 258.179286840566
  ```

### `eas_from_cas`

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.

- **Call:**

  ```c
  int32_t rm_aerobasic_eas_from_cas(double cas, double static_pressure, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_eas_from_cas_f32(float cas, float static_pressure, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `cas` | `double` | m/s | Calibrated airspeed. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the equivalent airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Calibrated airspeed to Mach number, then to equivalent airspeed.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_eas_from_cas(200.0, 26436.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 182.605000517315
  ```

### `dynamic_pressure_gamma`

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` for a ratio of specific heats `gamma`.

- **Call:**

  ```c
  int32_t rm_aerobasic_dynamic_pressure_gamma(double mach, double static_pressure, double gamma, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_dynamic_pressure_gamma_f32(float mach, float static_pressure, float gamma, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `gamma` | `double` | none | Ratio of specific heats of the gas. | above 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the dynamic pressure in Pa.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Half of gamma times the static pressure times the Mach number squared.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_dynamic_pressure_gamma(0.8, 26436.0, 1.4, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 11843.328
  ```

### `dynamic_pressure`

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` of air.

- **Call:**

  ```c
  int32_t rm_aerobasic_dynamic_pressure(double mach, double static_pressure, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_dynamic_pressure_f32(float mach, float static_pressure, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the dynamic pressure in Pa.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** The same as the gamma form with gamma 1.4.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_dynamic_pressure(0.8, 26436.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 11843.328
  ```

### `dynamic_pressure_from_tas`

**In plain words:** Gives the dynamic pressure `q = rho V^2 / 2`.

- **Call:**

  ```c
  int32_t rm_aerobasic_dynamic_pressure_from_tas(double tas, double density, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_dynamic_pressure_from_tas_f32(float tas, float density, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `tas` | `double` | m/s | True airspeed. | 0 or more |
  | `density` | `double` | kg/m^3 | Air density. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the dynamic pressure in Pa.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Half of the density times the speed squared.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_dynamic_pressure_from_tas(240.0, 0.4135, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 11908.8
  ```

### `compressibility_ratio`

**In plain words:** Gives the compressibility ratio `qc / q` of air (1 at Mach 0).

- **Call:**

  ```c
  int32_t rm_aerobasic_compressibility_ratio(double mach, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_compressibility_ratio_f32(float mach, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the ratio, no unit.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It is 1 at Mach 0 and grows with the Mach number.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_compressibility_ratio(0.8, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 1.17040180705055
  ```

### `total_temperature`

**In plain words:** Gives the total temperature `T (1 + r (g-1)/2 M^2)` of air.

- **Call:**

  ```c
  int32_t rm_aerobasic_total_temperature(double static_temperature, double mach, double recovery_factor, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_total_temperature_f32(float static_temperature, float mach, float recovery_factor, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `static_temperature` | `double` | K | Static temperature. | above 0 |
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `recovery_factor` | `double` | none | Recovery factor of the probe. | 0 to 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the total temperature in K.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Static temperature times one plus the recovery factor times 0.2 Mach squared.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_total_temperature(223.15, 0.8, 1.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 251.7132
  ```

### `static_temperature`

**In plain words:** Gives the static temperature from the total temperature, `T = Tt / (1 + r (g-1)/2 M^2)`.

- **Call:**

  ```c
  int32_t rm_aerobasic_static_temperature(double total_temperature, double mach, double recovery_factor, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_static_temperature_f32(float total_temperature, float mach, float recovery_factor, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `total_temperature` | `double` | K | Total temperature. | above 0 |
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `recovery_factor` | `double` | none | Recovery factor of the probe. | 0 to 1 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the static temperature in K.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** The inverse of total_temperature.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_static_temperature(256.0, 0.8, 1.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 226.950354609929
  ```

### `knots_to_ms`

**In plain words:** Gives metres per second from knots (1852/3600, exact).

- **Call:**

  ```c
  int32_t rm_aerobasic_knots_to_ms(double knots, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_knots_to_ms_f32(float knots, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `knots` | `double` | kn | Speed in knots. | finite |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the speed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Multiplies by 1852 and divides by 3600.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_knots_to_ms(100.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 51.4444444444444
  ```

### `feet_to_m`

**In plain words:** Gives metres from feet (0.3048, exact).

- **Call:**

  ```c
  int32_t rm_aerobasic_feet_to_m(double feet, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_feet_to_m_f32(float feet, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `feet` | `double` | ft | Length in feet. | finite |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the length in m.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Multiplies by 0.3048.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_feet_to_m(30000.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 9144
  ```

### `impact_pressure_at_altitude`

**In plain words:** Gives the impact pressure of air at a standard altitude. See [`impact_pressure`].

- **Call:**

  ```c
  int32_t rm_aerobasic_impact_pressure_at_altitude(double mach, double altitude, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_impact_pressure_at_altitude_f32(float mach, float altitude, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `altitude` | `double` | m | Geopotential altitude in the standard atmosphere. | inside the range of the atmosphere functions |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the impact pressure in Pa.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It reads the static pressure of the standard atmosphere, then calls impact_pressure.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_impact_pressure_at_altitude(0.8, 9144.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 15777.1749917116
  ```

### `cas_from_mach_at_altitude`

**In plain words:** Gives the calibrated airspeed of air at a standard altitude. See [`cas_from_mach`].

- **Call:**

  ```c
  int32_t rm_aerobasic_cas_from_mach_at_altitude(double mach, double altitude, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_cas_from_mach_at_altitude_f32(float mach, float altitude, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `altitude` | `double` | m | Geopotential altitude in the standard atmosphere. | inside the range of the atmosphere functions |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the calibrated airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It reads the static pressure of the standard atmosphere, then calls cas_from_mach.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_cas_from_mach_at_altitude(0.8, 9144.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 156.338098684063
  ```

### `mach_from_cas_at_altitude`

**In plain words:** Gives the Mach number from the calibrated airspeed at a standard altitude.

- **Call:**

  ```c
  int32_t rm_aerobasic_mach_from_cas_at_altitude(double cas, double altitude, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_mach_from_cas_at_altitude_f32(float cas, float altitude, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `cas` | `double` | m/s | Calibrated airspeed. | 0 or more |
  | `altitude` | `double` | m | Geopotential altitude in the standard atmosphere. | inside the range of the atmosphere functions |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Mach number.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It reads the static pressure of the standard atmosphere, then calls mach_from_cas.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_mach_from_cas_at_altitude(200.0, 9144.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 0.997307670956425
  ```

### `tas_from_mach_at_altitude`

**In plain words:** Gives the true airspeed from the Mach number at a standard altitude.

- **Call:**

  ```c
  int32_t rm_aerobasic_tas_from_mach_at_altitude(double mach, double altitude, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_tas_from_mach_at_altitude_f32(float mach, float altitude, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `altitude` | `double` | m | Geopotential altitude in the standard atmosphere. | inside the range of the atmosphere functions |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the true airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It reads the temperature of the standard atmosphere, then calls tas_from_mach.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_tas_from_mach_at_altitude(0.8, 9144.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 242.53894215749
  ```

### `tas_from_cas_at_altitude`

**In plain words:** Gives the true airspeed from the calibrated airspeed at a standard altitude.

- **Call:**

  ```c
  int32_t rm_aerobasic_tas_from_cas_at_altitude(double cas, double altitude, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_tas_from_cas_at_altitude_f32(float cas, float altitude, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `cas` | `double` | m/s | Calibrated airspeed. | 0 or more |
  | `altitude` | `double` | m | Geopotential altitude in the standard atmosphere. | inside the range of the atmosphere functions |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the true airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It reads pressure and temperature of the standard atmosphere, then calls tas_from_cas.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_tas_from_cas_at_altitude(200.0, 9144.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 302.357434399152
  ```

### `cas_from_tas_at_altitude`

**In plain words:** Gives the calibrated airspeed from the true airspeed at a standard altitude.

- **Call:**

  ```c
  int32_t rm_aerobasic_cas_from_tas_at_altitude(double tas, double altitude, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_cas_from_tas_at_altitude_f32(float tas, float altitude, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `tas` | `double` | m/s | True airspeed. | 0 or more |
  | `altitude` | `double` | m | Geopotential altitude in the standard atmosphere. | inside the range of the atmosphere functions |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the calibrated airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It reads pressure and temperature of the standard atmosphere, then calls cas_from_tas.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_cas_from_tas_at_altitude(240.0, 9144.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 154.544548258017
  ```

### `eas_from_cas_at_altitude`

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed at a standard altitude.

- **Call:**

  ```c
  int32_t rm_aerobasic_eas_from_cas_at_altitude(double cas, double altitude, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_eas_from_cas_at_altitude_f32(float cas, float altitude, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `cas` | `double` | m/s | Calibrated airspeed. | 0 or more |
  | `altitude` | `double` | m | Geopotential altitude in the standard atmosphere. | inside the range of the atmosphere functions |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the equivalent airspeed in m/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It reads the static pressure of the standard atmosphere, then calls eas_from_cas.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_eas_from_cas_at_altitude(200.0, 9144.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 184.941086644872
  ```

### `dynamic_pressure_at_altitude`

**In plain words:** Gives the dynamic pressure of air at a standard altitude. See [`dynamic_pressure`].

- **Call:**

  ```c
  int32_t rm_aerobasic_dynamic_pressure_at_altitude(double mach, double altitude, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_dynamic_pressure_at_altitude_f32(float mach, float altitude, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `altitude` | `double` | m | Geopotential altitude in the standard atmosphere. | inside the range of the atmosphere functions |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the dynamic pressure in Pa.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** It reads the static pressure of the standard atmosphere, then calls dynamic_pressure.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_dynamic_pressure_at_altitude(0.8, 9144.0, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 13480.135536932
  ```

### `sutherland_viscosity`

**In plain words:** Gives the dynamic viscosity from Sutherland's law.

- **Call:**

  ```c
  int32_t rm_aerobasic_sutherland_viscosity(double t, double mu_ref, double t_ref, double s, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_sutherland_viscosity_f32(float t, float mu_ref, float t_ref, float s, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `t` | `double` | K | Temperature. | above 0 |
  | `mu_ref` | `double` | Pa s | Reference viscosity. | above 0 |
  | `t_ref` | `double` | K | Reference temperature. | above 0 |
  | `s` | `double` | K | Sutherland temperature. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the dynamic viscosity in Pa s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** mu = mu_ref (t/t_ref)^1.5 (t_ref + s)/(t + s). You give the constants of your gas.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_sutherland_viscosity(250.0, 1.716e-05, 273.15, 110.4, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 1.59905239435734e-05
  ```

### `kinematic_viscosity`

**In plain words:** Gives the kinematic viscosity `nu = mu / rho`.

- **Call:**

  ```c
  int32_t rm_aerobasic_kinematic_viscosity(double mu, double density, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_kinematic_viscosity_f32(float mu, float density, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mu` | `double` | Pa s | Dynamic viscosity. | above 0 |
  | `density` | `double` | kg/m^3 | Air density. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the kinematic viscosity in m^2/s.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** The dynamic viscosity divided by the density.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_kinematic_viscosity(1.6e-05, 0.4135, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 3.86940749697703e-05
  ```

### `reynolds_number`

**In plain words:** Gives the Reynolds number `rho V L / mu`.

- **Call:**

  ```c
  int32_t rm_aerobasic_reynolds_number(double density, double speed, double length, double mu, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_reynolds_number_f32(float density, float speed, float length, float mu, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `density` | `double` | kg/m^3 | Air density. | above 0 |
  | `speed` | `double` | m/s | Speed. | 0 or more |
  | `length` | `double` | m | Reference length. | above 0 |
  | `mu` | `double` | Pa s | Dynamic viscosity. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Reynolds number, no unit.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Density times speed times length divided by the viscosity.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_reynolds_number(0.4135, 240.0, 1.5, 1.6e-05, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 9303750
  ```

### `reynolds_per_length`

**In plain words:** Gives the Reynolds number per metre of air, `rho V / mu`, from the Mach number.

- **Call:**

  ```c
  int32_t rm_aerobasic_reynolds_per_length(double mach, double static_pressure, double temperature, double mu, double *out, RmAerobasicErrorDetail *detail);
  int32_t rm_aerobasic_reynolds_per_length_f32(float mach, float static_pressure, float temperature, float mu, float *out, RmAerobasicErrorDetail *detail);
  ```
- **Inputs:** the last argument is `detail`. The pointer arguments are in the table.

  | Name | Type | Unit | Meaning | Limits |
  |---|---|---|---|---|
  | `mach` | `double` | none | Mach number. | 0 or more |
  | `static_pressure` | `double` | Pa | Static pressure of the air. | above 0 |
  | `temperature` | `double` | K | Static air temperature. | above 0 |
  | `mu` | `double` | Pa s | Dynamic viscosity. | above 0 |
  | `out` | `double *` | none | Your buffer for the result. Not null. The caller owns it. | at least the number of values in the Result |
  | `detail` | `RmAerobasicErrorDetail *` | none | Error detail record. May be null. The caller owns it. | null or a valid pointer |
- **Result:** Return code. The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Reynolds number per metre, in 1/m.
- **Errors:** the call returns a code that is not 0, and writes nothing to `out`. An input is out of range or is not a finite number.
  - `RM_AEROBASIC_NOT_FINITE`: An input or a result is not a finite number (NaN or infinity). Give finite numbers. If a result is not finite, change the inputs so that it has a value.
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the input. The error field names the argument.
- **Single precision:** the `_f32` form takes `float` in place of `double` for every real argument and buffer. The meaning is the same.
- **Method:** Density from the ideal gas law, speed from the Mach number and the temperature.
- **Example:**

  ```c
  double out[1];
  int32_t code = rm_aerobasic_reynolds_per_length(0.8, 26436.0, 223.15, 1.6e-05, out, NULL);
  printf("code %d, value %.15g\n", (int)code, out[0]);
  ```

  ```text
  code 0, value 6179455.65864609
  ```

## More functions

The sections below describe the functions that this package has and that the sections above do not cover. The words after "In plain words" are the same as in [docs/pages/functions.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/functions.md).

### `vlm_general`

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**Call:** `int32_t rm_aerobasic_vlm_general(double aspect_ratio, double taper, double sweep, double alpha, size_t strips, size_t rows, int32_t spacing, double dihedral, const double *camber_slope, size_t camber_slope_len, const double *moment_ref, double *work, size_t work_len, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** - `aspect_ratio`, `taper`, `sweep`, `alpha`: as in `vlm`. - `strips`: an even number from 2 to 100. `rows`: from 1 to 8 (`strips * rows` at most 200). - `options`: `spacing` (`Equal` or `Cosine`), `dihedral` in radians (from -1.2 to 1.2), `camber_slope` (empty, or the slope of the camber line at each control point, `strips * rows` numbers from -1 to 1) and `moment_ref` (the point `[x, z]` of the moment, span is 2). - `work`: a work buffer of at least `N * (N + 1)` numbers, `N = strips * rows`.

**Result:** three numbers with no unit: lift coefficient, induced drag coefficient and pitching moment coefficient (nose up is positive, reference chord is area divided by span).

**Errors:** an input is out of range (the error names it), the equations have no single answer, or a result is not finite.

**Method:** One horseshoe vortex on each panel; the Biot-Savart law gives the influence; the flow must not pass through the surface at each control point. The derivation is in the module doc.

### `lifting_line_general`

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

**Call:** `int32_t rm_aerobasic_lifting_line_general(double aspect_ratio, double taper, const double *alpha, size_t alpha_len, double a0, double *work, size_t work_len, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** Finite aspect ratio greater than zero; tip/root chord ratio from 0 to 10; 1 to 500 finite angles in radians; finite section lift slope greater than zero per radian. For angle index `j`, the span position is `y/b = -cos(pi*(j+1)/(n+1))/2`. Give a work buffer of at least `n*(n+1)` numbers.

**Result:** `[CL, CDi, Cl]`, three numbers with no units: lift, induced drag and rolling moment divided by dynamic pressure, wing area and span. Zero loading gives three zeros.

**Errors:** An input that is not finite or is out of range gives the error of the language.

**Method:** All sine terms of the unswept lifting-line equation. The section lift changes linearly with effective angle. Angles are relative to each section's zero-lift angle.

### `lifting_line_nonlinear`

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

**Call:** `int32_t rm_aerobasic_lifting_line_nonlinear(double aspect_ratio, double taper, const double *alpha, size_t alpha_len, double (*section)(size_t, double, void *), void *context, double damping, double tolerance, uint32_t max_steps, double *work, size_t work_len, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** The wing and angle inputs follow `lifting_line_general`. The section function takes a point index and effective angle in radians and returns section lift with no units. Give `[damping, tolerance]`: damping greater than zero and at most 1, and a positive tolerance, both finite. The tolerance is the largest allowed difference in circulation divided by `2*b*U`. Give a positive step limit and a work buffer of at least `2*n` numbers.

**Result:** `[CL, CDi, Cl]`, with the same units and signs as `lifting_line_general`.

**Errors:** An input that is not finite or is out of range gives the error of the language.

**Method:** Starts from zero circulation and uses damped updates of the full sine series. It checks the difference before damping. Sweep and section data tables are outside this function.

### `naca5_reflex_camber`

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

**Call:** `int32_t rm_aerobasic_naca5_reflex_camber(int32_t designation, double design_cl, double x, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** `designation` (221, 231, 241 or 251), `design_cl` (no unit, above 0, at most 2), `x` (fraction of the chord, 0 to 1).

**Result:** two numbers: the height in chord units and the slope.

**Errors:** an input is out of range or not finite. `naca5_reflex_constants` gives `m`, `k1` and `k2/k1`; `naca5_reflex_surface` gives the upper and lower points.

**Method:** The method is the one of docs/pages/functions.md.

### `naca6_mean_line`

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

**Call:** `int32_t rm_aerobasic_naca6_mean_line(double a, double design_cl, double x, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** `a` (0 up to but not 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1, fraction of the chord).

**Result:** two numbers: the height in chord units and the slope. `naca6_mean_line_g_h` gives the constants `g` and `h`.

**Errors:** an input is out of range or not finite.

**Method:** The method is the one of docs/pages/functions.md.

### `naca6_thickness`

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Call:** `int32_t rm_aerobasic_naca6_thickness(int32_t family, double t, double x, double *out, RmAerobasicErrorDetail *detail);` The single precision twin is `rm_aerobasic_naca6_thickness_f32`.

**Inputs:** `family` (63, 64, 65 or 66), `t` (0.06 to 0.21, thickness over chord), `x` (0 to 1, fraction of the chord).

**Result:** two numbers: `y` and the slope, in chord units.

**Errors:** an input is out of range or not finite, or the family is not 63, 64, 65 or 66.

**Method:** The method is the one of docs/pages/functions.md.

### `naca6_thickness_max`

**In plain words:** Gives the chord place of the largest thickness of a 6-series family.

**Call:** `int32_t rm_aerobasic_naca6_thickness_max(int32_t family, double *out, RmAerobasicErrorDetail *detail);` The single precision twin is `rm_aerobasic_naca6_thickness_max_f32`.

**Inputs:** `family` (63, 64, 65 or 66).

**Result:** one number, in chord units.

**Errors:** an input is out of range or not finite, or the family is not 63, 64, 65 or 66.

**Method:** The method is the one of docs/pages/functions.md.

### `naca6_leading_edge_radius`

**In plain words:** Gives the leading edge radius (chord units) of a 6-series section of thickness `t` (0.06 to 0.21).

**Call:** `int32_t rm_aerobasic_naca6_leading_edge_radius(int32_t family, double t, double *out, RmAerobasicErrorDetail *detail);` The single precision twin is `rm_aerobasic_naca6_leading_edge_radius_f32`.

**Inputs:** `family` (63, 64, 65 or 66), `t` (0.06 to 0.21).

**Result:** one number, in chord units.

**Errors:** an input is out of range or not finite, or the family is not 63, 64, 65 or 66.

**Method:** The method is the one of docs/pages/functions.md.

### `naca6_surface`

**In plain words:** Gives upper and lower surface points `[xu, yu, xl, yl]` of a 6-series section with the mean line of `naca6_mean_line`.

**Call:** `int32_t rm_aerobasic_naca6_surface(int32_t family, double t, double a, double design_cl, double x, double *out, RmAerobasicErrorDetail *detail);` The single precision twin is `rm_aerobasic_naca6_surface_f32`.

**Inputs:** `family`, `t` (0.06 to 0.21), `a` (0 to 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1).

**Result:** four numbers: `xu`, `yu`, `xl`, `yl`, in chord units.

**Errors:** an input is out of range or not finite, or the family is not 63, 64, 65 or 66.

**Method:** The method is the one of docs/pages/functions.md.

### `kp_delta_star_ratio`

**In plain words:** Gives the displacement thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `int32_t rm_aerobasic_kp_delta_star_ratio(double lambda, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** `lambda`, the pressure-gradient number, from -12 to 12 (no unit).

**Result:** one number, the ratio of the displacement thickness to the layer thickness (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `kp_theta_ratio`

**In plain words:** Gives the momentum thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `int32_t rm_aerobasic_kp_theta_ratio(double lambda, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** `lambda`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `kp_wall_shear_parameter`

**In plain words:** Gives the wall shear of the Karman-Pohlhausen profile as a number without unit.

**Call:** `int32_t rm_aerobasic_kp_wall_shear_parameter(double lambda, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** `lambda`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `ludwieg_tillmann_cf`

**In plain words:** Gives the skin-friction coefficient of a turbulent boundary layer from its shape factor and its momentum-thickness Reynolds number.

**Call:** `int32_t rm_aerobasic_ludwieg_tillmann_cf(double h, double re_theta, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** `h`, the shape factor, from 1.2 to 2.8 (no unit); `re_theta`, the Reynolds number from 250 to 10000 (no unit).

**Result:** one number, the skin-friction coefficient (no unit).

**Errors:** an input is out of range or not finite. The field names the bad input.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `thwaites_lambda`

**In plain words:** Gives the Thwaites pressure-gradient number from the momentum thickness, the viscosity and the change of the edge speed along the wall.

**Call:** `int32_t rm_aerobasic_thwaites_lambda(double theta, double nu, double dudx, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** `theta` in length (not negative), `nu` in length squared per time (above 0), `dudx` in 1 per time.

**Result:** one number (no unit).

**Errors:** an input is not finite, `theta` is negative or `nu` is not above 0.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `thwaites_theta`

**In plain words:** Gives the momentum thickness at the last station of a surface from the edge speed at each station.

**Call:** `int32_t rm_aerobasic_thwaites_theta(const double *x, const double *u, size_t len, double nu, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** `x` in length (first value 0, strictly increasing), `u` in length per time (above 0, same count as `x`, at least 2), `nu` in length squared per time (above 0).

**Result:** one number, the thickness at the last station, in length. This function has no measured form because its input is a list.

**Errors:** the lists differ in length or have fewer than 2 stations, `x` does not start at 0 or does not increase, `u` or `nu` is not above 0, or a value is not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `standard_atmosphere`

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**Call:** `int32_t rm_aerobasic_standard_atmosphere(double h, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** - `h`: geopotential altitude in metres, from -5000 to 84852.

**Result:** four numbers: temperature in K, pressure in Pa, density in kg/m^3, speed of sound in m/s.

**Errors:** `h` is not a finite number or is outside -5000 to 84852.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the layer equations of the 1976 standard; the base pressures are computed layer by layer.

### `geopotential_altitude`

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**Call:** `int32_t rm_aerobasic_geopotential_altitude(double z, double r0, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** - `z`: geometric altitude in metres, above `-r0`. - `r0`: earth radius in metres, above 0.

**Result:** the geopotential altitude in metres.

**Errors:** an input is not finite, `r0` is not above 0, or `z` is not above `-r0`.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the closed formula.

### `geometric_altitude`

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**Call:** `int32_t rm_aerobasic_geometric_altitude(double h, double r0, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** - `h`: geopotential altitude in metres, below `r0`. - `r0`: earth radius in metres, above 0.

**Result:** the geometric altitude in metres.

**Errors:** an input is not finite, `r0` is not above 0, or `h` is not below `r0`.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the closed formula.

### `pressure_altitude`

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**Call:** `int32_t rm_aerobasic_pressure_altitude(double p, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** - `p`: pressure in Pa, from the pressure at 84852 m to the pressure at -5000 m.

**Result:** the geopotential altitude in metres.

**Errors:** `p` is not finite or is outside the range.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the inverse of the layer pressure law.

### `density_altitude`

**In plain words:** Tells you at which altitude the standard air has a given density.

**Call:** `int32_t rm_aerobasic_density_altitude(double rho, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** - `rho`: density in kg/m^3, from the density at 84852 m to the density at -5000 m.

**Result:** the geopotential altitude in metres.

**Errors:** `rho` is not finite or is outside the range.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the inverse of the layer density law.

### `prandtl_glauert`

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**Call:** `int32_t rm_aerobasic_prandtl_glauert(double value, double mach, double *out, RmAerobasicErrorDetail *detail);`

**Inputs:** - `value`: a pressure coefficient or a lift slope, no unit. - `mach`: Mach number, at least 0 and below 1.

**Result:** the corrected value, same unit as `value`.

**Errors:** `value` is not finite, or `mach` is not in 0 to below 1.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the Prandtl-Glauert rule.


## Errors

Every calculation function returns an `int32_t` code. Zero is success.

- The low byte is the kind: `rm_aerobasic_error_kind(code)` gives it (`code & 255`).
- The upper bits are the one-based position of the C argument at fault, 0 when no argument is at fault. The zero-based position is `code / 256 - 1`.
- `rm_aerobasic_error_kind_name(code)` gives a static, zero-terminated name of the kind.

| Kind | Value | Name | Cause |
|---|---|---|---|
| `RM_AEROBASIC_OK` | 0 | `ok` | Success |
| `RM_AEROBASIC_INVALID_INPUT` | 1 | `invalid_input` | An input is out of range or a length is wrong |
| `RM_AEROBASIC_NOT_FINITE` | 2 | `not_finite` | An input or a result is not a finite number |
| `RM_AEROBASIC_NOT_CONVERGED` | 3 | `not_converged` | An internal search did not converge |
| `RM_AEROBASIC_SINGULAR` | 4 | `singular` | The equations have no single answer |
| `RM_AEROBASIC_NULL_POINTER` | 5 | `null_pointer` | A required pointer is null |
| `RM_AEROBASIC_PANIC` | 6 | `panic` | An internal panic was caught |
| `RM_AEROBASIC_UNKNOWN_ERROR` | 7 | `unknown` | An unrecognized error |

When a call fails, the library does not write to `out`.

### Detail struct

`RmAerobasicErrorDetail` is owned by the caller (208 bytes). It may be null. When `detail` is not null, every call writes it: all zero on success, and on failure:

| Field | Type | Content |
|---|---|---|
| `code` | `int32_t` | The returned code |
| `set` | `uint32_t` | Bit mask of the numeric fields that hold a value (`RM_AEROBASIC_DETAIL_*`) |
| `expected`, `found`, `index` | `uint64_t` | Integers; `index` is the iteration count of `not_converged` |
| `expected_value`, `found_value` | `double` | Real values |
| `field` | `char[32]` | Zero-terminated name of the argument at fault, or empty |
| `reason` | `char[128]` | Zero-terminated explanation |

Error texts cross the boundary only through the detail struct.

## Number types

- `double` forms calculate in double precision. `_f32` forms take and give `float`.
- `_ratio` takes `rm_ratio { int64_t num; int64_t den; }` for each real input.
  The denominator must be nonzero. Exact results are reduced `rm_ratio` values;
  overflow of either result field is an error. Other results keep the plain `double` output.
- `_i64` takes `int64_t` for each real input and gives the same output type as `_ratio`.
  Use it because C silently converts an `int64_t` to `double`, including integers above 2^53.
  An `int32_t` converts to `_i64` without loss. Rounded forms reject an integer that
  `double` cannot represent, including 2^53 + 1. This also applies to integral ratios.
- Examples: `rm_aerobasic_knots_to_ms(900, &value, NULL)` gives `463`;
  `rm_aerobasic_knots_to_ms_f32(900.0f, &single, NULL)` gives `463`;
  `rm_aerobasic_knots_to_ms_ratio((rm_ratio){900, 1}, &ratio, NULL)` gives `{463, 1}`;
  `rm_aerobasic_knots_to_ms_i64(INT64_C(900), &ratio, NULL)` gives `{463, 1}`.
  Here `value` is `double`, `single` is `float`, and `ratio` is `rm_ratio`.
  Every call returns status 0. Output storage stays unchanged on error.
- The [C number-form exclusions](c-number-form-exclusions.md) name interfaces that
  need converted list, structure or callback storage, or have no plain C binding.
  The shared [number-form index](number-forms.tsv) controls which forms exist.
- Counts and lengths are `size_t`. The flag `te` is `int32_t`.
- Angles are in radians. Airfoil lengths are in chord units. Wing geometry is in span units. The free-stream speed is 1. Lift, moment, pressure and drag coefficients have no unit.
- The caller owns every buffer. The library allocates no memory. It keeps no state between calls: a call reads only its arguments and writes only its outputs, its buffers and its detail struct. Calls from different threads are safe when their buffers, outputs and detail structs do not overlap.

## Accuracy

Every result of the library was compared with a reference. The reference evaluates the same formulas or equations with mpmath (a Python library for exact decimal arithmetic) at 60 digits. The checks cover all 18 functions in double precision and in single precision.
The report of the checks gives each function a number called `worst`. It is the largest absolute error, divided by the machine rounding step (`eps`) times a scale of the row. The largest `worst` value over all functions is 170. A value of a few units means that the error is a few rounding steps.
The tests of the repository call the C functions with the same data rows and compare each result bit for bit with the Rust result. The values are the bits of the Rust result.
These checks measure agreement with the mathematical models. They do not measure agreement with measured airfoil data. The methods assume incompressible, inviscid flow (air that does not change its density and has no friction).

## Uncertainty propagation (optional header)

Include `ricemath_aero_basic_uncertain.h` (it includes the plain header). Each `_propagate` export takes `values`, `std_devs`, an optional row-major `corr` (null: identity), the exact choices, `out` (one `rm_measured_out` for each output) and an optional row-major `out_grad` (one row for each output). New error numbers: 8 bad standard deviation, 9 bad correlation, 10 no standard deviation available. `rm_aero_basic_note_text` gives static text for a note. A partial jump needs a null `corr`; the affected outputs and every gradient row are NaN.

The same header declares `rm_aero_basic_<name>_u` and `rm_aero_basic_<name>_f32_u` for each in-scope function. Each real input is an `rm_measured` (`rm_measured_f32`) in the plain argument order; exact choices stay integers. One result is an `rm_measured_out`; several results are a struct `rm_aero_basic_<name>_result` with one `rm_measured_out` field per result in the plain order. The error detail is the last argument. A call that returns 0 can still carry a note, so the caller must inspect `note` of every output: 0 is normal, kind 1 is a near-limit warning (bits 8 to 15 hold the one-based input), kind 2 means the output has no standard deviation (value and `std_dev` are NaN). A negative, infinite or NaN `std_dev` fails with code 8 and the detail field `std_dev`; no output byte changes on an error. The values equal the plain results bit for bit and the deviations equal the `_propagate` deviations.


## Numbers with an uncertainty

Some inputs come from a measurement. A measured number has a value and a standard deviation (the usual size of its error, in the unit of the value). The C archive has a second header for this, `include/ricemath_aero_basic_uncertain.h`. It includes the plain header. A program that does not include it sees none of these declarations.

### Plain and measured calls side by side

| Plain call | Measured call |
|---|---|
| `rm_aerobasic_naca4_camber(m, p, x, out, &detail)` | `rm_aero_basic_naca4_camber_u(m, p, x, &result, &detail)` |
| `m`, `p`, `x` are `double` | `m`, `p`, `x` are `rm_measured` (`value`, `std_dev`) |
| `out` is `double[2]` | `result` has `yc` and `slope`, each an `rm_measured_out` |
| `_f32` for single precision | `_f32_u` with `rm_measured_f32` and `rm_measured_out_f32` |

The value of each measured result equals the plain result bit for bit. Exact choices (trailing edge, designation, Fourier order) stay integers. For an exact real input, give `std_dev` 0.

The uncertainty header also exports the four airspeed functions `mach_from_impact_pressure`, `cas_from_mach`, `tas_from_cas` and `total_temperature` in both measured (`rm_aero_basic_<name>_u`, `_f32_u`) and propagation (`rm_aerobasic_<name>_propagate`, `_propagate_f32`) forms.

### Standard deviations

Each `std_dev` is 0 or more and finite. A negative, infinite or NaN `std_dev` is an error: the code is 8 in its low byte (the example returns 264; test the low byte with `code & 0xff`) and the detail field is `std_dev`. A nominal value outside the range of the function is an error too, as in the plain call. When a call fails, the output memory is unchanged.

### Status and note

A status of 0 means that the call worked. It does not mean that every output is complete, so inspect `note` of each output, also when the status is 0. The low byte of `note` is the kind:

| Kind | Name | Meaning |
|---|---|---|
| 0 | `RM_AERO_BASIC_NOTE_NONE` | Normal. |
| 1 | `RM_AERO_BASIC_NOTE_NEAR_LIMIT` (`near_limit`) | A corner or an input limit is within 2 standard deviations. The result is valid. Bits 8 to 15 give the one-based input. |
| 2 | `RM_AERO_BASIC_NOTE_UNAVAILABLE` (`unavailable`) | This output has no standard deviation, because of a jump. Its `value` and `std_dev` are NaN. Other outputs of the same call keep theirs. |

A jump of the only output is an error (code 10). `rm_aero_basic_note_text(note)` gives static text for a note; do not free it. A near-limit note is a warning, not a failure.

### Checking the note

[`capi/examples/uncertain_note.c`](https://github.com/ricemath/ricemath-aero-basic/blob/main/capi/examples/uncertain_note.c) makes a plain call and a measured call, checks the status, reads the kind of each note, and shows a failed call with a bad `std_dev`:

```c
code = rm_aero_basic_naca4_camber_u(m, p, x, &res, &detail);
if (code != 0) {
  printf("failed: code %d field %s\n", (int)code, detail.field);
  return 1;
}
/* A status of 0 can still carry a note. */
if ((res.slope.note & 0xffu) == RM_AERO_BASIC_NOTE_UNAVAILABLE) {
  printf("no standard deviation: %s\n", rm_aero_basic_note_text(res.slope.note));
} else if ((res.slope.note & 0xffu) == RM_AERO_BASIC_NOTE_NEAR_LIMIT) {
  printf("warning: %s\n", rm_aero_basic_note_text(res.slope.note));
}
```

### The propagation form

Each function also has a lower-level export `rm_aerobasic_<name>_propagate` (and `_propagate_f32`). It takes arrays:

- `values`: the real inputs, in the order of the plain call.
- `std_devs`: one standard deviation for each input, in the unit of that input. Use 0 for an exact input.
- `corr`: optional correlation matrix, `n` by `n`, row-major. Null means no correlation (identity).
- the exact choices, as integers.
- `out`: one `rm_measured_out` for each output, in the order of the plain function.
- `out_grad`: optional, row-major, one row for each output and one column for each input. It holds the full derivatives of each output with respect to each input. Null means that you do not want them.

Errors are the same as for the measured calls, plus code 9 for a bad correlation matrix. A partial jump needs a null `corr`; the affected outputs and every gradient row are then NaN.

## Release notes

- **Unreleased:** this page. It has a section for each function, with plain words and examples.
- **0.1.1 (2026-12-08):** the C library: 39 functions, a header and this document. It is in this repository only, in no package registry.

The full list of changes is in [CHANGELOG.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/CHANGELOG.md).

## Help

Ask a question or report a fault on the [issues page](https://github.com/ricemath/ricemath-aero-basic/issues).

## Technical notes

### Header generator

Do not edit the header by hand. `python3 -I tools/gen_capi.py` writes it from `capi/src/lib.rs`, and `python3 -I tools/gen_capi.py --check` (a step of `tools/gate.sh`) fails when the header is not current.

### Example program

[`capi/examples/example.c`](https://github.com/ricemath/ricemath-aero-basic/blob/main/capi/examples/example.c) makes typical calls of different modules, one call that changes knots and feet to SI units with the unit helpers, and one failed call. A step of `tools/gate.sh` builds it against the static and the shared library and compares the output of both programs with the block below, so this block stays current. The examples of the function sections are tested too: `capi/tests/pages.rs` builds each one and compares its output with the block after it.

<!-- expected output of capi/examples/example.c -->
```text
version 0.1.2
naca4_thickness t=0.12 x=0.3: 0.0600172663939703
naca5_camber cl=0.3 p=0.15 x=0.25: 0.0165687213739599 -0.0220916284986132
joukowski_lift mu=(0.1,0.1) alpha=0.05: 0.964858691990419 4.03360419291089 1.94592903278954
lifting_line AR=8 taper=0.5 n=4: 0.249543773468314 0.00251420667175845 0.985490953036822
thin_naca4_f32 m=0.02 p=0.4 alpha=0.05: -0.0362547 0.541954 -0.188608 -0.0531195
tas_from_cas_at_altitude cas=250 kn altitude=35000 ft: 219.79122328888 m/s
failed call naca4_thickness t=0: code 257 kind 1 invalid_input position 0
detail field "t" reason "must be finite and greater than 0"
```

The batch functions and `batch_kernel` are available only in the Rust library.
Not in this language: batch_kernel, elliptic_wing_batch, naca4_camber_batch, naca4_thickness_batch

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
