# Perl user guide for ricemath-aero-basic

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github. <<cut 1716 chars by kit>>

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model g <<cut 473 chars by kit>>

This page is for Perl users. The Perl module is `Math::RiceMath::AeroBasic`. It calls the same Rust core as the other languages, so each result has the same bits.

## Install

Install the Perl module from [MetaCPAN](https://metacpan.org/pod/Math::RiceMath::AeroBasic):

```sh
cpanm Math::RiceMath::AeroBasic
```

`cpanm` installs the C library through the `Alien::RiceMath` runtime prerequisite.
You can also install a prebuilt C library from [GitHub Releases](https://github.com/ricemath/ricemath-aero-basic/releases),
extract it, and set `RICEMATH_AERO_BASIC_LIB` to its full shared-library path.
An explicit path works without `Alien::RiceMath`.
Otherwise the loader checks Alien, installed share directories, `FFI::CheckLib`, system paths, and the repository build, in that order.

To build from source, install Rust 1.85 or later and a C compiler.
Build the C library with `cargo build --release -p ricemath-aero-basic-capi`.
Install `FFI::Platypus` version 2.00 or later and, for the tests, `Test2::V0`.
Use `perl -Iperl/lib` or `use lib 'perl/lib'`, then `use Math::RiceMath::AeroBasic qw(naca4_thickness);`.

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

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre li <<cut 3 chars by kit>>

**Call:** `Math::RiceMath::AeroBasic::naca4_surface(m, p, t, x, te)`, or `naca4_surface(m, p, t, x, te)` after you import it. The single precision twin is `naca4_surface_f32`.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | number | none (fraction or ratio) | largest camber, fraction of the chord, from 0 to 0. | largest camber, fraction of the chord, from 0 to 0. 5. |
| `p` | number | none (fraction or ratio) | place of the largest camber, fraction of the chord, from 0 up to but not including 1. | place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 whe <<cut 19 chars by kit>>
| `t` | number | none (fraction or ratio) | full thickness, fraction of the chord, above 0 and at most 1. | full thickness, fraction of the chord, above 0 and at most 1. |
| `x` | number | none | place on the mean line, from 0 to 1. | place on the mean line, from 0 to 1. |
| `te` | integer | none | open or closed back edge. | Any finite number. |

**Result:** A hash reference 
KIT NOTE, NOT FILE CONTENT: this output was shortened by the kit; the file on disk is whole; show a part with sed -n A,Bp FILE (kit removed 47160 bytes)
