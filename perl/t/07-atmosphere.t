package main;
use strict;
use warnings;
use Test2::V0;
use FindBin qw($Bin);
use File::Spec;
use Carp                      qw(croak);
use Math::RiceMath::AeroBasic qw(
    standard_atmosphere standard_atmosphere_f32 geopotential_altitude geometric_altitude
    pressure_altitude density_altitude prandtl_glauert);

# Given the atmosphere reference rows (read in place), when each function runs on a row, then the
# value is inside the bound of the Rust test; one input out of range throws InvalidInput.
my $native_lib = eval { Math::RiceMath::AeroBasic::library_path() };
if ( !$native_lib ) {
    croak 'no C library (RICEMATH_AERO_BASIC_REQUIRE is set)' if $ENV{RICEMATH_AERO_BASIC_REQUIRE};
    plan( skip_all => 'no C library: set RICEMATH_AERO_BASIC_LIB' );
}
my $path = File::Spec->catfile( $Bin, File::Spec->updir, File::Spec->updir,
    'tests', 'fixtures', 'atmosphere.tsv' );
if ( !-f $path ) { plan( skip_all => 'repository checkout required' ); }
open my $fh, '<', $path or croak "$path: $!";
chomp( my @lines = <$fh> );
close $fh or croak "$path: $!";

sub near {
    my ( $got, $want, $rel, $abs, $what ) = @_;
    my $d = abs( $got - $want );
    return ok( $d <= $rel * abs($want) || $d < $abs, "$what: got $got, want $want" );
}

my $rows  = 0;
my @order = qw(T P rho a);
my @key   = qw(temperature pressure density speed_of_sound);
my %same  = (
    geopotential_altitude => [ \&geopotential_altitude, 1e-14, 1e-9 ],
    geometric_altitude    => [ \&geometric_altitude,    1e-14, 1e-9 ],
    pressure_altitude     => [ \&pressure_altitude,     0,     1e-7 ],
    density_altitude      => [ \&density_altitude,      0,     1e-7 ],
    prandtl_glauert       => [ \&prandtl_glauert,       1e-14, 0 ],
);
for my $line (@lines) {
    next if $line =~ /\A\#/msx || $line =~ /\Afunction/msx;
    my ( $fn, $case, $args, $value ) = split /\t/msx, $line;
    my @a    = split /,/msx, $args;
    my $what = "$fn $case $args";
    if ( $fn eq 'standard_atmosphere' ) {
        my ($k) = grep { $order[$_] eq $case } 0 .. $#order;
        near( standard_atmosphere( $a[0] )->{ $key[$k] }, $value, 1e-12, 0, $what );
    }
    else {
        my $row = $same{$fn} or croak "unknown function $fn";
        near( $row->[0]->(@a), $value, $row->[1], $row->[2], $what );
    }
    $rows++;
}
ok( $rows > 100, 'the rows were read' );
near( standard_atmosphere_f32(0)->{pressure}, 101325, 1e-5, 0, 'single precision sea level' );
ok( dies { standard_atmosphere(90000) }, 'an altitude out of range throws' );
done_testing;
1;
