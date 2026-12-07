# C library of ricemath-aero-basic

The crate `capi/` (package `ricemath-aero-basic-capi`) gives 39 C functions: 18 calculation
functions with a `double` form and a `float` form (suffix `_f32`), and three fixed functions
(`rm_aerobasic_error_kind`, `rm_aerobasic_error_kind_name`, `rm_aerobasic_version`).

The library is thin. It has no formula of its own: each calculation function checks its pointers,
calls one function of the Rust crate `ricemath-aero-basic` and writes the Rust result to the caller's
memory. The values are the bits of the Rust result. The library is not published.

## Build

```sh
cargo build --release -p ricemath-aero-basic-capi
```

The build writes two libraries to `target/release/`:

- `libricemath_aero_basic_capi.a`, the static library;
- `libricemath_aero_basic_capi.so` (`.dylib` on macOS, `.dll` on Windows), the shared library.

## Link

The header is `capi/include/ricemath_aerobasic.h`. It is valid C99 and C++11.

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

## Header generator

Do not edit the header by hand. `python3 -I tools/gen_capi.py` writes it from `capi/src/lib.rs`, and
`python3 -I tools/gen_capi.py --check` (a step of `tools/gate.sh`) fails when the header is not current.

## Name rule

- Every name starts with `rm_aerobasic_` (functions) or `RM_AEROBASIC_` (constants).
- The part after the prefix is the name of the Rust function, for example `rm_aerobasic_naca4_camber`
  calls `naca4_camber`.
- The `double` form has no suffix. The `float` form has the suffix `_f32` and takes `float` in place
  of `double` for every real argument, buffer and output.
- The last argument of every calculation function is `RmAerobasicErrorDetail *detail`, or null.
- A trailing-edge argument `te` is an `int32_t`: 0 open, 1 closed.

## Code rule

Every calculation function returns an `int32_t` code. Zero is success.

- The low byte is the kind: `rm_aerobasic_error_kind(code)` gives it (`code & 255`).
- The upper bits are the one-based position of the C argument at fault, 0 when no argument is at fault.
  The zero-based position is `code / 256 - 1`.
- `rm_aerobasic_error_kind_name(code)` gives a static, zero-terminated name of the kind.

| Kind | Value | Name | Cause |
|---|---|---|---|
| `RM_AEROBASIC_OK` | 0 | `ok` | Success |
| `RM_AEROBASIC_INVALID_INPUT` | 1 | `invalid_input` | Rust `Error::InvalidInput` |
| `RM_AEROBASIC_NOT_FINITE` | 2 | `not_finite` | Rust `Error::NotFinite` |
| `RM_AEROBASIC_NOT_CONVERGED` | 3 | `not_converged` | Rust `Error::NotConverged` |
| `RM_AEROBASIC_SINGULAR` | 4 | `singular` | Rust `Error::Singular` |
| `RM_AEROBASIC_NULL_POINTER` | 5 | `null_pointer` | A required pointer is null |
| `RM_AEROBASIC_PANIC` | 6 | `panic` | An internal panic was caught |
| `RM_AEROBASIC_UNKNOWN_ERROR` | 7 | `unknown` | An unrecognized Rust error |

When a call fails, the library does not write to `out`.

### Detail struct

`RmAerobasicErrorDetail` is caller-owned (208 bytes). When `detail` is not null, every call writes it:
all zero on success, and on failure:

| Field | Type | Content |
|---|---|---|
| `code` | `int32_t` | The returned code |
| `set` | `uint32_t` | Bit mask of the numeric fields that hold a value (`RM_AEROBASIC_DETAIL_*`) |
| `expected`, `found`, `index` | `uint64_t` | Integers; `index` is the iteration count of `not_converged` |
| `expected_value`, `found_value` | `double` | Real values |
| `field` | `char[32]` | Zero-terminated name of the argument at fault, or empty |
| `reason` | `char[128]` | Zero-terminated explanation |

Error texts cross the boundary only through the detail struct.

## Threads

The library keeps no stored state between calls: a call reads only its arguments and writes only
its outputs, its buffers and its detail struct. Calls
from different threads are safe when their buffers, outputs and detail structs do not overlap.

