package Math::RiceMath::AeroBasic;

use strict;
use warnings;

our $VERSION = '0.1.1';

use Exporter 'import';
use Math::RiceMath::AeroBasic::FFI;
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

=head1 ERRORS

Nonzero C status throws a Math::RiceMath::AeroBasic::Error subclass:
InvalidInput, NotFinite, NotConverged, Singular, NullPointer, Panic or
UnknownError. Accessors retain status, kind, kind_name, position, field,
reason and numeric details populated by the C set mask. Missing numeric
fields return undef. Errors stringify to their message. LibraryNotFound
names RICEMATH_AERO_BASIC_LIB and the repository fallback path.
See L<Math::RiceMath::AeroBasic::Error>.

=head1 LICENSE

MIT OR Apache-2.0

=cut
