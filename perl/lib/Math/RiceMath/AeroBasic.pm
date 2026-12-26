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
    [ 'standard_atmosphere',     'h',           [qw(temperature pressure density speed_of_sound)] ],
    [ 'geopotential_altitude',   'z r0',        [] ],
    [ 'geometric_altitude',      'h r0',        [] ],
    [ 'pressure_altitude',       'p',           [] ],
    [ 'density_altitude',        'rho',         [] ],
    [ 'prandtl_glauert',         'value mach',  [] ],
    [ 'naca5_reflex_constants',  'designation', [qw(m k1 k2_k1)] ],
    [ 'naca5_reflex_camber',       'designation design_cl x',      [qw(yc slope)] ],
    [ 'naca5_reflex_surface',      'designation design_cl t x te', [qw(xu yu xl yl)] ],
    [ 'naca6_mean_line',           'loading design_cl x',          [qw(yc slope)] ],
    [ 'naca6_mean_line_g_h',       'loading',                      [qw(g h)] ],
    [ 'naca6_thickness',           'family t x',                   [qw(y slope)] ],
    [ 'naca6_thickness_max',       'family',                       [] ],
    [ 'naca6_leading_edge_radius', 'family t',                     [] ],
    [ 'naca6_surface',             'family t loading design_cl x', [qw(xu yu xl yl)] ],
    [   'vlm_general',
        'aspect_ratio taper sweep alpha strips rows spacing dihedral camber_slope moment_ref work',
        [qw(cl cdi cm)]
    ],
    [ 'lifting_line_general', 'aspect_ratio taper alphas a0 work', [qw(cl cdi roll)] ],
    [   'lifting_line_nonlinear',
        'aspect_ratio taper alphas section context damping tolerance max_steps work',
        [qw(cl cdi roll)]
    ],
    [ 'impact_pressure',                 'mach static_pressure',                    [] ],
    [ 'impact_pressure_gamma',           'mach static_pressure gamma',              [] ],
    [ 'mach_from_impact_pressure',       'qc static_pressure',                      [] ],
    [ 'mach_from_impact_pressure_gamma', 'qc static_pressure gamma',                [] ],
    [ 'cas_from_mach',                   'mach static_pressure',                    [] ],
    [ 'mach_from_cas',                   'cas static_pressure',                     [] ],
    [ 'tas_from_mach',                   'mach temperature',                        [] ],
    [ 'mach_from_tas',                   'tas temperature',                         [] ],
    [ 'cas_from_tas',                    'tas static_pressure temperature',         [] ],
    [ 'tas_from_cas',                    'cas static_pressure temperature',         [] ],
    [ 'eas_from_mach',                   'mach static_pressure',                    [] ],
    [ 'eas_from_tas',                    'tas density',                             [] ],
    [ 'tas_from_eas',                    'eas density',                             [] ],
    [ 'eas_from_cas',                    'cas static_pressure',                     [] ],
    [ 'dynamic_pressure',                'mach static_pressure',                    [] ],
    [ 'dynamic_pressure_gamma',          'mach static_pressure gamma',              [] ],
    [ 'dynamic_pressure_from_tas',       'tas density',                             [] ],
    [ 'compressibility_ratio',           'mach',                                    [] ],
    [ 'total_temperature',               'static_temperature mach recovery_factor', [] ],
    [ 'static_temperature',              'total_temperature mach recovery_factor',  [] ],
    [ 'knots_to_ms',                     'knots',                                   [] ],
    [ 'feet_to_m',                       'feet',                                    [] ],
    [ 'impact_pressure_at_altitude',     'mach altitude',                           [] ],
    [ 'cas_from_mach_at_altitude',       'mach altitude',                           [] ],
    [ 'mach_from_cas_at_altitude',       'cas altitude',                            [] ],
    [ 'tas_from_mach_at_altitude',       'mach altitude',                           [] ],
    [ 'tas_from_cas_at_altitude',        'cas altitude',                            [] ],
    [ 'cas_from_tas_at_altitude',        'tas altitude',                            [] ],
    [ 'eas_from_cas_at_altitude',        'cas altitude',                            [] ],
    [ 'dynamic_pressure_at_altitude',    'mach altitude',                           [] ],
    [ 'sutherland_viscosity',            't mu_ref t_ref s',                        [] ],
    [ 'kinematic_viscosity',             'mu density',                              [] ],
    [ 'reynolds_number',                 'density speed length mu',                 [] ],
    [ 'reynolds_per_length',             'mach static_pressure temperature mu',     [] ],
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
lists all 152 calculation functions. Import the names used in each example:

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
2]. C<p> is its camber position in [0.05, 0.4]. Only standard, non-reflexed mean lines are supported. B<Result:> A hash
reference with C<m> and C<k1>, the constants of the standard mean line. B<Errors:> C<NotConverged> if an internal search
fails.

    my $r = naca5_constants( 0.3, 0.15 );

=head2 naca5_constants_f32(design_cl, p)

Single precision form of L</naca5_constants(design_cl, p)>. Example: C<my $r = naca5_constants_f32( 0.3, 0.15 );>.

=head2 naca5_camber(design_cl, p, x)

Calculates standard NACA 5-digit mean-line height and slope. B<Inputs:> C<design_cl> and C<p> follow
L</naca5_constants(design_cl, p)>. C<x> is a chord position in [0, 1]. B<Result:> A hash reference with C<yc> (mean-line
height in chord units) and C<slope> (dimensionless slope). B<Errors:> C<NotConverged> if an internal search fails.

    my $r = naca5_camber( 0.3, 0.15, 0.3 );

=head2 naca5_camber_f32(design_cl, p, x)

Single precision form of L</naca5_camber(design_cl, p, x)>. Example: C<my $r = naca5_camber_f32( 0.3, 0.15, 0.3 );>.

=head2 naca5_surface(design_cl, p, t, x, te)

