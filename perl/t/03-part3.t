package main;
use strict;
use warnings;
use Carp qw(croak);
use Test2::V0;
use FindBin                   qw($Bin);
use Math::RiceMath::AeroBasic ();

# Needs the built C library and a results file; without either it skips with the reason.
# The gate sets RICEMATH_AERO_BASIC_REQUIRE, so a missing input fails there instead of skipping.
my $native_lib = eval { Math::RiceMath::AeroBasic::library_path() };
my $results    = $ENV{RICEMATH_AERO_BASIC_RESULTS} // 'target/perl/fixture_results.tsv';
if ( !$native_lib || !-f $results ) {
    my $why = "results file $results is missing";
    if ( !$native_lib ) {
        $why = 'no C library: set RICEMATH_AERO_BASIC_LIB (build ricemath-aero-basic-capi)';
    }
    die "$why (RICEMATH_AERO_BASIC_REQUIRE is set)\n" if $ENV{RICEMATH_AERO_BASIC_REQUIRE};
    plan( skip_all => $why );
}

my @names = qw(naca5_constants naca5_camber naca5_surface naca4_nodes hess_smith
    thin_naca4 thin_naca4_fourier vlm);
my @fields = (
    [qw(m k1)], [qw(yc slope)], [qw(xu yu xl yl)], [],
    [qw(cl_circulation cl_pressure cm_origin)],
    [qw(alpha_l0 cl cm_le cm_c4)],
    [], [qw(cl cdi)]
);

# Given a native Rust core run (fixture_results), when both Perl forms run,
# then two distinct valid inputs per function match every result bit (f32 via pack 'f').
sub arguments {
    my ( $number, $args ) = @_;
    if ( $number == 13 ) {
        my $n = pop @{$args};
        push @{$args}, [ (0) x ( 2 * ( $n + 1 ) ) ];
    }
    if ( $number == 14 ) {
        my $alpha = shift @{$args};
        my $nodes = [ @{$args} ];
        my $n     = @{$nodes} / 2;
        @{$args} = ( $nodes, $alpha, [ (0) x ( $n * ( $n + 1 ) ) ], [ (0) x ( $n - 1 ) ] );
    }
    if ( $number == 17 ) { push @{$args}, [ (0) x ( $args->[4] * ( $args->[4] + 1 ) ) ]; }
    return;
}

