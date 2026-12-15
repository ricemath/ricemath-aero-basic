package Math::RiceMath::AeroBasic;

use strict;
use warnings;

our $VERSION = 'v0.1.1';

use Carp           qw(croak);
use File::Basename qw(dirname);
use File::Spec;
use Exporter 'import';
use Math::RiceMath::AeroBasic::FFI;

# Discovery is separate from FFI initialization so importing needs no native library.
sub library_names {
    my ($os) = @_;
    return qw(ricemath_aero_basic_capi.dll libricemath_aero_basic_capi.dll) if $os eq 'MSWin32';
    return 'libricemath_aero_basic_capi.dylib'                              if $os eq 'darwin';
    return 'libricemath_aero_basic_capi.so';
}

sub library_in_dirs {
    my ( $names, @dirs ) = @_;
    for my $dir ( grep { defined $_ && length $_ && !ref $_ } @dirs ) {
        for my $name ( @{$names} ) {
            my $path = File::Spec->catfile( $dir, $name );
            return $path if -f $path;
        }
    }
    return;
}

sub _alien_library {
    my ($names) = @_;
    my @paths = eval { require Alien::RiceMath; Alien::RiceMath->dynamic_libs() };
    for my $path (@paths) {
        next         if !defined $path || ref $path;
        return $path if -f $path;
        my $found = library_in_dirs( $names, $path );
        return $found if defined $found;
    }
    return;
}

sub _check_library {
    my @paths = eval {
        require FFI::CheckLib;
        FFI::CheckLib::find_lib( lib => 'ricemath_aero_basic_capi' );
    };
    for my $path (@paths) { return $path if defined $path && !ref $path && -f $path; }
    return;
}

