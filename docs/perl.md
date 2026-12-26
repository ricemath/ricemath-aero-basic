# Perl user guide for ricemath-aero-basic

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model glider, a drone wing or a wind turbine blade needs to know the outline of the wing and how much lift it gives. This library gives you the outline and the lift from a few numbers. For example, you give the thickness and the curve of a standard wing shape, and the library gives you the points of its top and bottom surface. Then you give the angle of the wing to the air, and the library tells you the lift. All the functions run without a network and without extra packages.

This page is for Perl users. The Perl module is `Math::RiceMath::AeroBasic`. It calls the same Rust core as the other languages, so each result has the same bits.

## Install

The package is not on CPAN yet. Until then, build it from the source. Do these steps in a copy of this repository:

1. Install Rust 1.85 or later and a C compiler.
2. Build the C library: `cargo build --release -p ricemath-aero-basic-capi`.
3. Install `FFI::Platypus` version 2.00 or later and, for the tests, `Test2::V0`.
4. Set `PERL5LIB` to the folder `perl/lib` of the copy (or use `perl -Iperl/lib`, or `use lib 'perl/lib';`).
5. Set `RICEMATH_AERO_BASIC_LIB` to the full path of the shared library, for example `target/release/libricemath_aero_basic_capi.so`. This step is optional when you built the library in the copy: the loader then finds `target/release/`.

Then write `use Math::RiceMath::AeroBasic qw(naca4_thickness);`.

