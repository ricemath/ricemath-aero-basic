using System.Globalization;
using System.Runtime.InteropServices;
using System.Text;

namespace RiceMath.AeroBasic;

/// <summary>A measured number: a value and its standard deviation. The standard deviation has the unit of the value.</summary>
/// <param name="Value">The nominal value.</param>
/// <param name="StdDev">The standard deviation. It is 0 for an exact input.</param>
public readonly record struct Measured(double Value, double StdDev)
{
    /// <summary>Gives an exact input: the standard deviation is 0.</summary>
    /// <param name="value">The exact value.</param>
    /// <returns>The measured number.</returns>
    public static Measured Exact(double value) => new(value, 0.0);

    /// <summary>Checks the standard deviation. It must be finite and not negative.</summary>
    /// <exception cref="AeroBasicException">The kind is <see cref="ErrorKind.BadStdDev"/> when it is not.</exception>
    public void Check()
    {
        if (!(StdDev >= 0.0) || double.IsInfinity(StdDev))
        {
            throw AeroBasicException.Make(
                ErrorKind.BadStdDev,
                "bad_std_dev",
                new ErrorDetail(0, "std_dev", "the standard deviation is negative or not finite", null, null, null, null, StdDev));
        }
    }

    /// <inheritdoc />
    public override string ToString() => string.Create(CultureInfo.InvariantCulture, $"{Value:R} ± {StdDev:R}");
}

/// <summary>One output of an uncertain call: value, standard deviation, gradient and warnings.</summary>
public sealed class MeasuredOutput
{
    private readonly double value;
    private readonly double stdDev;
    private readonly double[] gradient;
    private readonly string reason;

    internal MeasuredOutput(double value, double stdDev, double[] gradient, IReadOnlyList<string> warnings, string reason)
    {
        this.value = value;
        this.stdDev = stdDev;
        this.gradient = gradient;
        Warnings = warnings;
        this.reason = reason;
    }

    /// <summary>Gets a value that tells whether this output has a standard deviation. When it has none, the reason is in <see cref="UnavailableReason"/>.</summary>
    public bool IsAvailable => reason.Length == 0;

    /// <summary>Gets the reason why the output is unavailable, or an empty text.</summary>
    public string UnavailableReason => reason;

    /// <summary>Gets the value. It has the same bits as the plain result.</summary>
    /// <exception cref="AeroBasicException">The output is unavailable.</exception>
    public double Value => IsAvailable ? value : throw Unavailable();

    /// <summary>Gets the standard deviation of the output.</summary>
    /// <exception cref="AeroBasicException">The output is unavailable.</exception>
    public double StdDev => IsAvailable ? stdDev : throw Unavailable();

    /// <summary>Gets a copy of the gradient: one partial derivative for each input, in the order of the plain function.</summary>
    /// <exception cref="AeroBasicException">The output is unavailable.</exception>
    public double[] Gradient => IsAvailable ? [.. gradient] : throw Unavailable();

    /// <summary>Gets the warnings. A warning is not a failure: the result is complete.</summary>
    public IReadOnlyList<string> Warnings { get; }

    /// <summary>Gives the value, the standard deviation and the warnings as text.</summary>
    /// <returns>The text.</returns>
    public override string ToString()
    {
        if (!IsAvailable)
        {
            return "unavailable: " + reason;
        }

        var text = new StringBuilder(string.Create(CultureInfo.InvariantCulture, $"{value:R} ± {stdDev:R}"));
        foreach (string warning in Warnings)
        {
            text.Append(" (warning: ").Append(warning).Append(')');
        }

        return text.ToString();
    }

    private AeroBasicException Unavailable() =>
        AeroBasicException.Make(ErrorKind.Unavailable, "unavailable", new ErrorDetail(0, string.Empty, reason, null, null, null, null, null));
}

[StructLayout(LayoutKind.Sequential)]
internal struct NativeMeasuredOut
{
    internal double Value;
    internal double StdDev;
    internal uint Note;
    internal uint Reserved;
}

internal static unsafe class Uncertain
{
    internal static void CheckSizes(int values, int stdDevs, int corr, int inputs)
    {
        if (values != inputs)
        {
            throw new ArgumentException($"values holds {inputs} numbers.", "values");
        }

        if (stdDevs != inputs)
        {
            throw new ArgumentException($"stdDevs holds {inputs} numbers.", "stdDevs");
        }

        if (corr != 0 && corr != inputs * inputs)
        {
            throw new ArgumentException($"corr is empty or holds {inputs * inputs} numbers, row by row.", "corr");
        }
    }

    internal static MeasuredOutput[] Collect(ReadOnlySpan<NativeMeasuredOut> raw, ReadOnlySpan<double> grad, int inputs, string[] names)
    {
        var result = new MeasuredOutput[raw.Length];
        for (int i = 0; i < raw.Length; i++)
        {
            uint note = raw[i].Note;
            uint kind = note & 0xff;
            string text = Marshal.PtrToStringUTF8(Native.rm_aero_basic_note_text(note)) ?? string.Empty;
            var warnings = new List<string>();
            string reason = string.Empty;
            if (kind == 1)
            {
                int at = (int)((note >> 8) & 0xff);
                string who = at >= 1 && at <= names.Length ? names[at - 1] : "an input";
                warnings.Add($"near_limit: {who} is within 2 standard deviations of a limit or a seam");
            }
            else if (kind == 2)
            {
                reason = text;
            }

            result[i] = new MeasuredOutput(raw[i].Value, raw[i].StdDev, grad.Slice(i * inputs, inputs).ToArray(), warnings, reason);
        }

        return result;
    }

    internal static double[] Values(ReadOnlySpan<Measured> inputs, bool std)
    {
        var a = new double[inputs.Length];
        for (int i = 0; i < a.Length; i++)
        {
            a[i] = std ? inputs[i].StdDev : inputs[i].Value;
        }

        return a;
    }
}
