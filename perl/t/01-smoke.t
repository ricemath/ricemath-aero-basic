package main;
use strict;
use warnings;
use Carp       qw(croak);
use File::Path qw(make_path);
use File::Spec;
use File::Temp qw(tempdir);
use Test2::V0;
use version                   ();
use Math::RiceMath::AeroBasic ();

# Given the public version and a platform, when inspected, then CPAN and native names are strict.
ok( version::is_strict($Math::RiceMath::AeroBasic::VERSION), 'strict CPAN version' );
is( $Math::RiceMath::AeroBasic::VERSION, 'v0.1.1', 'release version' );
for my $case (
    [ 'linux',   ['libricemath_aero_basic_capi.so'] ],
    [ 'darwin',  ['libricemath_aero_basic_capi.dylib'] ],
    [ 'MSWin32', [qw(ricemath_aero_basic_capi.dll libricemath_aero_basic_capi.dll)] ]
    )
{
    is( [ Math::RiceMath::AeroBasic::library_names( $case->[0] ) ], $case->[1], $case->[0] );
}

my $tmp        = tempdir( CLEANUP => 1 );
my ($filename) = Math::RiceMath::AeroBasic::library_names($^O);
my $native     = File::Spec->catfile( $tmp, $filename );
open my $fh, '>', $native or croak "create: $!";
close $fh or croak "close: $!";

# Given an explicit path, when resolved, then it wins and a missing path never falls back.
{
    local $ENV{RICEMATH_AERO_BASIC_LIB} = $native;
    is( Math::RiceMath::AeroBasic::library_path(), $native, 'explicit library wins' );
    local $ENV{RICEMATH_AERO_BASIC_LIB} = "$tmp/missing";
    my $error = dies { Math::RiceMath::AeroBasic::library_path() };
    isa_ok( $error, ['Math::RiceMath::AeroBasic::Error::LibraryNotFound'] );
    like( "$error", qr/RICEMATH_AERO_BASIC_LIB=/msx, 'override is named' );
    like( "$error", qr/\Q$filename\E/msx,            'platform filename is named' );
    like(
        "$error",
        qr{https://github[.]com/ricemath/ricemath-aero-basic/releases}msx,
        'prebuilt archive URL is named'
    );
}

# Given optional providers and installed share files, when resolved, then precedence is stable.
{
    local $ENV{RICEMATH_AERO_BASIC_LIB} = q{};
    local $INC{'Alien/RiceMath.pm'}     = __FILE__;
    local $INC{'FFI/CheckLib.pm'}       = __FILE__;
    my $alien = mock 'Alien::RiceMath' => ( add => [ dynamic_libs => sub { return $native; } ] );
    my $check = mock 'FFI::CheckLib'   => ( add => [ find_lib     => sub { return $native; } ] );
    is( Math::RiceMath::AeroBasic::library_path(), $native, 'optional Alien provider' );
    $alien->override( dynamic_libs => sub { return; } );
    my $share = File::Spec->catdir( $tmp, qw(auto share dist Math-RiceMath-AeroBasic) );
    make_path($share);
    my $shared = File::Spec->catfile( $share, $filename );
    open my $share_fh, '>', $shared or croak "share: $!";
    close $share_fh or croak "close: $!";
    local @INC = ( $tmp, @INC );
    is( Math::RiceMath::AeroBasic::library_path(), $shared, 'share directory before CheckLib' );
    local @INC = grep { ref $_ || $_ ne $tmp } @INC;
    is( Math::RiceMath::AeroBasic::library_path(), $native, 'optional CheckLib provider' );
    $check->override( find_lib => sub { return; } );
    local $ENV{LD_LIBRARY_PATH}   = $tmp;
    local $ENV{DYLD_LIBRARY_PATH} = $tmp;
    local $ENV{PATH}              = $tmp;
    is( Math::RiceMath::AeroBasic::library_path(), $native, 'core environment path scan' );
}

# Given multiple directory candidates, when scanned, then the first directory and filename win.
{
    is( Math::RiceMath::AeroBasic::library_in_dirs( [ 'missing', $filename ], "$tmp/absent", $tmp ),
        $native,
        'directory and filename search order'
    );
    is( Math::RiceMath::AeroBasic::library_in_dirs( [$filename], "$tmp/absent" ),
        undef, 'missing directory returns no candidate' );
    local $ENV{RICEMATH_AERO_BASIC_LIB} = q{};
    my $search = mock 'Math::RiceMath::AeroBasic' => (
        override => [
            _alien_library  => sub { return; },
            _check_library  => sub { return; },
            library_in_dirs => sub { return; },
        ]
    );
    my $error = dies { Math::RiceMath::AeroBasic::library_path() };
    isa_ok( $error, ['Math::RiceMath::AeroBasic::Error::LibraryNotFound'] );
    like( "$error", qr/\Q$filename\E/msx, 'exhausted search names native file' );
    like(
        "$error",
        qr{https://github[.]com/ricemath/ricemath-aero-basic/releases}msx,
        'exhausted search gives archive URL'
    );
}

# Given an installed native library, when public functions run, then basic invariants hold.
subtest 'live FFI' => sub {
    my $path = eval { Math::RiceMath::AeroBasic::library_path() };
    if ( !$path ) {
        diag("Native library unavailable: $@");
        plan( skip_all => 'native library is not installed' );
    }
    ok( Math::RiceMath::AeroBasic::naca4_thickness( 0.12, 0.3, 0 ) > 0, 'positive thickness' );
    is( Math::RiceMath::AeroBasic::naca4_camber( 0, 0, 0.3 ),
        { yc => 0, slope => 0 },
        'symmetric section has zero camber'
    );
    is( Math::RiceMath::AeroBasic::elliptic_wing( 6, 6, 0 ),
        { cl => 0, cdi => 0 },
        'zero incidence gives zero lift and drag'
    );
    done_testing;
};
done_testing;
1;