sub library_path {
    my @names = library_names($^O);
    my $root = dirname( dirname( dirname( dirname( dirname( File::Spec->rel2abs(__FILE__) ) ) ) ) );
    my $built      = File::Spec->catdir( $root, 'target', 'release' );
    my $configured = $ENV{RICEMATH_AERO_BASIC_LIB};
    if ( !defined $configured || !length $configured ) {
        my $path = _alien_library( \@names );
        return $path if defined $path;
        $path = library_in_dirs( \@names,
            map { File::Spec->catdir( $_, qw(auto share dist Math-RiceMath-AeroBasic) ) }
            grep { !ref $_ } @INC );
        return $path if defined $path;
        $path = _check_library();
        return $path if defined $path;
        my $variable
            = $^O eq 'MSWin32' ? 'PATH'
            : $^O eq 'darwin'  ? 'DYLD_LIBRARY_PATH'
            :                    'LD_LIBRARY_PATH';
        my $separator = $^O eq 'MSWin32' ? qr/;/msx : qr/:/msx;
        $path = library_in_dirs( \@names, split( $separator, $ENV{$variable} // q{} ),
            '/usr/local/lib', '/usr/lib', '/opt/homebrew/lib', $built );
        return $path if defined $path;
    }
    else { return $configured if -f $configured; }
    croak
        bless { message => 'RICEMATH_AERO_BASIC_LIB='
            . ( $configured // '(unset)' )
            . '; platform='
            . join( ', ', @names )
            . "; repository=$built; "
            . 'get native archives: https://github.com/ricemath/ricemath-aero-basic/releases' },
        'Math::RiceMath::AeroBasic::Error::LibraryNotFound';
}

our @EXPORT_OK;
my @table = (
    [ 'solve_dense',         'a n',                 [] ],
    [ 'naca4_thickness',     't x te',              [] ],
    [ 'naca4_camber',        'm p x',               [qw(yc slope)] ],
    [ 'naca4_surface',       'm p t x te',          [qw(xu yu xl yl)] ],
    [ 'naca4_thickness_max', 't te',                [qw(x thickness)] ],
    [ 'joukowski_point',     'mux muy theta',       [qw(x y)] ],
    [ 'joukowski_lift',      'mux muy alpha',       [qw(cl chord gamma)] ],
    [ 'joukowski_cp',        'mux muy alpha theta', [] ],
    [ 'lifting_line',        'aspect_ratio taper alpha_root washout a0 n work', [qw(cl cdi e)] ],
    [ 'elliptic_wing',       'aspect_ratio a0 alpha',                           [qw(cl cdi)] ],
    [ 'naca5_constants',     'design_cl p',                                     [qw(m k1)] ],
    [ 'naca5_camber',        'design_cl p x',                                   [qw(yc slope)] ],
    [ 'naca5_surface',       'design_cl p t x te',                              [qw(xu yu xl yl)] ],
    [ 'naca4_nodes',         'm p t te out',                                    [] ],
    [ 'hess_smith',          'nodes alpha work cp', [qw(cl_circulation cl_pressure cm_origin)] ],
    [ 'thin_naca4',          'm p alpha',           [qw(alpha_l0 cl cm_le cm_c4)] ],
    [ 'thin_naca4_fourier',  'm p n',               [] ],
    [ 'vlm',                 'aspect_ratio taper sweep alpha n work', [qw(cl cdi)] ],
);
my $stash = \%Math::RiceMath::AeroBasic::;

for my $row (@table) {
    for my $form ( [ '', 'double' ], [ '_f32', 'float' ] ) {
        my $name = $row->[0] . $form->[0];
        push @EXPORT_OK, $name;
        $stash->{$name}
            = Math::RiceMath::AeroBasic::FFI::binding( $name, $row->[1], $row->[2], $form->[1] );
    }
}

1;

__END__

=head1 NAME

Math::RiceMath::AeroBasic - Airfoil shapes, wing lift and potential flow calculations

=head1 VERSION

Version v0.1.1.

=head1 SYNOPSIS

    use strict;
    use warnings;
    use Math::RiceMath::AeroBasic qw(naca4_thickness elliptic_wing solve_dense);

    my $t = naca4_thickness( 0.12, 0.3, 1 );
    printf "half thickness: %.6f\n", $t;
    my $wing = elliptic_wing( 6.0, 6.283185307179586, 0.05 );
    printf "lift: %.6f drag: %.6f\n", $wing->{cl}, $wing->{cdi};
    my $x = solve_dense( [ 2, 1, 5, 1, 3, 10 ], 2 );
    printf "solution: %.6f %.6f\n", $x->[0], $x->[1];

This prints:

    half thickness: 0.060007
    lift: 0.235619 drag: 0.002945
    solution: 1.000000 3.000000

=head1 DESCRIPTION

This library calculates airfoil shapes, lift, moment, pressure and induced drag.
It includes NACA 4-digit and standard NACA 5-digit sections, thin-airfoil theory,
Joukowski flow, Hess-Smith panels, lifting-line theory and a vortex lattice.
It also solves dense linear systems.
The flow models assume incompressible air with no viscosity.
They do not calculate stall or viscous drag.

The module calls the verified Rust core through the
C<ricemath-aero-basic-capi> C shared library with L<FFI::Platypus>.
Get prebuilt libraries from
L<https://github.com/ricemath/ricemath-aero-basic/releases>.
Set C<RICEMATH_AERO_BASIC_LIB> to the full shared library path if needed.

Angles are in radians. Airfoil lengths use chord units.
Wing geometry uses span units. The free-stream speed is 1.
Joukowski coordinates use the map's own length scale, not a unit chord.
Coefficients of lift, drag, pressure and moment have no unit.
The flag C<te> is 0 for an open trailing edge or 1 for a closed trailing edge.
Arrays are flat array references. Coordinate arrays hold C<x, y> pairs.
Mutable arrays are copied back only after success.

=head1 INSTALLATION

Use Perl 5.20 or later and C<FFI::Platypus> 2.00 or later.
Install the prebuilt C<ricemath-aero-basic-capi> shared library for your system
from L<https://github.com/ricemath/ricemath-aero-basic/releases>.
Extract the archive.
Set C<RICEMATH_AERO_BASIC_LIB> to the full path of the shared library.
Then install the Perl module:

    cpanm Math::RiceMath::AeroBasic

To build the native library from source, use Rust 1.85 or later and a C compiler:

    cargo build --release -p ricemath-aero-basic-capi

An explicit C<RICEMATH_AERO_BASIC_LIB> path overrides discovery.
An invalid override throws C<Math::RiceMath::AeroBasic::Error::LibraryNotFound>.
Without an override, discovery checks optional C<Alien::RiceMath>, installed
share directories, optional C<FFI::CheckLib>, system library paths and
C<target/release>, in that order.
Linux uses C<.so>, macOS uses C<.dylib> and Windows uses C<.dll>.
The Perl binding needs no XS code or C compiler to use a prebuilt library.
The tests need C<Test2::V0>.

=head1 EXPORTS

Nothing is exported by default.
C<@Math::RiceMath::AeroBasic::EXPORT_OK> lists all 36 calculation functions.
Import only the names you need:

    use Math::RiceMath::AeroBasic qw(naca4_thickness naca4_thickness_f32);

You can also call C<Math::RiceMath::AeroBasic::naca4_thickness(...)>.

=head1 FUNCTIONS

Names without a suffix calculate in double precision.
Each C<_f32> function has the same arguments, domains, result fields and errors
as its double precision form. It rounds inputs and calculates in single precision.
All scalar geometry inputs, angles and input coordinates must be finite.
Use whole numbers for counts and C<te>. See L</ERRORS> for common call errors.
The examples below import each function before use.

=head2 naca4_thickness

Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it
when you draw only the thickness of a wing section. The answer is half of the full
thickness at that place.

Call: C<naca4_thickness(t, x, te)>.

Inputs: C<t> is full thickness divided by chord in (0, 1]. C<x> is a chord position in [0,
1]. C<te> is 0 (open) or 1 (closed).

Result: A number: half thickness in chord units.

Errors: C<InvalidInput> for invalid domains or sizes. See L</ERRORS> for loader and
argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_thickness);

    my $r = naca4_thickness( 0.12, 0.3, 1 );
    printf "%.6f\n", $r;

=head2 naca4_thickness_f32

Single precision form of L</naca4_thickness>. It has the same purpose, input limits,
return type, fields and errors. Inputs and calculations use C<float>; results return as
Perl numbers.

Call: C<naca4_thickness_f32(t, x, te)>.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_thickness_f32);

    my $r = naca4_thickness_f32( 0.12, 0.3, 1 );
    printf "%.6f\n", $r;

