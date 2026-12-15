package main;
use strict;
use warnings;
use Carp    qw(croak);
use Cwd     qw(abs_path);
use FindBin qw($Bin);
use Test2::V0;

plan( skip_all => 'repository checkout required' ) if !-e "$Bin/../../.git";

my $root        = abs_path("$Bin/../..");
my $doc         = slurp("$root/docs/perl.md");
my $script_path = "$root/perl/examples/example.pl";

# Given the example script, when it runs, then its output equals the text block after the marker.
my $marker = '<!-- expected output of perl/examples/example.pl -->';
my ($after) = $doc =~ /\Q$marker\E\n\n```text\n(.*?)```/msx;
ok( defined $after, 'the document has the marker and a text block' ) or bail_out('no marker');
my $got = capture( $^X, "-I$root/perl/lib", $script_path );
is( $? >> 8, 0, 'the example exits 0' );
my @want = split /\n/msx, $after;
my @have = split /\n/msx, $got;

for my $i ( 0 .. ( @want > @have ? $#want : $#have ) ) {
    is( $have[$i], $want[$i], 'output line ' . ( $i + 1 ) . ' equals the document' );
}

# Given the document, when the perl block is read, then it equals the script.
my ($block) = $doc =~ /\#\#\ Quick\ start\n.*?```perl\n(.*?)```/msx;
is( $block, slurp($script_path), 'the perl block equals the script' );

# Given the module, when @EXPORT_OK is read, then every function has its own section with 7 fields.
require lib;
lib->import("$root/perl/lib");
require Math::RiceMath::AeroBasic;
my @names = @Math::RiceMath::AeroBasic::EXPORT_OK;
ok( scalar @names, 'EXPORT_OK is not empty' );
my %seen;
my @fields = ( 'In plain words', 'Call', 'Inputs', 'Result', 'Errors', 'Example', 'Method' );

for my $name (@names) {
    ok( index( $doc, "`$name`" ) >= 0, "the document names $name" );
    ( my $base = $name ) =~ s/_f32\z//msx;
    next if $seen{$base}++;
    my ($section) = $doc =~ /^\#\#\#\ `\Q$base\E`\n(.*?)(?=^\#\#)/msx;
    ok( defined $section, "$base has its own section" ) or next;
    for my $field (@fields) {
        ok( index( $section, "**$field:**" ) >= 0, "$base has the field $field" );
    }
    ok( index( $section, '| Name | Type | Unit | Meaning | Limits |' ) >= 0,
        "$base has an inputs table" );
}

# Given the document, when read, then it has the user-page marker and no internal text.
ok( index( $doc, '<!-- user-page -->' ) >= 0, 'the document has the user-page marker' );
my ($body) = $doc =~ /\A(.*?)^\#\#\ Technical\ notes/msx;
for my $word ( 'Status', 'Why this route', 'Lint and tests', 'PLAN.md', 'dev-0', 'mutants',
    'fixture' )
{
    ok( index( $body, $word ) < 0, "the document does not contain $word" );
}

sub capture {
    my @cmd = @_;
    open my $pipe, '-|', @cmd or croak "run: $!";
    local $/ = undef;
    my $text = <$pipe>;
    close $pipe or $! and croak "close: $!";
    return $text;
}

sub slurp {
    my ($path) = @_;
    open my $fh, '<', $path or croak "$path: $!";
    local $/ = undef;
    my $text = <$fh>;
    close $fh or croak "close: $!";
    return $text;
}

done_testing;

1;
