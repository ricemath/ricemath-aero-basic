using System.Text;

namespace RiceMath.AeroBasic;

/// <summary>The kind of an error of the C library.</summary>
public enum ErrorKind
{
    /// <summary>An input is out of range or has a wrong size.</summary>
    InvalidInput = 1,

    /// <summary>An input or a result is not a finite number.</summary>
    NotFinite = 2,

    /// <summary>An iteration did not converge.</summary>
    NotConverged = 3,

    /// <summary>A linear system is singular.</summary>
    Singular = 4,

    /// <summary>A required pointer was null.</summary>
    NullPointer = 5,

    /// <summary>The library stopped on an internal fault.</summary>
    Panic = 6,

    /// <summary>The library gave a kind that this binding does not know.</summary>
    UnknownError = 7,

    /// <summary>A standard deviation is negative, infinite or not a number.</summary>
    BadStdDev = 8,

    /// <summary>A correlation matrix is not valid.</summary>
    BadCorrelation = 9,

    /// <summary>An output of an uncertain call has no standard deviation.</summary>
    Unavailable = 10,
}

/// <summary>The fields of the error detail of the C library. A field that the library did not set is null.</summary>
/// <param name="ArgumentPosition">The one-based position of the argument at fault, or 0.</param>
/// <param name="Field">The name of the field at fault, or an empty text.</param>
/// <param name="Reason">The reason, or an empty text.</param>
/// <param name="Expected">The expected count or size.</param>
/// <param name="Found">The count or size that was found.</param>
/// <param name="Index">The index of the value at fault.</param>
/// <param name="ExpectedValue">The expected number.</param>
/// <param name="FoundValue">The number that was found.</param>
public readonly record struct ErrorDetail(
    int ArgumentPosition,
    string Field,
    string Reason,
    ulong? Expected,
    ulong? Found,
    ulong? Index,
    double? ExpectedValue,
    double? FoundValue);

/// <summary>The one exception of this library. It names the error kind and holds the fields of the C error detail.</summary>
public sealed class AeroBasicException : Exception
{
    internal AeroBasicException(ErrorKind kind, string kindName, ErrorDetail detail)
        : base(Describe(kindName, detail))
    {
        Kind = kind;
        Detail = detail;
    }

    /// <summary>Gets the kind of the error.</summary>
    public ErrorKind Kind { get; }

    /// <summary>Gets the fields of the C error detail.</summary>
    public ErrorDetail Detail { get; }

    internal static AeroBasicException Make(ErrorKind kind, string kindName, ErrorDetail detail) =>
        new(kind, kindName, detail);

    internal static unsafe void ThrowIfError(int code, in NativeDetail detail)
    {
        if (code == 0)
        {
            return;
        }

        int raw = Aero.KindOf(code);
        var kind = raw is >= 1 and <= 10 ? (ErrorKind)raw : ErrorKind.UnknownError;
        fixed (NativeDetail* d = &detail)
        {
            var info = new ErrorDetail(
                code >> 8,
                Text(d->Field, 32),
                Text(d->Reason, 128),
                (d->Set & 1u) != 0 ? d->Expected : null,
                (d->Set & 2u) != 0 ? d->Found : null,
                (d->Set & 4u) != 0 ? d->Index : null,
                (d->Set & 8u) != 0 ? d->ExpectedValue : null,
                (d->Set & 16u) != 0 ? d->FoundValue : null);
            throw new AeroBasicException(kind, raw switch
            {
                8 => "bad_std_dev",
                9 => "bad_correlation",
                10 => "unavailable",
                _ => Aero.KindName(code),
            }, info);
        }
    }

    private static unsafe string Text(byte* start, int size)
    {
        int length = 0;
        while (length < size && start[length] != 0)
        {
            length++;
        }

        return Encoding.UTF8.GetString(start, length);
    }

    private static string Describe(string kindName, ErrorDetail d)
    {
        var text = new StringBuilder(kindName);
        if (d.ArgumentPosition != 0)
        {
            text.Append(", argument ").Append(d.ArgumentPosition);
        }

        if (d.Field.Length != 0)
        {
            text.Append(", field ").Append(d.Field);
        }

        if (d.Reason.Length != 0)
        {
            text.Append(": ").Append(d.Reason);
        }

        return text.ToString();
    }
}
