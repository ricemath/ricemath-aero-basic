package Replay;
use strict;
use warnings;
use Carp                      qw(croak);
use Math::RiceMath::AeroBasic ();

our $VERSION = 'v0.1.2';
use Exporter 'import';
our @EXPORT_OK = qw(read_results bits_of replay_line @NAMES);

# Function number to public sub name; the order of the Rust FUNCTION_NAMES.
our @NAMES = qw(solve_dense naca4_thickness naca4_camber naca4_surface naca4_thickness_max
    joukowski_point joukowski_lift joukowski_cp lifting_line elliptic_wing
    naca5_constants naca5_camber naca5_surface naca4_nodes hess_smith
    thin_naca4 thin_naca4_fourier vlm
    thwaites_theta thwaites_lambda thwaites_l_cb thwaites_h_cb kp_delta_star_ratio kp_theta_ratio kp_wall_shear_parameter head_h1_cb head_entrainment_f_cb ludwieg_tillmann_cf);

# Result field names of the hash results, in the order of the Rust results.
my %FIELDS = (
    2  => [qw(yc slope)],
    3  => [qw(xu yu xl yl)],
    4  => [qw(x thickness)],
    5  => [qw(x y)],
    6  => [qw(cl chord gamma)],
    8  => [qw(cl cdi e)],
    9  => [qw(cl cdi)],
    10 => [qw(m k1)],
    11 => [qw(yc slope)],
    12 => [qw(xu yu xl yl)],
    14 => [qw(cl_circulation cl_pressure cm_origin)],
    15 => [qw(alpha_l0 cl cm_le cm_c4)],
    17 => [qw(cl cdi)],
);

# Positions of the arguments that the C ABI takes as integers.
my %INTEGER = (
    1  => [2],
    3  => [4],
    4  => [1],
    8  => [5],
    12 => [4],
    13 => [3],
    16 => [2],
    17 => [4],
);

sub read_results {
    my ($path) = @_;
    open my $fh, '<', $path or croak "$path: $!";
    my @lines = <$fh>;
    close $fh or croak "close: $!";
    chomp @lines;
    return @lines;
}

sub from_hex {
    my ($hex) = @_;
    return $hex eq q{-} ? () : map { unpack 'd>', pack 'H*', $_ } split /,/msx, $hex;
}

# The bits of a list of doubles in the width of the row type.
sub bits_of {
    my ( $type, @values ) = @_;
    return join q{,},
        map { $type eq 'f32' ? unpack( 'L<', pack 'f<', $_ ) : unpack( 'Q<', pack 'd<', $_ ) }
        @values;
}

sub whole {
    my ($v) = @_;
    return $v == $v && abs $v < 2**52 && $v == int $v ? int $v : $v;
}

sub work_of {
    my ($n) = @_;
    return [ (0) x ( $n * ( $n + 1 ) ) ];
}

# The Perl arguments of a row from its module arguments.
sub perl_args {
    my ( $number, @arg ) = @_;
    for my $i ( @{ $INTEGER{$number} // [] } ) { $arg[$i] = whole( $arg[$i] ); }
    if ( $number == 0 ) {
        my $n = 0;
        $n++ while $n * ( $n + 1 ) < @arg;
        return ( [@arg], $n );
    }
    if ( $number == 8 )  { return ( @arg, work_of( $arg[5] ) ); }
    if ( $number == 17 ) { return ( @arg, work_of( $arg[4] ) ); }
    if ( $number == 13 ) { my $n = pop @arg; return ( @arg, [ (0) x ( 2 * ( $n + 1 ) ) ] ); }
    if ( $number == 14 ) {
        my $alpha = shift @arg;
        my $n     = @arg / 2 - 1;
        return ( [@arg], $alpha, work_of( $n + 1 ), [ (0) x $n ] );
    }
    if ( $number == 18 ) {
        my $nu = shift @arg;
        my $n  = @arg / 2;
        return ( [ @arg[ 0 .. $n - 1 ] ], [ @arg[ $n .. $#arg ] ], $nu );
    }
    return @arg;
}

# Runs one R line; gives ( status, result bits, field ).
sub replay_line {
    my ($line) = @_;
    my ( $tag, $type, $number, $case, $inputs ) = split /\t/msx, $line;
    my @args = perl_args( $number, from_hex($inputs) );
    my $name = $NAMES[$number] . ( $type eq 'f32' ? '_f32' : q{} );
    my $got  = eval { Math::RiceMath::AeroBasic->can($name)->(@args) };
    if ( !defined $got ) {
        my $e = $@;
        return ref $e && $e->can('status')
            ? ( $e->status, q{-}, $e->field || q{-} )
            : ( "die: $e", q{-}, q{-} );
    }
    my @got
        = ref $got eq 'HASH'  ? @{$got}{ @{ $FIELDS{$number} } }
        : ref $got eq 'ARRAY' ? @{$got}
        :                       ($got);
    push @got, @{ $args[3] } if $number == 14;
    return ( 0, @got ? bits_of( $type, @got ) : q{-}, q{-} );
}

1;

__END__

=head1 NAME

Replay - helpers of the fixture replay test

=cut