=head2 naca4_camber

Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at
one place along the chord. You need it when you want the curve without the thickness.

Call: C<naca4_camber(m, p, x)>.

Inputs: C<m> is maximum camber in [0, 0.5]. C<p> is its chord position in [0, 1). C<p>
must be positive when C<m> is positive. C<x> is a chord position in [0, 1].

Result: A hash reference with C<yc> (mean-line height in chord units) and C<slope>
(dimensionless slope, not an angle).

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. See L</ERRORS> for loader and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_camber);

    my $r = naca4_camber( 0.02, 0.4, 0.3 );
    printf "yc=%.6f slope=%.6f\n", $r->{yc}, $r->{slope};

=head2 naca4_camber_f32

Single precision form of L</naca4_camber>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<naca4_camber_f32(m, p, x)>.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_camber_f32);

    my $r = naca4_camber_f32( 0.02, 0.4, 0.3 );
    printf "yc=%.6f slope=%.6f\n", $r->{yc}, $r->{slope};

=head2 naca4_surface

Gives you one point on the top surface and one point on the bottom surface of a NACA
4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is
set at a right angle to the curved centre line.

Call: C<naca4_surface(m, p, t, x, te)>.

Inputs: C<m> is maximum camber in [0, 0.5]. C<p> is its chord position in [0, 1). C<p>
must be positive when C<m> is positive. C<t> is full thickness divided by chord in (0, 1].
C<x> is a chord position in [0, 1]. C<te> is 0 (open) or 1 (closed).

Result: A hash reference with C<xu>, C<yu>, C<xl> and C<yl>: top x, top y, bottom x and
bottom y in chord units.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. See L</ERRORS> for loader and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_surface);

    my $r = naca4_surface( 0.02, 0.4, 0.12, 0.3, 1 );
    printf "xu=%.6f yu=%.6f xl=%.6f yl=%.6f\n", $r->{xu}, $r->{yu}, $r->{xl}, $r->{yl};

=head2 naca4_surface_f32

Single precision form of L</naca4_surface>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<naca4_surface_f32(m, p, t, x, te)>.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_surface_f32);

    my $r = naca4_surface_f32( 0.02, 0.4, 0.12, 0.3, 1 );
    printf "xu=%.6f yu=%.6f xl=%.6f yl=%.6f\n", $r->{xu}, $r->{yu}, $r->{xl}, $r->{yl};

=head2 naca4_thickness_max

Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it
to check or to label a section.

Call: C<naca4_thickness_max(t, te)>.

Inputs: C<t> is full thickness divided by chord in (0, 1]. C<te> is 0 (open) or 1
(closed).

Result: A hash reference with C<x> (chord position) and C<thickness> (maximum half
thickness in chord units).

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. C<NotConverged> if an internal search fails. See L</ERRORS> for loader and
argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_thickness_max);

    my $r = naca4_thickness_max( 0.12, 1 );
    printf "x=%.6f thickness=%.6f\n", $r->{x}, $r->{thickness};

=head2 naca4_thickness_max_f32

Single precision form of L</naca4_thickness_max>. It has the same purpose, input limits,
return type, fields and errors. Inputs and calculations use C<float>; results return as
Perl numbers.

Call: C<naca4_thickness_max_f32(t, te)>.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_thickness_max_f32);

    my $r = naca4_thickness_max_f32( 0.12, 1 );
    printf "x=%.6f thickness=%.6f\n", $r->{x}, $r->{thickness};

