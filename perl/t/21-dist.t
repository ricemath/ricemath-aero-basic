package main;
use strict;
use warnings;
use Carp       qw(croak);
use Cwd        qw(abs_path);
use File::Temp qw(tempdir);
use FindBin    qw($Bin);
use Test2::V0;

my $src  = abs_path("$Bin/..");
my $make = qx{command -v make 2>/dev/null};
skip_all('make is not installed') if $make eq q{};

# Given a copy of perl/ outside the tree, when the dist steps run, then each works and leaves the tree alone.
my $tmp = tempdir( CLEANUP => 1 );
my $dir = "$tmp/dist";
system( 'cp', '-R', $src, $dir ) == 0 or croak 'copy failed';
chdir $dir                            or croak "chdir: $!";

sub run_ok {
    my ( $name, @cmd ) = @_;
    my $out = qx{@cmd 2>&1};
    ok( $? == 0, $name ) or diag($out);
    return $out;
}

run_ok( 'perl Makefile.PL', "\"$^X\"", 'Makefile.PL' );
my $check = run_ok( 'make distcheck', 'make', 'distcheck' );
unlike( $check, qr/Not\ in\ MANIFEST|No\ such\ file/msx, 'distcheck lists no difference' );
run_ok( 'make dist', 'make', 'dist' );
my @tar = glob 'Math-RiceMath-AeroBasic-*.tar.gz';
is( scalar @tar, 1, 'one tarball' );

chdir q{/} or croak "chdir: $!";
done_testing;

1;
