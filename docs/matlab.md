# ricemath-aero-basic for MATLAB and Octave

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github. <<cut 1670 chars by kit>>

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model g <<cut 473 chars by kit>>

`ricemath-aero-basic` for MATLAB and Octave gives you 19 functions. You call them as `ricemath.aerobasic.<name>`. Each call runs the C library of this project, so the results are the same as in the other languages. The methods assume smooth <<cut 78 chars by kit>>

## Install

The package works with GNU Octave 8.0.0 or newer and with MATLAB (R2018a or newer). The commands below are for Linux. The package holds a prebuilt MEX gateway (a small compiled file that connects MATLAB or Octave to the C library). The gate <<cut 124 chars by kit>>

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

To make an Octave package, use an output folder outside the checkout. The folder above it must exist. `build_pkg` writes the archive `ricemath-aerobasic-<version>.tar.gz` there. Then `pkg install -local` installs it, and `pkg load` is the i <<cut 11 chars by kit>>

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

This program calls five functions and prints the results. It is a complete program. Run it after you add the folders to the path.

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

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre li <<cut 3 chars by kit>>

**Call:** `ricemath.aerobasic.naca4_surface(m, p, t, x, te)` or `[result, err] = ricemath.aerobasic.naca4_surface(m, p, t, x, te)`. Octave and MATLAB use the same call.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `m` | double or single scalar or array | fraction of chord | Largest camber of the mean line. | 0 to 0.5. |
| `p` | double or single scalar or array | fraction of chord | Place of the largest camber. | 0
KIT NOTE, NOT FILE CONTENT: this output was shortened by the kit; the file on disk is whole; show a part with sed -n A,Bp FILE (kit removed 46080 bytes)
