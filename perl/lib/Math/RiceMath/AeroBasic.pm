package Math::RiceMath::AeroBasic;

use strict;
use warnings;

our $VERSION = 'v0.1.2';

use Carp           qw(croak);
use File::Basename qw(basename dirname);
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
    my @paths = eval {
        require Alien::RiceMath;
        Alien::RiceMath->can('library_for')
            ? Alien::RiceMath->library_for('ricemath_aero_basic_capi')
            : Alien::RiceMath->dynamic_libs();
    };
    for my $path (@paths) {
        next         if !defined $path || ref $path;
        return $path if -f $path && grep { $_ eq basename($path) } @{$names};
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
    [ 'lifting_line_general', 'aspect_ratio taper alpha a0 work', [qw(cl cdi moment)] ],
    [   'lifting_line_nonlinear',
        'aspect_ratio taper alpha section damping tolerance max_steps work',
        [qw(cl cdi moment)]
    ],
    [   'vlm_general',
        'aspect_ratio taper sweep alpha strips rows spacing dihedral camber_slope xref zref work',
        [qw(cl cdi moment)]
    ],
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
    [ 'vlm',                     'aspect_ratio taper sweep alpha n work', [qw(cl cdi)] ],
    [ 'thwaites_theta',          'xs us nu',                              [] ],
    [ 'thwaites_lambda',         'theta nu dudx',                         [] ],
    [ 'thwaites_l_cb',           'lambda',                                [] ],
    [ 'thwaites_h_cb',           'lambda',                                [] ],
    [ 'kp_delta_star_ratio',     'lambda',                                [] ],
    [ 'kp_theta_ratio',          'lambda',                                [] ],
    [ 'kp_wall_shear_parameter', 'lambda',                                [] ],
    [ 'head_h1_cb',              'h',                                     [] ],
    [ 'head_entrainment_f_cb',   'h1',                                    [] ],
    [ 'ludwieg_tillmann_cf',     'h re_theta',                            [] ],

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

Version v0.1.2.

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

Calculate airfoil shapes, lift, moment, pressure and induced drag.
Methods include NACA 4-digit and standard 5-digit sections, thin-airfoil theory,
Joukowski flow, Hess-Smith panels, lifting-line theory and a vortex lattice.
The library also solves dense linear systems and estimates boundary layers with
Thwaites, Karman-Pohlhausen and Head integral methods and Ludwieg-Tillmann skin friction.
Flow is incompressible. The models do not calculate stall or a coupled viscous drag polar.
The module calls the verified Rust core through the C<ricemath-aero-basic-capi>
C shared library via L<FFI::Platypus>.

Angles use radians. Airfoil lengths use chord units. Wing geometry uses span units.
Free-stream speed is 1. Joukowski lengths use the map scale, not a unit chord.
Lift, drag, pressure and moment coefficients have no unit.
C<te> is 0 for an open trailing edge or 1 for a closed trailing edge.
Arrays are flat array references. Coordinates are C<x, y> pairs.
Mutable arrays are copied back only after success.

=head1 INSTALLATION

Use Perl 5.20 or later and C<FFI::Platypus> 2.00 or later.
Install the module with C<cpanm>; it installs the C library through the
C<Alien::RiceMath> runtime prerequisite:

    cpanm Math::RiceMath::AeroBasic

You can also install a prebuilt shared library from
L<https://github.com/ricemath/ricemath-aero-basic/releases> and set
C<RICEMATH_AERO_BASIC_LIB> to its full path. An explicit path overrides
discovery and works without C<Alien::RiceMath>. Without it, discovery checks
C<Alien::RiceMath>, installed share directories, optional C<FFI::CheckLib>,
system library paths and C<target/release>, in that order.
Linux uses C<.so>, macOS C<.dylib> and Windows C<.dll>.
Prebuilt libraries need no C compiler or XS code. Tests need C<Test2::V0>.

=head1 EXPORTS

Nothing is exported by default. C<@Math::RiceMath::AeroBasic::EXPORT_OK>
lists all 62 calculation functions. Import the names used in each example:

    use Math::RiceMath::AeroBasic qw(naca4_thickness naca4_thickness_f32);

Fully qualified calls such as C<Math::RiceMath::AeroBasic::naca4_thickness(...)> also work.

=head1 FUNCTIONS

Names without a suffix calculate in double precision.
Each C<_f32> function has the same arguments, domains, result fields and errors
as its double precision form. It rounds inputs and calculates in single precision.
All scalar geometry inputs, angles and input coordinates must be finite.
Use whole numbers for counts and C<te>. See L</ERRORS> for common call errors.
All functions can throw C<InvalidInput> for invalid domains or sizes.
Except C<naca4_thickness>, they can throw C<NotFinite> for a nonfinite calculation.
All functions share the loader and argument errors in L</ERRORS>.

=head2 naca4_thickness(t, x, te)

Calculates NACA 4-digit half thickness. B<Inputs:> C<t> is full thickness divided by chord in (0, 1]. C<x> is a chord
position in [0, 1]. C<te> is 0 (open) or 1 (closed). B<Result:> A number: half thickness in chord units.

    my $r = naca4_thickness( 0.12, 0.3, 1 );

=head2 naca4_thickness_f32(t, x, te)

Single precision form of L</naca4_thickness(t, x, te)>. Example: C<my $r = naca4_thickness_f32( 0.12, 0.3, 1 );>.

=head2 naca4_camber(m, p, x)

Calculates NACA 4-digit mean-line height and slope. B<Inputs:> C<m> is maximum camber in [0, 0.5]. C<p> is its position
in [0, 1). C<p> must be positive if C<m> is positive. C<x> is a chord position in [0, 1]. B<Result:> A hash reference
with C<yc> (mean-line height in chord units) and C<slope> (dimensionless slope, not an angle).

    my $r = naca4_camber( 0.02, 0.4, 0.3 );

=head2 naca4_camber_f32(m, p, x)

Single precision form of L</naca4_camber(m, p, x)>. Example: C<my $r = naca4_camber_f32( 0.02, 0.4, 0.3 );>.

=head2 naca4_surface(m, p, t, x, te)

Calculates upper and lower NACA 4-digit surface points. B<Inputs:> C<m> and C<p> follow L</naca4_camber(m, p, x)>. C<t>
is full thickness divided by chord in (0, 1]. C<x> is a chord position in [0, 1]. C<te> is 0 (open) or 1 (closed).
B<Result:> A hash reference with C<xu>, C<yu>, C<xl> and C<yl>: top x, top y, bottom x and bottom y in chord units.

    my $r = naca4_surface( 0.02, 0.4, 0.12, 0.3, 1 );

=head2 naca4_surface_f32(m, p, t, x, te)

Single precision form of L</naca4_surface(m, p, t, x, te)>. Example: C<my $r = naca4_surface_f32( 0.02, 0.4, 0.12, 0.3,
1 );>.

=head2 naca4_thickness_max(t, te)

Finds the maximum NACA 4-digit half thickness and its position. B<Inputs:> C<t> is full thickness divided by chord in
(0, 1]. C<te> is 0 (open) or 1 (closed). B<Result:> A hash reference with C<x> (chord position) and C<thickness>
(maximum half thickness in chord units). B<Errors:> C<NotConverged> if an internal search fails.

    my $r = naca4_thickness_max( 0.12, 1 );

=head2 naca4_thickness_max_f32(t, te)

Single precision form of L</naca4_thickness_max(t, te)>. Example: C<my $r = naca4_thickness_max_f32( 0.12, 1 );>.

=head2 naca5_constants(design_cl, p)

Computes the standard NACA 5-digit mean-line constants. B<Inputs:> C<design_cl> is the design lift coefficient in (0,
2]. C<p> is its camber position in [0.05, 0.4]. Only standard, non-reflexed mean lines are suppo
KIT NOTE, NOT FILE CONTENT: this output was shortened by the kit; the file on disk is whole; show a part with sed -n A,Bp FILE (kit removed 24616 bytes)
