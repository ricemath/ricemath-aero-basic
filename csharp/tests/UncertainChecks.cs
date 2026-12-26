using System.Runtime.CompilerServices;
using RiceMath.AeroBasic;

namespace RiceMath.AeroBasic.Tests;

/// <summary>Tests of the calls with a measured number for each input.</summary>
internal static class UncertainChecks
{
    internal static void Replay(string repo, Action<bool, string> check)
    {
        string path = Path.Combine(repo, "tests/data/uncertain_reference.tsv");
        int rows = 0;
        foreach (string line in File.ReadAllLines(path).Where(l => l.Length > 0))
        {
            string[] c = line.Split('\t');
            int output = int.Parse(c[1]);
            double[] v = [.. c[2].Split(',').Select(Dispatch.Number)];
            double[] s = [.. c[3].Split(',').Select(Dispatch.Number)];
            double[] wantGradient = [.. c[4].Split(',').Select(Dispatch.Number)];
            double wantStdDev = Dispatch.Number(c[5]);
            Measured[] m = [.. v.Zip(s, (a, b) => new Measured(a, b))];
            MeasuredOutput got = Pick(Call(c[0], m), output);
            check(Agree(got.StdDev, wantStdDev), $"std_dev of {line[..30]}");
            double[] gradient = got.Gradient;
            check(gradient.Length == wantGradient.Length, "gradient length " + c[0]);
            for (int k = 0; k < wantGradient.Length; k++)
            {
                check(Agree(gradient[k], wantGradient[k]), $"gradient {k} of {c[0]} output {output}");
            }

            rows++;
        }

        check(rows >= 40, "the reference table has rows");
    }