=head2 naca5_constants

Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need
them when you want to build the curve yourself.

Call: C<naca5_constants(design_cl, p)>.

Inputs: C<design_cl> is the design lift coefficient in (0, 2]. C<p> is its camber position
in [0.05, 0.4]. Only standard, non-reflexed mean lines are supported.

Result: A hash reference with C<m> and C<k1>, the constants of the standard mean line.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. C<NotConverged> if an internal search fails. See L</ERRORS> for loader and
argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(naca5_constants);

    my $r = naca5_constants( 0.3, 0.15 );
    printf "m=%.6f k1=%.6f\n", $r->{m}, $r->{k1};

=head2 naca5_constants_f32

Single precision form of L</naca5_constants>. It has the same purpose, input limits,
return type, fields and errors. Inputs and calculations use C<float>; results return as
Perl numbers.

Call: C<naca5_constants_f32(design_cl, p)>.

Example:

    use Math::RiceMath::AeroBasic qw(naca5_constants_f32);

    my $r = naca5_constants_f32( 0.3, 0.15 );
    printf "m=%.6f k1=%.6f\n", $r->{m}, $r->{k1};

=head2 naca5_camber

Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil
at one place along the chord. You need it when you want the curve without the thickness.

Call: C<naca5_camber(design_cl, p, x)>.

Inputs: C<design_cl> is the design lift coefficient in (0, 2]. C<p> is its camber position
in [0.05, 0.4]. Only standard, non-reflexed mean lines are supported. C<x> is a chord
position in [0, 1].

Result: A hash reference with C<yc> (mean-line height in chord units) and C<slope>
(dimensionless slope).

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. C<NotConverged> if an internal search fails. See L</ERRORS> for loader and
argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(naca5_camber);

    my $r = naca5_camber( 0.3, 0.15, 0.3 );
    printf "yc=%.6f slope=%.6f\n", $r->{yc}, $r->{slope};

=head2 naca5_camber_f32

Single precision form of L</naca5_camber>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<naca5_camber_f32(design_cl, p, x)>.

Example:

    use Math::RiceMath::AeroBasic qw(naca5_camber_f32);

    my $r = naca5_camber_f32( 0.3, 0.15, 0.3 );
    printf "yc=%.6f slope=%.6f\n", $r->{yc}, $r->{slope};

=head2 naca5_surface

Gives you one point on the top surface and one point on the bottom surface of a standard
NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

Call: C<naca5_surface(design_cl, p, t, x, te)>.

Inputs: C<design_cl> is the design lift coefficient in (0, 2]. C<p> is its camber position
in [0.05, 0.4]. Only standard, non-reflexed mean lines are supported. C<t> is full
thickness divided by chord in (0, 1]. C<x> is a chord position in [0, 1]. C<te> is 0
(open) or 1 (closed).

Result: A hash reference with C<xu>, C<yu>, C<xl> and C<yl>: top and bottom coordinates in
chord units.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. C<NotConverged> if an internal search fails. See L</ERRORS> for loader and
argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(naca5_surface);

    my $r = naca5_surface( 0.3, 0.15, 0.12, 0.3, 1 );
    printf "xu=%.6f yu=%.6f xl=%.6f yl=%.6f\n", $r->{xu}, $r->{yu}, $r->{xl}, $r->{yl};

=head2 naca5_surface_f32

Single precision form of L</naca5_surface>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<naca5_surface_f32(design_cl, p, t, x, te)>.

Example:

    use Math::RiceMath::AeroBasic qw(naca5_surface_f32);

    my $r = naca5_surface_f32( 0.3, 0.15, 0.12, 0.3, 1 );
    printf "xu=%.6f yu=%.6f xl=%.6f yl=%.6f\n", $r->{xu}, $r->{yu}, $r->{xl}, $r->{yl};

=head2 thin_naca4

Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You
need it for a first design check, before you use a slower method.

Call: C<thin_naca4(m, p, alpha)>.

Inputs: C<m> is maximum camber in [0, 0.5]. C<p> is its chord position in [0, 1). C<p>
must be positive when C<m> is positive. C<alpha> is finite, in radians.

Result: A hash reference with C<alpha_l0> (zero-lift angle in radians), C<cl> (lift
coefficient), C<cm_le> and C<cm_c4> (moment coefficients about the leading edge and
quarter chord).

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. See L</ERRORS> for loader and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(thin_naca4);

    my $r = thin_naca4( 0.02, 0.4, 0.05 );
    printf "alpha_l0=%.6f cl=%.6f cm_le=%.6f cm_c4=%.6f\n", $r->{alpha_l0}, $r->{cl}, $r->{cm_le}, $r->{cm_c4};