You can also use a prebuilt C library from [GitHub Releases](https://github.com/ricemath/ricemath-aero-basic/releases): extract it, and set `RICEMATH_AERO_BASIC_LIB` to its full shared-library path. An explicit path works without `Alien::RiceMath`. Otherwise the loader checks Alien, installed share directories, `FFI::CheckLib`, system paths, and the repository build, in that order.

When the package is on CPAN, this command installs it:

```sh
cpanm Math::RiceMath::AeroBasic
```

`cpanm` then installs the C library through the `Alien::RiceMath` runtime prerequisite.

**Supported:** Perl 5.20 or later on Linux and macOS. The module needs `FFI::Platypus` version 2.00 or later. The tests also need `Test2::V0`.

1. Build the C library: `cargo build --release -p ricemath-aero-basic-capi`.
2. Install the Perl module `FFI::Platypus` (version 2.00 or later) with your package manager or with `cpanm FFI::Platypus`.
3. Optional: set the variable `RICEMATH_AERO_BASIC_LIB` to the path of the shared library. If no installed library is found, the module checks `target/release/libricemath_aero_basic_capi.so` (`.dylib` on macOS) of the repository.
4. Import the functions that you need. Every function is exported on request only:

```perl
use lib 'perl/lib';
use Math::RiceMath::AeroBasic qw(naca4_thickness);
```

All angles are in radians. The argument `te` is 0 for an open back edge or 1 for a closed back edge. Arrays are array references. Each function has a `_f32` twin that rounds the inputs and does the work in single precision.

## Quick start

This program uses real inputs and prints a result. Save it as `example.pl` and run it with `perl -Iperl/lib example.pl`.

```perl
package main;
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../lib";
use Math::RiceMath::AeroBasic
    qw(naca4_thickness joukowski_lift elliptic_wing thin_naca4 solve_dense);

my $t = naca4_thickness( 0.12, 0.3, 1 );
printf "naca4_thickness: %.6f\n", $t;
my $j = joukowski_lift( 0.1, 0.0, 0.05 );
printf "joukowski_lift: cl=%.6f chord=%.6f\n", $j->{cl}, $j->{chord};
my $e = elliptic_wing( 6.0, 6.283185307179586, 0.05 );
printf "elliptic_wing: cl=%.6f cdi=%.6f\n", $e->{cl}, $e->{cdi};
my $s = thin_naca4( 0.02, 0.4, 0.05 );
printf "thin_naca4: cl=%.6f\n", $s->{cl};
my $x = solve_dense( [ 2, 1, 5, 1, 3, 10 ], 2 );
printf "solve_dense: %.6f %.6f\n", $x->[0], $x->[1];
my $ok = eval { naca4_thickness( -1, 0.3, 1 ); 1 };

if ( !$ok && ref $@ && $@->isa('Math::RiceMath::AeroBasic::Error') ) {
    printf "error: %s\n", $@->kind_name;
}

1;
```

<!-- expected output of perl/examples/example.pl -->

```text
naca4_thickness: 0.060007
joukowski_lift: cl=0.342576 chord=4.033333
elliptic_wing: cl=0.235619 cdi=0.002945
thin_naca4: cl=0.541954
solve_dense: 1.000000 3.000000
error: invalid_input
```

This short program shows how to catch an error. The thickness `-1` is not valid, so the call throws.

```perl
use strict;
use warnings;
use Math::RiceMath::AeroBasic qw(naca4_thickness);

my $ok = eval { naca4_thickness( -1, 0.3, 1 ); 1 };
if ( !$ok && ref $@ && $@->isa('Math::RiceMath::AeroBasic::Error') ) {
    printf "error kind: %s, field: %s\n", $@->kind_name, $@->field;
}
```

## Functions

Each function has a section below. The `_f32` twin of each function has the same call and the same result in single precision.

| Function | What it does |
| --- | --- |
| [`naca4_thickness`](#naca4_thickness) | Tells you how thick a NACA 4-digit airfoil is at one place along the chord. |
| [`naca4_camber`](#naca4_camber) | Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. |
| [`naca4_surface`](#naca4_surface) | Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. |
| [`naca4_thickness_max`](#naca4_thickness_max) | Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. |
| [`naca5_constants`](#naca5_constants) | Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. |
| [`naca5_camber`](#naca5_camber) | Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. |
| [`naca5_surface`](#naca5_surface) | Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. |
| [`thin_naca4`](#thin_naca4) | Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. |
| [`thin_naca4_fourier`](#thin_naca4_fourier) | Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. |
| [`joukowski_point`](#joukowski_point) | Gives you one point on the outline of a Joukowski airfoil. |
| [`joukowski_lift`](#joukowski_lift) | Tells you the exact lift of a Joukowski airfoil at one angle of attack. |
| [`joukowski_cp`](#joukowski_cp) | Tells you the exact pressure on the surface of a Joukowski airfoil at one point. |
| [`naca4_nodes`](#naca4_nodes) | Makes the list of corner points of a NACA 4-digit airfoil for a panel method. |
| [`hess_smith`](#hess_smith) | Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. |
| [`lifting_line`](#lifting_line) | Tells you the lift and the induced drag of a straight wing with a taper and a twist. |
| [`elliptic_wing`](#elliptic_wing) | Tells you the lift and the induced drag of a wing that has an elliptic lift spread. |
| [`vlm`](#vlm) | Tells you the lift and the induced drag of a flat wing that can taper and sweep back. |
| [`solve_dense`](#solve_dense) | Solves a set of linear equations. |
| [`naca5_reflex_constants`](#naca5_reflex_constants) | Gives the constants of a reflexed NACA 5-digit centre line. |
| [`naca5_reflex_camber`](#naca5_reflex_camber) | Gives the height and slope of a reflexed NACA 5-digit centre line. |
| [`naca5_reflex_surface`](#naca5_reflex_surface) | Gives a top and a bottom surface point of a reflexed NACA 5-digit airfoil. |
| [`naca6_mean_line`](#naca6_mean_line) | Gives the height and slope of a NACA 6-series centre line. |
| [`naca6_mean_line_g_h`](#naca6_mean_line_g_h) | Gives the two constants of a NACA 6-series centre line. |
| [`naca6_thickness`](#naca6_thickness) | Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section. |
| [`naca6_thickness_max`](#naca6_thickness_max) | Gives the chord place of the largest thickness of a 6-series family. |
| [`naca6_leading_edge_radius`](#naca6_leading_edge_radius) | Gives the leading edge radius of a 6-series section. |
| [`naca6_surface`](#naca6_surface) | Gives a top and a bottom surface point of a 6-series section. |
| [`vlm_general`](#vlm_general) | Like `vlm`, with cosine strips, rows, camber, dihedral and moment. |
| [`lifting_line_general`](#lifting_line_general) | Gives lift, induced drag and roll for different angles across the span. |
| [`lifting_line_nonlinear`](#lifting_line_nonlinear) | Like `lifting_line_general`, with your own section lift curve. |

Not in this language: batch_kernel, elliptic_wing_batch, naca4_camber_batch, naca4_thickness_batch

The batch functions and `batch_kernel` are only in the Rust library.

### `naca4_thickness`

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Call:** `Math::RiceMath::AeroBasic::naca4_thickness(t, x, te)`, or `naca4_thickness(t, x, te)` after you import it. The single precision twin is `naca4_thickness_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `t` | number | none (fraction or ratio) | full thickness as a fraction of the chord, no unit. | Use 0. 12 for a NACA 0012. It must be above 0 and at most 1. |
| `x` | number | none (fraction or ratio) | place along the chord, no unit. | It runs from 0 at the front to 1 at the back. It must be from 0 to 1. |
| `te` | integer | none | `TrailingEdge::Open` keeps a small thickness at the back edge. `TrailingEdge::Closed` makes the back edge sharp. | Any finite number. |

**Result:** A number (the half thickness). the half thickness, as a fraction of the chord.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `t` or `x` is not a finite number or is out of range

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca4_thickness);

my $r = naca4_thickness( 0.12, 0.3, 1 );
printf "%.6f\n", $r;
```

Printed output:

```text
0.060007
```

**Method:** It uses the polynomial that defines the NACA thickness.

### `naca4_camber`

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `Math::RiceMath::AeroBasic::naca4_camber(m, p, x)`, or `naca4_camber(m, p, x)` after you import it. The single precision twin is `naca4_camber_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | number | none (fraction or ratio) | largest camber as a fraction of the chord, no unit. | It must be from 0 to 0. 5. Use 0. 02 for a NACA 2412. |
| `p` | number | none (fraction or ratio) | place of the largest camber as a fraction of the chord. | It must be from 0 up to but not including 1. It must be above 0 when `m` is above 0. |
| `x` | number | none | place along the chord, from 0 to 1. | place along the chord, from 0 to 1. |

**Result:** A hash reference with `yc` and `slope`. two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca4_camber);

my $r = naca4_camber( 0.02, 0.4, 0.3 );
printf "yc=%.6f slope=%.6f\n", $r->{yc}, $r->{slope};
```

Printed output:

```text
yc=0.018750 slope=0.025000
```

**Method:** It uses two parabolas that join at the place of the largest camber.

### `naca4_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Call:** `Math::RiceMath::AeroBasic::naca4_surface(m, p, t, x, te)`, or `naca4_surface(m, p, t, x, te)` after you import it. The single precision twin is `naca4_surface_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | number | none (fraction or ratio) | largest camber, fraction of the chord, from 0 to 0. | largest camber, fraction of the chord, from 0 to 0. 5. |
| `p` | number | none (fraction or ratio) | place of the largest camber, fraction of the chord, from 0 up to but not including 1. | place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0. |
| `t` | number | none (fraction or ratio) | full thickness, fraction of the chord, above 0 and at most 1. | full thickness, fraction of the chord, above 0 and at most 1. |
| `x` | number | none | place on the mean line, from 0 to 1. | place on the mean line, from 0 to 1. |
| `te` | integer | none | open or closed back edge. | Any finite number. |

**Result:** A hash reference with `xu`, `yu`, `xl` and `yl`. four numbers in chord units: top x, top y, bottom x and bottom y.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `m`, `p`, `t` or `x` is not a finite number or is out of range

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca4_surface);

my $r = naca4_surface( 0.02, 0.4, 0.12, 0.3, 1 );
printf "xu=%.6f yu=%.6f xl=%.6f yl=%.6f\n", $r->{xu}, $r->{yu}, $r->{xl}, $r->{yl};
```

Printed output:

```text
xu=0.298500 yu=0.078738 xl=0.301500 yl=-0.041238
```

**Method:** It adds the half thickness to the mean line along the normal of the mean line.

### `naca4_thickness_max`

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Call:** `Math::RiceMath::AeroBasic::naca4_thickness_max(t, te)`, or `naca4_thickness_max(t, te)` after you import it. The single precision twin is `naca4_thickness_max_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `t` | number | none (fraction or ratio) | full thickness, fraction of the chord, above 0 and at most 1. | full thickness, fraction of the chord, above 0 and at most 1. |
| `te` | integer | none | open or closed back edge. | Any finite number. |

**Result:** A hash reference with `x` and `thickness`. two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `t` is not a finite number or is out of range

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca4_thickness_max);

my $r = naca4_thickness_max( 0.12, 1 );
printf "x=%.6f thickness=%.6f\n", $r->{x}, $r->{thickness};
```

Printed output:

```text
x=0.299528 thickness=0.060007
```

**Method:** It finds the place where the slope of the thickness is zero, with a bisection search.

### `naca5_constants`

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Call:** `Math::RiceMath::AeroBasic::naca5_constants(design_cl, p)`, or `naca5_constants(design_cl, p)` after you import it. The single precision twin is `naca5_constants_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `design_cl` | number | none (fraction or ratio) | the lift coefficient that the curve is made for, no unit, above 0 and at most 2. | the lift coefficient that the curve is made for, no unit, above 0 and at most 2. |
| `p` | number | none (fraction or ratio) | place of the largest camber, fraction of the chord, from 0. | place of the largest camber, fraction of the chord, from 0. 05 to 0. 4. |

**Result:** A hash reference with `m` and `k1`. two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `design_cl` or `p` is not a finite number or is out of range, or a result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca5_constants);

my $r = naca5_constants( 0.3, 0.15 );
printf "m=%.6f k1=%.6f\n", $r->{m}, $r->{k1};
```

Printed output:

```text
m=0.202682 k1=15.919652
```

**Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.

### `naca5_camber`

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `Math::RiceMath::AeroBasic::naca5_camber(design_cl, p, x)`, or `naca5_camber(design_cl, p, x)` after you import it. The single precision twin is `naca5_camber_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `design_cl` | number | none | design lift coefficient, above 0 and at most 2. | design lift coefficient, above 0 and at most 2. |
| `p` | number | none (fraction or ratio) | place of the largest camber, fraction of the chord, from 0. | place of the largest camber, fraction of the chord, from 0. 05 to 0. 4. |
| `x` | number | none | place along the chord, from 0 to 1. | place along the chord, from 0 to 1. |

**Result:** A hash reference with `yc` and `slope`. two numbers: the height of the mean line and its slope. The slope has no unit.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `design_cl`, `p` or `x` is not a finite number or is out of range, or a result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca5_camber);

my $r = naca5_camber( 0.3, 0.15, 0.3 );
printf "yc=%.6f slope=%.6f\n", $r->{yc}, $r->{slope};
```

Printed output:

```text
yc=0.015464 slope=-0.022092
```

**Method:** It uses the two cubic parts of the standard mean line.

### `naca5_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:** `Math::RiceMath::AeroBasic::naca5_surface(design_cl, p, t, x, te)`, or `naca5_surface(design_cl, p, t, x, te)` after you import it. The single precision twin is `naca5_surface_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `design_cl` | number | none | design lift coefficient, above 0 and at most 2. | design lift coefficient, above 0 and at most 2. |
| `p` | number | none (fraction or ratio) | place of the largest camber, fraction of the chord, from 0. | place of the largest camber, fraction of the chord, from 0. 05 to 0. 4. |
| `t` | number | none (fraction or ratio) | full thickness, fraction of the chord, above 0 and at most 1. | full thickness, fraction of the chord, above 0 and at most 1. |
| `x` | number | none | place on the mean line, from 0 to 1. | place on the mean line, from 0 to 1. |
| `te` | integer | none | open or closed back edge. | Any finite number. |

**Result:** A hash reference with `xu`, `yu`, `xl` and `yl`. four numbers in chord units: top x, top y, bottom x and bottom y.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `design_cl`, `p`, `t` or `x` is not a finite number or is out of range, or a result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca5_surface);

my $r = naca5_surface( 0.3, 0.15, 0.12, 0.3, 1 );
printf "xu=%.6f yu=%.6f xl=%.6f yl=%.6f\n", $r->{xu}, $r->{yu}, $r->{xl}, $r->{yl};
```

Printed output:

```text
xu=0.301325 yu=0.075457 xl=0.298675 yl=-0.044528
```

**Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.

### `thin_naca4`

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:** `Math::RiceMath::AeroBasic::thin_naca4(m, p, alpha)`, or `thin_naca4(m, p, alpha)` after you import it. The single precision twin is `thin_naca4_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | number | none (fraction or ratio) | largest camber, fraction of the chord, from 0 to 0. | largest camber, fraction of the chord, from 0 to 0. 5. |
| `p` | number | none (fraction or ratio) | place of the largest camber, fraction of the chord, from 0 up to but not including 1. | place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0. |
| `alpha` | number | radians | angle of attack in radians. | It must be a finite number. |

**Result:** A hash reference with `alpha_l0`, `cl`, `cm_le` and `cm_c4`. four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `m`, `p` or `alpha` is not a finite number or is out of range, or a result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(thin_naca4);

my $r = thin_naca4( 0.02, 0.4, 0.05 );
printf "alpha_l0=%.6f cl=%.6f cm_le=%.6f cm_c4=%.6f\n", $r->{alpha_l0}, $r->{cl}, $r->{cm_le}, $r->{cm_c4};
```

Printed output:

```text
alpha_l0=-0.036255 cl=0.541954 cm_le=-0.188608 cm_c4=-0.053120
```

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

### `thin_naca4_fourier`

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Call:** `Math::RiceMath::AeroBasic::thin_naca4_fourier(m, p, n)`, or `thin_naca4_fourier(m, p, n)` after you import it. The single precision twin is `thin_naca4_fourier_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | number | none (fraction or ratio) | largest camber, fraction of the chord, from 0 to 0. | largest camber, fraction of the chord, from 0 to 0. 5. |
| `p` | number | none (fraction or ratio) | place of the largest camber, fraction of the chord, from 0 up to but not including 1. | place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0. |
| `n` | integer | none | the number of the term, a whole number from 1 to 100000. | the number of the term, a whole number from 1 to 100000. |

**Result:** A number (the coefficient). the coefficient, with no unit. It is 0 for a flat plate.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `m` or `p` is out of range, `n` is 0 or above 100000, or the result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(thin_naca4_fourier);

my $r = thin_naca4_fourier( 0.02, 0.4, 1 );
printf "%.6f\n", $r;
```

Printed output:

```text
0.081495
```

**Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.

### `joukowski_point`

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Call:** `Math::RiceMath::AeroBasic::joukowski_point(mux, muy, theta)`, or `joukowski_point(mux, muy, theta)` after you import it. The single precision twin is `joukowski_point_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mux` | number | none | It sets the thickness. | the sideways offset of the circle, from 0 to 0. 5. |
| `muy` | number | none | It sets the camber. | the up offset of the circle, from 0 to 0. 5. |
| `theta` | number | radians | the angle round the circle, in radians. | It must be a finite number. |

**Result:** A hash reference with `x` and `y`. two numbers, x and y. The back edge is at x = 2, so the chord is not 1.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `mux`, `muy` or `theta` is not a finite number or is out of range, or a result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(joukowski_point);

my $r = joukowski_point( 0.1, 0.0, 1.0 );
printf "x=%.6f y=%.6f\n", $r->{x}, $r->{y};
```

Printed output:

```text
x=0.943263 y=0.085013
```

**Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

### `joukowski_lift`

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Call:** `Math::RiceMath::AeroBasic::joukowski_lift(mux, muy, alpha)`, or `joukowski_lift(mux, muy, alpha)` after you import it. The single precision twin is `joukowski_lift_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mux` | number | none | sideways offset of the circle, from 0 to 0. | sideways offset of the circle, from 0 to 0. 5. |
| `muy` | number | none | up offset of the circle, from 0 to 0. | up offset of the circle, from 0 to 0. 5. |
| `alpha` | number | radians | angle of attack in radians. | It must be a finite number. |

**Result:** A hash reference with `cl`, `chord` and `gamma`. three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `mux`, `muy` or `alpha` is not a finite number or is out of range, the search for the front edge does not converge, or a result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- `NotConverged` when the search does not converge.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(joukowski_lift);

my $r = joukowski_lift( 0.1, 0.0, 0.05 );
printf "cl=%.6f chord=%.6f gamma=%.6f\n", $r->{cl}, $r->{chord}, $r->{gamma};
```

Printed output:

```text
cl=0.342576 chord=4.033333 gamma=0.690862
```

**Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.

### `joukowski_cp`

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Call:** `Math::RiceMath::AeroBasic::joukowski_cp(mux, muy, alpha, theta)`, or `joukowski_cp(mux, muy, alpha, theta)` after you import it. The single precision twin is `joukowski_cp_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mux` | number | none | sideways offset of the circle, from 0 to 0. | sideways offset of the circle, from 0 to 0. 5. |
| `muy` | number | none | up offset of the circle, from 0 to 0. | up offset of the circle, from 0 to 0. 5. |
| `alpha` | number | radians | angle of attack in radians. | It must be a finite number. |
| `theta` | number | radians | the angle round the circle, in radians. Do not use the back edge angle, where the formula has no value. | Any finite number. |

**Result:** A number (the pressure coefficient). the pressure coefficient, with no unit. The air speed is 1.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range, or the result is not finite (for example at the back edge)

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(joukowski_cp);

my $r = joukowski_cp( 0.1, 0.0, 0.05, 1.0 );
printf "%.6f\n", $r;
```

Printed output:

```text
-0.051819
```

**Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

### `naca4_nodes`

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Call:** `Math::RiceMath::AeroBasic::naca4_nodes(m, p, t, te, out)`, or `naca4_nodes(m, p, t, te, out)` after you import it. The single precision twin is `naca4_nodes_f32`.
The array reference `out` must hold `2 * (n + 1)` numbers, where `n` is the even panel count.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | number | none (fraction or ratio) | largest camber, fraction of the chord, from 0 to 0. | largest camber, fraction of the chord, from 0 to 0. 5. |
| `p` | number | none (fraction or ratio) | place of the largest camber, fraction of the chord, from 0 up to but not including 1. | place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0. |
| `t` | number | none (fraction or ratio) | full thickness, fraction of the chord, above 0 and at most 1. | full thickness, fraction of the chord, above 0 and at most 1. |
| `te` | integer | none | open or closed back edge. | Any finite number. |
| `out` | array reference of numbers | none | your list of points to fill. It needs one more point than the number of panels. | The number of panels is the length of `out` minus 1. It must be even and from 4 to 100000. |

**Result:** The array reference `out`, now filled. nothing. The function fills `out` with x and y pairs. They run from the back edge along the bottom to the front edge and back along the top.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `m`, `p` or `t` is out of range, `out` has a wrong length, or a coordinate is not finite. It writes nothing when an input check fails

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca4_nodes);

my $out = naca4_nodes( 0.02, 0.4, 0.12, 1, [ (0) x 18 ] );
printf "values=%d first=(%.6f, %.6f)\n", scalar @{$out}, $out->[0], $out->[1];
```

Printed output:

```text
values=18 first=(1.000000, 0.000000)
```

**Method:** It puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.

### `hess_smith`

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Call:** `Math::RiceMath::AeroBasic::hess_smith(nodes, alpha, work, cp)`, or `hess_smith(nodes, alpha, work, cp)` after you import it. The single precision twin is `hess_smith_f32`.
The call updates the array references that you give as `work`, `cp` or `a` when it succeeds.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `nodes` | array reference of numbers | none | the corner points as x and y pairs, in one length unit. No two next points may be the same. | You need at least 4 points. They run from the back edge along the bottom to the front edge and back along the top. |
| `alpha` | number | radians | angle of attack in radians. | It must be a finite number. |
| `work` | array reference of numbers | none | a work buffer. | With `n` panels (the number of points minus 1), it needs at least `(n + 1) * (n + 2)` numbers. |
| `cp` | array reference of numbers | none | your list for the pressure coefficients. | It must have exactly `n` entries. |

**Result:** A hash reference with `cl_circulation`, `cl_pressure` and `cm_origin`; it also fills `cp`. three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: there are fewer than 4 points, a coordinate or `alpha` is not finite, a panel has zero length, `work` or `cp` has a wrong size, the equations have no single answer, or a result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- `Singular` when the equations have no single answer.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca4_nodes hess_smith);

my $nodes = naca4_nodes( 0.02, 0.4, 0.12, 1, [ (0) x 18 ] );
my $cp    = [ (0) x 8 ];
my $r     = hess_smith( $nodes, 0.05, [ (0) x 90 ], $cp );
printf "cl_circulation=%.6f cl_pressure=%.6f cm_origin=%.6f cp0=%.6f\n",
    $r->{cl_circulation}, $r->{cl_pressure}, $r->{cm_origin}, $cp->[0];
```

Printed output:

```text
cl_circulation=0.564054 cl_pressure=0.505326 cm_origin=-0.152665 cp0=0.073482
```

**Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

### `lifting_line`

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Call:** `Math::RiceMath::AeroBasic::lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n, work)`, or `lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n, work)` after you import it. The single precision twin is `lifting_line_f32`.
The call updates the array references that you give as `work`, `cp` or `a` when it succeeds.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `aspect_ratio` | number | none (fraction or ratio) | span squared divided by area, no unit, above 0. | span squared divided by area, no unit, above 0. |
| `taper` | number | none | tip chord divided by root chord, from 0 to 10. | tip chord divided by root chord, from 0 to 10. |
| `alpha_root` | number | radians | angle of attack at the wing root, in radians. | Any finite number. |
| `washout` | number | radians | twist that lowers the tip angle, in radians. A positive value lowers the tip. | Any finite number. |
| `a0` | number | none | lift slope of the wing section, per radian, above 0. | lift slope of the wing section, per radian, above 0. A thin airfoil has about 6. 28. |
| `n` | integer | none | the number of points along the half span, from 1 to 500. | the number of points along the half span, from 1 to 500. |
| `work` | array reference of numbers | none | a work buffer of at least `n * (n + 1)` numbers. | a work buffer of at least `n * (n + 1)` numbers. |

**Result:** A hash reference with `cl`, `cdi` and `e`. three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: an input is not a finite number or is out of range, `work` is too short, the equations have no single answer, or the result is not finite (for example when the lift is zero, so the efficiency has no value)

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- `Singular` when the equations have no single answer.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(lifting_line);

my $r = lifting_line( 6.0, 0.5, 0.05, 0.02, 6.283185307179586, 8, [ (0) x 72 ] );
printf "cl=%.6f cdi=%.6f e=%.6f\n", $r->{cl}, $r->{cdi}, $r->{e};
```

Printed output:

```text
cl=0.193220 cdi=0.002026 e=0.977827
```

**Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.

### `elliptic_wing`

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Call:** `Math::RiceMath::AeroBasic::elliptic_wing(aspect_ratio, a0, alpha)`, or `elliptic_wing(aspect_ratio, a0, alpha)` after you import it. The single precision twin is `elliptic_wing_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `aspect_ratio` | number | none (fraction or ratio) | span squared divided by area, no unit, above 0. | span squared divided by area, no unit, above 0. |
| `a0` | number | none | lift slope of the wing section, per radian, above 0. | lift slope of the wing section, per radian, above 0. |
| `alpha` | number | radians | angle of attack in radians. | It must be a finite number. |

**Result:** A hash reference with `cl` and `cdi`. two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `aspect_ratio` or `a0` is not a finite number above 0, `alpha` is not finite, or a result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(elliptic_wing);

my $r = elliptic_wing( 6.0, 6.283185307179586, 0.05 );
printf "cl=%.6f cdi=%.6f\n", $r->{cl}, $r->{cdi};
```

Printed output:

```text
cl=0.235619 cdi=0.002945
```

**Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

### `vlm`

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Call:** `Math::RiceMath::AeroBasic::vlm(aspect_ratio, taper, sweep, alpha, n, work)`, or `vlm(aspect_ratio, taper, sweep, alpha, n, work)` after you import it. The single precision twin is `vlm_f32`.
The call updates the array references that you give as `work`, `cp` or `a` when it succeeds.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `aspect_ratio` | number | none (fraction or ratio) | span squared divided by area, no unit, above 0. | span squared divided by area, no unit, above 0. The span is 2. |
| `taper` | number | none | tip chord divided by root chord, from 0 to 10. | tip chord divided by root chord, from 0 to 10. |
| `sweep` | number | radians | the angle of lean, in radians, from -1. | the angle of lean, in radians, from -1. 4 to 1. 4. |
| `alpha` | number | radians | angle of attack in radians. | It must be a finite number. |
| `n` | integer | none | the number of strips along the span, an even number from 2 to 500. | the number of strips along the span, an even number from 2 to 500. |
| `work` | array reference of numbers | none | a work buffer of at least `n * (n + 1)` numbers. | a work buffer of at least `n * (n + 1)` numbers. |

**Result:** A hash reference with `cl` and `cdi`. two numbers with no unit: the lift coefficient and the induced drag coefficient.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: an input is not a finite number or is out of range, `n` is odd, `work` is too short, the equations have no single answer, or a result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- `Singular` when the equations have no single answer.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(vlm);

my $r = vlm( 6.0, 0.5, 0.3, 0.05, 8, [ (0) x 72 ] );
printf "cl=%.6f cdi=%.6f\n", $r->{cl}, $r->{cdi};
```

Printed output:

```text
cl=0.226614 cdi=0.002427
```

**Method:** It puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.

### `solve_dense`

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Call:** `Math::RiceMath::AeroBasic::solve_dense(a, n)`, or `solve_dense(a, n)` after you import it. The single precision twin is `solve_dense_f32`.
The call updates the array references that you give as `work`, `cp` or `a` when it succeeds.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `a` | array reference of numbers | none | the equations as one list of numbers. | Each of the `n` rows holds the `n` coefficients and then the right-hand side, so the list has `n * (n + 1)` finite numbers. |
| `n` | integer | none | the number of unknowns, 1 or more. | the number of unknowns, 1 or more. |

**Result:** An array reference with the `n` answers. nothing. On success, the last number of each row holds the answer for that row. The function overwrites the other numbers, so keep a copy if you need them.

**Errors:** The call throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`.
It fails when: `n` is 0, the length of `a` is not `n * (n + 1)`, a number is not finite, the equations have no single answer, or a result is not finite

- `InvalidInput` when an input is out of range or a size is wrong.
- `NotFinite` when an input or a result is not a finite number.
- `Singular` when the equations have no single answer.
- Fix: check each input against the Limits column. Read the `field` and `reason` accessors of the error to see which input is wrong.
- A wrong argument count, or a value that is not an array reference where one is needed, makes the call die with a plain message (no error object).

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(solve_dense);

my $x = solve_dense( [ 2, 1, 5, 1, 3, 10 ], 2 );
printf "x=%.6f y=%.6f\n", $x->[0], $x->[1];
```

Printed output:

```text
x=1.000000 y=3.000000
```

**Method:** It uses Gaussian elimination with row swaps.

### `thwaites_theta`

**In plain words:** Gives the momentum thickness at the last flow station.

**Call:** `thwaites_theta(x, u, nu)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `x` | numeric vector | length | Station positions | Starts at zero, strictly increasing, at least two stations |
| `u` | numeric vector | length/time | Edge speeds | Positive, finite; same length as x |
| `nu` | number | length²/time | Kinematic viscosity | Positive, finite |

**Result:** Momentum thickness in length units.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`thwaites_theta` and `thwaites_theta_f32` take the same arguments; use `thwaites_theta([0, 0.5, 1], [1, 1, 1], 1.5e-5)`.

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `thwaites_lambda`

**In plain words:** Gives the pressure-gradient parameter from momentum thickness.

**Call:** `thwaites_lambda(theta, nu, dudx)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `theta` | number | length | Momentum thickness | Nonnegative, finite |
| `nu` | number | length²/time | Kinematic viscosity | Positive, finite |
| `dudx` | number | 1/time | Edge speed gradient | Finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`thwaites_lambda` and `thwaites_lambda_f32` take the same arguments; use `thwaites_lambda(0.001, 1.5e-5, 10)`.

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `thwaites_l_cb`

**In plain words:** Gives the laminar shear correlation.

**Call:** `thwaites_l_cb(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`thwaites_l_cb` and `thwaites_l_cb_f32` take the same arguments; use `thwaites_l_cb(0.05)`.

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `thwaites_h_cb`

**In plain words:** Gives the laminar shape factor.

**Call:** `thwaites_h_cb(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`thwaites_h_cb` and `thwaites_h_cb_f32` take the same arguments; use `thwaites_h_cb(0)`.

**Method:** Thwaites integral method. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `kp_delta_star_ratio`

**In plain words:** Gives the displacement thickness divided by layer thickness.

**Call:** `kp_delta_star_ratio(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`kp_delta_star_ratio` and `kp_delta_star_ratio_f32` take the same arguments; use `kp_delta_star_ratio(0)`.

**Method:** Karman-Pohlhausen quartic profile. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `kp_theta_ratio`

**In plain words:** Gives the momentum thickness divided by layer thickness.

**Call:** `kp_theta_ratio(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`kp_theta_ratio` and `kp_theta_ratio_f32` take the same arguments; use `kp_theta_ratio(0)`.

**Method:** Karman-Pohlhausen quartic profile. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `kp_wall_shear_parameter`

**In plain words:** Gives the wall shear parameter of the quartic profile.

**Call:** `kp_wall_shear_parameter(lambda)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `lambda` | number | 1 | Pressure-gradient parameter | [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`kp_wall_shear_parameter` and `kp_wall_shear_parameter_f32` take the same arguments; use `kp_wall_shear_parameter(-12)`.

**Method:** Karman-Pohlhausen quartic profile. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `head_h1_cb`

**In plain words:** Gives the turbulent entrainment shape parameter.

**Call:** `head_h1_cb(h)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h` | number | 1 | Shape factor | Above 1.1 for Head; above 1 for skin friction, finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`head_h1_cb` and `head_h1_cb_f32` take the same arguments; use `head_h1_cb(1.4)`.

**Method:** Head entrainment fit of Cebeci and Bradshaw. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `head_entrainment_f_cb`

**In plain words:** Gives the turbulent entrainment function.

**Call:** `head_entrainment_f_cb(h1)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h1` | number | 1 | Entrainment shape parameter | Above 3, finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`head_entrainment_f_cb` and `head_entrainment_f_cb_f32` take the same arguments; use `head_entrainment_f_cb(4)`.

**Method:** Head entrainment fit of Cebeci and Bradshaw. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `ludwieg_tillmann_cf`

**In plain words:** Gives the turbulent skin-friction coefficient.

**Call:** `ludwieg_tillmann_cf(h, re_theta)`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h` | number | 1 | Shape factor | Above 1.1 for Head; above 1 for skin friction, finite |
| `re_theta` | number | 1 | Momentum-thickness Reynolds number | Positive, finite |

**Result:** A dimensionless scalar.

**Errors:** Invalid input outside the model ranges; nonfinite result on overflow.

**Example:**

`ludwieg_tillmann_cf` and `ludwieg_tillmann_cf_f32` take the same arguments; use `ludwieg_tillmann_cf(1.4, 1000)`.

**Method:** Ludwieg-Tillmann skin-friction law. See [the boundary-layer reference](expansion/x38-boundary-layers-thwaites-int.md) for model definitions and limits.

### `standard_atmosphere`

**In plain words:** Gives temperature, pressure, density and speed of sound of the 1976 standard atmosphere at one altitude.

**Call:** `standard_atmosphere(h)`. The single precision twin is `standard_atmosphere_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h` | number | m | Geopotential altitude | -5000 to 84852 |

**Result:** A hash reference with `temperature` (K), `pressure` (Pa), `density` (kg/m^3) and `speed_of_sound` (m/s).

**Errors:** Invalid input when `h` is not finite or is out of range.

**Example:**

`standard_atmosphere` and `standard_atmosphere_f32` take the same arguments; `standard_atmosphere(0)` gives a `pressure` of 101325 Pa.

**Method:** The 1976 standard atmosphere and the Prandtl-Glauert rule, as in the Rust core. There is no uncertain form: the call takes plain numbers only.

### `geopotential_altitude`

**In plain words:** Turns a geometric altitude into a geopotential altitude.

**Call:** `geopotential_altitude(z, r0)`. The single precision twin is `geopotential_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `z` | number | m | Geometric altitude | Finite, within the model range |
| `r0` | number | m | Earth radius | Positive, finite |

**Result:** A scalar in m.

**Errors:** Invalid input when an argument is not finite or is out of range.

**Example:**

`geopotential_altitude` and `geopotential_altitude_f32` take the same arguments; `geopotential_altitude(0, 6356766)` gives 0.

**Method:** The 1976 standard atmosphere and the Prandtl-Glauert rule, as in the Rust core. There is no uncertain form: the call takes plain numbers only.

### `geometric_altitude`

**In plain words:** Turns a geopotential altitude into a geometric altitude. It is the inverse of `geopotential_altitude`.

**Call:** `geometric_altitude(h, r0)`. The single precision twin is `geometric_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `h` | number | m | Geopotential altitude | -5000 to 84852 |
| `r0` | number | m | Earth radius | Positive, finite |

**Result:** A scalar in m.

**Errors:** Invalid input when an argument is not finite or is out of range.

**Example:**

`geometric_altitude` and `geometric_altitude_f32` take the same arguments; `geometric_altitude(0, 6356766)` gives 0.

**Method:** The 1976 standard atmosphere and the Prandtl-Glauert rule, as in the Rust core. There is no uncertain form: the call takes plain numbers only.

### `pressure_altitude`

**In plain words:** Gives the altitude at which the standard atmosphere has a given pressure.

**Call:** `pressure_altitude(p)`. The single precision twin is `pressure_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `p` | number | Pa | Pressure | Positive, finite, within the model range |

**Result:** A scalar: the geopotential altitude in m.

**Errors:** Invalid input when `p` is not finite or is out of range.

**Example:**

`pressure_altitude` and `pressure_altitude_f32` take the same arguments; `pressure_altitude(101325)` gives 0.

**Method:** The 1976 standard atmosphere and the Prandtl-Glauert rule, as in the Rust core. There is no uncertain form: the call takes plain numbers only.

### `density_altitude`

**In plain words:** Gives the altitude at which the standard atmosphere has a given density.

**Call:** `density_altitude(rho)`. The single precision twin is `density_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `rho` | number | kg/m^3 | Density | Positive, finite, within the model range |

**Result:** A scalar: the geopotential altitude in m.

**Errors:** Invalid input when `rho` is not finite or is out of range.

**Example:**

`density_altitude` and `density_altitude_f32` take the same arguments; `density_altitude(1.225)` gives about 0.

**Method:** The 1976 standard atmosphere and the Prandtl-Glauert rule, as in the Rust core. There is no uncertain form: the call takes plain numbers only.

### `prandtl_glauert`

**In plain words:** Corrects a low-speed coefficient for compressibility. It holds for thin bodies below the critical Mach number, not near Mach 1.

**Call:** `prandtl_glauert(value, mach)`. The single precision twin is `prandtl_glauert_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `value` | number | 1 | Incompressible value | Finite |
| `mach` | number | 1 | Mach number | 0 up to but not including 1 |

**Result:** A scalar: the corrected value, same unit as `value`.

**Errors:** Invalid input when `value` is not finite or `mach` is out of range.

**Example:**

`prandtl_glauert` and `prandtl_glauert_f32` take the same arguments; `prandtl_glauert(-0.6, 0.6)` gives -0.75.

**Method:** The 1976 standard atmosphere and the Prandtl-Glauert rule, as in the Rust core. There is no uncertain form: the call takes plain numbers only.

### `naca5_reflex_constants`

**In plain words:** Gives the constants of a reflexed NACA 5-digit centre line. You need them to build the curve by hand.

**Call:** `naca5_reflex_constants(designation)`. The single precision twin is `naca5_reflex_constants_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `designation` | whole number | none | the three-digit NACA code. | 221, 231, 241 or 251. |

**Result:** A hash reference with `m`, `k1` and `k2_k1`. None has a unit.

**Errors:** `InvalidInput` when the code is not one of the four.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca5_reflex_constants);

my $r = naca5_reflex_constants(221);
printf "m=%.6f k1=%.6f k2_k1=%.6f\n", $r->{m}, $r->{k1}, $r->{k2_k1};
```

Output: `m=0.130000 k1=51.990000 k2_k1=0.000764`

**Method:** The printed constants of NACA Report 537, scaled by the design lift coefficient. See [the reflexed NACA note](expansion/x35-reflexed-naca-5-digit-naca-6.md).

### `naca5_reflex_camber`

**In plain words:** Gives the height and the slope of the centre line of a reflexed NACA 5-digit airfoil at one place on the chord.

**Call:** `naca5_reflex_camber(designation, design_cl, x)`. The single precision twin is `naca5_reflex_camber_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `designation` | whole number | none | the three-digit NACA code. | 221, 231, 241 or 251. |
| `design_cl` | number | none | design lift coefficient. | above 0, at most 2. |
| `x` | number | chord fraction | place on the chord. | 0 to 1. |

**Result:** A hash reference with `yc` (height, in chord units) and `slope` (no unit).

**Errors:** `InvalidInput` when an input is out of range. `NotFinite` when a result is not finite.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca5_reflex_camber);

my $r = naca5_reflex_camber( 221, 0.3, 0.3 );
printf "yc=%.6f slope=%.6f\n", $r->{yc}, $r->{slope};
```

Output: `yc=0.012051 slope=-0.022822`

**Method:** Two cubic parts that join at `x = m`. See [the reflexed NACA note](expansion/x35-reflexed-naca-5-digit-naca-6.md).

### `naca5_reflex_surface`

**In plain words:** Gives one point on the top surface and one on the bottom surface of a reflexed NACA 5-digit airfoil.

**Call:** `naca5_reflex_surface(designation, design_cl, t, x, te)`. The single precision twin is `naca5_reflex_surface_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `designation` | whole number | none | the three-digit NACA code. | 221, 231, 241 or 251. |
| `design_cl` | number | none | design lift coefficient. | above 0, at most 2. |
| `t` | number | chord fraction | full thickness. | above 0, at most 1. |
| `x` | number | chord fraction | place on the chord. | 0 to 1. |
| `te` | whole number | none | trailing edge: 0 open, 1 closed. | 0 or 1. |

**Result:** A hash reference with `xu`, `yu`, `xl` and `yl`, in chord units.

**Errors:** `InvalidInput` when an input is out of range. `NotFinite` when a result is not finite.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca5_reflex_surface);

my $r = naca5_reflex_surface( 221, 0.3, 0.12, 0.3, 1 );
printf "xu=%.6f yu=%.6f xl=%.6f yl=%.6f\n", $r->{xu}, $r->{yu}, $r->{xl}, $r->{yl};
```

Output: `xu=0.301369 yu=0.072042 xl=0.298631 yl=-0.047941`

**Method:** The thickness is put on the normal of the centre line.

### `naca6_mean_line`

**In plain words:** Gives the height and the slope of a NACA 6-series centre line at one place on the chord.

**Call:** `naca6_mean_line(loading, design_cl, x)`. The single precision twin is `naca6_mean_line_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `loading` | number | chord fraction | extent of the design loading (`a`). | 0 up to, not including, 1. |
| `design_cl` | number | none | design lift coefficient. | above 0, at most 2. |
| `x` | number | chord fraction | place on the chord. | above 0, at most 1. |

**Result:** A hash reference with `yc` (height, in chord units) and `slope` (no unit).

**Errors:** `InvalidInput` when an input is out of range. `NotFinite` when a result is not finite.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca6_mean_line);

my $r = naca6_mean_line( 0.5, 0.3, 0.3 );
printf "yc=%.6f slope=%.6f\n", $r->{yc}, $r->{slope};
```

Output: `yc=0.020527 slope=0.027006`

**Method:** The closed form of the NACA 6-series mean line. See [the 6-series note](expansion/x35-reflexed-naca-5-digit-naca-6.md).

### `naca6_mean_line_g_h`

**In plain words:** Gives the two constants `g` and `h` of a NACA 6-series centre line.

**Call:** `naca6_mean_line_g_h(loading)`. The single precision twin is `naca6_mean_line_g_h_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `loading` | number | chord fraction | extent of the design loading (`a`). | 0 up to, not including, 1. |

**Result:** A hash reference with `g` and `h`. Neither has a unit.

**Errors:** `InvalidInput` when `loading` is out of range.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca6_mean_line_g_h);

my $r = naca6_mean_line_g_h(0.5);
printf "g=%.6f h=%.6f\n", $r->{g}, $r->{h};
```

Output: `g=-0.201713 h=-0.500000`

**Method:** The closed form of the NACA 6-series constants.

### `naca6_thickness`

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Call:** `naca6_thickness(family, t, x)`. The single precision twin is `naca6_thickness_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `family` | whole number | none | the section family. | 63, 64, 65 or 66. |
| `t` | number | chord fraction | thickness over chord. | 0.06 to 0.21. |
| `x` | number | chord fraction | place on the chord. | 0 to 1. |

**Result:** A hash reference with `y` (chord units) and `slope` (no unit).

**Errors:** `InvalidInput` when `family` is not 63, 64, 65 or 66, or an input is out of range.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca6_thickness);

my $r = naca6_thickness(64, 0.12, 0.4);
printf "y=%.6f slope=%.6f\n", $r->{y}, $r->{slope};
```

Output: `y=0.059817 slope=-0.016581`

**Method:** The conformal map of the NACA 6-series thickness forms. See [the note](expansion/naca6-complete-sections.md).

### `naca6_thickness_max`

**In plain words:** Gives the chord place of the largest thickness of a 6-series family at `t` = 0.12.

**Call:** `naca6_thickness_max(family)`. The single precision twin is `naca6_thickness_max_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `family` | whole number | none | the section family. | 63, 64, 65 or 66. |

**Result:** A number: the chord fraction.

**Errors:** `InvalidInput` when `family` is not 63, 64, 65 or 66, or an input is out of range.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca6_thickness_max);

printf "x=%.6f\n", naca6_thickness_max(64);
```

Output: `x=0.376997`

**Method:** The conformal map of the NACA 6-series thickness forms. See [the note](expansion/naca6-complete-sections.md).

### `naca6_leading_edge_radius`

**In plain words:** Gives the leading edge radius of a 6-series section.

**Call:** `naca6_leading_edge_radius(family, t)`. The single precision twin is `naca6_leading_edge_radius_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `family` | whole number | none | the section family. | 63, 64, 65 or 66. |
| `t` | number | chord fraction | thickness over chord. | 0.06 to 0.21. |

**Result:** A number in chord units.

**Errors:** `InvalidInput` when `family` is not 63, 64, 65 or 66, or an input is out of range.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca6_leading_edge_radius);

printf "r=%.6f\n", naca6_leading_edge_radius(63, 0.09);
```

Output: `r=0.005995`

**Method:** The conformal map of the NACA 6-series thickness forms. See [the note](expansion/naca6-complete-sections.md).

### `naca6_surface`

**In plain words:** Gives a top and a bottom surface point of a 6-series section with the mean line of `naca6_mean_line`.

**Call:** `naca6_surface(family, t, loading, design_cl, x)`. The single precision twin is `naca6_surface_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `family` | whole number | none | the section family. | 63, 64, 65 or 66. |
| `t` | number | chord fraction | thickness over chord. | 0.06 to 0.21. |
| `loading` | number | chord fraction | extent of the design loading (`a`). | 0 to 1. |
| `design_cl` | number | none | design lift coefficient. | above 0, at most 2. |
| `x` | number | chord fraction | place on the chord. | above 0, at most 1. |

**Result:** A hash reference with `xu`, `yu`, `xl` and `yl`, in chord units.

**Errors:** `InvalidInput` when `family` is not 63, 64, 65 or 66, or an input is out of range.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(naca6_surface);

my $r = naca6_surface(64, 0.12, 1.0, 0.4, 0.5);
printf "xu=%.6f yu=%.6f xl=%.6f yl=%.6f\n", @{$r}{qw(xu yu xl yl)};
```

Output: `xu=0.500000 yu=0.076894 xl=0.500000 yl=-0.032767`

**Method:** The conformal map of the NACA 6-series thickness forms. See [the note](expansion/naca6-complete-sections.md).

### `vlm_general`

**In plain words:** Like `vlm`, with more choices: strips that are narrow near the tips, several rows along the chord, camber, dihedral and the pitching moment.

**Call:** `vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, camber_slope, moment_ref, work)`. The single precision twin is `vlm_general_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `aspect_ratio` | number | none | span squared over area. | above 0. |
| `taper` | number | none | tip chord over root chord. | 0 to 10. |
| `sweep` | number | radian | lean of the wing. | -1.4 to 1.4. |
| `alpha` | number | radian | angle of attack. | finite. |
| `strips` | whole number | none | strips along the span. | even, 2 to 100. |
| `rows` | whole number | none | rows along the chord. | 1 to 8; `strips * rows` at most 200. |
| `spacing` | whole number | none | 0 equal, 1 cosine. | 0 or 1. |
| `dihedral` | number | radian | V shape of the wing. | -1.2 to 1.2. |
| `camber_slope` | array reference | none | empty, or one slope for each control point. | `strips * rows` numbers from -1 to 1. |
| `moment_ref` | array reference | none | point `[x, z]` of the moment. | finite. |
| `work` | array reference | none | work buffer. | at least `N * (N + 1)` numbers, `N = strips * rows`. |

**Result:** A hash reference with `cl`, `cdi` and `cm`. None has a unit.

**Errors:** `InvalidInput` when an input is out of range or `work` is too short. `NotFinite` when a result is not finite.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(vlm_general);

my $r = vlm_general( 8, 0.5, 0.1, 0.05, 4, 1, 0, 0, [], [ 0.25, 0 ], [ (0) x 20 ] );
printf "cl=%.6f cdi=%.6f cm=%.6f\n", $r->{cl}, $r->{cdi}, $r->{cm};
```

Output: `cl=0.255146 cdi=0.002075 cm=0.142164`

**Method:** One horseshoe vortex on each panel. The flow must not pass through the surface at each control point. See [the VLM note](expansion/x36-vlm-cosine-spacing-camber-di.md).

### `lifting_line_general`

**In plain words:** Gives lift, induced drag and roll for a wing with different angles at points across the span.

**Call:** `lifting_line_general(aspect_ratio, taper, alphas, a0, work)`. The single precision twin is `lifting_line_general_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `aspect_ratio` | number | none | span squared over area. | above 0. |
| `taper` | number | none | tip chord over root chord. | 0 to 10. |
| `alphas` | array reference | radian | angle at each span point. | 1 to 500 finite numbers. |
| `a0` | number | per radian | section lift slope. | above 0. |
| `work` | array reference | none | work buffer. | at least `n * (n + 1)` numbers. |

**Result:** A hash reference with `cl`, `cdi` and `roll`. None has a unit. A positive `roll` means more lift on the positive side of the span.

**Errors:** `InvalidInput` when an input is out of range or `work` is too short. `NotFinite` when a result is not finite.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(lifting_line_general);

my $r = lifting_line_general( 8, 0.5, [ 0.05, 0.05 ], 6.2832, [ (0) x 6 ] );
printf "cl=%.6f cdi=%.6f roll=%.6f\n", $r->{cl}, $r->{cdi}, $r->{roll};
```

Output: `cl=0.232254 cdi=0.002146 roll=-0.000000`

**Method:** A sine series with all integer terms. See [the lifting line note](expansion/x37-lifting-line-asymmetric-load.md).

### `lifting_line_nonlinear`

**In plain words:** Like `lifting_line_general`, but you give the section lift curve as a Perl subroutine.

**Call:** `lifting_line_nonlinear(aspect_ratio, taper, alphas, section, context, damping, tolerance, max_steps, work)`. The single precision twin is `lifting_line_nonlinear_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `aspect_ratio` | number | none | span squared over area. | above 0. |
| `taper` | number | none | tip chord over root chord. | 0 to 10. |
| `alphas` | array reference | radian | angle at each span point. | 1 to 500 finite numbers. |
| `section` | code reference | none | called as `section($j, $alpha_effective)`; returns the section lift coefficient. | returns a finite number. |
| `context` | any | none | a value for your use; `undef` is fine. | none. |
| `damping` | number | none | share of each step that is taken. | above 0, at most 1. |
| `tolerance` | number | none | largest allowed change of circulation. | above 0. |
| `max_steps` | whole number | none | step limit. | above 0. |
| `work` | array reference | none | work buffer. | at least `2 * n` numbers. |

**Result:** A hash reference with `cl`, `cdi` and `roll`. None has a unit.

**Errors:** `InvalidInput` when an input is out of range. `NotFinite` when a result is not finite. An exception in `section` is caught and becomes an error. It does not cross the C call.

**Example:**

```perl
use Math::RiceMath::AeroBasic qw(lifting_line_nonlinear);

my $r = lifting_line_nonlinear( 8, 0.5, [ 0.05, 0.05 ],
    sub { my ( $j, $x ) = @_; return 6.2832 * $x / ( 1 + 2 * $x * $x ) },
    undef, 0.025, 1e-12, 1000, [ (0) x 6 ] );
printf "cl=%.6f cdi=%.6f roll=%.6f\n", $r->{cl}, $r->{cdi}, $r->{roll};
```

Output: `cl=0.231626 cdi=0.002135 roll=-0.000000`

**Method:** A fixed-point iteration with damping. See [the lifting line note](expansion/x37-lifting-line-asymmetric-load.md).

### `impact_pressure`

**In plain words:** Impact pressure (total minus static) at a Mach number and static pressure.

**Call:** `impact_pressure(mach, static_pressure)`. The single precision twin is `impact_pressure_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |

**Result:** A scalar: impact pressure in Pa.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`impact_pressure(0.8, 26436)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `impact_pressure_gamma`

**In plain words:** Impact pressure with a given ratio of specific heats.

**Call:** `impact_pressure_gamma(mach, static_pressure, gamma)`. The single precision twin is `impact_pressure_gamma_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |
| `gamma` | number | 1 | Ratio of specific heats | More than 1 |

**Result:** A scalar: impact pressure in Pa.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`impact_pressure_gamma(0.8, 26436, 1.4)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `mach_from_impact_pressure`

**In plain words:** Mach number from an impact pressure and a static pressure.

**Call:** `mach_from_impact_pressure(qc, static_pressure)`. The single precision twin is `mach_from_impact_pressure_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `qc` | number | Pa | Impact pressure | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |

**Result:** A scalar: mach number.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`mach_from_impact_pressure(13861.452492692433, 26436)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `mach_from_impact_pressure_gamma`

**In plain words:** Mach number from an impact pressure, with a given ratio of specific heats.

**Call:** `mach_from_impact_pressure_gamma(qc, static_pressure, gamma)`. The single precision twin is `mach_from_impact_pressure_gamma_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `qc` | number | Pa | Impact pressure | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |
| `gamma` | number | 1 | Ratio of specific heats | More than 1 |

**Result:** A scalar: mach number.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`mach_from_impact_pressure_gamma(13861.452492692433, 26436, 1.4)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `cas_from_mach`

**In plain words:** Calibrated airspeed from a Mach number and a static pressure.

**Call:** `cas_from_mach(mach, static_pressure)`. The single precision twin is `cas_from_mach_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |

**Result:** A scalar: calibrated airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`cas_from_mach(0.8, 26436)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `mach_from_cas`

**In plain words:** Mach number from a calibrated airspeed and a static pressure.

**Call:** `mach_from_cas(cas, static_pressure)`. The single precision twin is `mach_from_cas_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `cas` | number | m/s | Calibrated airspeed | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |

**Result:** A scalar: mach number.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`mach_from_cas(146.98, 26436)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `tas_from_mach`

**In plain words:** True airspeed from a Mach number and a static temperature.

**Call:** `tas_from_mach(mach, temperature)`. The single precision twin is `tas_from_mach_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `temperature` | number | K | Static air temperature | More than 0 |

**Result:** A scalar: true airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`tas_from_mach(0.8, 288.15)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `mach_from_tas`

**In plain words:** Mach number from a true airspeed and a static temperature.

**Call:** `mach_from_tas(tas, temperature)`. The single precision twin is `mach_from_tas_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `tas` | number | m/s | True airspeed | 0 or more |
| `temperature` | number | K | Static air temperature | More than 0 |

**Result:** A scalar: mach number.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`mach_from_tas(272.2, 288.15)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `cas_from_tas`

**In plain words:** Calibrated airspeed from a true airspeed, a static pressure and a static temperature.

**Call:** `cas_from_tas(tas, static_pressure, temperature)`. The single precision twin is `cas_from_tas_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `tas` | number | m/s | True airspeed | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |
| `temperature` | number | K | Static air temperature | More than 0 |

**Result:** A scalar: calibrated airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`cas_from_tas(200, 101325, 288.15)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `tas_from_cas`

**In plain words:** True airspeed from a calibrated airspeed, a static pressure and a static temperature.

**Call:** `tas_from_cas(cas, static_pressure, temperature)`. The single precision twin is `tas_from_cas_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `cas` | number | m/s | Calibrated airspeed | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |
| `temperature` | number | K | Static air temperature | More than 0 |

**Result:** A scalar: true airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`tas_from_cas(200, 101325, 288.15)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `eas_from_mach`

**In plain words:** Equivalent airspeed from a Mach number and a static pressure.

**Call:** `eas_from_mach(mach, static_pressure)`. The single precision twin is `eas_from_mach_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |

**Result:** A scalar: equivalent airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`eas_from_mach(0.8, 26436)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `eas_from_tas`

**In plain words:** Equivalent airspeed from a true airspeed and an air density.

**Call:** `eas_from_tas(tas, density)`. The single precision twin is `eas_from_tas_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `tas` | number | m/s | True airspeed | 0 or more |
| `density` | number | kg/m^3 | Air density | More than 0 |

**Result:** A scalar: equivalent airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`eas_from_tas(200, 0.9)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `tas_from_eas`

**In plain words:** True airspeed from an equivalent airspeed and an air density.

**Call:** `tas_from_eas(eas, density)`. The single precision twin is `tas_from_eas_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `eas` | number | m/s | Equivalent airspeed | 0 or more |
| `density` | number | kg/m^3 | Air density | More than 0 |

**Result:** A scalar: true airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`tas_from_eas(200, 0.9)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `eas_from_cas`

**In plain words:** Equivalent airspeed from a calibrated airspeed and a static pressure.

**Call:** `eas_from_cas(cas, static_pressure)`. The single precision twin is `eas_from_cas_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `cas` | number | m/s | Calibrated airspeed | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |

**Result:** A scalar: equivalent airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`eas_from_cas(146.98, 26436)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `dynamic_pressure`

**In plain words:** Dynamic pressure from a Mach number and a static pressure.

**Call:** `dynamic_pressure(mach, static_pressure)`. The single precision twin is `dynamic_pressure_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |

**Result:** A scalar: dynamic pressure in Pa.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`dynamic_pressure(0.8, 26436)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `dynamic_pressure_gamma`

**In plain words:** Dynamic pressure with a given ratio of specific heats.

**Call:** `dynamic_pressure_gamma(mach, static_pressure, gamma)`. The single precision twin is `dynamic_pressure_gamma_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |
| `gamma` | number | 1 | Ratio of specific heats | More than 1 |

**Result:** A scalar: dynamic pressure in Pa.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`dynamic_pressure_gamma(0.8, 26436, 1.4)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `dynamic_pressure_from_tas`

**In plain words:** Dynamic pressure from a true airspeed and an air density.

**Call:** `dynamic_pressure_from_tas(tas, density)`. The single precision twin is `dynamic_pressure_from_tas_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `tas` | number | m/s | True airspeed | 0 or more |
| `density` | number | kg/m^3 | Air density | More than 0 |

**Result:** A scalar: dynamic pressure in Pa.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`dynamic_pressure_from_tas(200, 0.9)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `compressibility_ratio`

**In plain words:** Ratio of impact pressure to dynamic pressure at a Mach number.

**Call:** `compressibility_ratio(mach)`. The single precision twin is `compressibility_ratio_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |

**Result:** A scalar: the ratio, without unit.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`compressibility_ratio(0.8)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `total_temperature`

**In plain words:** Total (stagnation) temperature from a static temperature, a Mach number and a recovery factor.

**Call:** `total_temperature(static_temperature, mach, recovery_factor)`. The single precision twin is `total_temperature_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `static_temperature` | number | K | Static air temperature | More than 0 |
| `mach` | number | 1 | Mach number | 0 or more |
| `recovery_factor` | number | 1 | Recovery factor of the probe | 0 to 1 |

**Result:** A scalar: total temperature in K.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`total_temperature(223.15, 0.8, 1.0)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `static_temperature`

**In plain words:** Static temperature from a total temperature, a Mach number and a recovery factor.

**Call:** `static_temperature(total_temperature, mach, recovery_factor)`. The single precision twin is `static_temperature_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `total_temperature` | number | K | Total air temperature | More than 0 |
| `mach` | number | 1 | Mach number | 0 or more |
| `recovery_factor` | number | 1 | Recovery factor of the probe | 0 to 1 |

**Result:** A scalar: static temperature in K.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`static_temperature(251.7132, 0.8, 1.0)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `knots_to_ms`

**In plain words:** Converts a speed from knots to m/s.

**Call:** `knots_to_ms(knots)`. The single precision twin is `knots_to_ms_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `knots` | number | kn | Speed in knots | Finite |

**Result:** A scalar: speed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`knots_to_ms(1)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `feet_to_m`

**In plain words:** Converts a length from feet to metres.

**Call:** `feet_to_m(feet)`. The single precision twin is `feet_to_m_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `feet` | number | ft | Length in feet | Finite |

**Result:** A scalar: length in m.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`feet_to_m(1)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `impact_pressure_at_altitude`

**In plain words:** Impact pressure at a Mach number and a standard-atmosphere altitude.

**Call:** `impact_pressure_at_altitude(mach, altitude)`. The single precision twin is `impact_pressure_at_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `altitude` | number | m | Geopotential altitude | -5000 to 84852 |

**Result:** A scalar: impact pressure in Pa.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`impact_pressure_at_altitude(0.8, 5000)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `cas_from_mach_at_altitude`

**In plain words:** Calibrated airspeed from a Mach number at a standard-atmosphere altitude.

**Call:** `cas_from_mach_at_altitude(mach, altitude)`. The single precision twin is `cas_from_mach_at_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `altitude` | number | m | Geopotential altitude | -5000 to 84852 |

**Result:** A scalar: calibrated airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`cas_from_mach_at_altitude(0.8, 5000)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `mach_from_cas_at_altitude`

**In plain words:** Mach number from a calibrated airspeed at a standard-atmosphere altitude.

**Call:** `mach_from_cas_at_altitude(cas, altitude)`. The single precision twin is `mach_from_cas_at_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `cas` | number | m/s | Calibrated airspeed | 0 or more |
| `altitude` | number | m | Geopotential altitude | -5000 to 84852 |

**Result:** A scalar: mach number.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`mach_from_cas_at_altitude(150, 5000)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `tas_from_mach_at_altitude`

**In plain words:** True airspeed from a Mach number at a standard-atmosphere altitude.

**Call:** `tas_from_mach_at_altitude(mach, altitude)`. The single precision twin is `tas_from_mach_at_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `altitude` | number | m | Geopotential altitude | -5000 to 84852 |

**Result:** A scalar: true airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`tas_from_mach_at_altitude(0.8, 5000)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `tas_from_cas_at_altitude`

**In plain words:** True airspeed from a calibrated airspeed at a standard-atmosphere altitude.

**Call:** `tas_from_cas_at_altitude(cas, altitude)`. The single precision twin is `tas_from_cas_at_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `cas` | number | m/s | Calibrated airspeed | 0 or more |
| `altitude` | number | m | Geopotential altitude | -5000 to 84852 |

**Result:** A scalar: true airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`tas_from_cas_at_altitude(150, 5000)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `cas_from_tas_at_altitude`

**In plain words:** Calibrated airspeed from a true airspeed at a standard-atmosphere altitude.

**Call:** `cas_from_tas_at_altitude(tas, altitude)`. The single precision twin is `cas_from_tas_at_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `tas` | number | m/s | True airspeed | 0 or more |
| `altitude` | number | m | Geopotential altitude | -5000 to 84852 |

**Result:** A scalar: calibrated airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`cas_from_tas_at_altitude(200, 5000)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `eas_from_cas_at_altitude`

**In plain words:** Equivalent airspeed from a calibrated airspeed at a standard-atmosphere altitude.

**Call:** `eas_from_cas_at_altitude(cas, altitude)`. The single precision twin is `eas_from_cas_at_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `cas` | number | m/s | Calibrated airspeed | 0 or more |
| `altitude` | number | m | Geopotential altitude | -5000 to 84852 |

**Result:** A scalar: equivalent airspeed in m/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`eas_from_cas_at_altitude(150, 5000)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `dynamic_pressure_at_altitude`

**In plain words:** Dynamic pressure at a Mach number and a standard-atmosphere altitude.

**Call:** `dynamic_pressure_at_altitude(mach, altitude)`. The single precision twin is `dynamic_pressure_at_altitude_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `altitude` | number | m | Geopotential altitude | -5000 to 84852 |

**Result:** A scalar: dynamic pressure in Pa.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`dynamic_pressure_at_altitude(0.8, 5000)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `sutherland_viscosity`

**In plain words:** Dynamic viscosity of air from the Sutherland law.

**Call:** `sutherland_viscosity(t, mu_ref, t_ref, s)`. The single precision twin is `sutherland_viscosity_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `t` | number | K | Air temperature | More than 0 |
| `mu_ref` | number | Pa s | Reference viscosity | More than 0 |
| `t_ref` | number | K | Reference temperature | More than 0 |
| `s` | number | K | Sutherland constant | More than 0 |

**Result:** A scalar: dynamic viscosity in Pa s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`sutherland_viscosity(288.15, 1.716e-5, 273.15, 110.4)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `kinematic_viscosity`

**In plain words:** Kinematic viscosity from a dynamic viscosity and a density.

**Call:** `kinematic_viscosity(mu, density)`. The single precision twin is `kinematic_viscosity_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mu` | number | Pa s | Dynamic viscosity | More than 0 |
| `density` | number | kg/m^3 | Air density | More than 0 |

**Result:** A scalar: kinematic viscosity in m^2/s.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`kinematic_viscosity(2e-5, 2)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `reynolds_number`

**In plain words:** Reynolds number from a density, a speed, a length and a dynamic viscosity.

**Call:** `reynolds_number(density, speed, length, mu)`. The single precision twin is `reynolds_number_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `density` | number | kg/m^3 | Air density | More than 0 |
| `speed` | number | m/s | Speed | 0 or more |
| `length` | number | m | Reference length | More than 0 |
| `mu` | number | Pa s | Dynamic viscosity | More than 0 |

**Result:** A scalar: reynolds number, without unit.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`reynolds_number(1.225, 50, 1, 1.8e-5)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.

### `reynolds_per_length`

**In plain words:** Reynolds number per metre from a Mach number, a pressure, a temperature and a viscosity.

**Call:** `reynolds_per_length(mach, static_pressure, temperature, mu)`. The single precision twin is `reynolds_per_length_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mach` | number | 1 | Mach number | 0 or more |
| `static_pressure` | number | Pa | Static pressure | More than 0 |
| `temperature` | number | K | Static air temperature | More than 0 |
| `mu` | number | Pa s | Dynamic viscosity | More than 0 |

**Result:** A scalar: reynolds number per metre, in 1/m.

**Errors:** `InvalidInput` when an input is not finite or is out of its limit.

**Example:**

`reynolds_per_length(0.8, 101325, 288.15, 1.8e-5)`

**Method:** The airspeed and viscosity functions of the Rust core through the C library. There is no uncertain form in Perl: the call takes plain numbers only.


## Measured inputs

The plain calls above do not change. Each function in this list also accepts a measured value in place of a number: `naca4_thickness`, `naca4_camber`, `naca4_surface`, `naca4_thickness_max`, `naca5_constants`, `naca5_camber`, `naca5_surface`, `naca5_reflex_camber`, `naca5_reflex_surface`, `naca6_mean_line`, `naca6_mean_line_g_h`, `thin_naca4`, `thin_naca4_fourier`, `joukowski_point`, `joukowski_lift`, `joukowski_cp`, `elliptic_wing`, `thwaites_lambda`, `thwaites_l_cb`, `thwaites_h_cb`, `kp_delta_star_ratio`, `kp_theta_ratio`, `kp_wall_shear_parameter`, `head_h1_cb`, `head_entrainment_f_cb` and `ludwieg_tillmann_cf`, each with its `_f32` twin. A measured value is a hash `{ value => 0.12, std_dev => 0.004 }`. Use plain numbers and hashes in the same call, in the same argument order. The choices `te`, `designation` and `n` stay plain numbers. A plain number, or a hash with `std_dev => 0`, is exact.

The two calls side by side:

```perl
my $plain    = naca4_thickness( 0.12, 0.3, 1 );
my $measured = naca4_thickness( { value => 0.12, std_dev => 0.004 }, 0.3, 1 );
printf "%.6f %.6f\n", $plain, $measured->{value};
printf "std_dev %.6f gradient %.6f %.6f\n", $measured->{std_dev}, @{ $measured->{gradient} };
```

The `value` is the same number as the plain call. The `std_dev` is the standard deviation of the result. The `gradient` lists the slope of the result for each measured input, in the argument order. A function with several results gives one such hash for each name, for example `$r->{yc}{value}`.

The inputs are independent. Each `std_dev` is in the unit of its input; a temperature `std_dev` is a difference. Do not pass a `Math::RiceMath::Uncertain` object: the call throws `Math::RiceMath::AeroBasic::Error::BadCorrelation`, because the correlations would be lost.

When the inputs are correlated, use the gradient. With the correlation `r` of the two inputs, the standard deviation of the result is `sqrt( g1*g1*u1*u1 + g2*g2*u2*u2 + 2*r*g1*g2*u1*u2 )`, with the gradient `g1`, `g2` and the deviations `u1`, `u2`:

```perl
my $m = ludwieg_tillmann_cf( { value => 1.4, std_dev => 0.05 }, { value => 2000, std_dev => 100 } );
my ( $g1, $g2 ) = @{ $m->{gradient} };
my ( $u1, $u2, $r ) = ( 0.05, 100, 0.5 );
my $correlated = sqrt( $g1**2 * $u1**2 + $g2**2 * $u2**2 + 2 * $r * $g1 * $g2 * $u1 * $u2 );
printf "independent %.6g correlated %.6g\n", $m->{std_dev}, $correlated;
```

The result also has `warnings` and `unavailable`. When an input is within two standard deviations of a limit or of a switch in the formula, the call still gives the full result, adds an entry with `kind` `near_limit` and the input name to `warnings`, and calls `carp`. A result that has no standard deviation near a jump has `undef` in `value`, `std_dev` and `gradient`, and its reason is in `unavailable`. When no result is available, the call throws `Math::RiceMath::AeroBasic::Error::Unavailable`. A negative or nonfinite `std_dev` throws `BadStdDev`. Other bad inputs throw the same errors as the plain call. Tests: `perl/t/05-measured.t`. Measured values need a C library newer than 0.1.2: with an older library, a measured call throws `Math::RiceMath::AeroBasic::Error::LibraryNotFound` and names the missing function.

## Errors

A call that fails throws an object. Its class is a subclass of `Math::RiceMath::AeroBasic::Error`. Catch it with `eval` and test it with `->isa`.

| Class | Meaning |
| --- | --- |
| `Math::RiceMath::AeroBasic::Error::InvalidInput` | An input is out of range or a size is wrong. |
| `Math::RiceMath::AeroBasic::Error::NotFinite` | An input or a result is not a finite number. |
| `Math::RiceMath::AeroBasic::Error::NotConverged` | An iterative search did not converge. |
| `Math::RiceMath::AeroBasic::Error::Singular` | The equations have no single answer. |
| `Math::RiceMath::AeroBasic::Error::NullPointer` | The C library got a null pointer. |
| `Math::RiceMath::AeroBasic::Error::Panic` | The Rust core stopped with an internal error. |
| `Math::RiceMath::AeroBasic::Error::UnknownError` | The status code is not known. |
| `Math::RiceMath::AeroBasic::Error::BadStdDev` | A `std_dev` of a measured value is negative or not finite. |
| `Math::RiceMath::AeroBasic::Error::BadCorrelation` | A `Math::RiceMath::Uncertain` object was passed. |
| `Math::RiceMath::AeroBasic::Error::Unavailable` | A measured call has no result with a standard deviation. |
| `Math::RiceMath::AeroBasic::Error::LibraryNotFound` | The shared library is missing. The message names `RICEMATH_AERO_BASIC_LIB` and the repository path that the module tried. |

Each error object has these accessors: `status`, `kind`, `kind_name`, `position`, `field`, `reason`, `expected`, `found`, `index`, `expected_value` and `found_value`. The accessors `expected`, `found`, `index`, `expected_value` and `found_value` return `undef` when the library gives no such detail. An error object turns into its message when you print it.

## Number types

Every number is a Perl floating-point number (a C `double`). The count `n` and the flag `te` are whole numbers. A `_f32` twin rounds each input to single precision, does the work in single precision and gives the result back as a Perl number.

## Accuracy

Each result comes from the Rust core with the same bits as in the other languages. The Perl module does no math of its own. The examples print six decimal places.

## Release notes

Release 0.1.1: the Perl module `Math::RiceMath::AeroBasic` calls the C library of this repository. It is not on CPAN yet.

## Help

Open an issue in the [repository](https://github.com/ricemath/ricemath-aero-basic). Say which function you called, give the inputs, and give the error message.

## Technical notes

The module loads the C library of `capi/` (see [c-api.md](c-api.md)) with `FFI::Platypus`. It needs no C compiler and no XS code. The Perl files pass `perl -c`, `podchecker`, `perlcritic` and `perltidy` in the project gate. The test `perl/t/20-docs.t` runs `perl/examples/example.pl`, compares its output with the text block above, and checks that this page has a full section for every function.


---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
