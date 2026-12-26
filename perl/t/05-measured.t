package main;
use strict;
use warnings;
use Test2::V0;
use Carp                      qw(croak);
use FindBin                   qw($Bin);
use Math::RiceMath::AeroBasic qw(
    naca4_thickness naca4_camber thin_naca4 thin_naca4_fourier naca6_mean_line
    naca6_mean_line_g_h thwaites_l_cb thwaites_h_cb kp_delta_star_ratio kp_theta_ratio
    kp_wall_shear_parameter head_h1_cb head_entrainment_f_cb ludwieg_tillmann_cf
    thwaites_lambda naca4_thickness_f32 solve_dense
    mach_from_impact_pressure cas_from_mach tas_from_cas total_temperature
);

my $native_lib = eval { Math::RiceMath::AeroBasic::library_path() };
if ( !$native_lib ) {
    die "no C library (RICEMATH_AERO_BASIC_REQUIRE is set)\n" if $ENV{RICEMATH_AERO_BASIC_REQUIRE};
    plan( skip_all => 'no C library: set RICEMATH_AERO_BASIC_LIB' );
}

# The measured exports are newer than the C library 0.1.2. Where the library lacks them, the
# measured parts are skipped with the reason; in the repository checkout (RICEMATH_AERO_BASIC_REQUIRE
# set) nothing is skipped and a missing export is a failure.
my $measured_ok  = eval { naca4_thickness( { value => 0.12, std_dev => 0.004 }, 0.3, 1 ); 1 };
my $measured_why = $measured_ok ? q{} : "the C library is too old for measured values: $@";
ok( $measured_ok, 'the C library has the measured exports' )
    if $ENV{RICEMATH_AERO_BASIC_REQUIRE};
my $skip_measured = !$measured_ok && !$ENV{RICEMATH_AERO_BASIC_REQUIRE};

sub warnings_of {
    my ($code) = @_;
    my @seen;
    local $SIG{__WARN__} = sub { push @seen, $_[0] };
    my $result = $code->();
    return ( $result, @seen );
}

sub error_of {
    my ($code) = @_;
    my $ok = eval { $code->(); 1 };
    return $ok ? undef : $@;
}

sub same_bits {
    my ( $got, $want ) = @_;
    return pack( 'd<', $got ) eq pack( 'd<', $want );
}

sub near {
    my ( $got, $want ) = @_;
    return abs( $got - $want ) <= 1e-9 * ( abs($want) > 1e-12 ? abs($want) : 1e-12 );
}

# Given the existing plain-call contract, when numbers and bad inputs are passed, then the results
# and the errors are the same as before.
is( ref( naca4_thickness( 0.12, 0.3, 1 ) ), q{},    'a plain call returns a number' );
is( ref( naca4_camber( 0.02, 0.4, 0.3 ) ),  'HASH', 'a plain call returns a hash' );
ok( !exists naca4_camber( 0.02, 0.4, 0.3 )->{warnings}, 'a plain hash has no measured keys' );
isa_ok(
    error_of( sub { naca4_thickness( -1, 0.3, 1 ) } ),
    ['Math::RiceMath::AeroBasic::Error::InvalidInput'],
    'a plain bad input still throws'
);
like( error_of( sub { naca4_thickness( 0.12, 0.3 ) } ), qr/expects/msx, 'arity error text' );

# Given the reference rows, when measured hashes are passed, then the nominal bits match the plain
# call, and std_dev and gradient agree with the reference.
my %plain = (
    thwaites_l_cb           => sub { thwaites_l_cb( $_[0] ) },
    thwaites_h_cb           => sub { thwaites_h_cb( $_[0] ) },
    kp_delta_star_ratio     => sub { kp_delta_star_ratio( $_[0] ) },
    kp_theta_ratio          => sub { kp_theta_ratio( $_[0] ) },
    kp_wall_shear_parameter => sub { kp_wall_shear_parameter( $_[0] ) },
    head_h1_cb              => sub { head_h1_cb( $_[0] ) },
    head_entrainment_f_cb   => sub { head_entrainment_f_cb( $_[0] ) },
    ludwieg_tillmann_cf     => sub { ludwieg_tillmann_cf(@_) },
    thwaites_lambda         => sub { thwaites_lambda(@_) },
    thin_naca4              => sub { thin_naca4(@_) },
    naca6_mean_line         => sub { naca6_mean_line(@_) },
    naca6_mean_line_g_h     => sub { naca6_mean_line_g_h( $_[0] ) },
);
my %fields = (
    thin_naca4          => [qw(alpha_l0 cl cm_le cm_c4)],
    naca6_mean_line     => [qw(yc slope)],
    naca6_mean_line_g_h => [qw(g h)],
);
my $tsv = "$Bin/../../tests/data/uncertain_reference.tsv";

