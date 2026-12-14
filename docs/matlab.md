# MATLAB and GNU Octave

## Status

The `ricemath.aerobasic` functions are not published. Build from this checkout.
The Octave package contains a prebuilt MEX gateway, so its archive is specific to
its operating system, architecture and Octave ABI. It is not a MATLAB binary.
The wrappers call the C library for every numerical result.
The models are incompressible and inviscid; they do not model viscosity or stall.

## Build with Octave

Use Octave 8.0.0 or later, its development tools (`mkoctfile`), a C compiler,
Python 3 for the wrapper list, and an offline-ready Rust toolchain. From the repository root,
the Linux commands used by the gate are:

```sh
nice -n 10 cargo build --offline --locked --release -j 2 -p ricemath-aero-basic-capi
mkdir -p target/matlab
CFLAGS="-std=c99 -Wall -Wextra -Werror" mkoctfile --mex \
  -Icapi/include -Imatlab/src -Imatlab/generated matlab/src/mex_core.c \
  target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm \
  -o target/matlab/ricemath_aerobasic_mex.mex
```

Start Octave in the repository root and use the checkout directly:

```matlab
addpath(fullfile(pwd(), 'matlab', 'src'), ...
        fullfile(pwd(), 'matlab', 'generated'), fullfile(pwd(), 'target', 'matlab'));
run('matlab/examples/example.m');
```

To build and install a package instead, use an output directory outside the checkout.
Its parent must already exist. The builder stages and archives only under that directory;
it does not compile the gateway or change the checkout. `DESCRIPTION` must match the
crate version. `INDEX` is written from `tools/matlab/gen_mex.py --list`, plus `version`.
Both licences are included, with the MIT text also supplied as Octave's `COPYING`.

```matlab
addpath(fullfile(pwd(), 'matlab', 'pkg'));
archive = build_pkg(tempname(), fullfile(pwd(), 'target', 'matlab', ...
                                       'ricemath_aerobasic_mex.mex'));
pkg('install', '-local', archive);
rmpath(fullfile(pwd(), 'matlab', 'src'), fullfile(pwd(), 'matlab', 'generated'), ...
        fullfile(pwd(), 'target', 'matlab'));
clear ricemath_aerobasic_mex ricemath_aerobasic_call;
pkg('load', 'ricemath-aerobasic');
r = ricemath.aerobasic.naca4_thickness(0.12, 0.3, 0);
```

The archive is named `ricemath-aerobasic-<version>.tar.gz`. A normal `pkg install -local`
uses your Octave package prefix and registry. The package test uses temporary locations for both,
loads the installed functions without the checkout paths, and uninstalls on cleanup.
Use `pkg('uninstall', '-local', 'ricemath-aerobasic')` to remove your installation.

## Build with MATLAB

Build the C static library with the cargo command above. On Linux, from the repository root,
run this in MATLAB with a configured C compiler:

```matlab
mex('-R2018a', '-Icapi/include', '-Imatlab/src', '-Imatlab/generated', ...
    'matlab/src/mex_core.c', 'target/release/libricemath_aero_basic_capi.a', ...
    '-ldl', '-lpthread', '-lm', '-outdir', 'target/matlab', ...
    '-output', 'ricemath_aerobasic_mex');
addpath(fullfile(pwd(), 'matlab', 'src'), ...
        fullfile(pwd(), 'matlab', 'generated'), fullfile(pwd(), 'target', 'matlab'));
```

Use the compiler and library format of your platform; the system libraries above are for Linux.
An Octave MEX must be rebuilt for MATLAB. MATLAB does not install Octave packages.
The gate has no MATLAB licence, so the MATLAB build and `checkcode` are not run by it.
`checkcode` is an owner validation step (D54), including the example and generated wrappers.

## API

