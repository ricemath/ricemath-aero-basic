# Math::RiceMath::AeroBasic

This module calculates airfoil shapes, lift and pressure coefficients.
It calls the ricemath aero-basic C library through FFI::Platypus.
It provides double and single precision functions.
Lengths use chord or span units. Angles use radians.

Get the C archive for your system from
[GitHub Releases](https://github.com/ricemath/ricemath-aero-basic/releases).
Extract the archive.
Set `RICEMATH_AERO_BASIC_LIB` to the full path of its shared library.
Use the `.so` file on Linux, the `.dylib` file on macOS or the `.dll` file on Windows.

Install the Perl module after it is available on CPAN:

```sh
cpanm Math::RiceMath::AeroBasic
```

The loader checks the environment override first.
A missing override path causes an error.
Next it checks optional Alien::RiceMath, installed share directories,
optional FFI::CheckLib, system library paths and the repository build directory.
The only required runtime dependency is FFI::Platypus 2.00 or later.
Perl 5.20 or later is required.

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