=head2 thin_naca4_f32

Single precision form of L</thin_naca4>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<thin_naca4_f32(m, p, alpha)>.

Example:

    use Math::RiceMath::AeroBasic qw(thin_naca4_f32);

    my $r = thin_naca4_f32( 0.02, 0.4, 0.05 );
    printf "alpha_l0=%.6f cl=%.6f cm_le=%.6f cm_c4=%.6f\n", $r->{alpha_l0}, $r->{cl}, $r->{cm_le}, $r->{cm_c4};

=head2 thin_naca4_fourier

Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit
airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the
curve. You need it when you study the curve term by term.

Call: C<thin_naca4_fourier(m, p, n)>.

Inputs: C<m> is maximum camber in [0, 0.5]. C<p> is its chord position in [0, 1). C<p>
must be positive when C<m> is positive. C<n> is a whole Fourier index in [1, 100000].

Result: A number: the dimensionless coefficient A_n. It is zero for a flat plate.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. See L</ERRORS> for loader and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(thin_naca4_fourier);

    my $r = thin_naca4_fourier( 0.02, 0.4, 1 );
    printf "%.6f\n", $r;

=head2 thin_naca4_fourier_f32

Single precision form of L</thin_naca4_fourier>. It has the same purpose, input limits,
return type, fields and errors. Inputs and calculations use C<float>; results return as
Perl numbers.

Call: C<thin_naca4_fourier_f32(m, p, n)>.

Example:

    use Math::RiceMath::AeroBasic qw(thin_naca4_fourier_f32);

    my $r = thin_naca4_fourier_f32( 0.02, 0.4, 1 );
    printf "%.6f\n", $r;

=head2 joukowski_point

Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a
simple map, and the flow around it is known exactly. You need it to draw the outline.

Call: C<joukowski_point(mux, muy, theta)>.

Inputs: C<mux> and C<muy> are the circle offsets in [0, 0.5]. C<theta> is a finite circle
angle in radians.

Result: A hash reference with C<x> and C<y> in mapping units.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. See L</ERRORS> for loader and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(joukowski_point);

    my $r = joukowski_point( 0.1, 0.0, 1.0 );
    printf "x=%.6f y=%.6f\n", $r->{x}, $r->{y};

=head2 joukowski_point_f32

Single precision form of L</joukowski_point>. It has the same purpose, input limits,
return type, fields and errors. Inputs and calculations use C<float>; results return as
Perl numbers.

Call: C<joukowski_point_f32(mux, muy, theta)>.

Example:

    use Math::RiceMath::AeroBasic qw(joukowski_point_f32);

    my $r = joukowski_point_f32( 0.1, 0.0, 1.0 );
    printf "x=%.6f y=%.6f\n", $r->{x}, $r->{y};

=head2 joukowski_lift

Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a
known true answer, for example to test a panel method.

Call: C<joukowski_lift(mux, muy, alpha)>.

Inputs: C<mux> and C<muy> are the circle offsets in [0, 0.5]. C<alpha> is a finite angle
of attack in radians.

Result: A hash reference with C<cl> (lift coefficient), C<chord> (chord length) and
C<gamma> (circulation). Lengths use mapping units and speed is 1.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. C<NotConverged> if an internal search fails. See L</ERRORS> for loader and
argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(joukowski_lift);

    my $r = joukowski_lift( 0.1, 0.0, 0.05 );
    printf "cl=%.6f chord=%.6f gamma=%.6f\n", $r->{cl}, $r->{chord}, $r->{gamma};

=head2 joukowski_lift_f32

Single precision form of L</joukowski_lift>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<joukowski_lift_f32(mux, muy, alpha)>.

Example:

    use Math::RiceMath::AeroBasic qw(joukowski_lift_f32);

    my $r = joukowski_lift_f32( 0.1, 0.0, 0.05 );
    printf "cl=%.6f chord=%.6f gamma=%.6f\n", $r->{cl}, $r->{chord}, $r->{gamma};

=head2 joukowski_cp

Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need
it to compare with a panel method or to plot the pressure.

Call: C<joukowski_cp(mux, muy, alpha, theta)>.

Inputs: C<mux> and C<muy> are the circle offsets in [0, 0.5]. C<alpha> and C<theta> are
finite angles in radians. Do not use the trailing-edge angle, where the formula is
singular.

Result: A number: the dimensionless pressure coefficient at the circle angle.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. See L</ERRORS> for loader and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(joukowski_cp);

    my $r = joukowski_cp( 0.1, 0.0, 0.05, 1.0 );
    printf "%.6f\n", $r;

