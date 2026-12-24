package Math::RiceMath::AeroBasic::Error;
use strict;
use warnings;
use Carp   qw(croak);
use Encode qw(decode);
## no critic (Modules::ProhibitMultiplePackages) -- ABI error subclasses share this implementation.
use overload q{""} => sub { $_[0]->{message} }, fallback => 1;

my @classes = qw(Ok InvalidInput NotFinite NotConverged Singular NullPointer Panic UnknownError
    BadStdDev BadCorrelation Unavailable);
my @kinds = qw(ok invalid_input not_finite not_converged singular null_pointer panic unknown_error
    bad_std_dev bad_correlation unavailable);

sub throw {
    my ( $class, $status, $detail ) = @_;
    my $kind  = $status & 255;
    my %error = (
        status    => $status,
        kind      => $kind,
        kind_name => $kinds[$kind],
        position  => $status >> 8,
        field     => $detail->field,
        reason    => $detail->reason
    );
    for my $name (qw(field reason)) {
        $error{$name} =~ s/\x00 .* \z//msx;
        $error{$name} = decode( 'UTF-8', $error{$name} );
    }
    my $bit = 1;
    for my $name (qw(expected found index expected_value found_value)) {
        $error{$name} = $detail->$name() if $detail->set & $bit;
        $bit *= 2;
    }
    $error{message} = "$error{kind_name}: $error{field}: $error{reason}";
    my $target = $class . q{::} . $classes[$kind];
    croak bless \%error, $target;
}
my $stash = \%Math::RiceMath::AeroBasic::Error::;
for my $name (
    qw(status kind kind_name field reason position expected found index expected_value found_value))
{
    $stash->{$name} = sub { return $_[0]->{$name}; };
}

package Math::RiceMath::AeroBasic::Error::InvalidInput;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';

package Math::RiceMath::AeroBasic::Error::NotFinite;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';

package Math::RiceMath::AeroBasic::Error::NotConverged;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';

package Math::RiceMath::AeroBasic::Error::Singular;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';

package Math::RiceMath::AeroBasic::Error::NullPointer;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';

package Math::RiceMath::AeroBasic::Error::Panic;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';

package Math::RiceMath::AeroBasic::Error::UnknownError;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';

package Math::RiceMath::AeroBasic::Error::BadStdDev;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';

package Math::RiceMath::AeroBasic::Error::BadCorrelation;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';

package Math::RiceMath::AeroBasic::Error::Unavailable;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';

package Math::RiceMath::AeroBasic::Error::LibraryNotFound;
use parent -norequire, 'Math::RiceMath::AeroBasic::Error';
1;
__END__
=head1 NAME

Math::RiceMath::AeroBasic::Error - Caller-owned C error details

=head1 DESCRIPTION

Exceptions expose status, kind, kind_name, field, reason and position accessors.
The expected, found, index, expected_value and found_value accessors return
undef unless the corresponding C detail set bit is present. Stringification
returns the message. Measured calls add the BadStdDev, BadCorrelation and Unavailable
classes (kinds 8, 9 and 10). The internal throw method constructs the matching subclass.
LibraryNotFound reports the configured and repository library paths.

=cut
