package Math::RiceMath::AeroBasic::Measured;
use strict;
use warnings;
use Carp                  qw(carp croak);
use Scalar::Util          qw(blessed looks_like_number);
use FFI::Platypus::Buffer qw(scalar_to_buffer);
use Math::RiceMath::AeroBasic::Error;

# Functions with a measured form: the _propagate exports of the C library.
my %form = map { $_ => 1 } qw(
    naca4_thickness naca4_camber naca4_surface naca4_thickness_max
    joukowski_point joukowski_lift joukowski_cp elliptic_wing
    naca5_constants naca5_camber naca5_surface thin_naca4 thin_naca4_fourier
    thwaites_lambda thwaites_l_cb thwaites_h_cb kp_delta_star_ratio kp_theta_ratio
    kp_wall_shear_parameter head_h1_cb head_entrainment_f_cb ludwieg_tillmann_cf
    naca5_reflex_camber naca5_reflex_surface naca6_mean_line naca6_mean_line_g_h
    mach_from_impact_pressure cas_from_mach tas_from_cas total_temperature
);
my %exact      = map { $_ => 1 } qw(te designation n);
my %native     = ();
my $note_fn    = undef;
my $infinity   = 9**9**9;
my $shape_text = 'an argument is a number or a { value => ..., std_dev => ... } record';

sub base_name {
    my ($name) = @_;
    my ($base) = $name =~ /\A (.+?) (?: _f32 )? \z/msx;
    return $base;
}

sub has_form {
    my ($name) = @_;
    return exists $form{ base_name($name) };
}

sub fail {
    my ( $status, $field, $reason ) = @_;
    my $detail = Math::RiceMath::AeroBasic::FFI->new;
    $detail->field($field);
    $detail->reason($reason);
    Math::RiceMath::AeroBasic::Error->throw( $status, $detail );
    return;
}

sub is_number {
    my ($v) = @_;
    return defined $v && !ref $v && looks_like_number($v) && $v == $v && abs($v) != $infinity;
}

sub is_uncertain {
    my ($v) = @_;
    return 0 if !blessed $v;
    return $v->isa('Math::RiceMath::Uncertain') || ref($v) =~ /(?: \A | :: ) Uncertain \z/msx;
}

# Reads one measured argument: gives (value, std_dev).
sub measured_argument {
    my ( $param, $arg ) = @_;
    if ( !ref $arg ) {
        fail( 1, $param, $shape_text ) if !defined $arg || !looks_like_number($arg);
        return ( $arg, 0 );
    }
    fail( 9, $param,
        'a RiceMath Uncertain object loses its correlations: pass { value => ..., std_dev => ... } records'
    ) if is_uncertain($arg);
    fail( 1, $param, $shape_text )
        if ref $arg ne 'HASH'
        || !defined $arg->{value}
        || ref $arg->{value}
        || !looks_like_number( $arg->{value} );
    my $sd = defined $arg->{std_dev} ? $arg->{std_dev} : 0;
    fail( 8, 'std_dev', 'the standard deviation is negative or not finite' )
        if !is_number($sd) || $sd < 0;
    return ( $arg->{value}, $sd );
}

# A C library without a measured export throws LibraryNotFound, the class of a missing library.
sub too_old {
    my ($symbol) = @_;
    my $reason = 'the installed C library is too old for measured values; '
        . 'measured values need a C library newer than 0.1.2';
    croak bless {
        message   => "$symbol: $reason",
        field     => $symbol,
        reason    => $reason,
        kind      => 0,
        kind_name => 'ok',
        },
        'Math::RiceMath::AeroBasic::Error::LibraryNotFound';
}

# Looks up one export; a missing export throws too_old, a missing library keeps its own error.
sub lookup {
    my ( $symbol, $args, $ret ) = @_;
    my $ffi = Math::RiceMath::AeroBasic::FFI::instance();
    my $fn  = eval { $ffi->function( $symbol => $args => $ret ) };
    too_old($symbol) if !$fn;
    return $fn;
}

sub native_function {
    my ( $base, $real, $lead, $tail ) = @_;
    my $suffix = $real eq 'float' ? '_f32' : q{};
    my $key    = "$base$suffix/$lead/$tail";
    return $native{$key} //= do {
        my @types = ( ('sint32') x $lead, "${real}[]", "${real}[]", 'opaque' );
        push @types, $base eq 'thin_naca4_fourier' ? 'uint32' : 'sint32' if $tail;
        lookup( "rm_aerobasic_${base}_propagate$suffix",
            [ @types, 'opaque', 'opaque', 'detail' ], 'sint32' );
    };
}

