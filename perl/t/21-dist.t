package main;
use strict;
use warnings;
use Carp qw(croak);
use Cwd  qw(abs_path);
use CPAN::Meta;
use CPAN::Meta::Validator;
use File::Temp qw(tempdir);
use FindBin    qw($Bin);
use Test2::V0;

plan( skip_all => 'repository checkout required' ) if !-e "$Bin/../../.git";

my $src    = abs_path("$Bin/..");
my ($make) = grep { -x "$_/make" } split /:/msx, $ENV{PATH} // q{};
skip_all('make is not installed') if !defined $make;
my $tmp = tempdir( CLEANUP => 1 );
my $dir = "$tmp/dist";
system( 'cp', '-R', $src, $dir ) == 0 or croak 'copy failed';
chdir $dir                            or croak "chdir: $!";

sub run_ok {
    my ( $name, @cmd ) = @_;
    open my $pipe, '-|', @cmd or croak "run: $!";
    local $/ = undef;
    my $out    = <$pipe>;
    my $closed = close $pipe;
    ok( $closed, $name ) or diag($out);
    return $out;
}

run_ok( 'perl Makefile.PL', $^X, 'Makefile.PL' );
my $check = run_ok( 'make distcheck', 'make', 'distcheck' );
unlike( $check, qr/Not\ in\ MANIFEST|No\ such\ file/msx, 'distcheck lists no difference' );
run_ok( 'make distmeta', 'make', 'distmeta' );
my $meta      = CPAN::Meta->load_file('Math-RiceMath-AeroBasic-v0.1.2/META.json');
my $raw       = $meta->as_struct;
my $validator = CPAN::Meta::Validator->new($raw);
ok( $validator->is_valid, 'metadata validates' ) or diag( $validator->errors );
is( $raw->{'meta-spec'}{version}, 2,                                     'meta-spec 2' );
is( $raw->{author},               ['Kevin J. Rice <info@ricemath.com>'], 'author' );
is( $raw->{license},              [qw(mit apache_2_0)],                  'dual license' );
is( $raw->{prereqs}{runtime}{requires}{'Alien::RiceMath'}, 0, 'Alien runtime prerequisite' );
is( $raw->{resources},
    {   homepage   => 'https://github.com/ricemath/ricemath-aero-basic/blob/HEAD/docs/perl.md',
        repository => {
            type => 'git',
            url  => 'https://github.com/ricemath/ricemath-aero-basic.git',
            web  => 'https://github.com/ricemath/ricemath-aero-basic'
        },
        bugtracker => { web => 'https://github.com/ricemath/ricemath-aero-basic/issues' },
    },
    'distribution resources'
);
run_ok( 'make dist', 'make', 'dist' );
my @tar = glob 'Math-RiceMath-AeroBasic-*.tar.gz';
is( \@tar, ['Math-RiceMath-AeroBasic-v0.1.2.tar.gz'], 'strict version tarball' );

chdir q{/} or croak "chdir: $!";
done_testing;

1;
