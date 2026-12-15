# Perl binding

The batch functions and `batch_kernel` are available only in the Rust library.
Not in this language: batch_kernel, elliptic_wing_batch, naca4_camber_batch, naca4_thickness_batch

## Status

The Perl dist `Math::RiceMath::AeroBasic` is available on CPAN. Install it with `cpanm`.

## Why this route

The dist calls the C library of `capi/` (see [c-api.md](c-api.md)) through `FFI::Platypus`. Perl has no
math of its own in the dist: each result comes from the Rust core, with the same bits, codes and detail
fields. No C compiler and no XS code are needed.

## Install

Install the prebuilt C library for your system from [GitHub Releases](https://github.com/ricemath/ricemath-aero-basic/releases).
Extract the archive and set `RICEMATH_AERO_BASIC_LIB` to the full path of its shared library.
You can also install the C library on your system and make it available to the dynamic loader.

Install the Perl module from [MetaCPAN](https://metacpan.org/pod/Math::RiceMath::AeroBasic):

```sh
cpanm Math::RiceMath::AeroBasic
```

To build from source, install Rust 1.85 or later and a C compiler.
Build the C library with `cargo build --release -p ricemath-aero-basic-capi`.
Install `FFI::Platypus` version 2.00 or later and, for the tests, `Test2::V0`.
Use `perl -Iperl/lib` or `use lib 'perl/lib'`, then `use Math::RiceMath::AeroBasic qw(naca4_thickness);`.

## API

All angles are radians. `te` is 0 (open) or 1 (closed). Arrays are flat array references. Each `_f32`
twin rounds the inputs and computes in single precision. Every function is exported on request only
(`@EXPORT_OK`).

| Function | Arguments | Result |
| --- | --- | --- |
| `solve_dense`, `solve_dense_f32` | `a n` | array reference with the solution |
| `naca4_thickness`, `naca4_thickness_f32` | `t x te` | half thickness |
| `naca4_camber`, `naca4_camber_f32` | `m p x` | hash `yc`, `slope` |
| `naca4_surface`, `naca4_surface_f32` | `m p t x te` | hash `xu`, `yu`, `xl`, `yl` |
| `naca4_thickness_max`, `naca4_thickness_max_f32` | `t te` | hash `x`, `thickness` |
| `joukowski_point`, `joukowski_point_f32` | `mux muy theta` | hash `x`, `y` |
| `joukowski_lift`, `joukowski_lift_f32` | `mux muy alpha` | hash `cl`, `chord`, `gamma` |
| `joukowski_cp`, `joukowski_cp_f32` | `mux muy alpha theta` | pressure coefficient |
| `lifting_line`, `lifting_line_f32` | `aspect_ratio taper alpha_root washout a0 n work` | hash `cl`, `cdi`, `e` |
| `elliptic_wing`, `elliptic_wing_f32` | `aspect_ratio a0 alpha` | hash `cl`, `cdi` |
| `naca5_constants`, `naca5_constants_f32` | `design_cl p` | hash `m`, `k1` |
| `naca5_camber`, `naca5_camber_f32` | `design_cl p x` | hash `yc`, `slope` |
| `naca5_surface`, `naca5_surface_f32` | `design_cl p t x te` | hash `xu`, `yu`, `xl`, `yl` |
| `naca4_nodes`, `naca4_nodes_f32` | `m p t te out` | `out`, a flat array reference of x, y pairs |
| `hess_smith`, `hess_smith_f32` | `nodes alpha work cp` | hash `cl_circulation`, `cl_pressure`, `cm_origin`; fills `cp` |
| `thin_naca4`, `thin_naca4_f32` | `m p alpha` | hash `alpha_l0`, `cl`, `cm_le`, `cm_c4` |
| `thin_naca4_fourier`, `thin_naca4_fourier_f32` | `m p n` | Fourier coefficient A_n |
| `vlm`, `vlm_f32` | `aspect_ratio taper sweep alpha n work` | hash `cl`, `cdi` |

## Errors

A nonzero C status throws an object of a subclass of `Math::RiceMath::AeroBasic::Error`: `InvalidInput`,
`NotFinite`, `NotConverged`, `Singular`, `NullPointer`, `Panic` or `UnknownError`. Catch it with `eval`
and test it with `->isa`. The accessors are `status`, `kind`, `kind_name`, `position`, `field`, `reason`,
`expected`, `found`, `index`, `expected_value` and `found_value`. A missing library throws
`Math::RiceMath::AeroBasic::Error::LibraryNotFound`.

## Lint and tests

The gate runs these steps for every Perl file of `perl/`: `perl -c` and `podchecker`, `perlcritic` at
severity 3 with `perl/.perlcriticrc`, `perltidy` with `perl/.perltidyrc` (no change), and `prove -r perl/t`.
An exception to a critic policy is written on the line as

```perl
## no critic (Policy::Name) -- reason
```

The policy name and the reason are required. `perl/t/20-docs.t` keeps this document equal to the example,
and `perl/t/21-dist.t` builds the dist in a temporary folder.

## Example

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