sub note_text {
    my ($note) = @_;
    $note_fn //= lookup( 'rm_aero_basic_note_text', ['uint32'], 'string' );
    return $note_fn->call($note) // 'no standard deviation is available';
}

sub decode_output {
    my ( $real,  $out,    $grad, $n, $j ) = @_;
    my ( $osize, $letter, $width ) = $real eq 'float' ? ( 16, 'f<', 4 ) : ( 24, 'd<', 8 );
    my ( $value, $sd,     $note )  = unpack "$letter $letter L<", substr $out, $osize * $j, $osize;
    my @gradient = unpack "$letter*", substr $grad, $width * $n * $j, $width * $n;
    return ( $value, $sd, $note, \@gradient );
}

# Splits the arguments: exact choices before the first measured one, measured ones, exact after.
sub read_arguments {
    my ( $names, $args ) = @_;
    my %read = ( lead => [], tail => [], values => [], sds => [], inputs => [] );
    for my $i ( 0 .. $#{$names} ) {
        my ( $param, $arg ) = ( $names->[$i], $args->[$i] );
        if ( $exact{$param} ) {
            fail( 1, $param, 'an exact argument must be a plain number' ) if !is_number($arg);
            push @{ $read{ @{ $read{values} } ? 'tail' : 'lead' } }, $arg;
            next;
        }
        my ( $v, $s ) = measured_argument( $param, $arg );
        push @{ $read{values} }, $v;
        push @{ $read{sds} },    $s;
        push @{ $read{inputs} }, $param;
    }
    return \%read;
}

sub call {
    my ( $name, $real, $names, $fields, $args ) = @_;
    my $base   = base_name($name);
    my $read   = read_arguments( $names, $args );
    my @inputs = @{ $read->{inputs} };
    my $n      = @inputs;
    my $k      = @{$fields} || 1;
    my $osize  = $real eq 'float' ? 16 : 24;
    my $width  = $real eq 'float' ? 4  : 8;
    my $out    = "\0" x ( $osize * $k );
    my $grad   = "\0" x ( $width * $n * $k );
    my ($optr) = scalar_to_buffer($out);
    my ($gptr) = scalar_to_buffer($grad);
    my $detail = Math::RiceMath::AeroBasic::FFI->new;
    my $fn = native_function( $base, $real, scalar @{ $read->{lead} }, scalar @{ $read->{tail} } );
    my $status = $fn->call(
        @{ $read->{lead} },
        $read->{values}, $read->{sds}, undef, @{ $read->{tail} },
        $optr, $gptr, $detail
    );
    Math::RiceMath::AeroBasic::Error->throw( $status, $detail ) if $status;

    my ( %result, %unavailable, @warnings, %seen );
    my @fields = @{$fields} ? @{$fields} : ('value');
    for my $j ( 0 .. $k - 1 ) {
        my ( $value, $sd, $note, $gradient ) = decode_output( $real, $out, $grad, $n, $j );
        my $kind  = $note & 255;
        my $field = $fields[$j];
        if ( $kind == 2 ) {
            $unavailable{$field} = note_text($note);
            $result{$field}      = { value => undef, std_dev => undef, gradient => undef };
            next;
        }
        if ( $kind == 1 ) {
            my $input = $inputs[ ( ( $note >> 8 ) & 255 ) - 1 ] // q{};
            push @warnings, { kind => 'near_limit', input => $input, output => $field };
            if ( !$seen{$input}++ ) {
                carp
                    "near_limit: $input is within 2 standard deviations of a limit or a seam ($base)";
            }
        }
        $result{$field} = { value => $value, std_dev => $sd, gradient => $gradient };
    }
    fail( 10, q{}, $unavailable{ $fields[0] } ) if keys %unavailable == $k;
    my $answer = @{$fields} ? \%result : $result{value};
    $answer->{warnings}    = \@warnings;
    $answer->{unavailable} = \%unavailable;
    return $answer;
}
1;
__END__
=head1 NAME

Math::RiceMath::AeroBasic::Measured - Measured-input calls of the Perl binding

=head1 DESCRIPTION

Used by the function bindings only after the plain path finds a reference argument.
Measured values need a C library newer than 0.1.2; an older library throws LibraryNotFound.
Reads records with C<value> and C<std_dev> keys and plain numbers in the plain
argument order, calls the C<_propagate> export of the C library with independent inputs,
and returns C<value>, C<std_dev> and C<gradient> for each output with C<warnings> and
C<unavailable>. A RiceMath Uncertain object throws BadCorrelation. A negative or
nonfinite C<std_dev> throws BadStdDev. A call without any available output throws
Unavailable.

=cut