Calculates upper and lower standard NACA 5-digit surface points. B<Inputs:> C<design_cl> and C<p> follow
L</naca5_constants(design_cl, p)>. C<t> is full thickness divided by chord in (0, 1]. C<x> is a chord position in [0,
1]. C<te> is 0 (open) or 1 (closed). B<Result:> A hash reference with C<xu>, C<yu>, C<xl> and C<yl>: top and bottom
coordinates in chord units. B<Errors:> C<NotConverged> if an internal search fails.

    my $r = naca5_surface( 0.3, 0.15, 0.12, 0.3, 1 );

=head2 naca5_surface_f32(design_cl, p, t, x, te)

Single precision form of L</naca5_surface(design_cl, p, t, x, te)>. Example: C<my $r = naca5_surface_f32( 0.3, 0.15,
0.12, 0.3, 1 );>.

=head2 thin_naca4(m, p, alpha)

Estimates thin NACA 4-digit airfoil lift and moment. B<Inputs:> C<m> and C<p> follow L</naca4_camber(m, p, x)>. C<alpha>
is finite, in radians. B<Result:> A hash reference with C<alpha_l0> (zero-lift angle in radians), C<cl> (lift
coefficient), C<cm_le> and C<cm_c4> (moment coefficients about the leading edge and quarter chord).

    my $r = thin_naca4( 0.02, 0.4, 0.05 );

=head2 thin_naca4_f32(m, p, alpha)

Single precision form of L</thin_naca4(m, p, alpha)>. Example: C<my $r = thin_naca4_f32( 0.02, 0.4, 0.05 );>.

=head2 thin_naca4_fourier(m, p, n)

Calculates one Fourier coefficient of the NACA 4-digit mean-line slope. B<Inputs:> C<m> and C<p> follow
L</naca4_camber(m, p, x)>. C<n> is a whole Fourier index in [1, 100000]. B<Result:> A number: the dimensionless
coefficient A_n. It is zero for a flat plate.

    my $r = thin_naca4_fourier( 0.02, 0.4, 1 );

=head2 thin_naca4_fourier_f32(m, p, n)

Single precision form of L</thin_naca4_fourier(m, p, n)>. Example: C<my $r = thin_naca4_fourier_f32( 0.02, 0.4, 1 );>.

=head2 joukowski_point(mux, muy, theta)

Maps a circle point to the Joukowski airfoil surface. B<Inputs:> C<mux> and C<muy> are the circle offsets in [0, 0.5].
C<theta> is a finite circle angle in radians. B<Result:> A hash reference with C<x> and C<y> in mapping units.

    my $r = joukowski_point( 0.1, 0.0, 1.0 );

=head2 joukowski_point_f32(mux, muy, theta)

Single precision form of L</joukowski_point(mux, muy, theta)>. Example: C<my $r = joukowski_point_f32( 0.1, 0.0, 1.0
);>.

=head2 joukowski_lift(mux, muy, alpha)

Calculates exact potential-flow lift of a Joukowski airfoil. B<Inputs:> C<mux> and C<muy> are the circle offsets in [0,
0.5]. C<alpha> is a finite angle of attack in radians. B<Result:> A hash reference with C<cl> (lift coefficient),
C<chord> (chord length) and C<gamma> (circulation). Lengths use mapping units and speed is 1. B<Errors:> C<NotConverged>
if an internal search fails.

    my $r = joukowski_lift( 0.1, 0.0, 0.05 );

=head2 joukowski_lift_f32(mux, muy, alpha)

Single precision form of L</joukowski_lift(mux, muy, alpha)>. Example: C<my $r = joukowski_lift_f32( 0.1, 0.0, 0.05 );>.

=head2 joukowski_cp(mux, muy, alpha, theta)

Calculates exact potential-flow surface pressure on a Joukowski airfoil. B<Inputs:> C<mux> and C<muy> are the circle
offsets in [0, 0.5]. C<alpha> and C<theta> are finite angles in radians. Do not use the trailing-edge angle, where the
formula is singular. B<Result:> A number: the dimensionless pressure coefficient at the circle angle.

    my $r = joukowski_cp( 0.1, 0.0, 0.05, 1.0 );

=head2 joukowski_cp_f32(mux, muy, alpha, theta)

Single precision form of L</joukowski_cp(mux, muy, alpha, theta)>. Example: C<my $r = joukowski_cp_f32( 0.1, 0.0, 0.05,
1.0 );>.

=head2 naca4_nodes(m, p, t, te, out)

Makes cosine-spaced NACA 4-digit nodes for a panel method. B<Inputs:> C<m> and C<p> follow L</naca4_camber(m, p, x)>.
C<t> is full thickness divided by chord in (0, 1]. C<te> is 0 (open) or 1 (closed). C<out> holds 2 * (n + 1) numbers for
an even panel count n in [4, 100000]. Nodes run from the trailing edge along the lower surface, then back along the
upper surface. B<Result:> The same array reference as C<out>, filled with flat x, y pairs in chord units.

    my $out = naca4_nodes( 0.02, 0.4, 0.12, 1, [ (0) x 18 ] );

=head2 naca4_nodes_f32(m, p, t, te, out)

Single precision form of L</naca4_nodes(m, p, t, te, out)>. Example: C<my $out = naca4_nodes_f32( 0.02, 0.4, 0.12, 1, [
(0) x 18 ] );>.

=head2 hess_smith(nodes, alpha, work, cp)

Calculates airfoil lift, moment and surface pressure from panel nodes. B<Inputs:> C<nodes> holds n + 1 finite x, y pairs
for n panels, with at least 4 points. Order them from the trailing edge along the bottom, around the front and back
along the top. Adjacent points must differ. C<alpha> is finite, in radians. C<work> needs at least (n + 1) * (n + 2)
entries. C<cp> needs exactly n entries. B<Result:> A hash reference with C<cl_circulation>, C<cl_pressure> and
C<cm_origin>: circulation lift, pressure lift and moment about the origin. It fills C<cp> with panel pressure
coefficients and updates C<work> on success. B<Errors:> C<Singular> if the equations have no single answer.

    my $nodes = naca4_nodes( 0.02, 0.4, 0.12, 1, [ (0) x 18 ] );
    my $cp    = [ (0) x 8 ];
    my $r     = hess_smith( $nodes, 0.05, [ (0) x 90 ], $cp );

