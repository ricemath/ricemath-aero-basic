package main;
use strict;
use warnings;
use Test2::V0;
use FindBin qw($Bin);
use File::Spec;
use Carp                      qw(croak);
use Math::RiceMath::AeroBasic ();

# Given the airspeed reference rows of tests/fixtures (read in place), when each function runs on
# the arguments of a row, then the value is inside the bound of tests/airspeed.rs (1e-12 relative).
my $native_lib = eval { Math::RiceMath::AeroBasic::library_path() };
if ( !$native_lib ) {
    croak 'no C library (RICEMATH_AERO_BASIC_REQUIRE is set)' if $ENV{RICEMATH_AERO_BASIC_REQUIRE};
    plan( skip_all => 'no C library: set RICEMATH_AERO_BASIC_LIB' );
}
my $path = File::Spec->catfile( $Bin, File::Spec->updir, File::Spec->updir,
    'tests', 'fixtures', 'airspeed.tsv' );
plan( skip_all => 'repository checkout required' ) if !-f $path;
open my $fh, '<', $path or croak "$path: $!";
chomp( my @all = <$fh> );
close $fh or croak "close: $!";
my @rows = grep { !/\A (?: \# | function\t )/msx } @all;
ok( @rows > 1000, 'the reference file has more than 1000 rows' );

sub fn {
    my ($name) = @_;
    my $code = Math::RiceMath::AeroBasic->can($name) or croak "no function $name";
    return $code;
}

my @bad;
for my $line (@rows) {
    my ( $name, undef, $args, $value ) = split /\t/msx, $line;
    my $got = fn($name)->( split /,/msx, $args );
    push @bad, "$name $args: got $got, want $value"
        if abs( $got - $value ) > 1e-12 * abs($value) + 1e-300;
}
is( \@bad, [], 'every row is inside 1e-12 relative' );

# The functions without reference rows agree with their definitions.
sub near {
    my ( $got, $want, $what ) = @_;
    return ok( abs( $got - $want ) <= 1e-12 * abs($want) + 1e-300, "$what: got $got, want $want" );
}
use Math::RiceMath::AeroBasic qw(
    knots_to_ms feet_to_m kinematic_viscosity reynolds_number tas_from_eas eas_from_tas
    dynamic_pressure_gamma dynamic_pressure impact_pressure_gamma impact_pressure
    mach_from_impact_pressure_gamma static_temperature total_temperature
    mach_from_cas_at_altitude cas_from_mach_at_altitude cas_from_tas_at_altitude
    tas_from_cas_at_altitude tas_from_mach_at_altitude tas_from_mach
    impact_pressure_at_altitude eas_from_cas_at_altitude dynamic_pressure_at_altitude
    cas_from_mach cas_from_tas compressibility_ratio dynamic_pressure_from_tas
    mach_from_cas mach_from_impact_pressure mach_from_tas eas_from_cas eas_from_mach
    reynolds_per_length sutherland_viscosity tas_from_cas
    cas_from_mach_f32 impact_pressure_f32);
near( knots_to_ms(1),                                1852 / 3600,         'knots_to_ms' );
near( feet_to_m(1),                                  0.3048,              'feet_to_m' );
near( kinematic_viscosity( 2e-5, 2 ),                1e-5,                'kinematic_viscosity' );
near( reynolds_number( 1.225, 50, 1, 1.8e-5 ),       1.225 * 50 / 1.8e-5, 'reynolds_number' );
near( tas_from_eas( eas_from_tas( 100, 1.1 ), 1.1 ), 100, 'tas_from_eas inverts eas_from_tas' );
near(
    dynamic_pressure_gamma( 0.5, 101325, 1.4 ),
    dynamic_pressure( 0.5, 101325 ),
    'dynamic_pressure_gamma'
);
near(
    impact_pressure_gamma( 0.5, 101325, 1.4 ),
    impact_pressure( 0.5, 101325 ),
    'impact_pressure_gamma'
);
ok( abs( mach_from_impact_pressure_gamma( impact_pressure( 0.7, 90000 ), 90000, 1.4 ) - 0.7 )
        < 1e-10,
    'mach_from_impact_pressure_gamma'
);
near( static_temperature( total_temperature( 250, 0.8, 1 ), 0.8, 1 ), 250, 'static_temperature' );
ok( abs( mach_from_cas_at_altitude( cas_from_mach_at_altitude( 0.6, 5000 ), 5000 ) - 0.6 ) < 1e-10,
    'mach_from_cas_at_altitude' );
ok( abs( cas_from_tas_at_altitude( tas_from_cas_at_altitude( 150, 3000 ), 3000 ) - 150 ) < 1e-10,
    'cas_from_tas_at_altitude' );
ok( abs( tas_from_mach_at_altitude( 0.6, 0 ) - tas_from_mach( 0.6, 288.15 ) ) < 1e-9,
    'tas_from_mach_at_altitude at sea level' );
ok( impact_pressure_at_altitude( 0.6, 5000 ) > 0,  'impact_pressure_at_altitude' );
ok( eas_from_cas_at_altitude( 150, 5000 ) > 0,     'eas_from_cas_at_altitude' );
ok( dynamic_pressure_at_altitude( 0.6, 5000 ) > 0, 'dynamic_pressure_at_altitude' );
ok( abs( cas_from_mach_f32( 0.8, 101325 ) / cas_from_mach( 0.8, 101325 ) - 1 ) < 1e-5,
    'the _f32 form is close to the double form' );

# Given an invalid input, when a new function is called, then it throws InvalidInput.
my $invalid = ['Math::RiceMath::AeroBasic::Error::InvalidInput'];
for my $case (
    [ 'compressibility_ratio',     -1 ],
    [ 'cas_from_mach',             0.5,  0 ],
    [ 'sutherland_viscosity',      0,    1.716e-5, 273.15, 110.4 ],
    [ 'kinematic_viscosity',       1e-5, 0 ],
    [ 'reynolds_number',           1,    1, 0, 1e-5 ],
    [ 'dynamic_pressure_from_tas', 10,   0 ],
    )
{
    my ( $name, @args ) = @{$case};
    my $error = dies { fn($name)->(@args) };
    isa_ok( $error, $invalid, "$name with an invalid input" );
}
done_testing;
1;
