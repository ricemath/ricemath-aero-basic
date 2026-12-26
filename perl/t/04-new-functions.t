package main;
use strict;
use warnings;
use Test2::V0;
use FindBin qw($Bin);
use File::Spec;
use Carp                      qw(croak);
use Math::RiceMath::AeroBasic qw(
    naca5_reflex_constants naca5_reflex_camber naca5_reflex_surface naca6_mean_line
    naca6_mean_line_g_h vlm_general lifting_line_general lifting_line_nonlinear
    naca6_thickness naca6_thickness_max naca6_leading_edge_radius naca6_surface);

# Given the reference files of tests/data (read in place), when each new function runs on the
# arguments of a row, then every value is inside the bound of the Rust test of that file.
my $native_lib = eval { Math::RiceMath::AeroBasic::library_path() };
if ( !$native_lib ) {
    croak 'no C library (RICEMATH_AERO_BASIC_REQUIRE is set)' if $ENV{RICEMATH_AERO_BASIC_REQUIRE};
    plan( skip_all => 'no C library: set RICEMATH_AERO_BASIC_LIB' );
}
my $eps  = 2.220446049250313e-16;
my $root = File::Spec->catdir( $Bin, File::Spec->updir, File::Spec->updir );
skip_without_data($root);

sub skip_without_data {
    my ($top) = @_;
    return if -d File::Spec->catdir( $top, 'tests', 'data' );
    return plan( skip_all => 'repository checkout required' );
}

sub row_hash {
    my ( $head, $line ) = @_;
    my %r;
    @r{ @{$head} } = split /\t/msx, $line, -1;
    return \%r;
}

sub rows {
    my ($name) = @_;
    my $path = File::Spec->catfile( $root, 'tests', 'data', $name );
    open my $fh, '<', $path or croak "$path: $!";
    chomp( my @all = <$fh> );
    my @lines = grep { !/\A \#/msx } @all;
    close $fh or croak "$path: $!";
    my @head = split /\t/msx, shift @lines;
    return map { row_hash( \@head, $_ ) } @lines;
}

sub close_to {
    my ( $got, $want, $bound, $what ) = @_;
    return ok( abs( $got - $want ) <= $bound, "$what: got $got, want $want" );
}

sub replay_naca5 {
    my ($r) = @_;
    my @a   = split /,/msx, $r->{args};
    my $got
        = $r->{function} eq 'naca5_reflex_constants' ? naca5_reflex_constants( $a[0] )
        : $r->{function} eq 'naca5_reflex_camber'    ? naca5_reflex_camber(@a)
        :                                              naca5_reflex_surface(@a);
    my @keys
        = $r->{function} eq 'naca5_reflex_constants' ? qw(m k1 k2_k1)
        : $r->{function} eq 'naca5_reflex_camber'    ? qw(yc slope)
        :                                              qw(xu yu xl yl);
    my $o = $r->{o};
    close_to(
        $got->{ $keys[ $r->{index} ] },
        $o,
        $r->{k} * $eps * ( abs($o) > 0.01 ? abs($o) : 0.01 ),
        "$r->{function} $r->{args}"
    );
    return;
}
replay_naca5($_) for rows('naca5_reflexed.tsv');

sub replay_naca6 {
    my ($r)  = @_;
    my @a    = split /,/msx, $r->{args};
    my $g    = $r->{function} eq 'naca6_mean_line_g_h';
    my $got  = $g ? naca6_mean_line_g_h( $a[0] ) : naca6_mean_line(@a);
    my @keys = $g ? qw(g h)                      : qw(yc slope);
    my $o    = $r->{o};
    close_to(
        $got->{ $keys[ $r->{index} ] },
        $o,
        $r->{k} * $eps * ( abs($o) > 0.01 ? abs($o) : 0.01 ),
        "$r->{function} $r->{args}"
    );
    return;
}
replay_naca6($_) for rows('naca6.tsv');

sub replay_lifting_line {
    my ($r) = @_;
    my ( $ar, $taper, $slope, $beta, @alpha ) = split /,/msx, $r->{args};
    my $got
        = $r->{function} eq 'lifting_line_general'
        ? lifting_line_general( $ar, $taper, [@alpha], $slope,
        [ (0) x ( @alpha * ( @alpha + 1 ) ) ] )
        : lifting_line_nonlinear( $ar, $taper, [@alpha],
        sub { my ( $j, $x ) = @_; return $slope * $x / ( 1 + $beta * $x * $x ); },
        undef, 0.025, $eps * 0.5, 20000, [ (0) x ( @alpha * ( @alpha + 1 ) ) ] );
    my $o = $r->{o};
    close_to(
        $got->{ (qw(cl cdi roll))[ $r->{index} ] },
        $o,
        $r->{k} * $eps * ( abs($o) > 0.01 ? abs($o) : 0.01 ),
        "$r->{function} $r->{args}"
    );
    return;
}
replay_lifting_line($_) for rows('lifting_line_general.tsv');

sub replay_vlm {
    my ($r)    = @_;
    my @f      = split /,/msx, $r->{args};
    my @slopes = $f[10] eq q{-} ? () : split /;/msx, $f[10];
    my $n      = $f[5] * $f[6];
    my $got    = vlm_general(
        @f[ 0 .. 3 ],
        $f[5], $f[6], $f[7] eq 'cosine' ? 1 : 0,
        $f[4], [@slopes],
        [ $f[8], $f[9] ],
        [ (0) x ( $n * ( $n + 1 ) ) ]
    );
    my $v = $r->{value};
    my $d = abs($v) > 1e-3 ? abs($v) : 1e-3;
    ok( abs( $got->{ (qw(cl cdi cm))[ $r->{index} ] } - $v ) / $d < 1e-10,
        "vlm_general $r->{case}" );
    return;
}
replay_vlm($_) for rows('vlm_general.tsv');

# The thickness forms replay tests/data/naca6_thickness.tsv (percent inputs, bound k * 1e-5).
sub replay_thickness {
    my ($r) = @_;
    my ( $family, $t, $x ) = split /,/msx, $r->{args};
    my $got = naca6_thickness( $family, $t / 100, $x / 100 );
    close_to( $got->{y}, $r->{o}, $r->{k} * 1e-5, "naca6_thickness $r->{args}" );
    return;
}
replay_thickness($_) for rows('naca6_thickness.tsv');
ok( naca6_thickness_max(64) > 0.3,                      'naca6_thickness_max is above 0.3' );
ok( naca6_leading_edge_radius( 63, 0.09 ) > 0,          'the radius is positive' );
ok( naca6_surface( 64, 0.12, 1.0, 0.4, 0.5 )->{yu} > 0, 'the upper surface is above 0' );
ok( dies { naca6_thickness( 62, 0.12, 0.5 ) },          'family 62 is refused' );

# A bad input gives the error of the language.
ok( dies { naca5_reflex_constants(210) }, 'reflex designation 210 is refused' );
ok( dies { naca6_mean_line_g_h(1.5) },    'loading 1.5 is refused' );
ok( dies { lifting_line_general( -1, 0.5, [ 0.1, 0.1 ], 6, [ (0) x 6 ] ) },
    'aspect ratio -1 is refused' );
ok( dies {
        lifting_line_nonlinear( 8, 0.4, [0.1], sub { croak 'boom' },
            undef, 0.5, 1e-10, 100, [ 0, 0 ] )
    },
    'an exception in the section function gives an error, not a crash'
);
done_testing;
1;