=head2 hess_smith_f32(nodes, alpha, work, cp)

Single precision form of L</hess_smith(nodes, alpha, work, cp)>. Example:

    my $nodes = naca4_nodes_f32( 0.02, 0.4, 0.12, 1, [ (0) x 18 ] );
    my $r = hess_smith_f32( $nodes, 0.05, [ (0) x 90 ], [ (0) x 8 ] );

=head2 lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n, work)

Calculates lift and induced drag of an unswept wing with taper and twist. B<Inputs:> C<aspect_ratio> is span squared
divided by area, greater than 0. C<a0> is section lift slope per radian, greater than 0. C<taper> is tip chord divided
by root chord in [0, 10]. C<alpha_root> and C<washout> are finite radians. Positive washout lowers the tip angle. C<n>
is a whole count in [1, 500]. C<work> needs at least n * (n + 1) entries. B<Result:> A hash reference with C<cl> (lift
coefficient), C<cdi> (induced drag coefficient) and C<e> (span efficiency). It updates C<work> on success. B<Errors:>
C<Singular> if the equations have no single answer.

    my $r = lifting_line( 6.0, 0.5, 0.05, 0.02, 6.283185307179586, 8, [ (0) x 72 ] );

=head2 lifting_line_f32(aspect_ratio, taper, alpha_root, washout, a0, n, work)

Single precision form of L</lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n, work)>. Example: C<my $r =
lifting_line_f32( 6.0, 0.5, 0.05, 0.02, 6.283185307179586, 8, [ (0) x 72 ] );>.

=head2 elliptic_wing(aspect_ratio, a0, alpha)

Calculates lift and induced drag for an elliptic wing. B<Inputs:> C<aspect_ratio> is span squared divided by area,
greater than 0. C<a0> is section lift slope per radian, greater than 0. C<alpha> is finite, in radians. B<Result:> A
hash reference with C<cl> (lift coefficient) and C<cdi> (induced drag coefficient). Span efficiency is exactly 1.

    my $r = elliptic_wing( 6.0, 6.283185307179586, 0.05 );

=head2 elliptic_wing_f32(aspect_ratio, a0, alpha)

Single precision form of L</elliptic_wing(aspect_ratio, a0, alpha)>. Example: C<my $r = elliptic_wing_f32( 6.0,
6.283185307179586, 0.05 );>.

=head2 vlm(aspect_ratio, taper, sweep, alpha, n, work)

Calculates lift and induced drag of a flat wing with taper and sweep. B<Inputs:> C<aspect_ratio> is span squared divided
by area, greater than 0. The span is 2. C<taper> is tip chord divided by root chord in [0, 10]. C<sweep> is in [-1.4,
1.4] radians. C<alpha> is finite, in radians. C<n> is an even strip count in [2, 500]. C<work> needs at least n * (n +
1) entries. B<Result:> A hash reference with C<cl> and C<cdi>, the lift and induced drag coefficients. It updates
C<work> on success. B<Errors:> C<Singular> if the equations have no single answer. See L</ERRORS> for loader and
argument errors.

    my $r = vlm( 6.0, 0.5, 0.3, 0.05, 8, [ (0) x 72 ] );

=head2 vlm_f32(aspect_ratio, taper, sweep, alpha, n, work)

Single precision form of L</vlm(aspect_ratio, taper, sweep, alpha, n, work)>. Example: C<my $r = vlm_f32( 6.0, 0.5, 0.3,
0.05, 8, [ (0) x 72 ] );>.

=head2 solve_dense(a, n)

Solves a set of linear equations. B<Inputs:> C<a> is an augmented row-major matrix of n * (n + 1) finite numbers. Each
row has n coefficients followed by its right-hand side. C<n> is a whole count in [1, 100000]. B<Result:> An array
reference with n solution numbers. It overwrites C<a> on success. The last entry of each row then holds its solution
value. Keep a copy if you need the original matrix. B<Errors:> C<Singular> if the equations have no single answer. See
L</ERRORS> for loader and argument errors.

    my $x = solve_dense( [ 2, 1, 5, 1, 3, 10 ], 2 );

=head2 solve_dense_f32(a, n)

Single precision form of L</solve_dense(a, n)>. Example: C<my $x = solve_dense_f32( [ 2, 1, 5, 1, 3, 10 ], 2 );>.

=head2 thwaites_theta(x, u, nu)

Gives the momentum thickness at the last flow station. Inputs follow the ranges in the boundary-layer model.
The result is momentum thickness in length units.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

=head2 thwaites_theta_f32(x, u, nu)

Gives the momentum thickness at the last flow station. Inputs follow the ranges in the boundary-layer model.
The result is momentum thickness in length units.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

Single precision form, with the same arguments and ranges.

=head2 thwaites_lambda(theta, nu, dudx)

Gives the pressure-gradient parameter from momentum thickness. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

=head2 thwaites_lambda_f32(theta, nu, dudx)

Gives the pressure-gradient parameter from momentum thickness. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

Single precision form, with the same arguments and ranges.

=head2 thwaites_l_cb(lambda)

Gives the laminar shear correlation. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

=head2 thwaites_l_cb_f32(lambda)

Gives the laminar shear correlation. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

Single precision form, with the same arguments and ranges.

=head2 thwaites_h_cb(lambda)

Gives the laminar shape factor. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

=head2 thwaites_h_cb_f32(lambda)

Gives the laminar shape factor. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

Single precision form, with the same arguments and ranges.

=head2 kp_delta_star_ratio(lambda)

Gives the displacement thickness divided by layer thickness. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

=head2 kp_delta_star_ratio_f32(lambda)

Gives the displacement thickness divided by layer thickness. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

Single precision form, with the same arguments and ranges.

=head2 kp_theta_ratio(lambda)

Gives the momentum thickness divided by layer thickness. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

=head2 kp_theta_ratio_f32(lambda)

Gives the momentum thickness divided by layer thickness. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

Single precision form, with the same arguments and ranges.