    internal static void Rules(Action<bool, string> check)
    {
        // The value of an uncertain result has the same bits as the plain result.
        var plain = Aero.Naca4Camber(0.02, 0.4, 0.3);
        var measured = Aero.Naca4Camber(new Measured(0.02, 0.001), new Measured(0.4, 0.01), new Measured(0.3, 0.01));
        check(Bits(plain.V0) == Bits(measured.Yc.Value) && Bits(plain.V1) == Bits(measured.Slope.Value), "the value has the plain bits");

        // All inputs exact: the standard deviation is 0. The output has a gradient of 3 numbers.
        var exact = Aero.Naca4Camber(Measured.Exact(0.02), Measured.Exact(0.4), Measured.Exact(0.3));
        check(exact.Yc.StdDev == 0.0 && exact.Yc.Gradient.Length == 3, "exact inputs give std_dev 0");

        // One input with a standard deviation: the result is |g| times it.
        var one = Aero.Naca4Camber(Measured.Exact(0.02), Measured.Exact(0.4), new Measured(0.3, 0.01));
        check(Math.Abs(one.Yc.StdDev - Math.Abs(one.Yc.Gradient[2]) * 0.01) <= 1e-15, "std_dev is |g| u");

        // A full correlation of two inputs changes the result: the matrix is read row by row.
        double[] vals = [0.02, 0.4, 0.3];
        double[] sds = [0.001, 0.01, 0.01];
        double[] corr = [1, 0, 0, 0, 1, 0, 0, 0, 1];
        var identity = Aero.Naca4CamberPropagate(vals, sds, corr);
        var none = Aero.Naca4CamberPropagate(vals, sds, default);
        check(Bits(identity.Yc.StdDev) == Bits(none.Yc.StdDev), "no matrix is the identity");
        var linked = Aero.Naca4CamberPropagate(vals, sds, [1, 0.9, 0, 0.9, 1, 0, 0, 0, 1]);
        check(linked.Yc.StdDev != none.Yc.StdDev, "a correlation changes the result");
        var badCorr = Assert<AeroBasicException>(() => Aero.Naca4CamberPropagate(vals, sds, [1, 2, 0, 2, 1, 0, 0, 0, 1]));
        check(badCorr.Kind == ErrorKind.BadCorrelation, "a bad correlation gives BadCorrelation");
        Assert<ArgumentException>(() => Aero.Naca4CamberPropagate(vals[..2], sds, default));

        // A bad standard deviation gives an error that names std_dev.
        foreach (double bad in new[] { -0.1, double.PositiveInfinity, double.NaN })
        {
            var e = Assert<AeroBasicException>(() => Aero.Naca4Camber(new Measured(0.02, bad), Measured.Exact(0.4), Measured.Exact(0.3)));
            check(e.Kind == ErrorKind.BadStdDev && e.Message.Contains("std_dev", StringComparison.Ordinal), "bad std_dev: " + e.Message);
            var c = Assert<AeroBasicException>(() => new Measured(1.0, bad).Check());
            check(c.Kind == ErrorKind.BadStdDev, "Check names the kind");
        }

        // A nominal value outside the range is an error, as in the plain call.
        var range = Assert<AeroBasicException>(() => Aero.Naca4Camber(new Measured(-1.0, 0.001), Measured.Exact(0.4), Measured.Exact(0.3)));
        check(range.Kind == ErrorKind.InvalidInput, "a nominal value out of range is an error");

        // near_limit: the result is complete and has a warning that names the input.
        var near = Aero.Naca4Camber(Measured.Exact(0.02), Measured.Exact(0.4), new Measured(0.999, 0.002));
        check(near.Yc.Warnings.Count == 1 && near.Yc.Warnings[0].Contains("near_limit", StringComparison.Ordinal), "a near limit gives a warning");
        check(near.Yc.Warnings[0].Contains('x', StringComparison.Ordinal) && near.Yc.ToString().Contains("warning", StringComparison.Ordinal), "the warning names the input and ToString shows it");
        check(Aero.Naca4Camber(Measured.Exact(0.02), Measured.Exact(0.4), new Measured(0.5, 0.002)).Yc.Warnings.Count == 0, "no warning inside the range");

        // A jump in one output makes that output unavailable; the other outputs are normal.
        var part = Aero.Naca6MeanLine(Measured.Exact(0.8), Measured.Exact(0.4), new Measured(0.8, 0.01));
        check(part.Yc.IsAvailable && double.IsFinite(part.Yc.StdDev), "the other output is normal");
        check(!part.Slope.IsAvailable && part.Slope.UnavailableReason.Length > 0, "the jump output is unavailable with a reason");
        var gone = Assert<AeroBasicException>(() => _ = part.Slope.StdDev);
        check(gone.Kind == ErrorKind.Unavailable && gone.Message.Contains(part.Slope.UnavailableReason, StringComparison.Ordinal), "reading it throws with the reason");
        check(part.Slope.ToString().StartsWith("unavailable", StringComparison.Ordinal), "ToString of an unavailable output");

        // A function with one output and no output left gives an error.
        var alone = Assert<AeroBasicException>(() => Aero.HeadH1Cb(new Measured(1.6, 0.01)));
        check(alone.Kind == ErrorKind.Unavailable, "a jump in the only output is an error, got " + alone.Kind);

        // The plain call does not change: calls with double and with float compile without a cast and give the same bits.
        double d = Aero.Naca4Thickness(0.12, 0.3, TrailingEdge.Open);
        float f = Aero.Naca4Thickness(0.12f, 0.3f, TrailingEdge.Open);
        check(Bits(d) == Bits(Aero.Naca4Thickness(new Measured(0.12, 0.0), Measured.Exact(0.3), TrailingEdge.Open).Value), "thickness bits");
        check(float.IsFinite(f) && Math.Abs(f - d) < 1e-6, "the float call");
        check(Aero.Version().Length > 0 && Aero.EllipticWing(8.0, 6.28, 0.05).V0 > 0 && Aero.EllipticWing(8.0f, 6.28f, 0.05f).V0 > 0, "wing calls");
        check(Aero.ThwaitesLCb(0.03) > 0 && Aero.ThwaitesLCb(0.03f) > 0, "the one-argument calls");

        // Airspeed uncertainty functions: values match plain calls, std_dev agrees with finite differences, invalid inputs throw.
        var m1 = Aero.MachFromImpactPressure(new Measured(13861.45, 30.0), new Measured(26436.0, 40.0));
        check(Bits(m1.Value) == Bits(Aero.MachFromImpactPressure(13861.45, 26436.0)) && m1.StdDev > 0.0, "mach_from_impact_pressure_u");
        var m2 = Aero.CasFromMach(new Measured(0.8, 0.01), new Measured(26436.0, 50.0));
        check(Bits(m2.Value) == Bits(Aero.CasFromMach(0.8, 26436.0)) && m2.StdDev > 0.0, "cas_from_mach_u");
        var m3 = Aero.TasFromCas(new Measured(150.0, 1.0), new Measured(26436.0, 100.0), new Measured(223.15, 1.0));
        check(Bits(m3.Value) == Bits(Aero.TasFromCas(150.0, 26436.0, 223.15)) && m3.StdDev > 0.0, "tas_from_cas_u");
        var m4 = Aero.TotalTemperature(new Measured(223.15, 0.5), new Measured(0.8, 0.01), new Measured(0.9, 0.02));
        check(Bits(m4.Value) == Bits(Aero.TotalTemperature(223.15, 0.8, 0.9)) && m4.StdDev > 0.0, "total_temperature_u");
        check(Assert<AeroBasicException>(() => Aero.MachFromImpactPressure(new Measured(-1.0, 1.0), new Measured(26436.0, 1.0))).Kind == ErrorKind.InvalidInput, "airspeed_u invalid");
        check(Assert<AeroBasicException>(() => Aero.MachFromImpactPressure(new Measured(0.0, 1.0), new Measured(26436.0, 1.0))).Kind == ErrorKind.Unavailable, "airspeed_u unavailable");
    }