=head2 joukowski_cp_f32

Single precision form of L</joukowski_cp>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<joukowski_cp_f32(mux, muy, alpha, theta)>.

Example:

    use Math::RiceMath::AeroBasic qw(joukowski_cp_f32);

    my $r = joukowski_cp_f32( 0.1, 0.0, 0.05, 1.0 );
    printf "%.6f\n", $r;

=head2 naca4_nodes

Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it
before you call `hess_smith`. The points are close together near the front and the back
edge, where the shape changes fast.

Call: C<naca4_nodes(m, p, t, te, out)>.

Inputs: C<m> is maximum camber in [0, 0.5]. C<p> is its chord position in [0, 1). C<p>
must be positive when C<m> is positive. C<t> is full thickness divided by chord in (0, 1].
C<te> is 0 (open) or 1 (closed). C<out> holds 2 * (n + 1) numbers for an even panel count
n in [4, 100000]. Nodes run from the trailing edge along the lower surface, then back
along the upper surface.

Result: The same array reference as C<out>, filled with flat x, y pairs in chord units.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. See L</ERRORS> for loader and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_nodes);

    my $out = naca4_nodes( 0.02, 0.4, 0.12, 1, [ (0) x 18 ] );
    printf "values=%d first=(%.6f, %.6f)\n", scalar @{$out}, $out->[0], $out->[1];

=head2 naca4_nodes_f32

Single precision form of L</naca4_nodes>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<naca4_nodes_f32(m, p, t, te, out)>.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_nodes_f32);

    my $out = naca4_nodes_f32( 0.02, 0.4, 0.12, 1, [ (0) x 18 ] );
    printf "values=%d first=(%.6f, %.6f)\n", scalar @{$out}, $out->[0], $out->[1];

=head2 hess_smith

Finds the lift, the moment and the surface pressure of any airfoil that you describe with
corner points. You need it when the airfoil is not a simple standard shape.

Call: C<hess_smith(nodes, alpha, work, cp)>.

Inputs: C<nodes> holds n + 1 finite x, y pairs for n panels, with at least 4 points. Order
them from the trailing edge along the bottom, around the front and back along the top.
Adjacent points must differ. C<alpha> is finite, in radians. C<work> needs at least (n +
1) * (n + 2) entries. C<cp> needs exactly n entries.

Result: A hash reference with C<cl_circulation>, C<cl_pressure> and C<cm_origin>:
circulation lift, pressure lift and moment about the origin. It fills C<cp> with panel
pressure coefficients and updates C<work> on success.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. C<Singular> if the equations have no single answer. See L</ERRORS> for loader
and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_nodes hess_smith);

    my $nodes = naca4_nodes( 0.02, 0.4, 0.12, 1, [ (0) x 18 ] );
    my $cp    = [ (0) x 8 ];
    my $r     = hess_smith( $nodes, 0.05, [ (0) x 90 ], $cp );
    printf "cl_circulation=%.6f cl_pressure=%.6f cm_origin=%.6f cp0=%.6f\n",
        $r->{cl_circulation}, $r->{cl_pressure}, $r->{cm_origin}, $cp->[0];

=head2 hess_smith_f32

Single precision form of L</hess_smith>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<hess_smith_f32(nodes, alpha, work, cp)>.

Example:

    use Math::RiceMath::AeroBasic qw(naca4_nodes hess_smith_f32);

    my $nodes = naca4_nodes( 0.02, 0.4, 0.12, 1, [ (0) x 18 ] );
    my $cp    = [ (0) x 8 ];
    my $r     = hess_smith_f32( $nodes, 0.05, [ (0) x 90 ], $cp );
    printf "cl_circulation=%.6f cl_pressure=%.6f cm_origin=%.6f cp0=%.6f\n",
        $r->{cl_circulation}, $r->{cl_pressure}, $r->{cm_origin}, $cp->[0];

=head2 lifting_line

Tells you the lift and the induced drag of a straight wing with a taper and a twist. You
need it to size a wing for a given lift.

Call: C<lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n, work)>.

Inputs: C<aspect_ratio> is span squared divided by area, greater than 0. C<a0> is section
lift slope per radian, greater than 0. C<taper> is tip chord divided by root chord in [0,
10]. C<alpha_root> and C<washout> are finite radians. Positive washout lowers the tip
angle. C<n> is a whole count in [1, 500]. C<work> needs at least n * (n + 1) entries.

