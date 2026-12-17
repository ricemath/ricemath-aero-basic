package main;
use strict;
use warnings;
use Carp qw(croak);
use File::Find;
use File::Spec;
use File::Temp qw(tempfile);
use FindBin    qw($Bin);
use lib "$Bin/../lib";
use Pod::Checker;
use Test2::V0;
use Math::RiceMath::AeroBasic ();

my $lib    = File::Spec->rel2abs("$Bin/../lib");
my $module = "$lib/Math/RiceMath/AeroBasic.pm";
my $text   = slurp($module);
my ($pod)  = $text =~ /^__END__\s*\n(.*)\z/msx;
ok( defined $pod, 'main module has POD' ) or bail_out('POD missing');

# Given all library modules, when Pod::Checker parses them, then no diagnostics occur.
my @modules;
find( { no_chdir => 1, wanted => sub { push @modules, $_ if -f $_ && /[.]pm\z/msx; } }, $lib );
ok( scalar @modules, 'library modules found' );
for my $path ( sort @modules ) {
    my $diagnostics = q{};
    open my $output, '>', \$diagnostics or croak "capture POD diagnostics: $!";
    my $checker = Pod::Checker->new( -warnings => 2 );
    $checker->parse_from_file( $path, $output );
    close $output or croak "close: $!";
    is( $checker->num_errors,   0, "$path has no POD errors" )   or diag($diagnostics);
    is( $checker->num_warnings, 0, "$path has no POD warnings" ) or diag($diagnostics);
}

# Given the public POD, when headings are read, then CPAN sections and exports are complete.
my @required = (
    'NAME',                      'VERSION',  'SYNOPSIS',  'DESCRIPTION',
    'INSTALLATION',              'EXPORTS',  'FUNCTIONS', 'ERRORS',
    'NUMBER TYPES AND ACCURACY', 'SEE ALSO', 'SUPPORT',   'AUTHOR',
    'COPYRIGHT AND LICENSE'
);
my @headings = $pod =~ /^=head1\s+([^\n]+)\n/gmsx;
is( \@headings, \@required, 'all thirteen sections appear in order' );
like( $pod, qr{https://justanyone[.]com}msx, 'author home page' );
my $heading  = qr/^=head2\s+(\w+)(?:\([^\n]*\))?\s*\n/msx;
my $ending   = qr/(?=^=head[12]\b|^=cut\b|\z)/msx;
my %sections = $pod =~ /$heading(.*?)$ending/gmsx;
ok( scalar @Math::RiceMath::AeroBasic::EXPORT_OK, 'exports found' );

for my $name (@Math::RiceMath::AeroBasic::EXPORT_OK) {
    like( $sections{$name} // q{}, qr/\S/msx, "$name has its own nonempty POD section" );
}

# Given the POD synopsis, when Perl runs it, then it prints calculation results.
my ($synopsis) = $pod =~ /^=head1\ SYNOPSIS\s*\n(.*?)(?=^=head1\b)/msx;
$synopsis //= q{};
my ($block) = $synopsis =~ /\A((?:[ \t]+[^\n]*\n|\n)+)/msx;
my @code    = ( $block // q{} ) =~ /^([ \t]+\S[^\n]*)/gmsx;
my $code    = join "\n", @code;
$code =~ s/^[ ]{4}//gmsx;
like( $code, qr/use\s+strict\s*;/msx,                        'synopsis enables strict' );
like( $code, qr/use\s+warnings\s*;/msx,                      'synopsis enables warnings' );
like( $code, qr/use\s+Math::RiceMath::AeroBasic\s+qw[(]/msx, 'synopsis imports functions' );
unlike(
    $code,
    qr/\$ (?: Math::RiceMath::AeroBasic:: )? VERSION\b/msx,
    'synopsis does more than print the version'
);
subtest 'execute SYNOPSIS' => sub {
    my $path  = eval { Math::RiceMath::AeroBasic::library_path() };
    my $error = $@;
    if (  !defined $path
        && ref $error
        && $error->isa('Math::RiceMath::AeroBasic::Error::LibraryNotFound')
        && !length( $ENV{RICEMATH_AERO_BASIC_LIB} // q{} ) )
    {
        plan( skip_all => 'native C library is not installed: set RICEMATH_AERO_BASIC_LIB to its path (build it with cargo build --release -p ricemath-aero-basic-capi from the ricemath-aero-basic repository)' );
    }
    ok( defined $path, 'configured native library exists' ) or return;
    my ( $fh, $script ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print {$fh} "$code\n" or croak "write synopsis: $!";
    close $fh             or croak "close: $!";
    open my $pipe, '-|', $^X, "-I$lib", $script or croak "run synopsis: $!";
    local $/ = undef;
    my $output = <$pipe>;
    my $closed = close $pipe;
    ok( $closed, 'synopsis exits zero' );
    like( $output // q{}, qr/\S/msx, 'synopsis prints results' );
    my ($expected) = $synopsis =~ /This\ prints:\n\n(.*)\z/msx;
    $expected //= q{};
    $expected =~ s/^[ ]{4}//gmsx;
    $expected =~ s/\s+\z/\n/msx;
    is( $output, $expected, 'synopsis output matches the POD' );
    done_testing;
};

# Given Changes, when read in either distribution layout, then it names this version.
my $changes = "$Bin/../Changes";
ok( -f $changes, 'Changes exists' );
( my $version = $Math::RiceMath::AeroBasic::VERSION ) =~ s/\Av//msx;
like( slurp($changes), qr/(?<![\w.])v?\Q$version\E(?![\w.])/msx, 'Changes names this version' );

sub slurp {
    my ($path) = @_;
    open my $fh, '<', $path or croak "$path: $!";
    local $/ = undef;
    my $content = <$fh>;
    close $fh or croak "close: $!";
    return $content;
}
done_testing;
1;
