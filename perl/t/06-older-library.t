package main;
use strict;
use warnings;
use Test2::V0;
use Carp       qw(croak);
use File::Temp qw(tempdir);
use FindBin    qw($Bin);

# A stub C library, built here with cc, that has one plain export and the note text, but no
# _propagate export. It stands for the released library 0.1.2.
my $source = <<'C';
#include <stdint.h>
int32_t rm_aerobasic_thwaites_l_cb(double lambda, double *out, void *detail)
{
    (void)detail;
    out[0] = 2.0 * lambda;
    return 0;
}
const char *rm_aero_basic_note_text(uint32_t note)
{
    (void)note;
    return "stub note";
}
C

skip_all('no C compiler (cc)') if system('cc --version >/dev/null 2>&1') != 0;

my $dir = tempdir( CLEANUP => 1 );
my $src = "$dir/stub.c";
my $lib = "$dir/libricemath_aero_basic_capi.so";
open my $out_c, '>', $src or croak "write $src: $!";
print {$out_c} $source or croak "write $src: $!";
close $out_c           or croak "close $src: $!";
system( 'cc', '-shared', '-fPIC', '-o', $lib, $src ) == 0
    or skip_all('cc cannot build the stub library');

# A new Perl process loads the module with the stub. The plain call and the measured call are
# run there, so the module loads fresh against the stub library.
my $child = <<'PERL';
use strict;
use warnings;
use Math::RiceMath::AeroBasic qw(thwaites_l_cb);
my $plain = thwaites_l_cb(0.5);
print "plain=$plain\n";
my $ok = eval { thwaites_l_cb( { value => 0.5, std_dev => 0.01 } ); 1 };
my $err = $@;
print "measured=", ( $ok ? 'no error' : 'error' ), "\n";
print "class=", ( ref $err || 'none' ), "\n";
print "text=", ( $ok ? q{} : "$err" ), "\n";
PERL

my $output = do {
    local $ENV{RICEMATH_AERO_BASIC_LIB} = $lib;
    open my $pipe, '-|', $^X, "-I$Bin/../lib", '-e', $child
        or croak "cannot start perl: $!";
    local $/ = undef;
    my $text = <$pipe>;
    ok( close($pipe), 'the child process exits with status 0' );
    $text // q{};
};

like( $output, qr/^plain=1$/msx,        'a plain call works with the older library' );
like( $output, qr/^measured=error$/msx, 'a measured call throws' );
like(
    $output,
    qr/^class=Math::RiceMath::AeroBasic::Error::LibraryNotFound$/msx,
    'the error is the missing-library class'
);
like( $output, qr/rm_aerobasic_thwaites_l_cb_propagate/msx, 'the error names the function' );
like( $output, qr/too\ old\ for\ measured\ values/msx, 'the error says the C library is too old' );

done_testing;
1;
