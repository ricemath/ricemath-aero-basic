# C library of ricemath-aero-basic, for C

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github. <<cut 1716 chars by kit>>

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model g <<cut 473 chars by kit>>

The crate `capi/` (package `ricemath-aero-basic-capi`) gives 39 C functions: 18 calculation functions, each with a `double` form and a `float` form (suffix `_f32`), and three fixed functions (`rm_aerobasic_error_kind`, `rm_aerobasic_error_k <<cut 301 chars by kit>>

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

Each archive contains one folder with the same name as the archive, without its extension.
The C99 header is in `include/ricemath_aerobasic.h`.
The libraries are in `lib/`.
Linux has a shared `.so` library and a static `.a` library.
macOS has a shared `.dylib` library and a static `.a` library.
Windows has a `.dll` library and its `.dll.lib` import library.
The Windows archive also includes the static `.lib` library if the build produces it.
The folder includes `LICENSE-MIT`, `LICENSE-APACHE` and `NOTICE`.

Download all five archives and `SHA256SUMS.txt` from the same release.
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

Every name starts with `rm_aerobasic_` (functions) or `RM_AEROBASIC_` (constants). The part after the prefix is the name of the Rust function. The `double` form has no suffix. The `float` form has the suffix `_f32`. The last argument of eve <<cut 205 chars by kit>>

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
  - `RM_AEROBASIC_INVALID_INPUT`: An input is out of range, or a length or a size is wrong. Read the limits in the Inputs table and correct the i
KIT NOTE, NOT FILE CONTENT: this output was shortened by the kit; the file on disk is whole; show a part with sed -n A,Bp FILE (kit removed 52018 bytes)
