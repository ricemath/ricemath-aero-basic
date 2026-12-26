package Math::RiceMath::AeroBasic::FFI;
use strict;
use warnings;
use Carp qw(croak);
use FFI::Platypus 2.00;
use Math::RiceMath::AeroBasic::Measured;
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
    my $path = Math::RiceMath::AeroBasic::library_path();
    $ffi = FFI::Platypus->new( api => 2, lib => $path );
    $ffi->type( 'record(Math::RiceMath::AeroBasic::FFI)*' => 'detail' );
    return $ffi;
}

my %buffer_names = map { $_ => 1 } qw(a work nodes cp out xs us alphas camber_slope moment_ref);

sub is_buffer {
    my ($name) = @_;
    return exists $buffer_names{$name};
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
            push @buffers, [ $value, $copy ] if $name =~ /\A (?: a | work | cp | out ) \z/msx;
            push @args,    $copy;
            push @args,    $length if $name ne 'xs' && $name ne 'moment_ref';
        }
        else { push @args, $value; }
    }
    return ( \@args, \@buffers );
}

sub check_theta_lengths {
    my ( $name, $values ) = @_;
    return if $name !~ /\A thwaites_theta/msx;
    my ( $x, $u ) = @{$values};
    return if ref $x ne 'ARRAY' || ref $u ne 'ARRAY';
    return if @{$x} == @{$u};
    my $detail = Math::RiceMath::AeroBasic::FFI->new;
    $detail->field('x');
    $detail->reason('x and u need the same length, at least 2');
    Math::RiceMath::AeroBasic::Error->throw( 257, $detail );
    return;
}

sub argument_type {
    my ( $name, $arg, $real ) = @_;
    my %fixed = (
        te          => 'sint32',
        designation => 'sint32',
        family      => 'sint32',
        spacing     => 'sint32',
        strips      => 'size_t',
        rows        => 'size_t',
        max_steps   => 'uint32',
        context     => 'opaque',
        xs          => "${real}[]",
        moment_ref  => "${real}[]",
        section     => "(size_t,$real,opaque)->$real",
    );
    return $fixed{$arg}                                              if exists $fixed{$arg};
    return $name =~ /\A thin_naca4_fourier/msx ? 'uint32' : 'size_t' if $arg eq 'n';
    return ( "${real}[]", 'size_t' )                                 if is_buffer($arg);
    return $real;
}

# An exception in the callback must not cross the C call: it gives NaN, and the
# library answers with its not_finite error.
sub guarded_section {
    my ($curve) = @_;
    croak 'section must be a code reference' if ref $curve ne 'CODE';
    my $failed = 0;
    return instance()->closure(
        sub {
            return 'NaN' + 0 if $failed;
            my $y = eval { $curve->( $_[0] + 1, $_[1] ) };
            if ( !defined $y || ref $y || $y != $y ) { $failed = 1; return 'NaN' + 0; }
            return $y;
        }
    );
}

sub binding {
    my ( $name, $names, $fields, $real ) = @_;
    my @names = split /[ ]/msx, $names;
    my $nodes = $name =~ /\A naca4_nodes/msx;
    my $dense = $name =~ /\A solve_dense/msx;
    my @types = map { argument_type( $name, $_, $real ) } @names;
    my @tail  = $nodes ? ('detail') : ( "${real}[]", 'detail' );
    my $native;
    return sub {
        croak "$name expects $names" if @_ != @names;
        for my $arg (@_) {
            next if !ref $arg;
            return Math::RiceMath::AeroBasic::Measured::call( $name, $real, \@names, $fields, \@_ )
                if Math::RiceMath::AeroBasic::Measured::has_form($name);
            last;
        }
        $native //= instance()->function( "rm_aerobasic_$name", [ @types, @tail ] => 'sint32' );
        check_theta_lengths( $name, \@_ );
        my @values = @_;
        for my $i ( 0 .. $#names ) {
            next if $names[$i] ne 'section';
            $values[$i] = guarded_section( $values[$i] );
        }
        my ( $args, $buffers ) = call_arguments( \@names, \@values );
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

Uses the main module to find a configured, Alien, share, system or repository
library. Uses the C header's caller-owned detail record. Numeric C
outputs are contiguous arrays, adapted to named Perl hashes where appropriate.
Every call owns its detail, output and mutable input storage.

=cut
