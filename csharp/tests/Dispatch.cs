using System.Globalization;

namespace RiceMath.AeroBasic.Tests;

internal static partial class Dispatch
{
    internal static double[] Call(string name, double[] a, TrailingEdge te, int n, bool small) =>
        small ? Call32(name, a, te, n) : Call64(name, a, te, n);

    internal static double Number(string text) => text switch
    {
        "nan" => double.NaN,
        "inf" => double.PositiveInfinity,
        "-inf" => double.NegativeInfinity,
        _ => double.Parse(text, CultureInfo.InvariantCulture),
    };

    private static double[] Conv(double[] a, double[] witness) => witness.Length == 0 ? (double[])a.Clone() : a;

    private static float[] Conv(double[] a, float[] witness) => witness.Length == 0 ? [.. a.Select(v => (float)v)] : [];

    private static double[] Flat(double[] a) => a;

    private static double[] Flat(float[] a) => [.. a.Select(v => (double)v)];

    private static double[] Flat(double value) => [value];

    private static double[] Flat(float value) => [value];

    private static double[] Flat(IValues values) => values.ToDoubles();
}
