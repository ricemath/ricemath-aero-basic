package main;

use strict;
use warnings;
use Carp qw(croak);
use Test2::V0;
use File::Find;
use ExtUtils::Manifest qw(maniread);
use version            ();

my $perl_dir = -d 'perl'       ? 'perl'       : q{.};
my $cargo    = -e 'Cargo.toml' ? 'Cargo.toml' : '../Cargo.toml';

my %listed = %{ maniread("$perl_dir/MANIFEST") };

my %found;
find(
    {   no_chdir => 1,
        wanted   => sub {
            return if -d $_;
            ( my $rel = $File::Find::name ) =~ s{\A\Q$perl_dir\E/}{}msx;
            return if $rel =~ m{\A (?: META | MYMETA )[.](?:yml|json) \z}msx;
            return if $rel =~ m{\A (?: Makefile | pm_to_blib | blib/.* ) \z}msx;
            $found{$rel} = 1;
        },
    },
    $perl_dir
);

is( [ sort grep { !exists $listed{$_} } keys %found ], [], 'every file of perl/ is in MANIFEST' );
is( [ sort grep { !-e "$perl_dir/$_" } keys %listed ], [], 'every MANIFEST line exists' );

use lib 'perl/lib', 'lib';
require Math::RiceMath::AeroBasic;
ok( version::is_strict($Math::RiceMath::AeroBasic::VERSION), 'strict version' );
if ( -f $cargo ) {
    my $cargo_version;
    open my $cfh, '<', $cargo or croak "Cargo.toml: $!";
    while ( my $line = <$cfh> ) {
        if ( $line =~ m{\A version \s* = \s* "([^"]+)"}msx ) { $cargo_version = $1; last; }
    }
    close $cfh or croak "close: $!";
    ( my $plain = $Math::RiceMath::AeroBasic::VERSION ) =~ s/\Av//msx;
    is( $plain, $cargo_version, '$VERSION equals Cargo.toml' );
}
ok( Math::RiceMath::AeroBasic->can('import'), 'the module loads' );

my $workflow_path = "$perl_dir/../.github/workflows/cpan.yml";
if ( -f $workflow_path ) {
    open my $wfh, '<', $workflow_path or croak "$workflow_path: $!";
    local $/ = undef;
    my $workflow = <$wfh>;
    close $wfh or croak "close: $!";
    like( $workflow, qr/\['v\*',\s*'perl-v\*'\]/msx,     'workflow triggers on release tags' );
    like( $workflow, qr/^\s+workflow_dispatch:\s*$/msx,  'workflow supports manual tests' );
    like( $workflow, qr/^\s+environment:\s+cpan\s*$/msx, 'publish uses the cpan environment' );
    like( $workflow, qr/fastapi\.metacpan\.org\/v1\/release/msx, 'publish checks MetaCPAN' );
    like( $workflow, qr/github\.event_name\s*==\s*'push'/msx,    'publish requires a push' );
    like( $workflow, qr/refs\/tags\/v/msx,                       'publish accepts v tags' );
    like( $workflow, qr/refs\/tags\/perl-v/msx,                  'publish accepts perl-v tags' );
    like(
        $workflow,
        qr/cpan-upload\s+-u\s+"\$PAUSE_USER"\s+-p\s+"\$PAUSE_PASSWORD"/msx,
        'publish uses cpan-upload'
    );
}
else {
SKIP: {
        skip( 'CPAN workflow check requires a repository checkout', 1 );
    }
}

done_testing;

1;
