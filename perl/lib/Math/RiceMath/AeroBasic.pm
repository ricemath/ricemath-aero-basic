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

Math::RiceMath::AeroBasic - Perl binding of the ricemath aero-basic C library

=head1 SYNOPSIS

    use Math::RiceMath::AeroBasic ();

=head1 DESCRIPTION

This module binds the C library of the aero-basic crate with FFI::Platypus.
All angles are radians. te is 0 (open) or 1 (closed). Arrays are flat
array references. Mutable matrix and work arrays are updated on success.
Each _f32 twin rounds inputs and computes in single precision.

Set RICEMATH_AERO_BASIC_LIB to an existing shared library to override discovery.
An invalid override throws LibraryNotFound without a fallback.
Otherwise the loader checks optional Alien::RiceMath, installed share directories,
optional FFI::CheckLib, system library paths and target/release in that order.
Linux uses .so, macOS uses .dylib and Windows uses .dll.
Get native archives from
L<https://github.com/ricemath/ricemath-aero-basic/releases>.

=head1 FUNCTIONS

=head2 solve_dense(a, n), solve_dense_f32(a, n)

Solves an augmented row-major matrix; returns a solution array reference.

=head2 naca4_thickness(t, x, te), naca4_thickness_f32(t, x, te)

Returns half thickness.

=head2 naca4_camber(m, p, x), naca4_camber_f32(m, p, x)

Returns a hash with yc and slope.

=head2 naca4_surface(m, p, t, x, te), naca4_surface_f32(m, p, t, x, te)

Returns a hash with xu, yu, xl and yl.

=head2 naca4_thickness_max(t, te), naca4_thickness_max_f32(t, te)

Returns a hash with x and thickness (half thickness).

=head2 joukowski_point(mux, muy, theta), joukowski_point_f32(mux, muy, theta)

Returns a hash with x and y.

=head2 joukowski_lift(mux, muy, alpha), joukowski_lift_f32(mux, muy, alpha)

Returns a hash with cl, chord and gamma.

=head2 joukowski_cp(mux, muy, alpha, theta), joukowski_cp_f32(mux, muy, alpha, theta)

Returns the pressure coefficient.

=head2 lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n, work)

Returns a hash with cl, cdi and e. Supply at least n * (n + 1) work entries.

=head2 lifting_line_f32(aspect_ratio, taper, alpha_root, washout, a0, n, work)

Single precision form of C<lifting_line>.

=head2 elliptic_wing(aspect_ratio, a0, alpha), elliptic_wing_f32(aspect_ratio, a0, alpha)

Returns a hash with cl and cdi.

=head2 naca5_constants(design_cl, p), naca5_constants_f32(design_cl, p)

Returns a hash with m and k1 for the standard, non-reflexed mean line.

=head2 naca5_camber(design_cl, p, x), naca5_camber_f32(design_cl, p, x)

Returns a hash with yc and slope.

=head2 naca5_surface(design_cl, p, t, x, te), naca5_surface_f32(design_cl, p, t, x, te)

Returns a hash with xu, yu, xl and yl.

=head2 naca4_nodes(m, p, t, te, out), naca4_nodes_f32(m, p, t, te, out)

Fills and returns out, a flat array reference of x, y pairs. Its length is
2 * (n + 1), where n is an even panel count from 4 to 100000. Points run
from the trailing edge along the lower surface and back along the upper.

=head2 hess_smith(nodes, alpha, work, cp), hess_smith_f32(nodes, alpha, work, cp)

Nodes is a flat array reference of x, y pairs. For n panels supply n + 1
points, at least (n + 1) * (n + 2) work entries, and exactly n cp entries.
Returns a hash with cl_circulation, cl_pressure and cm_origin, and fills cp
with panel pressure coefficients. Work is updated on success.

=head2 thin_naca4(m, p, alpha), thin_naca4_f32(m, p, alpha)

Returns a hash with alpha_l0, cl, cm_le and cm_c4.

=head2 thin_naca4_fourier(m, p, n), thin_naca4_fourier_f32(m, p, n)

Returns the scalar Fourier coefficient A_n. The index n is a uint32.

=head2 vlm(aspect_ratio, taper, sweep, alpha, n, work)

Returns a hash with cl and cdi. Supply at least n * (n + 1) work entries;
n is an even strip count from 2 to 500.

=head2 vlm_f32(aspect_ratio, taper, sweep, alpha, n, work)

Single precision form of C<vlm>.

=head1 ERRORS

Nonzero C status throws a Math::RiceMath::AeroBasic::Error subclass:
InvalidInput, NotFinite, NotConverged, Singular, NullPointer, Panic or
UnknownError. Accessors retain status, kind, kind_name, position, field,
reason and numeric details populated by the C set mask. Missing numeric
fields return undef. Errors stringify to their message. LibraryNotFound
names RICEMATH_AERO_BASIC_LIB, platform filenames and the native archive URL.
See L<Math::RiceMath::AeroBasic::Error>.

=head1 LICENSE

MIT OR Apache-2.0

=cut
