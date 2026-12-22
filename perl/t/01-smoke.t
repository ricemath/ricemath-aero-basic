package main;
use strict;
use warnings;
use Carp       qw(croak);
use File::Path qw(make_path);
use File::Spec;
use File::Temp qw(tempdir);
use Test2::V0;
use Math::RiceMath::AeroBasic ();

# Given the public version and a platform, when inspected, then CPAN and native names are strict.
is( $Math::RiceMath::AeroBasic::VERSION, 'v0.1.2', 'release version' );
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
touch($native);

# Given an explicit path, when resolved, then it wins and a missing path never falls back.
{
    local $ENV{RICEMATH_AERO_BASIC_LIB} = $native;
    is( Math::RiceMath::AeroBasic::library_path(), $native, 'explicit library wins' );
    local $ENV{RICEMATH_AERO_BASIC_LIB} = "$tmp/missing";
    my $error = dies { Math::RiceMath::AeroBasic::library_path() };
    like( "$error", qr/RICEMATH_AERO_BASIC_LIB=/msx, 'override is named' );
    missing_message($error);
}

# Given optional providers and installed share files, when resolved, then precedence is stable.
{
    local $ENV{RICEMATH_AERO_BASIC_LIB} = q{};
    local $INC{'Alien/RiceMath.pm'}     = __FILE__;
    local $INC{'FFI/CheckLib.pm'}       = __FILE__;
    my $alien = mock 'Alien::RiceMath' => ( add => [ dynamic_libs => sub { return $native; } ] );
    my $check = mock 'FFI::CheckLib'   => ( add => [ find_lib     => sub { return $native; } ] );
    is( Math::RiceMath::AeroBasic::library_path(), $native, 'optional Alien provider' );
    my $other = File::Spec->catfile( $tmp, 'libricemath_other_capi.so' );
    touch($other);

    # Given another module first, when Alien is searched, then only our library is selected.
    $alien->override( dynamic_libs => sub { return ( $other, $native ); } );
    is( Math::RiceMath::AeroBasic::library_path(), $native, 'Alien skips another module first' );

    # Given no matching Alien file, when resolved, then discovery continues to CheckLib.
    $alien->override( dynamic_libs => sub { return $other; } );
    is( Math::RiceMath::AeroBasic::_alien_library( [$filename] ),
        undef, 'wrong Alien file rejected' );
    is( Math::RiceMath::AeroBasic::library_path(), $native, 'wrong Alien file falls through' );

    # Given a targeted API, when resolved, then its module-specific result takes precedence.
    $alien->override( dynamic_libs => sub { croak 'dynamic_libs must not be called'; } );
    {
        my $targeted = mock 'Alien::RiceMath' => (
            add => [
                library_for => sub {
                    is( $_[1], 'ricemath_aero_basic_capi', 'Alien module key' );
                    return $native;
                }
            ]
        );
        is( Math::RiceMath::AeroBasic::library_path(), $native, 'targeted Alien provider' );
        $targeted->override( library_for => sub { return $other; } );
        is( Math::RiceMath::AeroBasic::_alien_library( [$filename] ),
            undef, 'targeted wrong file rejected' );
        is( Math::RiceMath::AeroBasic::library_path(),
            $native, 'targeted wrong file falls through' );
        $targeted->override( library_for => sub { croak 'Alien failed'; } );
        is( Math::RiceMath::AeroBasic::library_path(),
            $native, 'targeted Alien failure falls through' );
    }

    # Given an Alien exception, when resolved, then the next discovery step still runs.
    $alien->override( dynamic_libs => sub { croak 'Alien failed'; } );
    is( Math::RiceMath::AeroBasic::library_path(), $native, 'Alien failure falls through' );
    $alien->override( dynamic_libs => sub { return ( undef, [], "$tmp/missing", $tmp ); } );
    is( Math::RiceMath::AeroBasic::library_path(), $native, 'Alien directory and invalid entries' );
    $alien->override( dynamic_libs => sub { return; } );
    my $share = File::Spec->catdir( $tmp, qw(auto share dist Math-RiceMath-AeroBasic) );
    make_path($share);
    my $shared = File::Spec->catfile( $share, $filename );
    touch($shared);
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

# Given an exhausted search, when resolved, then the error gives installation guidance.
{
    local $ENV{RICEMATH_AERO_BASIC_LIB} = q{};
    my $search = mock 'Math::RiceMath::AeroBasic' => (
        override => [
            _alien_library  => sub { return; },
            _check_library  => sub { return; },
            library_in_dirs => sub { return; },
        ]
    );
    my $error = dies { Math::RiceMath::AeroBasic::library_path() };
    missing_message($error);
}

# Given an installed native library, when public functions run, then basic invariants hold.
subtest 'live FFI' => sub {
    my $path = eval { Math::RiceMath::AeroBasic::library_path() };
    if ( !$path ) {
        diag("Native library unavailable: $@");
        my $why = 'no C library: set RICEMATH_AERO_BASIC_LIB (build ricemath-aero-basic-capi)';
        plan( skip_all => $why );
    }
    ok( Math::RiceMath::AeroBasic::naca4_thickness( 0.12, 0.3, 0 ) > 0, 'positive thickness' );
    is( Math::RiceMath::AeroBasic::naca4_camber( 0, 0, 0.3 ),
        { yc => 0, slope => 0 },
        'symmetric section has zero camber'
    );
    done_testing;
};

sub touch {
    my ($path) = @_;
    open my $fh, '>', $path or croak "create $path: $!";
    close $fh or croak "close: $!";
    return;
}

sub missing_message {
    my ($error) = @_;
    isa_ok( $error, ['Math::RiceMath::AeroBasic::Error::LibraryNotFound'] );
    like( "$error", qr/\Q$filename\E/msx, 'platform filename is named' );
    like(
        "$error",
        qr{https://github[.]com/ricemath/ricemath-aero-basic/releases}msx,
        'prebuilt archive URL is named'
    );
    return;
}
done_testing;
1;
