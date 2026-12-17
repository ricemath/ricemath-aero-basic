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
    my $why
        = $native_lib ? "results file $results is missing" : 'native C library is not installed: set RICEMATH_AERO_BASIC_LIB to its path (build it with cargo build --release -p ricemath-aero-basic-capi from the ricemath-aero-basic repository)';
    die "$why (RICEMATH_AERO_BASIC_REQUIRE is set)\n" if $ENV{RICEMATH_AERO_BASIC_REQUIRE};
    plan( skip_all => $why );
}

# Given gate-built Rust results, when Perl calls each form, then all result bits agree.
# fixture_results is one native Rust run; f32 values are compared with pack 'f'.
my @names = qw(solve_dense naca4_thickness naca4_camber naca4_surface naca4_thickness_max
    joukowski_point joukowski_lift joukowski_cp lifting_line elliptic_wing);
my @fields = (
    [],                [],        [qw(yc slope)],       [qw(xu yu xl yl)],
    [qw(x thickness)], [qw(x y)], [qw(cl chord gamma)], [],
    [qw(cl cdi e)],    [qw(cl cdi)]
);
is( scalar @Math::RiceMath::AeroBasic::EXPORT_OK, 36, 'thirty-six public functions' );

sub replay_results {
    my %seen;
    my %inputs_seen;
    my $path = $ENV{RICEMATH_AERO_BASIC_RESULTS} // 'target/perl/fixture_results.tsv';
    open my $fh, '<', $path or croak "$path: $!";

    my @lines = <$fh>;
    close $fh or croak "close: $!";
    while ( my $line = shift @lines ) {
        chomp $line;
        my ( $tag, $type, $number, $case, $inputs, $outputs, $status ) = split /\t/msx, $line;
        next if $tag ne 'R' || $number > 9 || $status;
        my $name = $names[$number] . ( $type eq 'f32' ? '_f32' : q{} );
        next if ( $seen{$name} // 0 ) >= 2;
        next if $inputs_seen{"$name:$inputs"}++;
        $seen{$name}++;
        my @args = map { unpack 'd>', pack 'H*', $_ } split /,/msx, $inputs;

        if ( $number == 0 ) {
            my $n = int sqrt scalar @args;
            @args = ( [@args], $n );
        }
        if ( $number == 8 ) { push @args, [ (0) x ( $args[5] * ( $args[5] + 1 ) ) ]; }
        my $got = Math::RiceMath::AeroBasic->can($name)->(@args);
        my @got
            = ref $got eq 'HASH'  ? @{$got}{ @{ $fields[$number] } }
            : ref $got eq 'ARRAY' ? @{$got}
            :                       ($got);
        my @want   = map { unpack 'd>', pack 'H*', $_ } split /,/msx, $outputs;
        my $format = $type eq 'f32' ? 'f*' : 'd*';
        is( unpack( 'H*', pack $format, @got ),
            unpack( 'H*', pack $format, @want ),
            "$name $case bits"
        );
    }
    is( [ sort values %seen ], [ (2) x 20 ], 'two valid inputs per form' );
    return;
}
replay_results();

# Given invalid module inputs, when called, then typed errors retain the C details.
for my $case (
    [ 'solve_dense',     [ [ 0, 0 ], 1 ], 'Singular', 4, q{}, 0 ],
    [ 'naca4_thickness', [  0,   0.3, 0 ],   'InvalidInput', 257, 't',            1 ],
    [ 'joukowski_point', [ -0.1, 0,   1 ],   'InvalidInput', 257, 'mux',          1 ],
    [ 'elliptic_wing',   [  0,   6,   0.1 ], 'InvalidInput', 257, 'aspect_ratio', 1 ]
    )
{
    my ( $name, $args, $class, $status, $field, $position ) = @{$case};
    my $error = dies { Math::RiceMath::AeroBasic->can($name)->( @{$args} ) };
    isa_ok( $error, ["Math::RiceMath::AeroBasic::Error::$class"] );
    is( $error->status,    $status,                                             "$name status" );
    is( $error->kind,      $status & 255,                                       "$name kind" );
    is( $error->kind_name, $class eq 'Singular' ? 'singular' : 'invalid_input', "$name kind name" );
    is( $error->field,     $field,                                              "$name field" );
    is( $error->position,  $position,                                           "$name position" );
    ok( length $error->reason, "$name reason" );
    ok( length "$error",       "$name stringifies" );
    is( $error->expected, undef, "$name numeric field unset" );
    unlike( $error->reason, qr/\x00/msx, "$name text unpadded" );
}
is( dies { Math::RiceMath::AeroBasic::naca4_thickness( 0, 0.3, 0 ) }->reason,
    'must be finite and greater than 0',
    'reason matches C detail'
);
my $detail = Math::RiceMath::AeroBasic::FFI->new(
    code           => 259,
    set            => 31,
    expected       => 7,
    found          => 6,
    index          => 5,
    expected_value => 0.5,
    found_value    => 0.25,
    field          => 'work',
    reason         => 'test detail'
);
my $typed = dies { Math::RiceMath::AeroBasic::Error->throw( 259, $detail ) };
isa_ok( $typed, ['Math::RiceMath::AeroBasic::Error::NotConverged'] );
is( [ $typed->expected, $typed->found, $typed->index, $typed->expected_value, $typed->found_value ],
    [ 7,                6,             5,             0.5,                    0.25 ],
    'all set-mask fields retained'
);
{
    local $ENV{RICEMATH_AERO_BASIC_LIB} = '/missing-aerobasic-library';
    open my $child, '-|', $^X, "-I$Bin/../lib", '-e',
        'use Math::RiceMath::AeroBasic; eval { Math::RiceMath::AeroBasic::naca4_thickness(0.12,0.3,0) }; print ref($@), qq(\n), $@'
        or croak "child: $!";
    my @message = <$child>;
    close $child or croak "child close: $!";
    my $message = join q{}, @message;
    like( $message, qr/LibraryNotFound/msx, 'loader error class' );
    like( $message, qr/RICEMATH_AERO_BASIC_LIB=\/missing-aerobasic-library/msx, 'configured path' );
    like( $message, qr/repository=.*target\/release/msx,                        'fallback path' );
}
open my $pod, '<', "$Bin/../lib/Math/RiceMath/AeroBasic.pm" or croak "POD: $!";
my $text = do { local $/ = undef; <$pod> };
close $pod or croak "close: $!";
$text =~ s/\A .*? __END__ \s* //msx;
for my $name (@Math::RiceMath::AeroBasic::EXPORT_OK) {
    like( $text, qr/\Q$name\E/msx, "$name documented" );
}
done_testing;
1;