sub replay_results {
    my ( %seen, %inputs_seen );
    my $path = $ENV{RICEMATH_AERO_BASIC_RESULTS} // 'target/perl/fixture_results.tsv';
    open my $fh, '<', $path or croak "$path: $!";
    my @lines = <$fh>;
    close $fh or croak "close: $!";
    for my $line (@lines) {
        chomp $line;
        my ( $tag, $type, $number, $case, $inputs, $outputs, $status ) = split /\t/msx, $line;
        next if $tag ne 'R' || $number < 10 || $number > 17 || $status;
        my $name = $names[ $number - 10 ] . ( $type eq 'f32' ? '_f32' : q{} );
        next if ( $seen{$name} // 0 ) >= 2;
        next if $inputs_seen{"$name:$inputs"}++;
        $seen{$name}++;
        my @args = map { unpack 'd>', pack 'H*', $_ } split /,/msx, $inputs;
        arguments( $number, \@args );
        my $got = Math::RiceMath::AeroBasic->can($name)->(@args);
        my @got
            = ref $got eq 'HASH'  ? @{$got}{ @{ $fields[ $number - 10 ] } }
            : ref $got eq 'ARRAY' ? @{$got}
            :                       ($got);
        push @got, @{ $args[3] } if $number == 14;
        my @want   = map { unpack 'd>', pack 'H*', $_ } split /,/msx, $outputs;
        my $format = $type eq 'f32' ? 'f*' : 'd*';
        is( unpack( 'H*', pack $format, @got ),
            unpack( 'H*', pack $format, @want ),
            "$name $case bits"
        );
        is( $got, $args[4], "$name returns caller output" ) if $number == 13;

        if ( $number == 14 || $number == 17 ) {
            my $work = $args[ $number == 14 ? 2 : 5 ];
            ok( scalar( grep { $_ != 0 } @{$work} ), "$name updates work" );
        }
    }
    is( [ sort values %seen ], [ (2) x 16 ], 'two valid inputs per form' );
    return;
}
for my $name (@names) {
    ok( Math::RiceMath::AeroBasic->can($name), "$name exists" );
}
replay_results();

# Given unequal station arrays, when either precision runs, then it fails before the C call.
for my $suffix ( q{}, '_f32' ) {
    my $name = 'thwaites_theta' . $suffix;
    for my $args ( [ [ 0, 1 ], [1], 1e-5 ], [ [], [], 1e-5 ] ) {
        my $error = dies { Math::RiceMath::AeroBasic->can($name)->( @{$args} ) };
        isa_ok( $error, ['Math::RiceMath::AeroBasic::Error::InvalidInput'] );
        is( $error->field, 'x', "$name station error field" );
    }
}

# Given invalid inputs for each module, when either form runs, then C details survive.
for my $suffix ( q{}, '_f32' ) {
    for my $case (
        [ 'naca5_constants', [ 0, 0.15 ], 'design_cl', 1, 'must be finite and greater than 0' ],
        [   'naca4_nodes', [ 0, 0, 0.12, 0, [ (7) x 8 ] ],
            'out', 5, 'panel count must be even and in 4..=100000'
        ],
        [   'hess_smith', [ [ 1, 0, 0, -0.1, 0, 0.1, 1, 0 ], 0.1, [ (7) x 20 ], [7] ],
            'cp', 6, 'length must equal the panel count'
        ],
        [ 'thin_naca4', [ -0.1, 0.4, 0 ], 'm', 1, 'is outside its stated range' ],
        [   'vlm', [ 0, 1, 0, 0.1, 2, [ (7) x 6 ] ],
            'aspect_ratio', 1, 'must be finite and greater than 0'
        ]
        )
    {
        my ( $base, $args, $field, $position, $reason ) = @{$case};
        my $name   = $base . $suffix;
        my @before = map { ref $_ eq 'ARRAY' ? [ @{$_} ] : $_ } @{$args};
        my $error  = dies { Math::RiceMath::AeroBasic->can($name)->( @{$args} ) };
        isa_ok( $error, ['Math::RiceMath::AeroBasic::Error::InvalidInput'] );
        is( [   $error->status,   $error->kind,  $error->kind_name,
                $error->position, $error->field, $error->reason
            ],
            [ 1 + 256 * $position, 1, 'invalid_input', $position, $field, $reason ],
            "$name C detail"
        );
        is( [   $error->expected,       $error->found, $error->index,
                $error->expected_value, $error->found_value
            ],
            [ (undef) x 5 ],
            "$name unset details"
        );
        is( $args, \@before, "$name leaves buffers unchanged on failure" );
    }
}

# Given malformed buffers, when adapted, then no partial pair reaches the C ABI.
for my $suffix ( q{}, '_f32' ) {
    my $nodes = Math::RiceMath::AeroBasic->can( 'naca4_nodes' . $suffix );
    like(
        dies { $nodes->( 0, 0, 0.12, 0, [ (7) x 9 ] ) },
        qr/out[ ]must[ ]contain[ ]x,[ ]y[ ]pairs/msx,
        'odd output length rejected'
    );
    like(
        dies { $nodes->( 0, 0, 0.12, 0, 10 ) },
        qr/out[ ]must[ ]be[ ]an[ ]array[ ]reference/msx,
        'non-array output rejected'
    );
    like(
        dies { $nodes->( 0, 0, 0.12, 0 ) },
        qr/expects[ ]m[ ]p[ ]t[ ]te[ ]out/msx,
        'missing output rejected'
    );
    my $panel = Math::RiceMath::AeroBasic->can( 'hess_smith' . $suffix );
    like(
        dies { $panel->( [ 1, 0, 0 ], 0, [], [] ) },
        qr/nodes[ ]must[ ]contain[ ]x,[ ]y[ ]pairs/msx,
        'odd input length rejected'
    );
}

# Given public exports, when POD is inspected, then every export has a function heading.
open my $pod, '<', "$Bin/../lib/Math/RiceMath/AeroBasic.pm" or croak "POD: $!";
my $text = do { local $/ = undef; <$pod> };
close $pod or croak "close: $!";
for my $name (@Math::RiceMath::AeroBasic::EXPORT_OK) {
    like( $text, qr/^=head2 [^\n]* \b \Q$name\E \(/msx, "$name has POD" );
}
is( scalar @Math::RiceMath::AeroBasic::EXPORT_OK, 56, 'all twenty-eight functions and twins' );
done_testing;
1;
