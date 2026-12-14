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

sub is_buffer {
    my ($name) = @_;
    return $name =~ /\A (?: a | work | nodes | cp | out ) \z/msx;
}

sub call_arguments {
    my ( $names, $values ) = @_;
    my ( @args, @buffers );
    for my $i ( 0 .. $#{$names} ) {
        my ( $name, $value ) = ( $names->[$i], $values->[$i] );
        if ( is_buffer($name) ) {
            croak "$name must be an array reference" if ref $value ne 'ARRAY';
            my $copy   = [ @{$value} ];
            my $length = @{$copy};
            if ( $name eq 'nodes' || $name eq 'out' ) {
                croak "$name must contain x, y pairs" if $length % 2;
                $length /= 2;
            }
            push @buffers, [ $value, $copy ] if $name ne 'nodes';
            push @args, $copy, $length;
        }
        else { push @args, $value; }
    }
    return ( \@args, \@buffers );
}

sub binding {
    my ( $name, $names, $fields, $real ) = @_;
    my @names = split /[ ]/msx, $names;
    my $nodes = $name =~ /\A naca4_nodes/msx;
    my $dense = $name =~ /\A solve_dense/msx;
    my @types = map {
              $_ eq 'te'    ? 'sint32'
            : $_ eq 'n'     ? ( $name =~ /\A thin_naca4_fourier/msx ? 'uint32' : 'size_t' )
            : is_buffer($_) ? ( "${real}[]", 'size_t' )
            : $real
    } @names;
    my @tail = $nodes ? ('detail') : ( "${real}[]", 'detail' );
    my $native;
    return sub {
        croak "$name expects $names" if @_ != @names;
        $native //= instance()->function( "rm_aerobasic_$name", [ @types, @tail ] => 'sint32' );
        my ( $args, $buffers ) = call_arguments( \@names, \@_ );
        my $count = $dense ? $_[1] : @{$fields} || 1;
        croak 'n must be an integer in 0..100000'
            if $count < 0 || $count > 100_000 || int($count) != $count;
        my @out    = (0) x $count;
        my $detail = Math::RiceMath::AeroBasic::FFI->new;
        my @output = $nodes ? () : ( \@out );
        my $status = $native->call( @{$args}, @output, $detail );
        Math::RiceMath::AeroBasic::Error->throw( $status, $detail ) if $status;
        for my $pair ( @{$buffers} ) { @{ $pair->[0] } = @{ $pair->[1] }; }
        return $_[-1]  if $nodes;
        return \@out   if $dense;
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