=head2 kp_wall_shear_parameter(lambda)

Gives the wall shear parameter of the quartic profile. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

=head2 kp_wall_shear_parameter_f32(lambda)

Gives the wall shear parameter of the quartic profile. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

Single precision form, with the same arguments and ranges.

=head2 head_h1_cb(h)

Gives the turbulent entrainment shape parameter. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

=head2 head_h1_cb_f32(h)

Gives the turbulent entrainment shape parameter. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

Single precision form, with the same arguments and ranges.

=head2 head_entrainment_f_cb(h1)

Gives the turbulent entrainment function. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

=head2 head_entrainment_f_cb_f32(h1)

Gives the turbulent entrainment function. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

Single precision form, with the same arguments and ranges.

=head2 ludwieg_tillmann_cf(h, re_theta)

Gives the turbulent skin-friction coefficient. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

=head2 ludwieg_tillmann_cf_f32(h, re_theta)

Gives the turbulent skin-friction coefficient. Inputs follow the ranges in the boundary-layer model.
The result is dimensionless.
Invalid inputs throw C<InvalidInput>; overflow throws C<NotFinite>.

Single precision form, with the same arguments and ranges.

=head2 standard_atmosphere(h)

Gives temperature, pressure, density and speed of sound of the 1976 standard atmosphere at one altitude. B<Inputs:> C<h> (m). B<Result:> A hash reference with temperature (K), pressure (Pa), density (kg/m^3) and speed_of_sound (m/s). B<Errors:> Invalid input when h is not finite or is out of range.

=head2 standard_atmosphere_f32(h)

Single precision form of L</standard_atmosphere(h)>.

=head2 geopotential_altitude(z, r0)

Turns a geometric altitude into a geopotential altitude. B<Inputs:> C<z> (m), C<r0> (m). B<Result:> A scalar in m. B<Errors:> Invalid input when an argument is not finite or is out of range.

=head2 geopotential_altitude_f32(z, r0)

Single precision form of L</geopotential_altitude(z, r0)>.

=head2 geometric_altitude(h, r0)

Turns a geopotential altitude into a geometric altitude. It is the inverse of `geopotential_altitude`. B<Inputs:> C<h> (m), C<r0> (m). B<Result:> A scalar in m. B<Errors:> Invalid input when an argument is not finite or is out of range.

=head2 geometric_altitude_f32(h, r0)

Single precision form of L</geometric_altitude(h, r0)>.

=head2 pressure_altitude(p)

Gives the altitude at which the standard atmosphere has a given pressure. B<Inputs:> C<p> (Pa). B<Result:> A scalar: the geopotential altitude in m. B<Errors:> Invalid input when p is not finite or is out of range.

=head2 pressure_altitude_f32(p)

Single precision form of L</pressure_altitude(p)>.

=head2 density_altitude(rho)

Gives the altitude at which the standard atmosphere has a given density. B<Inputs:> C<rho> (kg/m^3). B<Result:> A scalar: the geopotential altitude in m. B<Errors:> Invalid input when rho is not finite or is out of range.

=head2 density_altitude_f32(rho)

Single precision form of L</density_altitude(rho)>.

=head2 prandtl_glauert(value, mach)

Corrects a low-speed coefficient for compressibility. It holds for thin bodies below the critical Mach number, not near Mach 1. B<Inputs:> C<value> (1), C<mach> (1). B<Result:> A scalar: the corrected value, same unit as value. B<Errors:> Invalid input when value is not finite or mach is out of range.

=head2 prandtl_glauert_f32(value, mach)

Single precision form of L</prandtl_glauert(value, mach)>.

=head2 naca5_reflex_constants(designation)

Gives the constants of a reflexed NACA 5-digit mean line. B<Inputs:> C<designation> is the three-digit code 221, 231, 241
or 251. Other codes are refused. B<Result:> A hash reference with C<m>,
C<k1> and C<k2_k1>, all without unit. B<Errors:> C<InvalidInput> for an unknown designation.

    my $r = naca5_reflex_constants(221);

=head2 naca5_reflex_constants_f32(designation)

Single precision form of L</naca5_reflex_constants(designation)>. Example: C<my $r = naca5_reflex_constants_f32(221);>.

=head2 naca5_reflex_camber(designation, design_cl, x)

Gives the mean-line height and slope of a reflexed NACA 5-digit airfoil. B<Inputs:> C<designation> follows
L</naca5_reflex_constants(designation)>. C<design_cl> is the design lift coefficient, above 0 and at most 2. C<x> is a
chord position in [0, 1]. B<Result:> A hash reference with C<yc> (height in chord units) and C<slope> (no unit).

    my $r = naca5_reflex_camber( 221, 0.3, 0.3 );

=head2 naca5_reflex_camber_f32(designation, design_cl, x)

Single precision form of L</naca5_reflex_camber(designation, design_cl, x)>. Example:
C<my $r = naca5_reflex_camber_f32( 221, 0.3, 0.3 );>.

=head2 naca5_reflex_surface(designation, design_cl, t, x, te)

Gives upper and lower surface points of a reflexed NACA 5-digit airfoil. B<Inputs:> C<designation> and C<design_cl>
follow L</naca5_reflex_camber(designation, design_cl, x)>. C<t> is full thickness divided by chord in (0, 1]. C<x> is a
chord position in [0, 1]. C<te> is 0 (open) or 1 (closed). B<Result:> A hash reference with C<xu>, C<yu>, C<xl> and
C<yl> in chord units.

    my $r = naca5_reflex_surface( 221, 0.3, 0.12, 0.3, 1 );

=head2 naca5_reflex_surface_f32(designation, design_cl, t, x, te)

Single precision form of L</naca5_reflex_surface(designation, design_cl, t, x, te)>. Example:
C<my $r = naca5_reflex_surface_f32( 221, 0.3, 0.12, 0.3, 1 );>.

=head2 naca6_mean_line(loading, design_cl, x)

