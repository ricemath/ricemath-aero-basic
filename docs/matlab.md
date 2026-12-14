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
| `rm_aerobasic_naca4_thickness` | `ricemath.aerobasic.naca4_thickness(t, x, te)` | Numeric half thickness |
| `rm_aerobasic_naca4_camber` | `ricemath.aerobasic.naca4_camber(m, p, x)` | yc, slope. |
| `rm_aerobasic_naca4_surface` | `ricemath.aerobasic.naca4_surface(m, p, t, x, te)` | xu, yu, xl, yl. |
| `rm_aerobasic_naca4_thickness_max` | `ricemath.aerobasic.naca4_thickness_max(t, te)` | x, value. |
| `rm_aerobasic_joukowski_point` | `ricemath.aerobasic.joukowski_point(mux, muy, theta)` | x, y. |
| `rm_aerobasic_joukowski_lift` | `ricemath.aerobasic.joukowski_lift(mux, muy, alpha)` | cl, chord, gamma. |
| `rm_aerobasic_joukowski_cp` | `ricemath.aerobasic.joukowski_cp(mux, muy, alpha, theta)` | Numeric pressure coefficient |
| `rm_aerobasic_elliptic_wing` | `ricemath.aerobasic.elliptic_wing(aspect_ratio, a0, alpha)` | CL, CDi. |
| `rm_aerobasic_naca5_constants` | `ricemath.aerobasic.naca5_constants(design_cl, p)` | m, k1. |
| `rm_aerobasic_naca5_camber` | `ricemath.aerobasic.naca5_camber(design_cl, p, x)` | yc, slope. |
| `rm_aerobasic_naca5_surface` | `ricemath.aerobasic.naca5_surface(design_cl, p, t, x, te)` | xu, yu, xl, yl. |
| `rm_aerobasic_thin_naca4` | `ricemath.aerobasic.thin_naca4(m, p, alpha)` | alpha_l0, cl, cm_le, cm_c4. |
| `rm_aerobasic_thin_naca4_fourier` | `ricemath.aerobasic.thin_naca4_fourier(m, p, n)` | Numeric Fourier coefficient |
| `rm_aerobasic_solve_dense` | `ricemath.aerobasic.solve_dense(a, n)` | column vector. |
| `rm_aerobasic_lifting_line` | `ricemath.aerobasic.lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)` | struct with fields CL, CDi, e. |
| `rm_aerobasic_naca4_nodes` | `ricemath.aerobasic.naca4_nodes(m, p, t, te, out_len)` | column vector. |
| `rm_aerobasic_hess_smith` | `ricemath.aerobasic.hess_smith(nodes, alpha)` | struct with fields cl_circulation, cl_pressure, cm_origin, cp. |
| `rm_aerobasic_vlm` | `ricemath.aerobasic.vlm(aspect_ratio, taper, sweep, alpha, n)` | struct with fields CL, CDi. |
| `rm_aerobasic_version` | `ricemath.aerobasic.version()` | version text. Errors: none. |

`solve_dense(a, n)` reads an augmented matrix flattened in row order: each of the `n` rows
has `n` coefficients followed by its right-hand side. It returns just the `n` solution values.
It does not modify `a`. `naca4_nodes(..., out_len)` takes the number of points, not panels:
`out_len - 1` must be even and at least 4. It returns interleaved `[x1; y1; x2; y2; ...]`,
from lower trailing edge through leading edge to upper trailing edge.
`hess_smith(nodes, alpha)` takes that same interleaved clockwise representation;
`cp` is a column with one value per panel. `lifting_line` and `vlm` allocate their own work arrays.

Every wrapper supports these two forms:

```matlab
result = ricemath.aerobasic.naca4_thickness(0.12, 0.3, 0);
[result, err] = ricemath.aerobasic.naca4_thickness(0, 0.3, 0);
```

The one-output form throws an exception with identifier `ricemath:aerobasic:<kind>`.
C kinds are `invalid_input`, `not_finite`, `not_converged`, `singular`, `null_pointer`,
`panic` and `unknown_error`. Gateway misuse can also throw `ricemath:aerobasic:usage`.
In the two-output form a C failure returns `result = []` and an `err` struct; success returns
`err = []`. Gateway input validation also gives an `invalid_input` struct, but argument-count
or gateway usage errors can still throw. The struct contains the full C `status`, `kind_name`,
`message`, and whichever detail fields the C record sets: `argument`, `index`, `field`, `reason`.
Do not assume optional fields are present. The low eight status bits are the kind; higher bits
encode the argument position. `argument` is one-based when set. An array call stops on its
first error and returns no partial result. `version()` returns version text.
The C helpers `rm_aerobasic_error_kind` and `rm_aerobasic_error_kind_name` are represented by
these error fields, with no separate MATLAB wrapper.

## Bits

All numerical results come from the C library and Rust core. The wrappers do no numerical
approximation. Transcendental functions use the core's `libm` dependency. Fixture replay checks
f64 and f32 result bits against native Rust results and checks full status codes, error fields
and messages. Printed decimal examples show only 12 significant digits; use replay for bit checks.
Agreement with the mathematical models does not imply agreement with measured airfoil data.

## Lint and tests

From the repository root, run `nice -n 10 tools/gate.sh`. The gate checks:

- Generated files with `python3 -I tools/matlab/gen_mex.py --check`.
- MATLAB style, lint and metrics with `mh_style matlab`, `mh_lint matlab` and
  `mh_metric --ci matlab` (MISS_HIT).
- The MEX C gateway with GCC warnings and analyzer, clang-tidy and cppcheck.
- Native fixture results generated by the Rust example, then every `matlab/tests/test_*.m`
  through `matlab/tests/run_tests.m`, including both precisions and all fixture rows.
- The exact script and output below, API table completeness, and temporary package build,
  install, load and uninstall. The package test takes under one minute.

After building the gateway, the Octave test commands used by the gate are:

```sh
nice -n 10 cargo run --offline --locked -j 2 --quiet \
  -p ricemath-aero-basic-wasm --example fixture_results > target/matlab/fixture_results.tsv
RICEMATH_AERO_BASIC_RESULTS="$PWD/target/matlab/fixture_results.tsv" \
  octave --no-gui --no-window-system --norc --quiet --eval \
  "addpath('matlab/src', 'matlab/generated', 'target/matlab', 'matlab/tests'); exit(run_tests())"
```

Missing tools are errors. Lint exceptions must use `% mh:ignore_style -- <reason>` or
`%| pragma Justify(mh_metric, "<metric>", "<reason>");` on the smallest applicable item.
No exception is needed for the example or package builder.

## Example

The script [`matlab/examples/example.m`](../matlab/examples/example.m) calls five modules
and reports one input error using the two-output form. `test_docs.m` compares the script and
its captured output line by line; a changed output line is reported by number.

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

<!-- expected output of matlab/examples/example.m -->
```text
half thickness: 0.060017266394
mean line: 0.016568721374 -0.0220916284986
Joukowski lift: 0.96485869199 chord: 4.03360419291
wing lift: 0.251225472122 induced drag: 0.00251123573304
single thin airfoil lift: 0.541954159737
error 257 invalid_input: invalid input t: must be finite and greater than 0
```
