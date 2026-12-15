package main;
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../lib";
use Math::RiceMath::AeroBasic
    qw(naca4_thickness joukowski_lift elliptic_wing thin_naca4 solve_dense);

my $t = naca4_thickness( 0.12, 0.3, 1 );
printf "naca4_thickness: %.6f\n", $t;
my $j = joukowski_lift( 0.1, 0.0, 0.05 );
printf "joukowski_lift: cl=%.6f chord=%.6f\n", $j->{cl}, $j->{chord};
my $e = elliptic_wing( 6.0, 6.283185307179586, 0.05 );
printf "elliptic_wing: cl=%.6f cdi=%.6f\n", $e->{cl}, $e->{cdi};
my $s = thin_naca4( 0.02, 0.4, 0.05 );
printf "thin_naca4: cl=%.6f\n", $s->{cl};
my $x = solve_dense( [ 2, 1, 5, 1, 3, 10 ], 2 );
printf "solve_dense: %.6f %.6f\n", $x->[0], $x->[1];
my $ok = eval { naca4_thickness( -1, 0.3, 1 ); 1 };

if ( !$ok && ref $@ && $@->isa('Math::RiceMath::AeroBasic::Error') ) {
    printf "error: %s\n", $@->kind_name;
}

1;