Gives the mean-line height and slope of a NACA 6-series line. B<Inputs:> C<loading> is the chordwise extent of the
design loading, from 0 up to but not 1. C<design_cl> is the design lift coefficient, above 0 and at most 2. C<x> is a
chord position above 0 and at most 1.
B<Result:> A hash reference with C<yc> (height in chord units) and C<slope> (no unit).

    my $r = naca6_mean_line( 0.5, 0.3, 0.3 );

=head2 naca6_mean_line_f32(loading, design_cl, x)

Single precision form of L</naca6_mean_line(loading, design_cl, x)>. Example:
C<my $r = naca6_mean_line_f32( 0.5, 0.3, 0.3 );>.

=head2 naca6_mean_line_g_h(loading)

Gives the two constants of a NACA 6-series mean line. B<Inputs:> C<loading> is the chordwise extent of the design
loading, from 0 up to but not 1. B<Result:> A hash reference with C<g> and C<h>, both without unit.

    my $r = naca6_mean_line_g_h(0.5);

=head2 naca6_thickness(family, t, x)

Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one chord position. B<Inputs:> C<family> is the whole number 63, 64, 65 or 66. C<t> is the thickness over chord, 0.06 to 0.21. C<x> is a chord position from 0 to 1. B<Result:> A hash reference with C<y> (half thickness in chord units) and C<slope> (no unit). Any other family gives an error.

    my $r = naca6_thickness( 64, 0.12, 0.4 );

=head2 naca6_thickness_f32(family, t, x)

Single precision form of L</naca6_thickness(family, t, x)>. Example:
C<my $r = naca6_thickness_f32( 64, 0.12, 0.4 );>.

=head2 naca6_thickness_max(family)

Gives the chord position of the largest thickness of a 6-series family at C<t> = 0.12. B<Inputs:> C<family> is 63, 64, 65 or 66. B<Result:> A number, a fraction of the chord.

    my $r = naca6_thickness_max( 64 );

=head2 naca6_thickness_max_f32(family)

Single precision form of L</naca6_thickness_max(family)>. Example:
C<my $r = naca6_thickness_max_f32( 64 );>.

=head2 naca6_leading_edge_radius(family, t)

Gives the leading edge radius of a 6-series section. B<Inputs:> C<family> is 63, 64, 65 or 66. C<t> is the thickness over chord, 0.06 to 0.21. B<Result:> A number in chord units.

    my $r = naca6_leading_edge_radius( 63, 0.09 );

=head2 naca6_leading_edge_radius_f32(family, t)

Single precision form of L</naca6_leading_edge_radius(family, t)>. Example:
C<my $r = naca6_leading_edge_radius_f32( 63, 0.09 );>.

=head2 naca6_surface(family, t, loading, design_cl, x)

Gives the surface points of a 6-series section with the mean line of C<naca6_mean_line>. B<Inputs:> C<family> is 63, 64, 65 or 66. C<t> is the thickness over chord, 0.06 to 0.21. C<loading> is the loading extent, 0 to 1. C<design_cl> is above 0 and at most 2. C<x> is above 0 and at most 1. B<Result:> A hash reference with C<xu>, C<yu>, C<xl> and C<yl> in chord units.

    my $r = naca6_surface( 64, 0.12, 1.0, 0.4, 0.5 );

=head2 naca6_surface_f32(family, t, a, design_cl, x)

Single precision form of L</naca6_surface(family, t, loading, design_cl, x)>. Example:
C<my $r = naca6_surface_f32( 64, 0.12, 1.0, 0.4, 0.5 );>.

=head2 naca6_mean_line_g_h_f32(loading)

Single precision form of L</naca6_mean_line_g_h(loading)>. Example: C<my $r = naca6_mean_line_g_h_f32(0.5);>.

=head2 vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, camber_slope, moment_ref, work)

Vortex lattice method with options. B<Inputs:> C<aspect_ratio>, C<taper>, C<sweep> and C<alpha> follow C<vlm>.
C<strips> is an even number from 2 to 100 and C<rows> from 1 to 8. C<spacing> is 0 (equal) or 1 (cosine). C<dihedral>
is in radians, from -1.2 to 1.2. C<camber_slope> is an array reference: empty, or C<strips * rows> slopes from -1 to 1.
C<moment_ref> is an array reference C<[x, z]>. C<work> is an array reference with at least C<N * (N + 1)> numbers,
C<N = strips * rows>. B<Result:> A hash reference with C<cl>, C<cdi> and C<cm>, all without unit.

    my $r = vlm_general( 8, 0.5, 0.1, 0.05, 4, 1, 0, 0, [], [ 0.25, 0 ], [ (0) x 20 ] );

=head2 vlm_general_f32(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, camber_slope, moment_ref, work)

Single precision form of L</vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, camber_slope, moment_ref, work)>.

=head2 lifting_line_general(aspect_ratio, taper, alphas, a0, work)

Lifting line for a wing with unequal angles on the two sides. B<Inputs:> C<aspect_ratio> is above 0. C<taper> is from 0
to 10. C<alphas> is an array reference of 1 to 500 angles in radians. C<a0> is the section lift slope per radian, above
0. C<work> is an array reference with at least C<n * (n + 1)> numbers. B<Result:> A hash reference with C<cl>, C<cdi>
and C<roll>, all without unit.

    my $r = lifting_line_general( 8, 0.5, [ 0.05, 0.05 ], 6.2832, [ (0) x 6 ] );

=head2 lifting_line_general_f32(aspect_ratio, taper, alphas, a0, work)

Single precision form of L</lifting_line_general(aspect_ratio, taper, alphas, a0, work)>.

=head2 lifting_line_nonlinear(aspect_ratio, taper, alphas, section, context, damping, tolerance, max_steps, work)

Lifting line with a section lift curve that is not a straight line. B<Inputs:> C<aspect_ratio>, C<taper>, C<alphas> and
C<work> follow L</lifting_line_general(aspect_ratio, taper, alphas, a0, work)>. C<section> is a code reference called as
C<section($j, $alpha_effective)>. It returns the section lift coefficient. C<context> is C<undef> or a user value.
C<damping> is in (0, 1]. C<tolerance> is above 0. C<max_steps> is a positive whole number. B<Result:> A hash
reference with C<cl>, C<cdi> and C<roll>. B<Errors:> An exception in C<section> is turned into an error. It does not
cross the C call.

    my $r = lifting_line_nonlinear( 8, 0.5, [ 0.05, 0.05 ],
        sub { my ( $j, $x ) = @_; return 6.2832 * $x / ( 1 + 2 * $x * $x ) },
        undef, 0.025, 1e-12, 1000, [ (0) x 6 ] );