## Functions

Each function in the table also has a `_f32` form. `out` has the count of values in the column
Outputs, in the order of the Rust result array.

| C function | Arguments (before `detail`) | Outputs | Rust function |
|---|---|---|---|
| `rm_aerobasic_solve_dense` | `a, a_len, n, out` | `n` solution values; `a` is overwritten | `solve_dense` |
| `rm_aerobasic_naca4_thickness` | `t, x, te, out` | 1 | `naca4_thickness` |
| `rm_aerobasic_naca4_camber` | `m, p, x, out` | 2 | `naca4_camber` |
| `rm_aerobasic_naca4_surface` | `m, p, t, x, te, out` | 4 | `naca4_surface` |
| `rm_aerobasic_naca4_thickness_max` | `t, te, out` | 2 | `naca4_thickness_max` |
| `rm_aerobasic_joukowski_point` | `mux, muy, theta, out` | 2 | `joukowski_point` |
| `rm_aerobasic_joukowski_lift` | `mux, muy, alpha, out` | 3 | `joukowski_lift` |
| `rm_aerobasic_joukowski_cp` | `mux, muy, alpha, theta, out` | 1 | `joukowski_cp` |
| `rm_aerobasic_lifting_line` | `aspect_ratio, taper, alpha_root, washout, a0, n, work, work_len, out` | 3 | `lifting_line` |
| `rm_aerobasic_elliptic_wing` | `aspect_ratio, a0, alpha, out` | 2 | `elliptic_wing` |
| `rm_aerobasic_naca5_constants` | `design_cl, p, out` | 2 | `naca5_constants` |
| `rm_aerobasic_naca5_camber` | `design_cl, p, x, out` | 2 | `naca5_camber` |
| `rm_aerobasic_naca5_surface` | `design_cl, p, t, x, te, out` | 4 | `naca5_surface` |
| `rm_aerobasic_naca4_nodes` | `m, p, t, te, out, out_len` | `2 * out_len` (x, y pairs) | `naca4_nodes` |
| `rm_aerobasic_hess_smith` | `nodes, nodes_len, alpha, work, work_len, cp, cp_len, out` | 3, and `cp` | `hess_smith` |
| `rm_aerobasic_thin_naca4` | `m, p, alpha, out` | 4 | `thin_naca4` |
| `rm_aerobasic_thin_naca4_fourier` | `m, p, n, out` | 1 | `thin_naca4_fourier` |
| `rm_aerobasic_vlm` | `aspect_ratio, taper, sweep, alpha, n, work, work_len, out` | 2 | `vlm` |

| Fixed function | Result |
|---|---|
| `int32_t rm_aerobasic_error_kind(int32_t code)` | The kind of a code |
| `const char *rm_aerobasic_error_kind_name(int32_t code)` | Static name of the kind |
| `const char *rm_aerobasic_version(void)` | Static crate version |

The meaning, units and limits of each argument are in the Rust documentation of the Rust function and
in its specification under `spec/`.

## Example

[`capi/examples/example.c`](../capi/examples/example.c) makes typical calls of different modules and
one failed call. A step of `tools/gate.sh` builds it against the static and the shared library and
compares the output of both programs with the block below, so this block stays current.

<!-- expected output of capi/examples/example.c -->
```text
version 0.1.0
naca4_thickness t=0.12 x=0.3: 0.0600172663939703
naca5_camber cl=0.3 p=0.15 x=0.25: 0.0165687213739599 -0.0220916284986132
joukowski_lift mu=(0.1,0.1) alpha=0.05: 0.964858691990419 4.03360419291089 1.94592903278954
lifting_line AR=8 taper=0.5 n=4: 0.249543773468314 0.00251420667175845 0.985490953036822
thin_naca4_f32 m=0.02 p=0.4 alpha=0.05: -0.0362547 0.541954 -0.188608 -0.0531195
failed call naca4_thickness t=0: code 257 kind 1 invalid_input position 0
detail field "t" reason "must be finite and greater than 0"
```
