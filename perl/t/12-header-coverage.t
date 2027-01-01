package main;
use strict;
use warnings;
use Test2::V0;
use FindBin qw($Bin);
use File::Spec;
use Carp                      qw(croak);
use Math::RiceMath::AeroBasic ();

# Given the C header, when the exported functions are listed, then each rm_aerobasic_ function is
# exported or has a documented exception, with deferred forms requiring their plain function.
my %exception = (
    error_kind      => 'Perl throws a typed exception class; there is no error-code reader',
    error_kind_name => 'Perl throws a typed exception class; there is no error-code reader',
    version         => 'the module has $VERSION; the C library version is not a calculation',
);
my $header = File::Spec->catfile( $Bin, File::Spec->updir, File::Spec->updir,
    'capi', 'include', 'ricemath_aerobasic.h' );
plan( skip_all => 'repository checkout required' ) if !-f $header;
open my $fh, '<', $header or croak "$header: $!";
local $/ = undef;
my $text = <$fh>;
close $fh or croak "close: $!";
my %names = map { $_ => 1 } $text =~ /\brm_aerobasic_([a-z0-9_]+)\(/msxg;
ok( keys %names > 100, 'the header has more than 100 functions' );

# The forms of this language come with its own task; keep plain and orphan names checked.
my %deferred = map { $_ => 1 } grep { deferred_number_form($_) } keys %names;
ok( $deferred{naca4_thickness_ratio},               'the ratio form has a plain function' );
ok( $deferred{naca4_thickness_i64},                 'the integer form has a plain function' );
ok( !deferred_number_form('naca4_thickness_f32'),   'the float form stays covered' );
ok( !deferred_number_form('compressibility_ratio'), 'the plain ratio name stays covered' );
ok( !deferred_number_form('unknown_i64'),           'an orphan form stays covered' );
my $page_path = File::Spec->catfile( $Bin, File::Spec->updir, 'README.md' );
open my $page_fh, '<', $page_path or croak "$page_path: $!";
my $page = <$page_fh>;
close $page_fh or croak "close: $!";
like( $page, qr/`_ratio`\ and\ `_i64`/msx, 'the page names the deferred forms' );
like(
    $page,
    qr/the\ forms\ of\ this\ language\ come\ with\ its\ own\ task/msx,
    'the page gives the deferred form reason'
);
my %have    = map       { $_ => 1 } @Math::RiceMath::AeroBasic::EXPORT_OK;
my @missing = sort grep { !$have{$_} && !exists $exception{$_} && !$deferred{$_} } keys %names;
is( \@missing, [], 'every C header function is in Perl or has an exception' )
    or diag( 'not in Perl: ' . join q{ }, @missing );

for my $name ( sort keys %exception ) {
    ok( $names{$name} && !$have{$name}, "the exception $name is in the header and not in Perl" );
}

sub deferred_number_form {
    my ($name) = @_;
    return $name =~ /\A(.+)_(?:ratio|i64)\z/msx && exists $names{$1};
}

done_testing;
1;