=head2 lifting_line_nonlinear_f32(aspect_ratio, taper, alphas, section, context, damping, tolerance, max_steps, work)

Single precision form of L</lifting_line_nonlinear(aspect_ratio, taper, alphas, section, context, damping, tolerance, max_steps, work)>.

=head2 impact_pressure(mach, static_pressure)

Impact pressure (total minus static) at a Mach number and static pressure. B<Inputs:> C<mach> (1), C<static_pressure> (Pa). B<Result:> A number: impact pressure in Pa. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = impact_pressure(0.8, 26436);

=head2 impact_pressure_f32(mach, static_pressure)

Single precision form of L</impact_pressure(mach, static_pressure)>.

=head2 impact_pressure_gamma(mach, static_pressure, gamma)

Impact pressure with a given ratio of specific heats. B<Inputs:> C<mach> (1), C<static_pressure> (Pa), C<gamma> (1). B<Result:> A number: impact pressure in Pa. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = impact_pressure_gamma(0.8, 26436, 1.4);

=head2 impact_pressure_gamma_f32(mach, static_pressure, gamma)

Single precision form of L</impact_pressure_gamma(mach, static_pressure, gamma)>.

=head2 mach_from_impact_pressure(qc, static_pressure)

Mach number from an impact pressure and a static pressure. B<Inputs:> C<qc> (Pa), C<static_pressure> (Pa). B<Result:> A number: mach number. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = mach_from_impact_pressure(13861.452492692433, 26436);

=head2 mach_from_impact_pressure_f32(qc, static_pressure)

Single precision form of L</mach_from_impact_pressure(qc, static_pressure)>.

=head2 mach_from_impact_pressure_gamma(qc, static_pressure, gamma)

Mach number from an impact pressure, with a given ratio of specific heats. B<Inputs:> C<qc> (Pa), C<static_pressure> (Pa), C<gamma> (1). B<Result:> A number: mach number. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = mach_from_impact_pressure_gamma(13861.452492692433, 26436, 1.4);

=head2 mach_from_impact_pressure_gamma_f32(qc, static_pressure, gamma)

Single precision form of L</mach_from_impact_pressure_gamma(qc, static_pressure, gamma)>.

=head2 cas_from_mach(mach, static_pressure)

Calibrated airspeed from a Mach number and a static pressure. B<Inputs:> C<mach> (1), C<static_pressure> (Pa). B<Result:> A number: calibrated airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = cas_from_mach(0.8, 26436);

=head2 cas_from_mach_f32(mach, static_pressure)

Single precision form of L</cas_from_mach(mach, static_pressure)>.

=head2 mach_from_cas(cas, static_pressure)

Mach number from a calibrated airspeed and a static pressure. B<Inputs:> C<cas> (m/s), C<static_pressure> (Pa). B<Result:> A number: mach number. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = mach_from_cas(146.98, 26436);

=head2 mach_from_cas_f32(cas, static_pressure)

Single precision form of L</mach_from_cas(cas, static_pressure)>.

=head2 tas_from_mach(mach, temperature)

True airspeed from a Mach number and a static temperature. B<Inputs:> C<mach> (1), C<temperature> (K). B<Result:> A number: true airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = tas_from_mach(0.8, 288.15);

=head2 tas_from_mach_f32(mach, temperature)

Single precision form of L</tas_from_mach(mach, temperature)>.

=head2 mach_from_tas(tas, temperature)

Mach number from a true airspeed and a static temperature. B<Inputs:> C<tas> (m/s), C<temperature> (K). B<Result:> A number: mach number. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = mach_from_tas(272.2, 288.15);

=head2 mach_from_tas_f32(tas, temperature)

Single precision form of L</mach_from_tas(tas, temperature)>.

=head2 cas_from_tas(tas, static_pressure, temperature)

Calibrated airspeed from a true airspeed, a static pressure and a static temperature. B<Inputs:> C<tas> (m/s), C<static_pressure> (Pa), C<temperature> (K). B<Result:> A number: calibrated airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = cas_from_tas(200, 101325, 288.15);

=head2 cas_from_tas_f32(tas, static_pressure, temperature)

Single precision form of L</cas_from_tas(tas, static_pressure, temperature)>.

=head2 tas_from_cas(cas, static_pressure, temperature)

True airspeed from a calibrated airspeed, a static pressure and a static temperature. B<Inputs:> C<cas> (m/s), C<static_pressure> (Pa), C<temperature> (K). B<Result:> A number: true airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = tas_from_cas(200, 101325, 288.15);

=head2 tas_from_cas_f32(cas, static_pressure, temperature)

Single precision form of L</tas_from_cas(cas, static_pressure, temperature)>.

=head2 eas_from_mach(mach, static_pressure)

Equivalent airspeed from a Mach number and a static pressure. B<Inputs:> C<mach> (1), C<static_pressure> (Pa). B<Result:> A number: equivalent airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = eas_from_mach(0.8, 26436);

=head2 eas_from_mach_f32(mach, static_pressure)

Single precision form of L</eas_from_mach(mach, static_pressure)>.

=head2 eas_from_tas(tas, density)

Equivalent airspeed from a true airspeed and an air density. B<Inputs:> C<tas> (m/s), C<density> (kg/m^3). B<Result:> A number: equivalent airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = eas_from_tas(200, 0.9);

=head2 eas_from_tas_f32(tas, density)

Single precision form of L</eas_from_tas(tas, density)>.

=head2 tas_from_eas(eas, density)

True airspeed from an equivalent airspeed and an air density. B<Inputs:> C<eas> (m/s), C<density> (kg/m^3). B<Result:> A number: true airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = tas_from_eas(200, 0.9);

