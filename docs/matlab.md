# ricemath-aero-basic for MATLAB and Octave

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#perl) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#ada) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#fortran) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#excel) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model glider, a drone wing or a wind turbine blade needs to know the outline of the wing and how much lift it gives. This library gives you the outline and the lift from a few numbers. For example, you give the thickness and the curve of a standard wing shape, and the library gives you the points of its top and bottom surface. Then you give the angle of the wing to the air, and the library tells you the lift. All the functions run without a network and without extra packages.

`ricemath-aero-basic` for MATLAB and Octave gives you 19 functions. You call them as `ricemath.aerobasic.<name>`. Each call runs the C library of this project, so the results are the same as in the other languages. The methods assume smooth, steady, incompressible air with no friction: no boundary layer and no stall.

## Install

The package works with GNU Octave 8.0.0 or newer and with MATLAB (R2018a or newer). The commands below are for Linux. The package holds a prebuilt MEX gateway (a small compiled file that connects MATLAB or Octave to the C library). The gateway is specific to your operating system, your processor type and your Octave version, so you build it from this repository.

### Install with Octave

You need Octave 8.0.0 or newer, `mkoctfile`, a C compiler, Python 3 and a Rust toolchain. Run these commands in the repository root:

```sh
nice -n 10 cargo build --offline --locked --release -j 2 -p ricemath-aero-basic-capi
mkdir -p target/matlab
CFLAGS="-std=c99 -Wall -Wextra -Werror" mkoctfile --mex \
  -Icapi/include -Imatlab/src -Imatlab/generated matlab/src/mex_core.c \
  target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm \
  -o target/matlab/ricemath_aerobasic_mex.mex
```

To use the code in the checkout without an install, start Octave in the repository root and add the folders to the path. This is the import line:

```matlab
addpath(fullfile(pwd(), 'matlab', 'src'), ...
        fullfile(pwd(), 'matlab', 'generated'), fullfile(pwd(), 'target', 'matlab'));
```

To make an Octave package, use an output folder outside the checkout. The folder above it must exist. `build_pkg` writes the archive `ricemath-aerobasic-<version>.tar.gz` there. Then `pkg install -local` installs it, and `pkg load` is the import line.

```matlab
addpath(fullfile(pwd(), 'matlab', 'pkg'));
archive = build_pkg(tempname(), fullfile(pwd(), 'target', 'matlab', ...
                                       'ricemath_aerobasic_mex.mex'));
pkg('install', '-local', archive);
pkg('load', 'ricemath-aerobasic');
r = ricemath.aerobasic.naca4_thickness(0.12, 0.3, 0);
```

To remove the package, call `pkg('uninstall', '-local', 'ricemath-aerobasic')`.

### Install with MATLAB

First build the C static library with the `cargo` command above. Then run this in MATLAB on Linux. You need a configured C compiler.

```matlab
mex('-R2018a', '-Icapi/include', '-Imatlab/src', '-Imatlab/generated', ...
    'matlab/src/mex_core.c', 'target/release/libricemath_aero_basic_capi.a', ...
    '-ldl', '-lpthread', '-lm', '-outdir', 'target/matlab', ...
    '-output', 'ricemath_aerobasic_mex');
addpath(fullfile(pwd(), 'matlab', 'src'), ...
        fullfile(pwd(), 'matlab', 'generated'), fullfile(pwd(), 'target', 'matlab'));
```

On another platform, use the compiler and the library format of that platform. MATLAB does not install Octave packages, so you rebuild the MEX file for MATLAB.

## Quick start

This program calls nine functions and prints the results. The last calls change knots and feet to SI units with the unit helpers. It is a complete program. Run it after you add the folders to the path.

<!-- example script: matlab/examples/example.m -->
```matlab
% Example calls through the C library, with both error forms available.
% Copyright (c) 2026 Kevin J. Rice
thickness = ricemath.aerobasic.naca4_thickness(0.12, 0.3, 0);
fprintf('half thickness: %.12g\n', thickness);
camber = ricemath.aerobasic.naca5_camber(0.3, 0.15, 0.25);
fprintf('mean line: %.12g %.12g\n', camber.yc, camber.slope);
lift = ricemath.aerobasic.joukowski_lift(0.1, 0.1, 0.05);
fprintf('Joukowski lift: %.12g chord: %.12g\n', lift.cl, lift.chord);
wing = ricemath.aerobasic.elliptic_wing(8, 6.28, 0.05);
fprintf('wing lift: %.12g induced drag: %.12g\n', wing.CL, wing.CDi);
thin = ricemath.aerobasic.thin_naca4(single(0.02), single(0.4), single(0.05));
fprintf('single thin airfoil lift: %.12g\n', thin.cl);
[result, err] = ricemath.aerobasic.naca4_thickness(0, 0.3, 0);
assert(isempty(result));
fprintf('error %.12g %s: %s\n', err.status, err.kind_name, err.message);
% The plain functions take SI units: change knots and feet with the unit helpers first.
cas = ricemath.aerobasic.knots_to_ms(250);
altitude = ricemath.aerobasic.feet_to_m(35000);
tas = ricemath.aerobasic.tas_from_cas_at_altitude(cas, altitude);
fprintf('true airspeed: %.12g m/s\n', tas);
```

This is the exact printed output:

<!-- expected output of matlab/examples/example.m -->
```text
half thickness: 0.060017266394
mean line: 0.016568721374 -0.0220916284986
Joukowski lift: 0.96485869199 chord: 4.03360419291
wing lift: 0.251225472122 induced drag: 0.00251123573304
single thin airfoil lift: 0.541954159737
error 257 invalid_input: invalid input t: must be finite and greater than 0
true airspeed: 219.791223289 m/s
```

To catch an error, use `try` and `catch`. The call below gives a thickness of 0, which is out of range. The error identifier tells you the kind of error.

<!-- example catch -->
```matlab
try
  ricemath.aerobasic.naca4_thickness(0, 0.3, 0);
catch ex
  fprintf('%s\n', ex.identifier);
end
```

<!-- expected output of example catch -->
```text
ricemath:aerobasic:invalid_input
```

## Functions

This table lists all functions. Each name links to its section.