SKIP: {
    skip( $measured_why, 1 ) if $skip_measured;

    sub read_lines {
        my ($path) = @_;
        open my $fh, '<', $path or croak "$path: $!";
        my @lines = <$fh>;
        close $fh or croak "close: $!";
        return @lines;
    }
SKIP: {
        skip 'no reference file', 1 if !-f $tsv;
        my $rows = 0;
        for my $line ( read_lines($tsv) ) {
            chomp $line;
            my ( $name, $out, $v, $s, $g, $sd ) = split /\t/msx, $line;
            my @v    = split /,/msx, $v;
            my @s    = split /,/msx, $s;
            my @want = split /,/msx, $g;
            my $n    = 0;
            ( $name, $n ) = split /:/msx, $name if $name =~ /:/msx;
            my @records = map { { value => $v[$_], std_dev => $s[$_] } } 0 .. $#v;
            my ( $got, $call, $field );

            if ( $name eq 'thin_naca4_fourier' ) {
                ( $got, ) = warnings_of( sub { thin_naca4_fourier( @records, $n ) } );
                $call = thin_naca4_fourier( @v, $n );
            }
            else {
                ( $got, ) = warnings_of( sub { $plain{$name}->(@records) } );
                $call = $plain{$name}->(@v);
            }
            if ( ref $call eq 'HASH' ) {
                $field = $fields{$name}[$out];
                $got   = $got->{$field};
                $call  = $call->{$field};
            }
            ok( same_bits( $got->{value}, $call ),
                "$name row $rows: nominal bits equal the plain call" );
            ok( near( $got->{std_dev}, $sd ), "$name row $rows: std_dev agrees" );
            my $all = 1;
            for my $i ( 0 .. $#want ) { $all &&= near( $got->{gradient}[$i], $want[$i] ); }
            ok( $all, "$name row $rows: gradient agrees" );
            $rows++;
        }
        ok( $rows > 20, 'the reference rows were replayed' );
    }

    # Given mixed numbers and zero deviations, when called, then exact inputs give zero deviation.
    {
        my $r = naca4_thickness( 0.12, 0.3, 1 );
        my ($m) = warnings_of( sub { naca4_thickness( { value => 0.12, std_dev => 0 }, 0.3, 1 ) } );
        ok( same_bits( $m->{value}, $r ), 'zero deviation keeps the nominal bits' );
        is( $m->{std_dev},              0, 'an exact input gives zero deviation' );
        is( scalar @{ $m->{gradient} }, 2, 'the gradient has one entry for each measured input' );
        my ($k) = warnings_of( sub { naca4_thickness( { value => 0.12 }, 0.3, 1 ) } );
        is( $k->{std_dev}, 0, 'a missing std_dev is exact' );
        my ($f)
            = warnings_of(
            sub { naca4_thickness_f32( { value => 0.12, std_dev => 0.004 }, 0.3, 1 ) } );
        ok( $f->{std_dev} > 0, 'the f32 form gives a deviation' );
    }

    # Given invalid measured inputs, when called, then the errors name the reason.
    {
        my $e
            = error_of(
            sub { naca4_thickness( bless( {}, 'Math::RiceMath::Uncertain' ), 0.3, 1 ) } );
        isa_ok(
            $e,
            ['Math::RiceMath::AeroBasic::Error::BadCorrelation'],
            'an Uncertain object is rejected'
        );
        like( $e->reason, qr/correlations/msx, 'the reason names the lost correlations' );
        for my $bad ( -1, 'nan', 'inf', '-inf' ) {
            my $d
                = error_of( sub { naca4_thickness( { value => 0.12, std_dev => $bad }, 0.3, 1 ) } );
            isa_ok(
                $d,
                ['Math::RiceMath::AeroBasic::Error::BadStdDev'],
                "std_dev $bad is rejected"
            );
            is( $d->field, 'std_dev', 'the field is std_dev' );
        }
        my $p = error_of( sub { naca4_thickness( { value => -1, std_dev => 0.01 }, 0.3, 1 ) } );
        isa_ok(
            $p,
            ['Math::RiceMath::AeroBasic::Error::InvalidInput'],
            'an invalid nominal point keeps the core error'
        );
        isa_ok(
            error_of( sub { naca4_thickness( 0.12, 0.3, { value => 1 } ) } ),
            ['Math::RiceMath::AeroBasic::Error::InvalidInput'],
            'an exact argument must be a plain number'
        );
        isa_ok(
            error_of( sub { naca4_thickness( [1], 0.3, 1 ) } ),
            ['Math::RiceMath::AeroBasic::Error::InvalidInput'],
            'a list is not a measured value'
        );
    }

   # Given an input near a limit, when called, then the full result comes with a near_limit warning.
    {
        my ( $r, @w )
            = warnings_of( sub { naca4_thickness( 0.12, { value => 0.99, std_dev => 0.01 }, 1 ) } );
        ok( defined $r->{value},                           'the full result is returned' );
        ok( ( grep { /near_limit/msx && /\bx\b/msx } @w ), 'carp names near_limit and the input' );
        is( $r->{warnings}[0]{input}, 'x', 'the warning record names the input' );
    }

    # Given a corner, when called, then a warning is given and the deviation is finite.
    {
        my ( $r, @w ) = warnings_of( sub { thwaites_l_cb( { value => 0, std_dev => 0.004 } ) } );
        ok( ( grep {/near_limit/msx} @w ), 'a corner warns near_limit' );
        ok( $r->{std_dev} >= 0 && $r->{std_dev} == $r->{std_dev},
            'the corner deviation is finite' );
        my ( $z, ) = warnings_of( sub { thwaites_l_cb( { value => 0, std_dev => 0 } ) } );
        is( $z->{std_dev}, 0, 'a zero-step zero-deviation corner gives zero' );
    }

    # Given a jump, when every output is lost, then the call throws Unavailable.
    {
        my $e = error_of( sub { head_h1_cb( { value => 1.6, std_dev => 0.01 } ) } );
        isa_ok(
            $e,
            ['Math::RiceMath::AeroBasic::Error::Unavailable'],
            'a jump with no output throws'
        );
        ok( length $e->reason, 'the reason is given' );
    }

}

# Given a function without a measured form, when a record is passed, then the plain path decides.
ok( error_of( sub { solve_dense( { value => 1 }, 1 ) } ), 'solve_dense has no measured form' );

# Given the four uncertain airspeed functions, when called with measured records, then values match plain and bad inputs throw.
{
    my $m1 = mach_from_impact_pressure( { value => 13861.45, std_dev => 30.0 },
        { value => 26436.0, std_dev => 40.0 } );
    is( $m1->{value},
        mach_from_impact_pressure( 13861.45, 26436.0 ),
        'mach_from_impact_pressure_u value'
    );
    ok( $m1->{std_dev} > 0, 'mach_from_impact_pressure_u std_dev' );
    my $m2
        = cas_from_mach( { value => 0.8, std_dev => 0.01 }, { value => 26436.0, std_dev => 50.0 } );
    is( $m2->{value}, cas_from_mach( 0.8, 26436.0 ), 'cas_from_mach_u value' );
    ok( $m2->{std_dev} > 0, 'cas_from_mach_u std_dev' );
    my $m3 = tas_from_cas(
        { value => 150.0,   std_dev => 1.0 },
        { value => 26436.0, std_dev => 100.0 },
        { value => 223.15,  std_dev => 1.0 }
    );
    is( $m3->{value}, tas_from_cas( 150.0, 26436.0, 223.15 ), 'tas_from_cas_u value' );
    ok( $m3->{std_dev} > 0, 'tas_from_cas_u std_dev' );
    my $m4 = total_temperature(
        { value => 223.15, std_dev => 0.5 },
        { value => 0.8,    std_dev => 0.01 },
        { value => 0.9,    std_dev => 0.02 }
    );
    is( $m4->{value}, total_temperature( 223.15, 0.8, 0.9 ), 'total_temperature_u value' );
    ok( $m4->{std_dev} > 0, 'total_temperature_u std_dev' );
    ok( error_of(
            sub {
                mach_from_impact_pressure( { value => -1.0, std_dev => 1.0 },
                    { value => 26436.0, std_dev => 1.0 } );
            }
        ),
        'mach_from_impact_pressure_u rejects invalid input'
    );
    isa_ok(
        error_of(
            sub {
                mach_from_impact_pressure( { value => 0.0, std_dev => 1.0 },
                    { value => 26436.0, std_dev => 1.0 } );
            }
        ),
        ['Math::RiceMath::AeroBasic::Error::Unavailable'],
        'mach_from_impact_pressure_u Mach 0 throws Unavailable'
    );
}

done_testing;
1;