=head2 tas_from_eas_f32(eas, density)

Single precision form of L</tas_from_eas(eas, density)>.

=head2 eas_from_cas(cas, static_pressure)

Equivalent airspeed from a calibrated airspeed and a static pressure. B<Inputs:> C<cas> (m/s), C<static_pressure> (Pa). B<Result:> A number: equivalent airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = eas_from_cas(146.98, 26436);

=head2 eas_from_cas_f32(cas, static_pressure)

Single precision form of L</eas_from_cas(cas, static_pressure)>.

=head2 dynamic_pressure(mach, static_pressure)

Dynamic pressure from a Mach number and a static pressure. B<Inputs:> C<mach> (1), C<static_pressure> (Pa). B<Result:> A number: dynamic pressure in Pa. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = dynamic_pressure(0.8, 26436);

=head2 dynamic_pressure_f32(mach, static_pressure)

Single precision form of L</dynamic_pressure(mach, static_pressure)>.

=head2 dynamic_pressure_gamma(mach, static_pressure, gamma)

Dynamic pressure with a given ratio of specific heats. B<Inputs:> C<mach> (1), C<static_pressure> (Pa), C<gamma> (1). B<Result:> A number: dynamic pressure in Pa. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = dynamic_pressure_gamma(0.8, 26436, 1.4);

=head2 dynamic_pressure_gamma_f32(mach, static_pressure, gamma)

Single precision form of L</dynamic_pressure_gamma(mach, static_pressure, gamma)>.

=head2 dynamic_pressure_from_tas(tas, density)

Dynamic pressure from a true airspeed and an air density. B<Inputs:> C<tas> (m/s), C<density> (kg/m^3). B<Result:> A number: dynamic pressure in Pa. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = dynamic_pressure_from_tas(200, 0.9);

=head2 dynamic_pressure_from_tas_f32(tas, density)

Single precision form of L</dynamic_pressure_from_tas(tas, density)>.

=head2 compressibility_ratio(mach)

Ratio of impact pressure to dynamic pressure at a Mach number. B<Inputs:> C<mach> (1). B<Result:> A number: the ratio, without unit. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = compressibility_ratio(0.8);

=head2 compressibility_ratio_f32(mach)

Single precision form of L</compressibility_ratio(mach)>.

=head2 total_temperature(static_temperature, mach, recovery_factor)

Total (stagnation) temperature from a static temperature, a Mach number and a recovery factor. B<Inputs:> C<static_temperature> (K), C<mach> (1), C<recovery_factor> (1). B<Result:> A number: total temperature in K. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = total_temperature(223.15, 0.8, 1.0);

=head2 total_temperature_f32(static_temperature, mach, recovery_factor)

Single precision form of L</total_temperature(static_temperature, mach, recovery_factor)>.

=head2 static_temperature(total_temperature, mach, recovery_factor)

Static temperature from a total temperature, a Mach number and a recovery factor. B<Inputs:> C<total_temperature> (K), C<mach> (1), C<recovery_factor> (1). B<Result:> A number: static temperature in K. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = static_temperature(251.7132, 0.8, 1.0);

=head2 static_temperature_f32(total_temperature, mach, recovery_factor)

Single precision form of L</static_temperature(total_temperature, mach, recovery_factor)>.

=head2 knots_to_ms(knots)

Converts a speed from knots to m/s. B<Inputs:> C<knots> (kn). B<Result:> A number: speed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = knots_to_ms(1);

=head2 knots_to_ms_f32(knots)

Single precision form of L</knots_to_ms(knots)>.

=head2 feet_to_m(feet)

Converts a length from feet to metres. B<Inputs:> C<feet> (ft). B<Result:> A number: length in m. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = feet_to_m(1);

=head2 feet_to_m_f32(feet)

Single precision form of L</feet_to_m(feet)>.

=head2 impact_pressure_at_altitude(mach, altitude)

Impact pressure at a Mach number and a standard-atmosphere altitude. B<Inputs:> C<mach> (1), C<altitude> (m). B<Result:> A number: impact pressure in Pa. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = impact_pressure_at_altitude(0.8, 5000);

=head2 impact_pressure_at_altitude_f32(mach, altitude)

Single precision form of L</impact_pressure_at_altitude(mach, altitude)>.

=head2 cas_from_mach_at_altitude(mach, altitude)

Calibrated airspeed from a Mach number at a standard-atmosphere altitude. B<Inputs:> C<mach> (1), C<altitude> (m). B<Result:> A number: calibrated airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = cas_from_mach_at_altitude(0.8, 5000);

=head2 cas_from_mach_at_altitude_f32(mach, altitude)

Single precision form of L</cas_from_mach_at_altitude(mach, altitude)>.

=head2 mach_from_cas_at_altitude(cas, altitude)

Mach number from a calibrated airspeed at a standard-atmosphere altitude. B<Inputs:> C<cas> (m/s), C<altitude> (m). B<Result:> A number: mach number. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = mach_from_cas_at_altitude(150, 5000);

=head2 mach_from_cas_at_altitude_f32(cas, altitude)

Single precision form of L</mach_from_cas_at_altitude(cas, altitude)>.

=head2 tas_from_mach_at_altitude(mach, altitude)

True airspeed from a Mach number at a standard-atmosphere altitude. B<Inputs:> C<mach> (1), C<altitude> (m). B<Result:> A number: true airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = tas_from_mach_at_altitude(0.8, 5000);

=head2 tas_from_mach_at_altitude_f32(mach, altitude)

Single precision form of L</tas_from_mach_at_altitude(mach, altitude)>.

=head2 tas_from_cas_at_altitude(cas, altitude)

True airspeed from a calibrated airspeed at a standard-atmosphere altitude. B<Inputs:> C<cas> (m/s), C<altitude> (m). B<Result:> A number: true airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = tas_from_cas_at_altitude(150, 5000);

=head2 tas_from_cas_at_altitude_f32(cas, altitude)

Single precision form of L</tas_from_cas_at_altitude(cas, altitude)>.