Result: A hash reference with C<cl> (lift coefficient), C<cdi> (induced drag coefficient)
and C<e> (span efficiency). It updates C<work> on success.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. C<Singular> if the equations have no single answer. See L</ERRORS> for loader
and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(lifting_line);

    my $r = lifting_line( 6.0, 0.5, 0.05, 0.02, 6.283185307179586, 8, [ (0) x 72 ] );
    printf "cl=%.6f cdi=%.6f e=%.6f\n", $r->{cl}, $r->{cdi}, $r->{e};

=head2 lifting_line_f32

Single precision form of L</lifting_line>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<lifting_line_f32(aspect_ratio, taper, alpha_root, washout, a0, n, work)>.

Example:

    use Math::RiceMath::AeroBasic qw(lifting_line_f32);

    my $r = lifting_line_f32( 6.0, 0.5, 0.05, 0.02, 6.283185307179586, 8, [ (0) x 72 ] );
    printf "cl=%.6f cdi=%.6f e=%.6f\n", $r->{cl}, $r->{cdi}, $r->{e};

=head2 elliptic_wing

Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This
is the best case. You need it as a quick estimate or as a check of `lifting_line`.

Call: C<elliptic_wing(aspect_ratio, a0, alpha)>.

Inputs: C<aspect_ratio> is span squared divided by area, greater than 0. C<a0> is section
lift slope per radian, greater than 0. C<alpha> is finite, in radians.

Result: A hash reference with C<cl> (lift coefficient) and C<cdi> (induced drag
coefficient). Span efficiency is exactly 1.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. See L</ERRORS> for loader and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(elliptic_wing);

    my $r = elliptic_wing( 6.0, 6.283185307179586, 0.05 );
    printf "cl=%.6f cdi=%.6f\n", $r->{cl}, $r->{cdi};

=head2 elliptic_wing_f32

Single precision form of L</elliptic_wing>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<elliptic_wing_f32(aspect_ratio, a0, alpha)>.

Example:

    use Math::RiceMath::AeroBasic qw(elliptic_wing_f32);

    my $r = elliptic_wing_f32( 6.0, 6.283185307179586, 0.05 );
    printf "cl=%.6f cdi=%.6f\n", $r->{cl}, $r->{cdi};

=head2 vlm

Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You
need it when the wing leans back, so `lifting_line` does not fit.

Call: C<vlm(aspect_ratio, taper, sweep, alpha, n, work)>.

Inputs: C<aspect_ratio> is span squared divided by area, greater than 0. The span is 2.
C<taper> is tip chord divided by root chord in [0, 10]. C<sweep> is in [-1.4, 1.4]
radians. C<alpha> is finite, in radians. C<n> is an even strip count in [2, 500]. C<work>
needs at least n * (n + 1) entries.

Result: A hash reference with C<cl> and C<cdi>, the lift and induced drag coefficients. It
updates C<work> on success.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. C<Singular> if the equations have no single answer. See L</ERRORS> for loader
and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(vlm);

    my $r = vlm( 6.0, 0.5, 0.3, 0.05, 8, [ (0) x 72 ] );
    printf "cl=%.6f cdi=%.6f\n", $r->{cl}, $r->{cdi};

=head2 vlm_f32

Single precision form of L</vlm>. It has the same purpose, input limits, return type,
fields and errors. Inputs and calculations use C<float>; results return as Perl numbers.

Call: C<vlm_f32(aspect_ratio, taper, sweep, alpha, n, work)>.

Example:

    use Math::RiceMath::AeroBasic qw(vlm_f32);

    my $r = vlm_f32( 6.0, 0.5, 0.3, 0.05, 8, [ (0) x 72 ] );
    printf "cl=%.6f cdi=%.6f\n", $r->{cl}, $r->{cdi};

=head2 solve_dense

Solves a set of linear equations. You need it when you have your own equations with `n`
unknowns and you want the unknowns.

Call: C<solve_dense(a, n)>.

Inputs: C<a> is an augmented row-major matrix of n * (n + 1) finite numbers. Each row has
n coefficients followed by its right-hand side. C<n> is a whole count in [1, 100000].

Result: An array reference with n solution numbers. It overwrites C<a> on success. The
last entry of each row then holds its solution value. Keep a copy if you need the original
matrix.

Errors: C<InvalidInput> for invalid domains or sizes. C<NotFinite> for a nonfinite
calculation. C<Singular> if the equations have no single answer. See L</ERRORS> for loader
and argument errors.

Example:

    use Math::RiceMath::AeroBasic qw(solve_dense);

    my $x = solve_dense( [ 2, 1, 5, 1, 3, 10 ], 2 );
    printf "x=%.6f y=%.6f\n", $x->[0], $x->[1];

=head2 solve_dense_f32