The [C API](c-api.md) defines the argument units, limits, status codes and algorithms.
The [Rust function guide](../README.md#functions) explains the physical quantities.
Angles are radians, airfoil lengths are chord fractions, wing geometry uses span units,
and free-stream speed is 1. Joukowski coordinates use the map's own length scale.
`te` is numeric: 0 for open, 1 for closed. Counts must be finite integers within the C limits.

Use real, full `double` or `single` inputs. If any input is `single`, the gateway calls the
`_f32` C export and returns `single` numerical fields; otherwise it calls the double export.
For scalar functions, inputs may be scalars or arrays of one common size. Scalars broadcast;
each numerical field has the input shape. Complex, sparse and mismatched arrays are rejected.
The five buffer functions accept scalar parameters and real row or column vectors, not matrices.
The gateway copies inputs, allocates scratch buffers and returns column vectors.

In the table, each numerical C export also has an `_f32` variant. The C buffer, length and
error-detail arguments are managed by the gateway rather than passed by MATLAB callers.
Struct fields have the spelling and case shown below.

| C export | MATLAB call (arguments in order) | Result or result fields |
|---|---|---|
| `rm_aerobasic_naca4_thickness` | `ricemath.aerobasic.naca4_thickness(t, x, te)` | half. |
| `rm_aerobasic_naca4_camber` | `ricemath.aerobasic.naca4_camber(m, p, x)` | yc, slope. |
| `rm_aerobasic_naca4_surface` | `ricemath.aerobasic.naca4_surface(m, p, t, x, te)` | xu, yu, xl, yl. |
| `rm_aerobasic_naca4_thickness_max` | `ricemath.aerobasic.naca4_thickness_max(t, te)` | x, value. |
| `rm_aerobasic_joukowski_point` | `ricemath.aerobasic.joukowski_point(mux, muy, theta)` | x, y. |
| `rm_aerobasic_joukowski_lift` | `ricemath.aerobasic.joukowski_lift(mux, muy, alpha)` | cl, chord, gamma. |
| `rm_aerobasic_joukowski_cp` | `ricemath.aerobasic.joukowski_cp(mux, muy, alpha, theta)` | cp. |
| `rm_aerobasic_elliptic_wing` | `ricemath.aerobasic.elliptic_wing(aspect_ratio, a0, alpha)` | CL, CDi. |
| `rm_aerobasic_naca5_constants` | `ricemath.aerobasic.naca5_constants(design_cl, p)` | m, k1. |
| `rm_aerobasic_naca5_camber` | `ricemath.aerobasic.naca5_camber(design_cl, p, x)` | yc, slope. |
| `rm_aerobasic_naca5_surface` | `ricemath.aerobasic.naca5_surface(design_cl, p, t, x, te)` | xu, yu, xl, yl. |
| `rm_aerobasic_thin_naca4` | `ricemath.aerobasic.thin_naca4(m, p, alpha)` | alpha_l0, cl, cm_le, cm_c4. |
| `rm_aerobasic_thin_naca4_fourier` | `ricemath.aerobasic.thin_naca4_fourier(m, p, n)` | coefficient. |
| `rm_aerobasic_solve_dense` | `ricemath.aerobasic.solve_dense(a, n)` | column vector. |
| `rm_aerobasic_lifting_line` | `ricemath.aerobasic.lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)` | struct with fields CL, CDi, e. |
| `rm_aerobasic_naca4_nodes` | `ricemath.aerobasic.naca4_nodes(m, p, t, te, out_len)` | column vector. |
| `rm_aerobasic_hess_smith` | `ricemath.aerobasic.hess_smith(nodes, alpha)` | struct with fields cl_circulation, cl_pressure, cm_origin, cp. |
| `rm_aerobasic_vlm` | `ricemath.aerobasic.vlm(aspect_ratio, taper, sweep, alpha, n)` | struct with fields CL, CDi. |
| `rm_aerobasic_version` | `ricemath.aerobasic.version()` | version text. Errors: none. |