| Function | Call |
|---|---|
| [`naca4_thickness`](#naca4_thickness) | `ricemath.aerobasic.naca4_thickness(t, x, te)` |
| [`naca4_camber`](#naca4_camber) | `ricemath.aerobasic.naca4_camber(m, p, x)` |
| [`naca4_surface`](#naca4_surface) | `ricemath.aerobasic.naca4_surface(m, p, t, x, te)` |
| [`naca4_thickness_max`](#naca4_thickness_max) | `ricemath.aerobasic.naca4_thickness_max(t, te)` |
| [`naca5_constants`](#naca5_constants) | `ricemath.aerobasic.naca5_constants(design_cl, p)` |
| [`naca5_camber`](#naca5_camber) | `ricemath.aerobasic.naca5_camber(design_cl, p, x)` |
| [`naca5_surface`](#naca5_surface) | `ricemath.aerobasic.naca5_surface(design_cl, p, t, x, te)` |
| [`thin_naca4`](#thin_naca4) | `ricemath.aerobasic.thin_naca4(m, p, alpha)` |
| [`thin_naca4_fourier`](#thin_naca4_fourier) | `ricemath.aerobasic.thin_naca4_fourier(m, p, n)` |
| [`joukowski_point`](#joukowski_point) | `ricemath.aerobasic.joukowski_point(mux, muy, theta)` |
| [`joukowski_lift`](#joukowski_lift) | `ricemath.aerobasic.joukowski_lift(mux, muy, alpha)` |
| [`joukowski_cp`](#joukowski_cp) | `ricemath.aerobasic.joukowski_cp(mux, muy, alpha, theta)` |
| [`naca4_nodes`](#naca4_nodes) | `ricemath.aerobasic.naca4_nodes(m, p, t, te, out_len)` |
| [`hess_smith`](#hess_smith) | `ricemath.aerobasic.hess_smith(nodes, alpha)` |
| [`lifting_line`](#lifting_line) | `ricemath.aerobasic.lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)` |
| [`elliptic_wing`](#elliptic_wing) | `ricemath.aerobasic.elliptic_wing(aspect_ratio, a0, alpha)` |
| [`vlm`](#vlm) | `ricemath.aerobasic.vlm(aspect_ratio, taper, sweep, alpha, n)` |
| [`solve_dense`](#solve_dense) | `ricemath.aerobasic.solve_dense(a, n)` |

Rules for all functions:

- Angles are in radians. Airfoil lengths are fractions of the chord. Wing geometry uses span units. The free-stream speed is 1.
- Use real `double` or `single` inputs. If any input is `single`, the call uses the single-precision C function and gives `single` results. Otherwise it gives `double`.
- A function that takes scalars also takes arrays of one common size. A scalar is repeated to fit. Each numeric field of the result has the shape of the input.
- Complex, sparse and mismatched arrays give an error.
- Two call forms work for every function: `result = f(...)` throws an error, and `[result, err] = f(...)` gives `result = []` and a struct `err`. See [Errors](#errors).
- `ricemath.aerobasic.version()` returns the version text of the library. It has no inputs and no errors.

Not in this language: naca4_thickness_batch naca4_camber_batch elliptic_wing_batch batch_kernel

### `naca4_thickness`

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Call:** `ricemath.aerobasic.naca4_thickness(t, x, te)` or `[result, err] = ricemath.aerobasic.naca4_thickness(t, x, te)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `t` | double or single scalar or array | fraction of chord | Full thickness of the airfoil. | Above 0 and at most 1. |
| `x` | double or single scalar or array | fraction of chord | Place along the chord. | 0 to 1. |
| `te` | double or single scalar or array | none | Back edge: 0 is open, 1 is closed (sharp). | 0 or 1. |

**Result:** A number: the half thickness, as a fraction of the chord.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `t` or `x` is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
thickness = ricemath.aerobasic.naca4_thickness(0.12, 0.3, 0);
fprintf('half thickness: %.12g\n', thickness);
```

Printed output:

```text
half thickness: 0.060017266394
```

**Method:** It uses the polynomial that defines the NACA thickness.

### `naca4_camber`

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `ricemath.aerobasic.naca4_camber(m, p, x)` or `[result, err] = ricemath.aerobasic.naca4_camber(m, p, x)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | double or single scalar or array | fraction of chord | Largest camber of the mean line. | 0 to 0.5. |
| `p` | double or single scalar or array | fraction of chord | Place of the largest camber. | 0 up to but not including 1. Above 0 when `m` is above 0. |
| `x` | double or single scalar or array | fraction of chord | Place along the chord. | 0 to 1. |

**Result:** A struct with two fields: `yc` (height of the mean line, fraction of chord) and `slope` (slope of the mean line, no unit, not an angle).

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
c = ricemath.aerobasic.naca4_camber(0.02, 0.4, 0.25);
fprintf('yc: %.12g slope: %.12g\n', c.yc, c.slope);
```

Printed output:

```text
yc: 0.0171875 slope: 0.0375
```

**Method:** It uses two parabolas that join at the place of the largest camber.

### `naca4_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Call:** `ricemath.aerobasic.naca4_surface(m, p, t, x, te)` or `[result, err] = ricemath.aerobasic.naca4_surface(m, p, t, x, te)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | double or single scalar or array | fraction of chord | Largest camber of the mean line. | 0 to 0.5. |
| `p` | double or single scalar or array | fraction of chord | Place of the largest camber. | 0 up to but not including 1. Above 0 when `m` is above 0. |
| `t` | double or single scalar or array | fraction of chord | Full thickness of the airfoil. | Above 0 and at most 1. |
| `x` | double or single scalar or array | fraction of chord | Place on the mean line. | 0 to 1. |
| `te` | double or single scalar or array | none | Back edge: 0 is open, 1 is closed (sharp). | 0 or 1. |

**Result:** A struct with four fields in chord units: `xu` and `yu` (top point), `xl` and `yl` (bottom point).

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `m`, `p`, `t` or `x` is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
s = ricemath.aerobasic.naca4_surface(0.02, 0.4, 0.12, 0.5, 0);
fprintf('top: %.12g %.12g\n', s.xu, s.yu);
fprintf('bottom: %.12g %.12g\n', s.xl, s.yl);
```

Printed output:

```text
top: 0.500588188715 0.0723814288308
bottom: 0.499411811285 -0.0334925399419
```

**Method:** It adds the half thickness to the mean line along the normal of the mean line.

### `naca4_thickness_max`

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Call:** `ricemath.aerobasic.naca4_thickness_max(t, te)` or `[result, err] = ricemath.aerobasic.naca4_thickness_max(t, te)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `t` | double or single scalar or array | fraction of chord | Full thickness of the airfoil. | Above 0 and at most 1. |
| `te` | double or single scalar or array | none | Back edge: 0 is open, 1 is closed (sharp). | 0 or 1. |

**Result:** A struct with two fields: `x` (place of the largest thickness, fraction of chord, about 0.3) and `value` (the half thickness there).

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `t` is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
r = ricemath.aerobasic.naca4_thickness_max(0.12, 0);
fprintf('place: %.12g half thickness: %.12g\n', r.x, r.value);
```

Printed output:

```text
place: 0.29982787807 half thickness: 0.060017273088
```

**Method:** It finds the place where the slope of the thickness is zero, with a bisection search.

### `naca5_constants`

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Call:** `ricemath.aerobasic.naca5_constants(design_cl, p)` or `[result, err] = ricemath.aerobasic.naca5_constants(design_cl, p)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `design_cl` | double or single scalar or array | none | Design lift coefficient. | Above 0 and at most 2. |
| `p` | double or single scalar or array | fraction of chord | Place of the largest camber. | 0.05 to 0.4. |

**Result:** A struct with two fields: `m` (the place where the two parts of the curve join, not the camber height) and `k1` (the scale of the curve). Both have no unit.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `design_cl` or `p` is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
k = ricemath.aerobasic.naca5_constants(0.3, 0.15);
fprintf('m: %.12g k1: %.12g\n', k.m, k.k1);
```

Printed output:

```text
m: 0.202681978192 k1: 15.9196523168
```

**Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.

### `naca5_camber`

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `ricemath.aerobasic.naca5_camber(design_cl, p, x)` or `[result, err] = ricemath.aerobasic.naca5_camber(design_cl, p, x)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `design_cl` | double or single scalar or array | none | Design lift coefficient. | Above 0 and at most 2. |
| `p` | double or single scalar or array | fraction of chord | Place of the largest camber. | 0.05 to 0.4. |
| `x` | double or single scalar or array | fraction of chord | Place along the chord. | 0 to 1. |

**Result:** A struct with two fields: `yc` (height of the mean line, fraction of chord) and `slope` (no unit).

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `design_cl`, `p` or `x` is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
c = ricemath.aerobasic.naca5_camber(0.3, 0.15, 0.25);
fprintf('yc: %.12g slope: %.12g\n', c.yc, c.slope);
```

Printed output:

```text
yc: 0.016568721374 slope: -0.0220916284986
```

**Method:** It uses the two cubic parts of the standard mean line.

### `naca5_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:** `ricemath.aerobasic.naca5_surface(design_cl, p, t, x, te)` or `[result, err] = ricemath.aerobasic.naca5_surface(design_cl, p, t, x, te)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `design_cl` | double or single scalar or array | none | Design lift coefficient. | Above 0 and at most 2. |
| `p` | double or single scalar or array | fraction of chord | Place of the largest camber. | 0.05 to 0.4. |
| `t` | double or single scalar or array | fraction of chord | Full thickness of the airfoil. | Above 0 and at most 1. |
| `x` | double or single scalar or array | fraction of chord | Place on the mean line. | 0 to 1. |
| `te` | double or single scalar or array | none | Back edge: 0 is open, 1 is closed (sharp). | 0 or 1. |

**Result:** A struct with four fields in chord units: `xu` and `yu` (top point), `xl` and `yl` (bottom point).

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `design_cl`, `p`, `t` or `x` is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
s = ricemath.aerobasic.naca5_surface(0.3, 0.15, 0.12, 0.5, 0);
fprintf('top: %.12g %.12g\n', s.xu, s.yu);
fprintf('bottom: %.12g %.12g\n', s.xl, s.yl);
```

Printed output:

```text
top: 0.501169251094 0.0639731524949
bottom: 0.498830748906 -0.0418815239963
```

**Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.

### `thin_naca4`

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:** `ricemath.aerobasic.thin_naca4(m, p, alpha)` or `[result, err] = ricemath.aerobasic.thin_naca4(m, p, alpha)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | double or single scalar or array | fraction of chord | Largest camber of the mean line. | 0 to 0.5. |
| `p` | double or single scalar or array | fraction of chord | Place of the largest camber. | 0 up to but not including 1. Above 0 when `m` is above 0. |
| `alpha` | double or single scalar or array | radian | Angle of attack. | Finite. |

**Result:** A struct with four fields, all with no unit: `alpha_l0` (angle of zero lift, radian), `cl` (lift coefficient), `cm_le` (moment coefficient about the leading edge) and `cm_c4` (moment coefficient about the quarter chord).

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `m`, `p` or `alpha` is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
r = ricemath.aerobasic.thin_naca4(0.02, 0.4, 0.05);
fprintf('zero lift angle: %.12g\n', r.alpha_l0);
fprintf('lift: %.12g\n', r.cl);
fprintf('moments: %.12g %.12g\n', r.cm_le, r.cm_c4);
```

Printed output:

```text
zero lift angle: -0.036254684421
lift: 0.54195416583
moments: -0.188608054918 -0.0531195134601
```

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

### `thin_naca4_fourier`

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Call:** `ricemath.aerobasic.thin_naca4_fourier(m, p, n)` or `[result, err] = ricemath.aerobasic.thin_naca4_fourier(m, p, n)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | double or single scalar or array | fraction of chord | Largest camber of the mean line. | 0 to 0.5. |
| `p` | double or single scalar or array | fraction of chord | Place of the largest camber. | 0 up to but not including 1. Above 0 when `m` is above 0. |
| `n` | double or single scalar or array | none | Number of the Fourier term. | A whole number from 1 to 100000. |

**Result:** A number: the coefficient, with no unit. It is 0 for a flat plate.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `m` or `p` is out of range, or `n` is 0 or above 100000. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
a1 = ricemath.aerobasic.thin_naca4_fourier(0.02, 0.4, 1);
fprintf('first coefficient: %.12g\n', a1);
```

Printed output:

```text
first coefficient: 0.0814951416009
```

**Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.

### `joukowski_point`

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Call:** `ricemath.aerobasic.joukowski_point(mux, muy, theta)` or `[result, err] = ricemath.aerobasic.joukowski_point(mux, muy, theta)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mux` | double or single scalar or array | none | Sideways offset of the circle. It sets the thickness. | 0 to 0.5. |
| `muy` | double or single scalar or array | none | Up offset of the circle. It sets the camber. | 0 to 0.5. |
| `theta` | double or single scalar or array | radian | Angle round the circle. | Finite. |

**Result:** A struct with two fields, `x` and `y`. The back edge is at x = 2, so the chord is not 1.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `mux`, `muy` or `theta` is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
pt = ricemath.aerobasic.joukowski_point(0.1, 0.1, 1);
fprintf('x: %.12g y: %.12g\n', pt.x, pt.y);
```

Printed output:

```text
x: 0.877014453642 y: 0.241519903852
```

**Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

### `joukowski_lift`

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Call:** `ricemath.aerobasic.joukowski_lift(mux, muy, alpha)` or `[result, err] = ricemath.aerobasic.joukowski_lift(mux, muy, alpha)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mux` | double or single scalar or array | none | Sideways offset of the circle. It sets the thickness. | 0 to 0.5. |
| `muy` | double or single scalar or array | none | Up offset of the circle. It sets the camber. | 0 to 0.5. |
| `alpha` | double or single scalar or array | radian | Angle of attack. | Finite. |

**Result:** A struct with three fields: `cl` (lift coefficient, no unit), `chord` (the chord, in the length scale of the map) and `gamma` (circulation). The air speed is 1.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `mux`, `muy` or `alpha` is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_converged` | The search does not converge. | Change the inputs. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
r = ricemath.aerobasic.joukowski_lift(0.1, 0.1, 0.05);
fprintf('lift: %.12g chord: %.12g circulation: %.12g\n', r.cl, r.chord, r.gamma);
```

Printed output:

```text
lift: 0.96485869199 chord: 4.03360419291 circulation: 1.94592903279
```

**Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.

### `joukowski_cp`

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Call:** `ricemath.aerobasic.joukowski_cp(mux, muy, alpha, theta)` or `[result, err] = ricemath.aerobasic.joukowski_cp(mux, muy, alpha, theta)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mux` | double or single scalar or array | none | Sideways offset of the circle. It sets the thickness. | 0 to 0.5. |
| `muy` | double or single scalar or array | none | Up offset of the circle. It sets the camber. | 0 to 0.5. |
| `alpha` | double or single scalar or array | radian | Angle of attack. | Finite. |
| `theta` | double or single scalar or array | radian | Angle round the circle. Do not use the back edge angle. | Finite. |

**Result:** A number: the pressure coefficient, with no unit. The air speed is 1.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | The result is not finite, for example at the back edge. | Use another `theta`. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
cp = ricemath.aerobasic.joukowski_cp(0.1, 0.1, 0.05, 1);
fprintf('pressure coefficient: %.12g\n', cp);
```

Printed output:

```text
pressure coefficient: -0.433055575581
```

**Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

### `naca4_nodes`

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Call:** `ricemath.aerobasic.naca4_nodes(m, p, t, te, out_len)` or `[result, err] = ricemath.aerobasic.naca4_nodes(m, p, t, te, out_len)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | double or single scalar or array | fraction of chord | Largest camber of the mean line. | 0 to 0.5. |
| `p` | double or single scalar or array | fraction of chord | Place of the largest camber. | 0 up to but not including 1. Above 0 when `m` is above 0. |
| `t` | double or single scalar or array | fraction of chord | Full thickness of the airfoil. | Above 0 and at most 1. |
| `te` | double or single scalar or array | none | Back edge: 0 is open, 1 is closed (sharp). | 0 or 1. |
| `out_len` | double or single scalar or array | none | Number of points, not panels. | `out_len - 1` is even, from 4 to 100000. |

**Result:** A column vector of `2 * out_len` numbers: x and y pairs in the order x1, y1, x2, y2, and so on. They run from the lower back edge, round the front edge, to the upper back edge. Lengths are chord fractions.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `m`, `p` or `t` is out of range, or `out_len` is a wrong length. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
nodes = ricemath.aerobasic.naca4_nodes(0.02, 0.4, 0.12, 0, 9);
fprintf('%d numbers\n', numel(nodes));
fprintf('first point: %.12g %.12g\n', nodes(1), nodes(2));
fprintf('front edge: %.12g %.12g\n', nodes(9), nodes(10));
```

Printed output:

```text
18 numbers
first point: 0.999916186047 -0.0012572092989
front edge: 0 0
```

**Method:** It puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.

### `hess_smith`

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Call:** `ricemath.aerobasic.hess_smith(nodes, alpha)` or `[result, err] = ricemath.aerobasic.hess_smith(nodes, alpha)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `nodes` | double or single real vector | chord fraction | Corner points as interleaved x and y pairs. Use the output of `naca4_nodes`, or the same order. | At least 4 points. No two next points are the same. All finite. |
| `alpha` | double or single scalar or array | radian | Angle of attack. | Finite. |

**Result:** A struct with four fields: `cl_circulation` and `cl_pressure` (lift coefficients), `cm_origin` (moment coefficient about the origin) and `cp` (a column with the pressure coefficient of each panel). The air speed is 1.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | There are fewer than 4 points, a coordinate or `alpha` is not finite, or a panel has zero length. | Check the nodes and `alpha`. |
| `ricemath:aerobasic:singular` | The equations have no single answer. | Change the inputs so that the equations are not degenerate. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
nodes = ricemath.aerobasic.naca4_nodes(0, 0.4, 0.12, 1, 41);
r = ricemath.aerobasic.hess_smith(nodes, 0.05);
fprintf('lift (circulation): %.12g\n', r.cl_circulation);
fprintf('lift (pressure): %.12g\n', r.cl_pressure);
fprintf('moment: %.12g\n', r.cm_origin);
fprintf('panels: %d first cp: %.12g\n', numel(r.cp), r.cp(1));
```

Printed output:

```text
lift (circulation): 0.350104209795
lift (pressure): 0.3446050215
moment: -0.0893449752565
panels: 40 first cp: 0.329997375184
```

**Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

### `lifting_line`

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Call:** `ricemath.aerobasic.lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)` or `[result, err] = ricemath.aerobasic.lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `aspect_ratio` | double or single scalar or array | none | Span squared divided by area. | Above 0. |
| `taper` | double or single scalar or array | none | Tip chord divided by root chord. | 0 to 10. |
| `alpha_root` | double or single scalar or array | radian | Angle of attack at the wing root. | Finite. |
| `washout` | double or single scalar or array | radian | Twist that lowers the tip angle. A positive value lowers the tip. | Finite. |
| `a0` | double or single scalar or array | per radian | Lift slope of the wing section. A thin airfoil has about 6.28. | Above 0. |
| `n` | double or single scalar or array | none | Number of points along the half span. | A whole number from 1 to 500. |

**Result:** A struct with three fields, with no unit: `CL` (lift coefficient), `CDi` (induced drag coefficient) and `e` (span efficiency).

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is not a finite number or is out of range. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:singular` | The equations have no single answer. | Change the inputs so that the equations are not degenerate. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
r = ricemath.aerobasic.lifting_line(8, 0.5, 0.05, 0.02, 6.28, 20);
fprintf('CL: %.12g CDi: %.12g e: %.12g\n', r.CL, r.CDi, r.e);
```

Printed output:

```text
CL: 0.205299098096 CDi: 0.00172073903316 e: 0.974583855788
```

**Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.

### `elliptic_wing`

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Call:** `ricemath.aerobasic.elliptic_wing(aspect_ratio, a0, alpha)` or `[result, err] = ricemath.aerobasic.elliptic_wing(aspect_ratio, a0, alpha)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `aspect_ratio` | double or single scalar or array | none | Span squared divided by area. | Above 0. |
| `a0` | double or single scalar or array | per radian | Lift slope of the wing section. A thin airfoil has about 6.28. | Above 0. |
| `alpha` | double or single scalar or array | radian | Angle of attack. | Finite. |

**Result:** A struct with two fields, with no unit: `CL` (lift coefficient) and `CDi` (induced drag coefficient). The span efficiency is exactly 1.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `aspect_ratio` or `a0` is not a finite number above 0, or `alpha` is not finite. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
w = ricemath.aerobasic.elliptic_wing(8, 6.28, 0.05);
fprintf('CL: %.12g CDi: %.12g\n', w.CL, w.CDi);
```

Printed output:

```text
CL: 0.251225472122 CDi: 0.00251123573304
```

**Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

### `vlm`

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Call:** `ricemath.aerobasic.vlm(aspect_ratio, taper, sweep, alpha, n)` or `[result, err] = ricemath.aerobasic.vlm(aspect_ratio, taper, sweep, alpha, n)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `aspect_ratio` | double or single scalar or array | none | Span squared divided by area. | Above 0. |
| `taper` | double or single scalar or array | none | Tip chord divided by root chord. | 0 to 10. |
| `sweep` | double or single scalar or array | radian | Angle at which the wing leans back. | -1.4 to 1.4. |
| `alpha` | double or single scalar or array | radian | Angle of attack. | Finite. |
| `n` | double or single scalar or array | none | Number of strips along the span. | An even whole number from 2 to 500. |

**Result:** A struct with two fields, with no unit: `CL` (lift coefficient) and `CDi` (induced drag coefficient).

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is not a finite number or is out of range, or `n` is odd. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:singular` | The equations have no single answer. | Change the inputs so that the equations are not degenerate. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
w = ricemath.aerobasic.vlm(8, 0.5, 0.3, 0.05, 8);
fprintf('CL: %.12g CDi: %.12g\n', w.CL, w.CDi);
```

Printed output:

```text
CL: 0.243715104791 CDi: 0.00210770467966
```

**Method:** It puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.

### `impact_pressure_gamma`

**In plain words:** Tells you the pressure that a pitot probe reads above the static pressure, for a gas with any ratio of specific heats. The result is the impact pressure in Pa.

**Call:** `ricemath.aerobasic.impact_pressure_gamma(mach, static_pressure, gamma)` or `[result, err] = ricemath.aerobasic.impact_pressure_gamma(mach, static_pressure, gamma)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |
| `gamma` | double or single scalar or array | none | Ratio of specific heats of the gas. | Above 1. |

**Result:** A number: the impact pressure in Pa.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.impact_pressure_gamma(0.8, 26436.0, 1.4);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 13861.4524927
```

**Method:** Isentropic stagnation in the subsonic case and the normal shock in the supersonic case.

### `impact_pressure`

**In plain words:** Tells you the pressure that a pitot probe reads above the static pressure, for air. The result is the impact pressure in Pa.

**Call:** `ricemath.aerobasic.impact_pressure(mach, static_pressure)` or `[result, err] = ricemath.aerobasic.impact_pressure(mach, static_pressure)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |

**Result:** A number: the impact pressure in Pa.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.impact_pressure(0.8, 26436.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 13861.4524927
```

**Method:** The same as the gamma form with gamma 1.4.

### `mach_from_impact_pressure_gamma`

**In plain words:** Tells you the Mach number from the impact pressure, for a gas with any ratio of specific heats. The result is the Mach number.

**Call:** `ricemath.aerobasic.mach_from_impact_pressure_gamma(qc, static_pressure, gamma)` or `[result, err] = ricemath.aerobasic.mach_from_impact_pressure_gamma(qc, static_pressure, gamma)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `qc` | double or single scalar or array | Pa | Impact pressure (pitot pressure minus static pressure). | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |
| `gamma` | double or single scalar or array | none | Ratio of specific heats of the gas. | Above 1. |

**Result:** A number: the Mach number.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.mach_from_impact_pressure_gamma(9000.0, 26436.0, 1.4);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 0.66075208639
```

**Method:** A closed form in the subsonic case and a bisection in the supersonic case.

### `mach_from_impact_pressure`

**In plain words:** Tells you the Mach number from the impact pressure, for air. The result is the Mach number.

**Call:** `ricemath.aerobasic.mach_from_impact_pressure(qc, static_pressure)` or `[result, err] = ricemath.aerobasic.mach_from_impact_pressure(qc, static_pressure)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `qc` | double or single scalar or array | Pa | Impact pressure (pitot pressure minus static pressure). | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |

**Result:** A number: the Mach number.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.mach_from_impact_pressure(9000.0, 26436.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 0.66075208639
```

**Method:** The same as the gamma form with gamma 1.4.

### `cas_from_mach`

**In plain words:** Tells you the calibrated airspeed for a Mach number and a static pressure. The result is the calibrated airspeed in m/s.

**Call:** `ricemath.aerobasic.cas_from_mach(mach, static_pressure)` or `[result, err] = ricemath.aerobasic.cas_from_mach(mach, static_pressure)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |

**Result:** A number: the calibrated airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.cas_from_mach(0.8, 26436.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 146.984377336
```

**Method:** The speed at sea level that gives the same impact pressure.

### `mach_from_cas`

**In plain words:** Tells you the Mach number for a calibrated airspeed and a static pressure. The result is the Mach number.

**Call:** `ricemath.aerobasic.mach_from_cas(cas, static_pressure)` or `[result, err] = ricemath.aerobasic.mach_from_cas(cas, static_pressure)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | double or single scalar or array | m/s | Calibrated airspeed. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |

**Result:** A number: the Mach number.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.mach_from_cas(200.0, 26436.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 1.05055470351
```

**Method:** The inverse of cas_from_mach.

### `tas_from_mach`

**In plain words:** Tells you the true airspeed for a Mach number and a temperature. The result is the true airspeed in m/s.

**Call:** `ricemath.aerobasic.tas_from_mach(mach, temperature)` or `[result, err] = ricemath.aerobasic.tas_from_mach(mach, temperature)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `temperature` | double or single scalar or array | K | Static air temperature. | Above 0. |

**Result:** A number: the true airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.tas_from_mach(0.8, 223.15);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 239.570616213
```

**Method:** Mach number times the speed of sound.

### `mach_from_tas`

**In plain words:** Tells you the Mach number for a true airspeed and a temperature. The result is the Mach number.

**Call:** `ricemath.aerobasic.mach_from_tas(tas, temperature)` or `[result, err] = ricemath.aerobasic.mach_from_tas(tas, temperature)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `tas` | double or single scalar or array | m/s | True airspeed. | 0 or more. |
| `temperature` | double or single scalar or array | K | Static air temperature. | Above 0. |

**Result:** A number: the Mach number.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.mach_from_tas(240.0, 223.15);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 0.801433844582
```

**Method:** The inverse of tas_from_mach.

### `cas_from_tas`

**In plain words:** Tells you the calibrated airspeed for a true airspeed, a static pressure and a temperature. The result is the calibrated airspeed in m/s.

**Call:** `ricemath.aerobasic.cas_from_tas(tas, static_pressure, temperature)` or `[result, err] = ricemath.aerobasic.cas_from_tas(tas, static_pressure, temperature)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `tas` | double or single scalar or array | m/s | True airspeed. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |
| `temperature` | double or single scalar or array | K | Static air temperature. | Above 0. |

**Result:** A number: the calibrated airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.cas_from_tas(240.0, 26436.0, 223.15);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 147.275187808
```

**Method:** True airspeed to Mach number, then to calibrated airspeed.

### `tas_from_cas`

**In plain words:** Tells you the true airspeed for a calibrated airspeed, a static pressure and a temperature. The result is the true airspeed in m/s.

**Call:** `ricemath.aerobasic.tas_from_cas(cas, static_pressure, temperature)` or `[result, err] = ricemath.aerobasic.tas_from_cas(cas, static_pressure, temperature)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | double or single scalar or array | m/s | Calibrated airspeed. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |
| `temperature` | double or single scalar or array | K | Static air temperature. | Above 0. |

**Result:** A number: the true airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.tas_from_cas(200.0, 26436.0, 223.15);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 314.602547106
```

**Method:** Calibrated airspeed to Mach number, then to true airspeed.

### `eas_from_mach`

**In plain words:** Tells you the equivalent airspeed for a Mach number and a static pressure. The result is the equivalent airspeed in m/s.

**Call:** `ricemath.aerobasic.eas_from_mach(mach, static_pressure)` or `[result, err] = ricemath.aerobasic.eas_from_mach(mach, static_pressure)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |

**Result:** A number: the equivalent airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.eas_from_mach(0.8, 26436.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 139.054158651
```

**Method:** Sea-level speed of sound times Mach times the square root of the pressure ratio.

### `eas_from_tas`

**In plain words:** Tells you the equivalent airspeed for a true airspeed and a density. The result is the equivalent airspeed in m/s.

**Call:** `ricemath.aerobasic.eas_from_tas(tas, density)` or `[result, err] = ricemath.aerobasic.eas_from_tas(tas, density)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `tas` | double or single scalar or array | m/s | True airspeed. | 0 or more. |
| `density` | double or single scalar or array | kg/m^3 | Air density. | Above 0. |

**Result:** A number: the equivalent airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.eas_from_tas(240.0, 0.4135);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 139.437986837
```

**Method:** True airspeed times the square root of the density ratio.

### `tas_from_eas`

**In plain words:** Tells you the true airspeed for an equivalent airspeed and a density. The result is the true airspeed in m/s.

**Call:** `ricemath.aerobasic.tas_from_eas(eas, density)` or `[result, err] = ricemath.aerobasic.tas_from_eas(eas, density)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `eas` | double or single scalar or array | m/s | Equivalent airspeed. | 0 or more. |
| `density` | double or single scalar or array | kg/m^3 | Air density. | Above 0. |

**Result:** A number: the true airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.tas_from_eas(150.0, 0.4135);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 258.179286841
```

**Method:** The inverse of eas_from_tas.

### `eas_from_cas`

**In plain words:** Tells you the equivalent airspeed for a calibrated airspeed and a static pressure. The result is the equivalent airspeed in m/s.

**Call:** `ricemath.aerobasic.eas_from_cas(cas, static_pressure)` or `[result, err] = ricemath.aerobasic.eas_from_cas(cas, static_pressure)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | double or single scalar or array | m/s | Calibrated airspeed. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |

**Result:** A number: the equivalent airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.eas_from_cas(200.0, 26436.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 182.605000517
```

**Method:** Calibrated airspeed to Mach number, then to equivalent airspeed.

### `dynamic_pressure_gamma`

**In plain words:** Tells you the dynamic pressure for a Mach number, a static pressure and a ratio of specific heats. The result is the dynamic pressure in Pa.

**Call:** `ricemath.aerobasic.dynamic_pressure_gamma(mach, static_pressure, gamma)` or `[result, err] = ricemath.aerobasic.dynamic_pressure_gamma(mach, static_pressure, gamma)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |
| `gamma` | double or single scalar or array | none | Ratio of specific heats of the gas. | Above 1. |

**Result:** A number: the dynamic pressure in Pa.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.dynamic_pressure_gamma(0.8, 26436.0, 1.4);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 11843.328
```

**Method:** Half of gamma times the static pressure times the Mach number squared.

### `dynamic_pressure`

**In plain words:** Tells you the dynamic pressure for a Mach number and a static pressure, for air. The result is the dynamic pressure in Pa.

**Call:** `ricemath.aerobasic.dynamic_pressure(mach, static_pressure)` or `[result, err] = ricemath.aerobasic.dynamic_pressure(mach, static_pressure)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |

**Result:** A number: the dynamic pressure in Pa.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.dynamic_pressure(0.8, 26436.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 11843.328
```

**Method:** The same as the gamma form with gamma 1.4.

### `dynamic_pressure_from_tas`

**In plain words:** Tells you the dynamic pressure for a true airspeed and a density. The result is the dynamic pressure in Pa.

**Call:** `ricemath.aerobasic.dynamic_pressure_from_tas(tas, density)` or `[result, err] = ricemath.aerobasic.dynamic_pressure_from_tas(tas, density)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `tas` | double or single scalar or array | m/s | True airspeed. | 0 or more. |
| `density` | double or single scalar or array | kg/m^3 | Air density. | Above 0. |

**Result:** A number: the dynamic pressure in Pa.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.dynamic_pressure_from_tas(240.0, 0.4135);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 11908.8
```

**Method:** Half of the density times the speed squared.

### `compressibility_ratio`

**In plain words:** Tells you the ratio of the impact pressure to the dynamic pressure at a Mach number. The result is the ratio, no unit.

**Call:** `ricemath.aerobasic.compressibility_ratio(mach)` or `[result, err] = ricemath.aerobasic.compressibility_ratio(mach)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |

**Result:** A number: the ratio, no unit.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.compressibility_ratio(0.8);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 1.17040180705
```

**Method:** It is 1 at Mach 0 and grows with the Mach number.

### `total_temperature`

**In plain words:** Tells you the total temperature that a probe reads for a static temperature and a Mach number. The result is the total temperature in K.

**Call:** `ricemath.aerobasic.total_temperature(static_temperature, mach, recovery_factor)` or `[result, err] = ricemath.aerobasic.total_temperature(static_temperature, mach, recovery_factor)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `static_temperature` | double or single scalar or array | K | Static temperature. | Above 0. |
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `recovery_factor` | double or single scalar or array | none | Recovery factor of the probe. | 0 to 1. |

**Result:** A number: the total temperature in K.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.total_temperature(223.15, 0.8, 1.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 251.7132
```

**Method:** Static temperature times one plus the recovery factor times 0.2 Mach squared.

### `static_temperature`

**In plain words:** Tells you the static temperature for a total temperature and a Mach number. The result is the static temperature in K.

**Call:** `ricemath.aerobasic.static_temperature(total_temperature, mach, recovery_factor)` or `[result, err] = ricemath.aerobasic.static_temperature(total_temperature, mach, recovery_factor)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `total_temperature` | double or single scalar or array | K | Total temperature. | Above 0. |
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `recovery_factor` | double or single scalar or array | none | Recovery factor of the probe. | 0 to 1. |

**Result:** A number: the static temperature in K.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.static_temperature(256.0, 0.8, 1.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 226.95035461
```

**Method:** The inverse of total_temperature.

### `knots_to_ms`

**In plain words:** Changes a speed from knots to metres per second. The result is the speed in m/s.

**Call:** `ricemath.aerobasic.knots_to_ms(knots)` or `[result, err] = ricemath.aerobasic.knots_to_ms(knots)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `knots` | double or single scalar or array | kn | Speed in knots. | Finite. |

**Result:** A number: the speed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.knots_to_ms(100.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 51.4444444444
```

**Method:** Multiplies by 1852 and divides by 3600.

### `feet_to_m`

**In plain words:** Changes a length from feet to metres. The result is the length in m.

**Call:** `ricemath.aerobasic.feet_to_m(feet)` or `[result, err] = ricemath.aerobasic.feet_to_m(feet)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `feet` | double or single scalar or array | ft | Length in feet. | Finite. |

**Result:** A number: the length in m.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.feet_to_m(30000.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 9144
```

**Method:** Multiplies by 0.3048.

### `impact_pressure_at_altitude`

**In plain words:** Tells you the impact pressure for a Mach number at an altitude of the standard atmosphere. The result is the impact pressure in Pa.

**Call:** `ricemath.aerobasic.impact_pressure_at_altitude(mach, altitude)` or `[result, err] = ricemath.aerobasic.impact_pressure_at_altitude(mach, altitude)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `altitude` | double or single scalar or array | m | Geopotential altitude in the standard atmosphere. | Inside the range of the atmosphere functions. |

**Result:** A number: the impact pressure in Pa.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.impact_pressure_at_altitude(0.8, 9144.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 15777.1749917
```

**Method:** It reads the static pressure of the standard atmosphere, then calls impact_pressure.

### `cas_from_mach_at_altitude`

**In plain words:** Tells you the calibrated airspeed for a Mach number at an altitude of the standard atmosphere. The result is the calibrated airspeed in m/s.

**Call:** `ricemath.aerobasic.cas_from_mach_at_altitude(mach, altitude)` or `[result, err] = ricemath.aerobasic.cas_from_mach_at_altitude(mach, altitude)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `altitude` | double or single scalar or array | m | Geopotential altitude in the standard atmosphere. | Inside the range of the atmosphere functions. |

**Result:** A number: the calibrated airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.cas_from_mach_at_altitude(0.8, 9144.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 156.338098684
```

**Method:** It reads the static pressure of the standard atmosphere, then calls cas_from_mach.

### `mach_from_cas_at_altitude`

**In plain words:** Tells you the Mach number for a calibrated airspeed at an altitude of the standard atmosphere. The result is the Mach number.

**Call:** `ricemath.aerobasic.mach_from_cas_at_altitude(cas, altitude)` or `[result, err] = ricemath.aerobasic.mach_from_cas_at_altitude(cas, altitude)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | double or single scalar or array | m/s | Calibrated airspeed. | 0 or more. |
| `altitude` | double or single scalar or array | m | Geopotential altitude in the standard atmosphere. | Inside the range of the atmosphere functions. |

**Result:** A number: the Mach number.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.mach_from_cas_at_altitude(200.0, 9144.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 0.997307670956
```

**Method:** It reads the static pressure of the standard atmosphere, then calls mach_from_cas.

### `tas_from_mach_at_altitude`

**In plain words:** Tells you the true airspeed for a Mach number at an altitude of the standard atmosphere. The result is the true airspeed in m/s.

**Call:** `ricemath.aerobasic.tas_from_mach_at_altitude(mach, altitude)` or `[result, err] = ricemath.aerobasic.tas_from_mach_at_altitude(mach, altitude)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `altitude` | double or single scalar or array | m | Geopotential altitude in the standard atmosphere. | Inside the range of the atmosphere functions. |

**Result:** A number: the true airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.tas_from_mach_at_altitude(0.8, 9144.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 242.538942157
```

**Method:** It reads the temperature of the standard atmosphere, then calls tas_from_mach.

### `tas_from_cas_at_altitude`

**In plain words:** Tells you the true airspeed for a calibrated airspeed at an altitude of the standard atmosphere. The result is the true airspeed in m/s.

**Call:** `ricemath.aerobasic.tas_from_cas_at_altitude(cas, altitude)` or `[result, err] = ricemath.aerobasic.tas_from_cas_at_altitude(cas, altitude)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | double or single scalar or array | m/s | Calibrated airspeed. | 0 or more. |
| `altitude` | double or single scalar or array | m | Geopotential altitude in the standard atmosphere. | Inside the range of the atmosphere functions. |

**Result:** A number: the true airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.tas_from_cas_at_altitude(200.0, 9144.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 302.357434399
```

**Method:** It reads pressure and temperature of the standard atmosphere, then calls tas_from_cas.

### `cas_from_tas_at_altitude`

**In plain words:** Tells you the calibrated airspeed for a true airspeed at an altitude of the standard atmosphere. The result is the calibrated airspeed in m/s.

**Call:** `ricemath.aerobasic.cas_from_tas_at_altitude(tas, altitude)` or `[result, err] = ricemath.aerobasic.cas_from_tas_at_altitude(tas, altitude)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `tas` | double or single scalar or array | m/s | True airspeed. | 0 or more. |
| `altitude` | double or single scalar or array | m | Geopotential altitude in the standard atmosphere. | Inside the range of the atmosphere functions. |

**Result:** A number: the calibrated airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.cas_from_tas_at_altitude(240.0, 9144.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 154.544548258
```

**Method:** It reads pressure and temperature of the standard atmosphere, then calls cas_from_tas.

### `eas_from_cas_at_altitude`

**In plain words:** Tells you the equivalent airspeed for a calibrated airspeed at an altitude of the standard atmosphere. The result is the equivalent airspeed in m/s.

**Call:** `ricemath.aerobasic.eas_from_cas_at_altitude(cas, altitude)` or `[result, err] = ricemath.aerobasic.eas_from_cas_at_altitude(cas, altitude)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `cas` | double or single scalar or array | m/s | Calibrated airspeed. | 0 or more. |
| `altitude` | double or single scalar or array | m | Geopotential altitude in the standard atmosphere. | Inside the range of the atmosphere functions. |

**Result:** A number: the equivalent airspeed in m/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.eas_from_cas_at_altitude(200.0, 9144.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 184.941086645
```

**Method:** It reads the static pressure of the standard atmosphere, then calls eas_from_cas.

### `dynamic_pressure_at_altitude`

**In plain words:** Tells you the dynamic pressure for a Mach number at an altitude of the standard atmosphere. The result is the dynamic pressure in Pa.

**Call:** `ricemath.aerobasic.dynamic_pressure_at_altitude(mach, altitude)` or `[result, err] = ricemath.aerobasic.dynamic_pressure_at_altitude(mach, altitude)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `altitude` | double or single scalar or array | m | Geopotential altitude in the standard atmosphere. | Inside the range of the atmosphere functions. |

**Result:** A number: the dynamic pressure in Pa.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.dynamic_pressure_at_altitude(0.8, 9144.0);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 13480.1355369
```

**Method:** It reads the static pressure of the standard atmosphere, then calls dynamic_pressure.

### `sutherland_viscosity`

**In plain words:** Tells you the dynamic viscosity of a gas at a temperature, by the law of Sutherland. The result is the dynamic viscosity in Pa s.

**Call:** `ricemath.aerobasic.sutherland_viscosity(t, mu_ref, t_ref, s)` or `[result, err] = ricemath.aerobasic.sutherland_viscosity(t, mu_ref, t_ref, s)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `t` | double or single scalar or array | K | Temperature. | Above 0. |
| `mu_ref` | double or single scalar or array | Pa s | Reference viscosity. | Above 0. |
| `t_ref` | double or single scalar or array | K | Reference temperature. | Above 0. |
| `s` | double or single scalar or array | K | Sutherland temperature. | Above 0. |

**Result:** A number: the dynamic viscosity in Pa s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.sutherland_viscosity(250.0, 1.716e-05, 273.15, 110.4);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 1.59905239436e-05
```

**Method:** mu = mu_ref (t/t_ref)^1.5 (t_ref + s)/(t + s). You give the constants of your gas.

### `kinematic_viscosity`

**In plain words:** Tells you the kinematic viscosity from the dynamic viscosity and the density. The result is the kinematic viscosity in m^2/s.

**Call:** `ricemath.aerobasic.kinematic_viscosity(mu, density)` or `[result, err] = ricemath.aerobasic.kinematic_viscosity(mu, density)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mu` | double or single scalar or array | Pa s | Dynamic viscosity. | Above 0. |
| `density` | double or single scalar or array | kg/m^3 | Air density. | Above 0. |

**Result:** A number: the kinematic viscosity in m^2/s.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.kinematic_viscosity(1.6e-05, 0.4135);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 3.86940749698e-05
```

**Method:** The dynamic viscosity divided by the density.

### `reynolds_number`

**In plain words:** Tells you the Reynolds number for a density, a speed, a length and a dynamic viscosity. The result is the Reynolds number, no unit.

**Call:** `ricemath.aerobasic.reynolds_number(density, speed, length, mu)` or `[result, err] = ricemath.aerobasic.reynolds_number(density, speed, length, mu)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `density` | double or single scalar or array | kg/m^3 | Air density. | Above 0. |
| `speed` | double or single scalar or array | m/s | Speed. | 0 or more. |
| `length` | double or single scalar or array | m | Reference length. | Above 0. |
| `mu` | double or single scalar or array | Pa s | Dynamic viscosity. | Above 0. |

**Result:** A number: the Reynolds number, no unit.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.reynolds_number(0.4135, 240.0, 1.5, 1.6e-05);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 9303750
```

**Method:** Density times speed times length divided by the viscosity.

### `reynolds_per_length`

**In plain words:** Tells you the Reynolds number for each metre of length, from a Mach number, a static pressure, a temperature and a viscosity. The result is the Reynolds number per metre, in 1/m.

**Call:** `ricemath.aerobasic.reynolds_per_length(mach, static_pressure, temperature, mu)` or `[result, err] = ricemath.aerobasic.reynolds_per_length(mach, static_pressure, temperature, mu)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mach` | double or single scalar or array | none | Mach number. | 0 or more. |
| `static_pressure` | double or single scalar or array | Pa | Static pressure of the air. | Above 0. |
| `temperature` | double or single scalar or array | K | Static air temperature. | Above 0. |
| `mu` | double or single scalar or array | Pa s | Dynamic viscosity. | Above 0. |

**Result:** A number: the Reynolds number per metre, in 1/m.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | An input is out of range, as the Inputs table shows. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:not_finite` | An input or a result is not a finite number. | Give finite numbers. Change the inputs so that the result has a value. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
value = ricemath.aerobasic.reynolds_per_length(0.8, 26436.0, 223.15, 1.6e-05);
fprintf('value: %.12g\n', value);
```

Printed output:

```text
value: 6179455.65865
```

**Method:** Density from the ideal gas law, speed from the Mach number and the temperature.

### `solve_dense`

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Call:** `ricemath.aerobasic.solve_dense(a, n)` or `[result, err] = ricemath.aerobasic.solve_dense(a, n)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `a` | double or single real vector | none | The equations in row order. Each of the `n` rows holds `n` coefficients and then the right-hand side. | `n * (n + 1)` finite numbers. |
| `n` | double or single scalar or array | none | Number of unknowns. | 1 or more. |

**Result:** A column vector of the `n` unknowns. The call does not change `a`.

**Errors:** The one-output call throws an error with the identifier in the first column. The two-output call puts the same kind in `err.kind_name`.

| Identifier | Cause | How to fix |
|---|---|---|
| `ricemath:aerobasic:invalid_input` | `n` is 0, the length of `a` is not `n * (n + 1)`, or a number is not finite. | Use a value inside the limits of the Inputs table. |
| `ricemath:aerobasic:singular` | The equations have no single answer. | Change the inputs so that the equations are not degenerate. |
| `ricemath:aerobasic:not_finite` | A result is not a finite number. | Change the inputs. The formula has no value for them. |
| `ricemath:aerobasic:usage` | You gave the wrong number of arguments, or an argument that is complex, sparse or of the wrong shape. | Check the call. Use real scalars or real vectors. |

**Example:**

```matlab
x = ricemath.aerobasic.solve_dense([2 1 5 1 3 10], 2);
fprintf('x: %.12g %.12g\n', x(1), x(2));
```

Printed output:

```text
x: 1 3
```

**Method:** It uses Gaussian elimination with row swaps.

### `thwaites_theta`

**In plain words:** Gives the momentum thickness at the last flow station.

**Call:** `ricemath.aerobasic.thwaites_theta(x, u, nu)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `x` | numeric vector | length | Station positions | Starts at zero, strictly increasing, at least two stations |
| `u` | numeric vector | length/time | Edge speeds | Positive, finite; same length as x |
| `nu` | number | length²/time | Kinematic viscosity | Positive, finite |

**Result:** Momentum thickness in length units.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

```matlab
[~, err] = ricemath.aerobasic.thwaites_theta([0, 1], [1, 1], -1);
fprintf('%s\n', err.kind_name);
```

Printed output:

```text
invalid_input
```

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `thwaites_lambda`

**In plain words:** Gives the pressure-gradient parameter from momentum thickness.

**Call:** `ricemath.aerobasic.thwaites_lambda(theta, nu, dudx)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `theta` | number | length | Momentum thickness | Nonnegative, finite |
| `nu` | number | length²/time | Kinematic viscosity | Positive, finite |
| `dudx` | number | 1/time | Edge speed gradient | Finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

```matlab
[~, err] = ricemath.aerobasic.thwaites_lambda(0.1, -1, 1);
fprintf('%s\n', err.kind_name);
```

Printed output:

```text
invalid_input
```

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `thwaites_l_cb`

**In plain words:** Gives the laminar shear correlation.

**Call:** `ricemath.aerobasic.thwaites_l_cb(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

```matlab
[~, err] = ricemath.aerobasic.thwaites_l_cb(100);
fprintf('%s\n', err.kind_name);
```

Printed output:

```text
invalid_input
```

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `thwaites_h_cb`

**In plain words:** Gives the laminar shape factor.

**Call:** `ricemath.aerobasic.thwaites_h_cb(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

```matlab
[~, err] = ricemath.aerobasic.thwaites_h_cb(100);
fprintf('%s\n', err.kind_name);
```

Printed output:

```text
invalid_input
```

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `kp_delta_star_ratio`

**In plain words:** Gives the displacement thickness divided by layer thickness.

**Call:** `ricemath.aerobasic.kp_delta_star_ratio(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

```matlab
[~, err] = ricemath.aerobasic.kp_delta_star_ratio(100);
fprintf('%s\n', err.kind_name);
```

Printed output:

```text
invalid_input
```

**Method:** Karman-Pohlhausen quartic profile. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `kp_theta_ratio`

**In plain words:** Gives the momentum thickness divided by layer thickness.

**Call:** `ricemath.aerobasic.kp_theta_ratio(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

```matlab
[~, err] = ricemath.aerobasic.kp_theta_ratio(100);
fprintf('%s\n', err.kind_name);
```

Printed output:

```text
invalid_input
```

**Method:** Karman-Pohlhausen quartic profile. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `kp_wall_shear_parameter`

**In plain words:** Gives the wall shear parameter of the quartic profile.

**Call:** `ricemath.aerobasic.kp_wall_shear_parameter(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

```matlab
[~, err] = ricemath.aerobasic.kp_wall_shear_parameter(100);
fprintf('%s\n', err.kind_name);
```

Printed output:

```text
invalid_input
```

**Method:** Karman-Pohlhausen quartic profile. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `head_h1_cb`

**In plain words:** Gives the turbulent entrainment shape parameter.

**Call:** `ricemath.aerobasic.head_h1_cb(h)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h` | number | 1 | Shape factor | Above 1.1 for Head; above 1 for skin friction, finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

```matlab
[~, err] = ricemath.aerobasic.head_h1_cb(0);
fprintf('%s\n', err.kind_name);
```

Printed output:

```text
invalid_input
```

**Method:** Head entrainment fit of Cebeci and Bradshaw. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `head_entrainment_f_cb`

**In plain words:** Gives the turbulent entrainment function.

**Call:** `ricemath.aerobasic.head_entrainment_f_cb(h1)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h1` | number | 1 | Entrainment shape parameter | Above 3, finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

```matlab
[~, err] = ricemath.aerobasic.head_entrainment_f_cb(0);
fprintf('%s\n', err.kind_name);
```

Printed output:

```text
invalid_input
```

**Method:** Head entrainment fit of Cebeci and Bradshaw. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `ludwieg_tillmann_cf`

**In plain words:** Gives the turbulent skin-friction coefficient.

**Call:** `ricemath.aerobasic.ludwieg_tillmann_cf(h, re_theta)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h` | number | 1 | Shape factor | Above 1.1 for Head; above 1 for skin friction, finite |
| `re_theta` | number | 1 | Momentum-thickness Reynolds number | Positive, finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

```matlab
[~, err] = ricemath.aerobasic.ludwieg_tillmann_cf(1.4, -1);
fprintf('%s\n', err.kind_name);
```

Printed output:

```text
invalid_input
```

**Method:** Ludwieg-Tillmann skin-friction law. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.


### `naca5_reflex_constants`

**In plain words:** Gives the mean-line values of a NACA section.

**Call:** `r = ricemath.aerobasic.naca5_reflex_constants(221)`. Use single inputs for single precision.

**Inputs:** Designation is 221, 231, 241 or 251; design lift is in (0,2]. For reflexed sections x is in [0,1]; for the 6-series x is in (0,1] and a is in [0,1). Thickness t is in (0,1]; te is 0 open or 1 closed. All numeric inputs must be finite.

**Result:** Struct fields `m`, `k1`, `k2k1`. Coordinates and thickness use chord units; slopes and constants have no units.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for invalid inputs or `ricemath:aerobasic:not_finite` for nonfinite results. Two outputs return an error detail record.

**Example:**

```matlab
r = ricemath.aerobasic.naca5_reflex_constants(221);
fprintf('%.6f %.6f %.6f\n', r.m, r.k1, r.k2k1);
```

Printed output:

```text
0.130000 51.990000 0.000764
```

**Method:** The Rust NACA section equations through the C library.

### `naca5_reflex_camber`

**In plain words:** Gives the mean-line values of a NACA section.

**Call:** `r = ricemath.aerobasic.naca5_reflex_camber(221, 0.3, 0.5)`. Use single inputs for single precision.

**Inputs:** Designation is 221, 231, 241 or 251; design lift is in (0,2]. For reflexed sections x is in [0,1]; for the 6-series x is in (0,1] and a is in [0,1). Thickness t is in (0,1]; te is 0 open or 1 closed. All numeric inputs must be finite.

**Result:** Struct fields `yc`, `slope`. Coordinates and thickness use chord units; slopes and constants have no units.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for invalid inputs or `ricemath:aerobasic:not_finite` for nonfinite results. Two outputs return an error detail record.

**Example:**

```matlab
r = ricemath.aerobasic.naca5_reflex_camber(221, 0.3, 0.5);
fprintf('%.6f %.6f\n', r.yc, r.slope);
```

Printed output:

```text
0.007675 -0.020677
```

**Method:** The Rust NACA section equations through the C library.

### `naca5_reflex_surface`

**In plain words:** Gives the surface points of a NACA section.

**Call:** `r = ricemath.aerobasic.naca5_reflex_surface(221, 0.3, 0.12, 0.5, 0)`. Use single inputs for single precision.

**Inputs:** Designation is 221, 231, 241 or 251; design lift is in (0,2]. For reflexed sections x is in [0,1]; for the 6-series x is in (0,1] and a is in [0,1). Thickness t is in (0,1]; te is 0 open or 1 closed. All numeric inputs must be finite.

**Result:** Struct fields `xu`, `yu`, `xl`, `yl`. Coordinates and thickness use chord units; slopes and constants have no units.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for invalid inputs or `ricemath:aerobasic:not_finite` for nonfinite results. Two outputs return an error detail record.

**Example:**

```matlab
r = ricemath.aerobasic.naca5_reflex_surface(221, 0.3, 0.12, 0.5, 0);
fprintf('%.6f %.6f %.6f %.6f\n', r.xu, r.yu, r.xl, r.yl);
```

Printed output:

```text
0.501094 0.060603 0.498906 -0.045254
```

**Method:** The Rust NACA section equations through the C library.

### `naca6_mean_line`

**In plain words:** Gives the mean-line values of a NACA section.

**Call:** `r = ricemath.aerobasic.naca6_mean_line(0.5, 0.3, 0.5)`. Use single inputs for single precision.

**Inputs:** Designation is 221, 231, 241 or 251; design lift is in (0,2]. For reflexed sections x is in [0,1]; for the 6-series x is in (0,1] and a is in [0,1). Thickness t is in (0,1]; te is 0 open or 1 closed. All numeric inputs must be finite.

**Result:** Struct fields `yc`, `slope`. Coordinates and thickness use chord units; slopes and constants have no units.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for invalid inputs or `ricemath:aerobasic:not_finite` for nonfinite results. Two outputs return an error detail record.

**Example:**

```matlab
r = ricemath.aerobasic.naca6_mean_line(0.5, 0.3, 0.5);
fprintf('%.6f %.6f\n', r.yc, r.slope);
```

Printed output:

```text
0.022064 -0.015915
```

**Method:** The Rust NACA section equations through the C library.

### `naca6_mean_line_g_h`

**In plain words:** Gives the mean-line values of a NACA section.

**Call:** `r = ricemath.aerobasic.naca6_mean_line_g_h(0.5)`. Use single inputs for single precision.

**Inputs:** Designation is 221, 231, 241 or 251; design lift is in (0,2]. For reflexed sections x is in [0,1]; for the 6-series x is in (0,1] and a is in [0,1). Thickness t is in (0,1]; te is 0 open or 1 closed. All numeric inputs must be finite.

**Result:** Struct fields `g`, `h`. Coordinates and thickness use chord units; slopes and constants have no units.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for invalid inputs or `ricemath:aerobasic:not_finite` for nonfinite results. Two outputs return an error detail record.

**Example:**

```matlab
r = ricemath.aerobasic.naca6_mean_line_g_h(0.5);
fprintf('%.6f %.6f\n', r.g, r.h);
```

Printed output:

```text
-0.201713 -0.500000
```

**Method:** The Rust NACA section equations through the C library.

### `standard_atmosphere`

**In plain words:** Gives temperature, pressure, density and speed of sound of the 1976 standard atmosphere.

**Call:** `r = ricemath.aerobasic.standard_atmosphere(11000)`. Use single inputs for single precision.

**Inputs:** Geopotential altitude h in m, from -5000 to 84852.

**Result:** Struct fields `T` in K, `P` in Pa, `rho` in kg/m^3 and `a` in m/s.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for a value out of range, or `ricemath:aerobasic:not_finite` for a nonfinite result. Two outputs return an error detail record.

**Example:**

```matlab
r = ricemath.aerobasic.standard_atmosphere(11000);
fprintf('%.2f %.1f\n', r.T, r.P);
```

Printed output:

```text
216.65 22632.1
```

**Method:** The Rust standard atmosphere module through the C library (1976 model, see docs/expansion/standard-atmosphere.md).

### `geopotential_altitude`

**In plain words:** Turns a geometric altitude into the geopotential altitude.

**Call:** `h = ricemath.aerobasic.geopotential_altitude(10000, 6356766)`. Use single inputs for single precision.

**Inputs:** Geometric altitude z in m and earth radius r0 in m (the standard uses 6356766).

**Result:** One number: the geopotential altitude in m.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for a value out of range, or `ricemath:aerobasic:not_finite` for a nonfinite result. Two outputs return an error detail record.

**Example:**

```matlab
h = ricemath.aerobasic.geopotential_altitude(10000, 6356766);
fprintf('%.3f\n', h);
```

Printed output:

```text
9984.293
```

**Method:** The Rust standard atmosphere module through the C library (1976 model, see docs/expansion/standard-atmosphere.md).

### `geometric_altitude`

**In plain words:** Turns a geopotential altitude into the geometric altitude. It is the inverse of `geopotential_altitude`.

**Call:** `z = ricemath.aerobasic.geometric_altitude(10000, 6356766)`. Use single inputs for single precision.

**Inputs:** Geopotential altitude h in m and earth radius r0 in m.

**Result:** One number: the geometric altitude in m.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for a value out of range, or `ricemath:aerobasic:not_finite` for a nonfinite result. Two outputs return an error detail record.

**Example:**

```matlab
z = ricemath.aerobasic.geometric_altitude(10000, 6356766);
fprintf('%.3f\n', z);
```

Printed output:

```text
10015.756
```

**Method:** The Rust standard atmosphere module through the C library (1976 model, see docs/expansion/standard-atmosphere.md).

### `pressure_altitude`

**In plain words:** Gives the geopotential altitude where the standard atmosphere has a given pressure.

**Call:** `h = ricemath.aerobasic.pressure_altitude(22632.06)`. Use single inputs for single precision.

**Inputs:** Pressure p in Pa, inside the range of the standard atmosphere.

**Result:** One number: the geopotential altitude in m.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for a value out of range, or `ricemath:aerobasic:not_finite` for a nonfinite result. Two outputs return an error detail record.

**Example:**

```matlab
s = ricemath.aerobasic.standard_atmosphere(11000);
h = ricemath.aerobasic.pressure_altitude(s.P);
fprintf('%.1f\n', h);
```

Printed output:

```text
11000.0
```

**Method:** The Rust standard atmosphere module through the C library (1976 model, see docs/expansion/standard-atmosphere.md).

### `density_altitude`

**In plain words:** Gives the geopotential altitude where the standard atmosphere has a given density.

**Call:** `h = ricemath.aerobasic.density_altitude(0.3639)`. Use single inputs for single precision.

**Inputs:** Density rho in kg/m^3, inside the range of the standard atmosphere.

**Result:** One number: the geopotential altitude in m.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for a value out of range, or `ricemath:aerobasic:not_finite` for a nonfinite result. Two outputs return an error detail record.

**Example:**

```matlab
s = ricemath.aerobasic.standard_atmosphere(11000);
h = ricemath.aerobasic.density_altitude(s.rho);
fprintf('%.1f\n', h);
```

Printed output:

```text
11000.0
```

**Method:** The Rust standard atmosphere module through the C library (1976 model, see docs/expansion/standard-atmosphere.md).

### `prandtl_glauert`

**In plain words:** Corrects an incompressible lift or pressure coefficient for a Mach number below 1.

**Call:** `c = ricemath.aerobasic.prandtl_glauert(0.5, 0.6)`. Use single inputs for single precision.

**Inputs:** Incompressible value, and Mach number from 0 to below 1 (the theory does not hold near Mach 1).

**Result:** One number: the corrected value, `value / sqrt(1 - mach^2)`.

**Errors:** One output throws `ricemath:aerobasic:invalid_input` for a value out of range, or `ricemath:aerobasic:not_finite` for a nonfinite result. Two outputs return an error detail record.

**Example:**

```matlab
c = ricemath.aerobasic.prandtl_glauert(0.5, 0.6);
fprintf('%.3f\n', c);
```

Printed output:

```text
0.625
```

**Method:** The Rust standard atmosphere module through the C library (1976 model, see docs/expansion/standard-atmosphere.md).

## Errors

Every function has two call forms:

```matlab
result = ricemath.aerobasic.naca4_thickness(0.12, 0.3, 0);
[result, err] = ricemath.aerobasic.naca4_thickness(0, 0.3, 0);
```

The one-output form throws an error. Its identifier is `ricemath:aerobasic:<kind>`. The kinds are `invalid_input`, `not_finite`, `not_converged`, `singular`, `null_pointer`, `panic` and `unknown_error`. A wrong call (for example the wrong number of arguments) can also throw `ricemath:aerobasic:usage`. Catch the error with `try` and `catch`, and read `ex.identifier` and `ex.message`.

In the two-output form, a failed C call gives `result = []` and a struct `err`. A good call gives `err = []`. The struct has the fields `status`, `kind_name` and `message`. It can also have `argument`, `index`, `field` and `reason`. Do not assume that these optional fields are present. The low eight bits of `status` are the kind. The higher bits hold the position of the argument. `argument` counts from one. An array call stops at its first error and gives no partial result.

## Number types

Use real `double` or `single` numbers. A call with any `single` input uses the single-precision C function and gives `single` results. Integers such as `n` and `out_len` are finite whole numbers inside the limits of the function. The flag `te` is 0 (open back edge) or 1 (closed back edge). Complex numbers and sparse arrays give an error. The functions `naca4_nodes`, `hess_smith` and `solve_dense` take real row or column vectors, not matrices.

## Measured inputs

Plain calls do not change. Numbers, arrays, `single` inputs, results and errors are the same as before. A call with a measured input is a second form of the same function name.

A measured input is a scalar struct with the fields `value` and `std_dev` (the standard deviation, in the unit of the input). Plain numbers and measured structs can be mixed, in the plain argument order. A plain number is exact, and so is a deviation of zero. Exact choices such as `te`, `designation` and `n` stay plain numbers. A struct array is an error. A temperature deviation is a difference.

```matlab
p = ricemath.aerobasic.thwaites_l_cb(0.05);
m = struct('value', 0.05, 'std_dev', 0.004);
r = ricemath.aerobasic.thwaites_l_cb(m);
fprintf('%.6f %.6f %.6f %.6f\n', p, r.value, r.std_dev, r.gradient);
```
Printed output:
```text
0.295832 0.295832 0.005921 1.480137
```

The result has `value` (the same bits as the plain call), `std_dev` and `gradient` (one slope for each measured input, in argument order). A function with more than one output gives a struct with one such struct for each output, and the field `unavailable`.

The inputs are independent. Two calls that use the same measured input are not independent, so combine them with the gradient:

```matlab
m = struct('value', 0.05, 'std_dev', 0.004);
a = ricemath.aerobasic.thwaites_l_cb(m);
b = ricemath.aerobasic.thwaites_h_cb(m);
spread = abs(a.gradient - b.gradient) * m.std_dev;
fprintf('%.6f\n', spread);
```
Printed output:
```text
0.018097
```

The independent sum of the two deviations would give 0.013539, which is too small for this shared input.

Near a limit or a seam (within two deviations) the call returns the result and calls `warning` with the identifier `ricemath:aerobasic:near_limit` and the input name. At a step in an output, that output is `NaN` and its reason is in `unavailable`. If every output is lost, the call raises `ricemath:aerobasic:unavailable`. A bad `std_dev` (negative, infinite or `NaN`) raises `ricemath:aerobasic:bad_std_dev`.

MATLAB cannot tell a RiceMath `Uncertain` handle that is carried in a plain `double` from any other number, so such a value is used as a plain number. Pass a struct for a measured input.

## Accuracy

The numbers come from the C library and its Rust core. Transcendental functions use the `libm` library. The examples on this page print 12 significant digits. The models have no friction, no compressibility and no stall. So the results for a real wing can differ from a measured result, even when the numbers are exact for the model.

## Release notes

- Version 0.1.1: this page describes the MATLAB and Octave functions of version 0.1.1.

## Help

Read the [C library page](c-api.md) for units, limits and status codes. Read the [function guide](pages/functions.md) for the plain-words text of every function. Type `help ricemath.aerobasic.<name>` for the short help of a function.

## Technical notes

This section is for people who change the library. The gate runs `nice -n 10 tools/gate.sh`. It checks the generated files with `python3 -I tools/matlab/gen_mex.py --check`, the MATLAB style with MISS_HIT, and the C gateway with GCC warnings, clang-tidy and cppcheck. It then runs the native fixture results with every `matlab/tests/test_*.m` file through `matlab/tests/run_tests.m`. `test_docs.m` runs the examples of this page and compares each printed output line by line. It also checks that each function has its own section with the seven bold fields. `tools/check_pages.py` checks the plain-words text, the footer and the banned words. The MATLAB build and `checkcode` are owner steps, because the gate has no MATLAB licence. Replay checks the f64 and f32 bits against native Rust.

### `vlm_general`

**Call:** `ricemath.aerobasic.vlm_general(6, 1, 0, .1, 6, 1, 0, 0, [], [0, 0])`.
**In plain words:** Computes wing loads.

**Result:** a struct with dimensionless `CL`, `CDi` and pitching `CM`.
Rounded to six decimals, the result is `0.466521 0.009426 0.020240`.
**Inputs:** aspect ratio, taper, sweep, incidence, strips, rows, spacing, dihedral, camber slopes and moment reference.
Angles are radians. Aspect ratio is positive, taper is in [0, 10], and sweep magnitude is at most 1.4.
Strips must be even in 2..100; rows must be in 1..8; at most 200 panels are allowed.
Spacing is 0 for equal strips or 1 for cosine strips. Dihedral magnitude is at most 1.2 radians.
Camber slopes are empty or one per panel in [-1, 1]. Moment reference is [x, z] in wing length units (span 2).
A single input selects single precision. The gateway allocates the work buffer.
**Errors:** Invalid inputs raise `ricemath:aerobasic:invalid_input`; nonfinite results or singular systems also raise an error.
Use `[result, err] = ricemath.aerobasic.vlm_general(...)` to receive error details.

**Method:** The Rust vortex-lattice core with caller geometry and camber slopes.

**Example:**
```matlab
r = ricemath.aerobasic.vlm_general(6, 1, 0, .1, 6, 1, 0, 0, [], [0, 0]);
fprintf('%.6f %.6f %.6f\n', r.CL, r.CDi, r.CM);
```
Printed output:
```text
0.457438 0.009638 -0.113788
```

### `lifting_line_general`

**Call:** `ricemath.aerobasic.lifting_line_general(8, .4, [.1], 6)`.
**In plain words:** Computes wing loads.

**Result:** a struct with dimensionless `CL`, `CDi` and rolling `Cl`.
Rounded to six decimals, the result is `0.530973 0.011218 -0.000000`.
**Inputs:** positive aspect ratio, taper in [0, 10], a vector of 1..500 finite station angles in radians, and positive section slope per radian.
Stations run from negative to positive span. A single input selects single precision; work is allocated by the gateway.
**Errors:** Invalid inputs raise `ricemath:aerobasic:invalid_input`; nonfinite results and singular systems also raise an error.
Use `[result, err] = ricemath.aerobasic.lifting_line_general(...)` for error details.

**Method:** The Rust full-span Fourier lifting-line core.

**Example:**
```matlab
r = ricemath.aerobasic.lifting_line_general(8, .4, [.1], 6);
fprintf('%.6f %.6f %.6f\n', r.CL, r.CDi, r.Cl);
```
Printed output:
```text
0.530973 0.011218 -0.000000
```

### `lifting_line_nonlinear`

**Call:** `ricemath.aerobasic.lifting_line_nonlinear(8, .4, [.06 .1 .12], @(station, angle) 6 * angle, .1, 1e-10, 2000)`.
**In plain words:** Computes wing loads for a section curve that you give.

**Result:** a struct with dimensionless `CL`, `CDi` and rolling `Cl`.
Rounded to six decimals, the result is `0.466521 0.009426 0.020240`.
**Inputs:** the wing and station angles are the same as for `lifting_line_general`. `section` is a function handle `cl = section(station, angle)`. The station counts from 1 and the angle is in radians. It must return one real number. `damping` is above 0 and not above 1, `tolerance` is positive and `max_steps` is a whole number above 0.
A single input selects single precision; work is allocated by the gateway. The handle is called in double precision.
**Errors:** Invalid inputs raise `ricemath:aerobasic:invalid_input`. No convergence raises `ricemath:aerobasic:not_converged`. An error in the section function, or a result that is not one real number, stops the iteration and raises `ricemath:aerobasic:callback`. The error does not cross the C call.
Use `[result, err] = ricemath.aerobasic.lifting_line_nonlinear(...)` for error details.

**Method:** The Rust damped fixed-point iteration, with your section curve called from C.

**Example:**
```matlab
r = ricemath.aerobasic.lifting_line_nonlinear(8, .4, [.06 .1 .12], @(station, angle) 6 * angle, .1, 1e-10, 2000);
fprintf('%.6f %.6f %.6f\n', r.CL, r.CDi, r.Cl);
```
Printed output:
```text
0.466521 0.009426 0.020240
```

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