Single precision form of L</solve_dense>. It has the same purpose, input limits, return
type, fields and errors. Inputs and calculations use C<float>; results return as Perl
numbers.

Call: C<solve_dense_f32(a, n)>.

Example:

    use Math::RiceMath::AeroBasic qw(solve_dense_f32);

    my $x = solve_dense_f32( [ 2, 1, 5, 1, 3, 10 ], 2 );
    printf "x=%.6f y=%.6f\n", $x->[0], $x->[1];

=head1 ERRORS

A failed C call throws a subclass of C<Math::RiceMath::AeroBasic::Error>.
The classes are:

=over 4

=item C<Math::RiceMath::AeroBasic::Error::InvalidInput>

An input is outside its domain or an array has the wrong size.

=item C<Math::RiceMath::AeroBasic::Error::NotFinite>

An input or calculated result is not finite.

=item C<Math::RiceMath::AeroBasic::Error::NotConverged>

An internal search did not converge. C<index> gives the iteration count when set.

=item C<Math::RiceMath::AeroBasic::Error::Singular>

The linear equations have no single answer.

=item C<Math::RiceMath::AeroBasic::Error::NullPointer>

The C library received a required pointer that was null.

=item C<Math::RiceMath::AeroBasic::Error::Panic>

The Rust core caught an internal panic.

=item C<Math::RiceMath::AeroBasic::Error::UnknownError>

The C status code is not known.

=item C<Math::RiceMath::AeroBasic::Error::LibraryNotFound>

Discovery did not find a shared library, or the configured path does not exist.
Its message names C<RICEMATH_AERO_BASIC_LIB>, platform filenames, the repository
path and the native archive URL. It has no C status or numeric detail fields.

=back

C errors have these accessors:
C<status> is the packed C status; C<kind> is its low byte;
C<kind_name> is the Perl name of the kind.
C<position> is the one-based C argument position, or zero when none applies.
C<field> names the argument. C<reason> explains the error.
These texts are decoded from UTF-8.
C<expected>, C<found> and C<index> hold integer details.
C<expected_value> and C<found_value> hold real details.
The five numeric detail accessors return C<undef> when the C set mask omits them.
Stringification gives the error message. There is no C error object on success.
See L<Math::RiceMath::AeroBasic::Error>.

A wrong argument count, an invalid array reference or an odd coordinate-array
length throws a plain message. The dense solver also checks its output count
before it calls C. These messages are not error objects.

Catch an error with C<eval>. Test its class before you use its accessors:

    my $ok = eval { naca4_thickness( -1, 0.3, 1 ); 1 };
    if ( !$ok && ref $@ && $@->isa('Math::RiceMath::AeroBasic::Error') ) {
        printf "error kind: %s, field: %s\n", $@->kind_name, $@->field;
    }

=head1 NUMBER TYPES AND ACCURACY

Calculation values are Perl numbers passed as C C<double> values.
Counts C<n> and the flag C<te> must be whole numbers.
Counts use C<size_t>, except the Fourier index, which uses C<uint32_t>.
The flag uses C<int32_t>. Use the domains in each function section.
The binding does not provide an exact integer or decimal-string calculation API.
It passes scalar values through FFI conversion; it does not validate numeric
strings as a separate input type. Supply numeric values for calculations.
Do not rely on a fractional count or an invalid string being rejected by C.

A C<_f32> function rounds inputs to C<float> and calculates in single precision.
Its results return as Perl numbers. Other functions calculate in double precision.
Each result has the same bits as the corresponding Rust core result.
The Perl module does no mathematical calculation of its own.
The examples print six decimal places. This display format is not an error bound.
The checks measure the mathematical models, not agreement with measured airfoil data.

=head1 SEE ALSO

L<Math::RiceMath::AeroBasic::Error>, L<Math::RiceMath::AeroBasic::FFI>,
L<Math::RiceMath>, L<FFI::Platypus>,
L<https://github.com/ricemath/ricemath-aero-basic/blob/HEAD/docs/perl.md>,
L<https://ricemath.com/>.

=head1 SUPPORT

Report faults at L<https://github.com/ricemath/ricemath-aero-basic/issues>.
Give the function name, inputs and error message.
Read the module page at L<https://metacpan.org/pod/Math::RiceMath::AeroBasic>.

=head1 AUTHOR

Kevin J. Rice E<lt>info@ricemath.comE<gt>

=head1 COPYRIGHT AND LICENSE

Copyright (c) 2026 Kevin J. Rice.
Licensed under MIT OR Apache-2.0, at your option.
See the LICENSE file in this distribution.
L<https://justanyone.com> is the home page of Kevin J. Rice.

=cut
