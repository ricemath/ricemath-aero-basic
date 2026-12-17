package main;
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/lib";
use Test2::V0;
use Replay qw(read_results bits_of replay_line @NAMES);

# Needs a results file only (no library call here); without it the test skips with the reason.
# The gate sets RICEMATH_AERO_BASIC_REQUIRE, so a missing file fails there instead of skipping.
my $results_env = $ENV{RICEMATH_AERO_BASIC_RESULTS};
if ( !defined $results_env || !-f $results_env ) {
    my $why = 'results file RICEMATH_AERO_BASIC_RESULTS is not given';
    die "$why (RICEMATH_AERO_BASIC_REQUIRE is set)\n" if $ENV{RICEMATH_AERO_BASIC_REQUIRE};
    plan( skip_all => $why );
}

# Given the fixture results file, when every R line runs through the public subs,
# then status, result bits and detail field equal those of the Rust core.
my $path = $ENV{RICEMATH_AERO_BASIC_RESULTS}
    or die "RICEMATH_AERO_BASIC_RESULTS is not set: run the fixture_results example first\n";
my @lines = read_results($path);
my ($declared) = ( pop @lines ) =~ /\AEND[ \t](\d+)\z/msx;
ok( defined $declared, 'last line is END' ) or bail_out('bad last line');

my ( %seen, @diff, $count );
for my $line (@lines) {
    my ( $tag, $type, $number, $case, $inputs, $outputs, $status, $field ) = split /\t/msx, $line;
    next if $tag ne 'R';
    $count++;
    $seen{$number}++;
    my $want = join q{|}, $status, $outputs eq q{-} ? q{-} : _bits( $type, $outputs ), $field;
    my $have = join q{|}, replay_line($line);
    push @diff, "$type $NAMES[$number] $case: want $want, got $have" if $want ne $have;
}

sub _bits {
    my ( $type, $outputs ) = @_;
    return bits_of( $type, map { unpack 'd>', pack 'H*', $_ } split /,/msx, $outputs );
}
is( $count,                               $declared, 'R count equals END' );
is( [ grep { !$seen{$_} } 0 .. $#NAMES ], [],        'every function has a line' );
note( "replayed $count lines, " . scalar(@diff) . ' differences' );
note($_) for grep {defined} @diff[ 0 .. ( $#diff < 9 ? $#diff : 9 ) ];
is( \@diff, [], 'no differences' );
done_testing;
1;
