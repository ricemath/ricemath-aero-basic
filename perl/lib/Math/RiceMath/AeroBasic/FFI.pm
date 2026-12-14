package Math::RiceMath::AeroBasic::FFI;
use strict;
use warnings;
use Carp           qw(croak);
use File::Basename qw(dirname);
use File::Spec;
use FFI::Platypus 2.00;
use FFI::Platypus::Record;
record_layout_1(
    qw(sint32 code uint32 set uint64 expected uint64 found uint64 index
        double expected_value double found_value),
    'string(32)'  => 'field',
    'string(128)' => 'reason'
);
use Math::RiceMath::AeroBasic::Error;
my $ffi;

sub instance {
    return $ffi if $ffi;
    my $root = dirname(
        dirname( dirname( dirname( dirname( dirname( File::Spec->rel2abs(__FILE__) ) ) ) ) ) );
    my $extension = $^O eq 'darwin' ? 'dylib' : 'so';
    my $built     = File::Spec->catfile( $root, 'target', 'release',
        "libricemath_aero_basic_capi.$extension" );
    my $configured = $ENV{RICEMATH_AERO_BASIC_LIB};
    my $path       = defined $configured ? $configured : $built;
    if ( !-f $path ) {
        croak
            bless { message => 'RICEMATH_AERO_BASIC_LIB='
                . ( $configured // '(unset)' )
                . "; repository=$built" },
            'Math::RiceMath::AeroBasic::Error::LibraryNotFound';
    }
    $ffi = FFI::Platypus->new( api => 2, lib => $path );
    $ffi->type( 'record(Math::RiceMath::AeroBasic::FFI)*' => 'detail' );
    return $ffi;
}

sub binding {
    my ( $name, $names, $fields, $real ) = @_;
    my @names = split /[ ]/msx, $names;
    my @types = map {
              $_ eq 'te'                ? 'sint32'
            : $_ eq 'n'                 ? 'size_t'
            : $_ eq 'a' || $_ eq 'work' ? ( "${real}[]", 'size_t' )
            : $real
    } @names;
    my $native;
    return sub {
        croak "$name expects $names" if @_ != @names;
        $native //= instance()
            ->function( "rm_aerobasic_$name", [ @types, "${real}[]", 'detail' ] => 'sint32' );
        my @args;
        my @buffers;
        for my $i ( 0 .. $#names ) {
            my $value = $_[$i];
            if ( $names[$i] eq 'a' || $names[$i] eq 'work' ) {
                croak "$names[$i] must be an array reference" if ref $value ne 'ARRAY';
                my $copy = [ @{$value} ];
                push @buffers, [ $value, $copy ];
                push @args, $copy, scalar @{$copy};
            }
            else { push @args, $value; }
        }
        my $count = $name =~ /\Asolve_dense/msx ? $_[1] : @{$fields} || 1;
        croak 'n must be an integer in 0..100000'
            if $count < 0 || $count > 100_000 || int($count) != $count;
        my @out    = (0) x $count;
        my $detail = Math::RiceMath::AeroBasic::FFI->new;
        my $status = $native->call( @args, \@out, $detail );
        Math::RiceMath::AeroBasic::Error->throw( $status, $detail ) if $status;
        for my $pair (@buffers) { @{ $pair->[0] } = @{ $pair->[1] }; }
        return \@out   if $name =~ /\Asolve_dense/msx;
        return $out[0] if !@{$fields};
        my %result;
        @result{ @{$fields} } = @out;
        return \%result;
    };
}
1;
__END__
=head1 NAME

Math::RiceMath::AeroBasic::FFI - Internal Platypus loader and call adapter

=head1 DESCRIPTION

Loads RICEMATH_AERO_BASIC_LIB when set, otherwise target/release under the
repository root. Uses the C header's caller-owned detail record. Numeric C
outputs are contiguous arrays, adapted to named Perl hashes where appropriate.
Every call owns its detail, output and mutable input storage.

=cut