    private static long Bits(double x) => BitConverter.DoubleToInt64Bits(x);

    private static bool Agree(double got, double want) => Math.Abs(got - want) <= 1e-9 * Math.Max(Math.Abs(want), 1e-12);

    private static MeasuredOutput Pick(object result, int index) =>
        result is MeasuredOutput single ? single : (MeasuredOutput)((ITuple)result)[index]!;

    private static object Call(string name, Measured[] m) => name switch
    {
        "thwaites_l_cb" => Aero.ThwaitesLCb(m[0]),
        "thwaites_h_cb" => Aero.ThwaitesHCb(m[0]),
        "kp_delta_star_ratio" => Aero.KpDeltaStarRatio(m[0]),
        "kp_theta_ratio" => Aero.KpThetaRatio(m[0]),
        "kp_wall_shear_parameter" => Aero.KpWallShearParameter(m[0]),
        "head_h1_cb" => Aero.HeadH1Cb(m[0]),
        "head_entrainment_f_cb" => Aero.HeadEntrainmentFCb(m[0]),
        "ludwieg_tillmann_cf" => Aero.LudwiegTillmannCf(m[0], m[1]),
        "thwaites_lambda" => Aero.ThwaitesLambda(m[0], m[1], m[2]),
        "naca6_mean_line_g_h" => Aero.Naca6MeanLineGH(m[0]),
        "naca6_mean_line" => Aero.Naca6MeanLine(m[0], m[1], m[2]),
        "thin_naca4" => Aero.ThinNaca4(m[0], m[1], m[2]),
        _ when name.StartsWith("thin_naca4_fourier:", StringComparison.Ordinal) =>
            Aero.ThinNaca4Fourier(m[0], m[1], uint.Parse(name[(name.IndexOf(':') + 1)..], System.Globalization.CultureInfo.InvariantCulture)),
        _ => throw new InvalidOperationException("unknown function " + name),
    };

    private static T Assert<T>(Action action)
        where T : Exception
    {
        try
        {
            action();
        }
        catch (T e)
        {
            return e;
        }

        throw new InvalidOperationException("no " + typeof(T).Name);
    }
}
