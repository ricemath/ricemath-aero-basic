# Math::RiceMath::AeroBasic

This module calculates airfoil shapes, lift and pressure coefficients.
It calls the ricemath aero-basic C library through FFI::Platypus.
Angles use radians.

Get the C archive for your system from
[GitHub Releases](https://github.com/ricemath/ricemath-aero-basic/releases).
Extract the archive.
Set `RICEMATH_AERO_BASIC_LIB` to the full path of its shared library.
Use the `.so` file on Linux, the `.dylib` file on macOS or the `.dll` file on Windows.

`cpanm Math::RiceMath::AeroBasic`

If the registry does not have this version, build it from the source: see the steps in the [Perl user guide](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md).

```perl
use strict;
use warnings;
use Math::RiceMath::AeroBasic qw(naca4_thickness);

my $half_thickness = naca4_thickness(0.12, 0.3, 0);
printf "Half thickness: %.6f\n", $half_thickness;
```

See [docs/perl.md](https://github.com/ricemath/ricemath-aero-basic/blob/HEAD/docs/perl.md)
for all functions and error details.

License: MIT OR Apache-2.0. See `LICENSE`.

## Number types

The existing calls accept floating point numbers, including the `_f32` forms.
The C `_ratio` and `_i64` forms are not exported by this package:
the forms of this language come with its own task.

## Calls added for the reflexed, 6-series and wing functions

Each call has an `_f32` form. A result with several values is a hash reference. A bad input dies with
a `Math::RiceMath::AeroBasic::Error` object.

| Call | Inputs | Result |
| --- | --- | --- |
| `naca5_reflex_constants(designation)` | 221, 231, 241 or 251 | `m`, `k1`, `k2_k1` |
| `naca5_reflex_camber(designation, design_cl, x)` | | `yc`, `slope` |
| `naca5_reflex_surface(designation, design_cl, t, x, te)` | `te` is 0 or 1 | `xu`, `yu`, `xl`, `yl` |
| `naca6_mean_line(loading, design_cl, x)` | | `yc`, `slope` |
| `naca6_mean_line_g_h(loading)` | | `g`, `h` |
| `vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, \@camber_slope, \@moment_ref, \@work)` | `spacing` is 0 (equal) or 1 (cosine); `work` has `N * (N + 1)` entries, `N = strips * rows` | `cl`, `cdi`, `cm` |
| `lifting_line_general(aspect_ratio, taper, \@alphas, a0, \@work)` | `work` has `n * (n + 1)` entries | `cl`, `cdi`, `roll` |
| `lifting_line_nonlinear(aspect_ratio, taper, \@alphas, \&section, undef, damping, tolerance, max_steps, \@work)` | `section->(station, angle)`; `work` has `2 * n` entries | `cl`, `cdi`, `roll` |

An exception in `section` is caught. It gives an error of kind `not_finite`.
For example outputs of these calls, see the [Perl user guide](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md).