=head2 cas_from_tas_at_altitude(tas, altitude)

Calibrated airspeed from a true airspeed at a standard-atmosphere altitude. B<Inputs:> C<tas> (m/s), C<altitude> (m). B<Result:> A number: calibrated airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = cas_from_tas_at_altitude(200, 5000);

=head2 cas_from_tas_at_altitude_f32(tas, altitude)

Single precision form of L</cas_from_tas_at_altitude(tas, altitude)>.

=head2 eas_from_cas_at_altitude(cas, altitude)

Equivalent airspeed from a calibrated airspeed at a standard-atmosphere altitude. B<Inputs:> C<cas> (m/s), C<altitude> (m). B<Result:> A number: equivalent airspeed in m/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = eas_from_cas_at_altitude(150, 5000);

=head2 eas_from_cas_at_altitude_f32(cas, altitude)

Single precision form of L</eas_from_cas_at_altitude(cas, altitude)>.

=head2 dynamic_pressure_at_altitude(mach, altitude)

Dynamic pressure at a Mach number and a standard-atmosphere altitude. B<Inputs:> C<mach> (1), C<altitude> (m). B<Result:> A number: dynamic pressure in Pa. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = dynamic_pressure_at_altitude(0.8, 5000);

=head2 dynamic_pressure_at_altitude_f32(mach, altitude)

Single precision form of L</dynamic_pressure_at_altitude(mach, altitude)>.

=head2 sutherland_viscosity(t, mu_ref, t_ref, s)

Dynamic viscosity of air from the Sutherland law. B<Inputs:> C<t> (K), C<mu_ref> (Pa s), C<t_ref> (K), C<s> (K). B<Result:> A number: dynamic viscosity in Pa s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = sutherland_viscosity(288.15, 1.716e-5, 273.15, 110.4);

=head2 sutherland_viscosity_f32(t, mu_ref, t_ref, s)

Single precision form of L</sutherland_viscosity(t, mu_ref, t_ref, s)>.

=head2 kinematic_viscosity(mu, density)

Kinematic viscosity from a dynamic viscosity and a density. B<Inputs:> C<mu> (Pa s), C<density> (kg/m^3). B<Result:> A number: kinematic viscosity in m^2/s. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = kinematic_viscosity(2e-5, 2);

=head2 kinematic_viscosity_f32(mu, density)

Single precision form of L</kinematic_viscosity(mu, density)>.

=head2 reynolds_number(density, speed, length, mu)

Reynolds number from a density, a speed, a length and a dynamic viscosity. B<Inputs:> C<density> (kg/m^3), C<speed> (m/s), C<length> (m), C<mu> (Pa s). B<Result:> A number: reynolds number, without unit. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = reynolds_number(1.225, 50, 1, 1.8e-5);

=head2 reynolds_number_f32(density, speed, length, mu)

Single precision form of L</reynolds_number(density, speed, length, mu)>.

=head2 reynolds_per_length(mach, static_pressure, temperature, mu)

Reynolds number per metre from a Mach number, a pressure, a temperature and a viscosity. B<Inputs:> C<mach> (1), C<static_pressure> (Pa), C<temperature> (K), C<mu> (Pa s). B<Result:> A number: reynolds number per metre, in 1/m. B<Errors:> C<InvalidInput> when an input is not finite or is out of its limit.

    my \$r = reynolds_per_length(0.8, 101325, 288.15, 1.8e-5);

=head2 reynolds_per_length_f32(mach, static_pressure, temperature, mu)

Single precision form of L</reynolds_per_length(mach, static_pressure, temperature, mu)>.


=head1 ERRORS

Failed C calls throw subclasses of L<Math::RiceMath::AeroBasic::Error>:

C<Math::RiceMath::AeroBasic::Error::InvalidInput>: An input is outside its domain or an array has the wrong size.

C<Math::RiceMath::AeroBasic::Error::NotFinite>: An input or result is not finite.

C<Math::RiceMath::AeroBasic::Error::NotConverged>: An internal search failed. C<index> gives its iteration count when set.

C<Math::RiceMath::AeroBasic::Error::Singular>: The equations have no single answer.

C<Math::RiceMath::AeroBasic::Error::NullPointer>: The C library received a required pointer that was null.

C<Math::RiceMath::AeroBasic::Error::Panic>: The Rust core caught an internal panic.

C<Math::RiceMath::AeroBasic::Error::UnknownError>: The C status code is not known.

C<Math::RiceMath::AeroBasic::Error::LibraryNotFound>: Discovery failed or the configured path does not exist. Its message names the override, platform filenames, repository path and archive URL. It has no C status or numeric details.

Accessors: C<status> is the packed C status; C<kind> is its low byte;
C<kind_name> names that kind. C<position> is the one-based C argument position,
or zero if none applies. C<field> names the argument. C<reason> explains the error.
Texts are decoded from UTF-8. C<expected>, C<found> and C<index> hold integer details.
C<expected_value> and C<found_value> hold real details.
These five detail accessors return C<undef> when omitted by the C set mask.
Stringification gives the message. Success creates no C error object.
A wrong argument count, invalid array reference or odd coordinate-array length
throws a plain message. The dense solver also checks its output count before C.
Catch errors with C<eval>. Check C<ref $@> and its class with C<< $@->isa(...) >>
before using accessors.

=head1 NUMBER TYPES AND ACCURACY

Calculation values are Perl numbers passed as C C<double> values.
Counts C<n> and flag C<te> must be whole numbers within the documented domains.
Counts use C<size_t>, except Fourier indices use C<uint32_t>. The flag uses C<int32_t>.
There is no exact integer or decimal-string calculation API.
Scalars undergo FFI conversion. Numeric strings have no separate validation.
Supply numeric values. Do not rely on fractional counts or invalid strings being rejected by C.
C<_f32> functions round inputs to C<float> and calculate in single precision.
Results return as Perl numbers. Other functions calculate in double precision.
Results have the same bits as the Rust core. This module does no math of its own.
Six printed decimal places are a display format, not an error bound.
Checks measure mathematical models, not agreement with measured airfoil data.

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
