# Math::RiceMath::AeroBasic

This module calculates airfoil shapes, lift and pressure coefficients.
It calls the ricemath aero-basic C library through FFI::Platypus.
Angles use radians.

Get the C archive for your system from
[GitHub Releases](https://github.com/ricemath/ricemath-aero-basic/releases).
Extract the archive.
Set `RICEMATH_AERO_BASIC_LIB` to the full path of its shared library.
Use the `.so` file on Linux, the `.dylib` file on macOS or the `.dll` file on Windows.

Install the Perl module:

```sh
cpanm Math::RiceMath::AeroBasic
```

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
