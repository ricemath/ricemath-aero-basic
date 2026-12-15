package main;

use strict;
use warnings;
use Carp qw(croak);
use Test2::V0;
use File::Find;

my $perl_dir = -d 'perl'       ? 'perl'       : q{.};
my $cargo    = -e 'Cargo.toml' ? 'Cargo.toml' : '../Cargo.toml';

my %listed;
open my $fh, '<', "$perl_dir/MANIFEST" or croak "MANIFEST: $!";
while ( my $line = <$fh> ) {
    chomp $line;
    next if $line eq q{};
    $listed{$line} = 1;
}
close $fh or croak "close: $!";

my %found;
find(
    {   no_chdir => 1,
        wanted   => sub {
            return if -d $_;
            ( my $rel = $File::Find::name ) =~ s{\A\Q$perl_dir\E/}{}msx;
            $found{$rel} = 1;
        },
    },
    $perl_dir
);

is( [ sort grep { !$listed{$_} } keys %found ],        [], 'every file of perl/ is in MANIFEST' );
is( [ sort grep { !-e "$perl_dir/$_" } keys %listed ], [], 'every MANIFEST line exists' );

my $cargo_version;
open my $cfh, '<', $cargo or croak "Cargo.toml: $!";
while ( my $line = <$cfh> ) {
    if ( $line =~ m{\A version \s* = \s* "([^"]+)"}msx ) { $cargo_version = $1; last; }
}
close $cfh or croak "close: $!";

use lib 'perl/lib', 'lib';
require Math::RiceMath::AeroBasic;
is( $Math::RiceMath::AeroBasic::VERSION, $cargo_version, '$VERSION equals Cargo.toml' );
ok( Math::RiceMath::AeroBasic->can('import'), 'the module loads' );

done_testing;

1;
