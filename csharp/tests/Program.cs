using System.Reflection;
using System.Text.RegularExpressions;
using RiceMath.AeroBasic;
using RiceMath.AeroBasic.Tests;

// A console test program: the exit code is not zero when a test fails. No test package is used.
string repo = FindRepo();
var failures = new List<string>();
int checks = 0;

void Check(bool ok, string what)
{
    checks++;
    if (!ok)
    {
        failures.Add(what);
    }
}

void Run(string name, Action test)
{
    try
    {
        test();
    }
    catch (Exception exception)
    {
        failures.Add($"{name}: {exception.GetType().Name}: {exception.Message}");
    }
}

Run("coverage", Coverage);
Run("replay", Replay);
Run("atmosphere", Atmosphere);
Run("errors", Errors);
Run("callback", Callback);
Run("loader", Loader);
Run("threads", Threads);
Run("uncertain replay", () => UncertainChecks.Replay(repo, Check));
Run("uncertain rules", () => UncertainChecks.Rules(Check));
Run("example", ExampleMatchesPage);

foreach (string failure in failures.Take(40))
{
    Console.Error.WriteLine("FAIL " + failure);
}

Console.WriteLine($"{checks} checks, {failures.Count} failures");
return failures.Count == 0 ? 0 : 1;

static string FindRepo()
{
    string? dir = AppContext.BaseDirectory;
    while (dir is not null && !File.Exists(Path.Combine(dir, "capi/include/ricemath_aerobasic.h")))
    {
        dir = Path.GetDirectoryName(dir);
    }

    return dir ?? throw new InvalidOperationException("The repository root was not found.");
}

static string Pascal(string name) => string.Concat(name.Split('_').Select(p => char.ToUpperInvariant(p[0]) + p[1..]));

void Coverage()
{
    // Every function of the header has a method, or a reason in csharp/README.md.
    string header = File.ReadAllText(Path.Combine(repo, "capi/include/ricemath_aerobasic.h"));
    string readme = File.ReadAllText(Path.Combine(repo, "csharp/README.md"));
    var methods = typeof(Aero).GetMethods(BindingFlags.Public | BindingFlags.Static);
    var names = Regex.Matches(header, @"\b(rm_aerobasic_(\w+))\(")
        .Select(m => m.Groups[2].Value).ToHashSet(StringComparer.Ordinal);
    // The forms of this language come with its own task; require the plain C function.
    bool Deferred(string name) => new[] { "_ratio", "_i64" }.Any(ending =>
        name.EndsWith(ending, StringComparison.Ordinal) && names.Contains(name[..^ending.Length]));
    Check(Deferred("naca4_thickness_ratio") && Deferred("naca4_thickness_i64"), "deferred number forms");
    Check(!Deferred("compressibility_ratio") && !Deferred("unknown_i64") && !Deferred("naca4_thickness_f32"),
        "plain functions and float forms still need coverage");
    Check(readme.Contains("the forms of this language come with its own task", StringComparison.Ordinal),
        "number form reason on user page");
    foreach (Match match in Regex.Matches(header, @"\b(rm_aerobasic_(\w+))\("))
    {
        string cName = match.Groups[1].Value;
        string rest = match.Groups[2].Value;
        if (Deferred(rest))
        {
            continue;
        }
        bool small = rest.EndsWith("_f32", StringComparison.Ordinal);
        string baseName = small ? rest[..^4] : rest;
        var found = methods.Where(m => m.Name == Pascal(baseName) || (small && m.Name == Pascal(baseName) + "F32")).ToList();
        bool typed = found.Any(m => small ? Mentions(m, typeof(float)) : !Mentions(m, typeof(float)) || Mentions(m, typeof(double)));
        bool reason = readme.Contains($"`{cName}`", StringComparison.Ordinal) && Regex.IsMatch(readme, @"(?m)^Not called from C#:.*`" + cName + "`");
        Check(typed || reason, "no method and no named reason for " + cName);
    }
}

static bool Mentions(MethodInfo method, Type type) =>
    method.GetParameters().Any(p => p.ParameterType == type || p.ParameterType.IsGenericType && p.ParameterType.GetGenericArguments().Contains(type))
    || method.ReturnType == type || method.ReturnType.IsGenericType && method.ReturnType.GetGenericArguments().Contains(type);

void Replay()
{
    foreach (bool small in new[] { false, true })
    {
        double eps = small ? Math.Pow(2, -23) : Math.Pow(2, -52);
        foreach (string line in Rows(small ? "tests/fixtures/cases_f32.tsv" : "tests/fixtures/cases.tsv"))
        {
            string[] r = line.Split('\t');
            string[] args = r[3].Split(',');
            double[] a = [.. args.Select(Dispatch.Number)];
            int n = r[1].Contains(':') ? int.Parse(r[1].Split(':')[1]) : 0;
            var te = r[1].StartsWith("closed", StringComparison.Ordinal) ? TrailingEdge.Closed : TrailingEdge.Open;
            try
            {
                double y = Dispatch.Call(r[0], a, te, n, small)[int.Parse(r[4])];
                Check(r[5] == "-", "an error was expected: " + line);
                double o = Dispatch.Number(r[6]);
                double bound = Dispatch.Number(r[8]) * eps * Dispatch.Number(r[7]);
                Check(Math.Abs(y - o) <= bound, $"reference differs: {line} got {y}");
                if (r[9] != "-")
                {
                    double x = Dispatch.Number(r[9]);
                    Check(Math.Abs(y - x) <= bound + Math.Abs(x - o), "second reference differs: " + line);
                }
            }
            catch (AeroBasicException e)
            {
                Check(e.Kind.ToString() == r[5].Split(':')[0], $"wrong error {e.Kind}: {line}");
            }
        }
    }

    foreach (string line in Rows("tests/fixtures/x38_boundary_layer.tsv"))
    {
        string[] r = line.Split('\t');
        double[] a = [.. r[2].Split(',').Select(Dispatch.Number)];
        double want = Dispatch.Number(r[3]);
        foreach (bool small in new[] { false, true })
        {
            double y = Dispatch.Call(r[0], a, TrailingEdge.Open, 0, small)[0];
            Check(Math.Abs(y - want) <= (small ? 1e-4 : 1e-12) * Math.Abs(want), "boundary layer: " + line);
        }
    }

    foreach (string line in Rows("tests/fixtures/airspeed.tsv"))
    {
        string[] r = line.Split('\t');
        double[] a = [.. r[2].Split(',').Select(Dispatch.Number)];
        double want = Dispatch.Number(r[3]);
        double y = Dispatch.Call(r[0], a, TrailingEdge.Open, 0, false)[0];
        Check(Math.Abs(y - want) <= 1e-12 * Math.Abs(want) + 1e-300, "airspeed: " + line + " got " + y);
    }

    var badMach = Assert<AeroBasicException>(() => Aero.ImpactPressure(-1.0, 101325.0));
    Check(badMach.Kind == ErrorKind.InvalidInput && badMach.Detail.ArgumentPosition == 1, "a negative Mach number is rejected");
    Check(Math.Abs(Aero.KnotsToMs(250.0f) - Aero.KnotsToMs(250.0)) < 1e-3, "the float form agrees with the double form");

    foreach (string file in new[] { "naca5_reflexed", "naca6" })
    {
        foreach (string line in Rows($"tests/data/{file}.tsv"))
        {
            string[] r = line.Split('\t');
            double[] a = [.. r[2].Split(',').Select(Dispatch.Number)];
            double want = Dispatch.Number(r[4]);
            foreach (bool small in new[] { false, true })
            {
                double eps = small ? Math.Pow(2, -23) : Math.Pow(2, -52);
                double y = Dispatch.Call(r[0], a, TrailingEdge.Open, 0, small)[int.Parse(r[3])];
                Check(Math.Abs(y - want) <= Dispatch.Number(r[5]) * eps * Math.Max(0.01, Math.Abs(want)), "family: " + line);
            }
        }
    }

    foreach (string line in Rows("tests/data/naca6_thickness.tsv"))
    {
        string[] r = line.Split('\t');
        double[] a = [.. r[2].Split(',').Select(Dispatch.Number)];
        double want = Dispatch.Number(r[4]);
        double tol = Dispatch.Number(r[5]) * 1e-5;
        double y = Aero.Naca6Thickness((int)a[0], a[1] / 100, a[2] / 100).V0;
        Check(Math.Abs(y - want) <= tol, "naca6 thickness: " + line);
        float yf = Aero.Naca6Thickness((int)a[0], (float)(a[1] / 100), (float)(a[2] / 100)).V0;
        Check(Math.Abs(yf - want) <= tol + 1e-6, "naca6 thickness f32: " + line);
    }
    Check(Aero.Naca6ThicknessMax(64) > 0.3, "naca6 thickness max");
    Check(Aero.Naca6LeadingEdgeRadius(63, 0.09) > 0, "naca6 radius");
    Check(Aero.Naca6Surface(64, 0.12, 1.0, 0.4, 0.5).V1 > 0, "naca6 surface");
    var badFamily = Assert<AeroBasicException>(() => Aero.Naca6Thickness(62, 0.12, 0.5));
    Check(badFamily.Kind == ErrorKind.InvalidInput, "an unknown 6-series family is rejected");

    double[] xs = [0, 0.5, 1];
    double[] us = [1, 1, 1];
    Check(Math.Abs(Aero.ThwaitesTheta(xs, us, 3, 1e-5) - Aero.ThwaitesTheta(xs, us, 3, 1e-5)) == 0, "thwaites theta repeats");
    Check(Aero.ThwaitesTheta(xs, us, 3, 1e-5) > 0, "thwaites theta is positive");
}

IEnumerable<string> Rows(string path) =>
    File.ReadAllLines(Path.Combine(repo, path)).Where(l => l.Length > 0 && l[0] != '#' && !l.StartsWith("function\t", StringComparison.Ordinal));

void Atmosphere()
{
    // The reference rows of the 1976 atmosphere, with the bounds of the Rust test.
    static bool Close(double got, double want, double rel, double abs) =>
        Math.Abs(got - want) <= rel * Math.Abs(want) || Math.Abs(got - want) < abs;
    int rows = 0;
    foreach (string line in Rows("tests/fixtures/atmosphere.tsv"))
    {
        string[] r = line.Split('\t');
        double[] a = [.. r[2].Split(',').Select(double.Parse)];
        double want = double.Parse(r[3]);
        bool ok;
        switch (r[0])
        {
            case "standard_atmosphere":
                var air = Aero.StandardAtmosphere(a[0]);
                double[] v = [air.V0, air.V1, air.V2, air.V3];
                ok = Close(v[Array.IndexOf(new[] { "T", "P", "rho", "a" }, r[1])], want, 1e-12, 0.0);
                break;
            case "geopotential_altitude":
                ok = Close(Aero.GeopotentialAltitude(a[0], a[1]), want, 1e-14, 1e-9);
                break;
            case "geometric_altitude":
                ok = Close(Aero.GeometricAltitude(a[0], a[1]), want, 1e-14, 1e-9);
                break;
            case "pressure_altitude":
                ok = Close(Aero.PressureAltitude(a[0]), want, 0.0, 1e-7);
                break;
            case "density_altitude":
                ok = Close(Aero.DensityAltitude(a[0]), want, 0.0, 1e-7);
                break;
            case "prandtl_glauert":
                ok = Close(Aero.PrandtlGlauert(a[0], a[1]), want, 1e-14, 0.0);
                break;
            default:
                throw new InvalidOperationException("unknown function " + r[0]);
        }

        Check(ok, "atmosphere row: " + line);
        rows++;
    }

    Check(rows > 100, "atmosphere rows were read");
    Check(Math.Abs(Aero.StandardAtmosphere(0.0f).V1 - 101325.0f) < 1.0f, "single precision sea level");
    var bad = Assert<AeroBasicException>(() => Aero.StandardAtmosphere(90000.0));
    Check(bad.Kind == ErrorKind.InvalidInput, "an altitude out of range gives InvalidInput, got " + bad.Kind);
}

void Errors()
{
    var e = Assert<AeroBasicException>(() => Aero.Naca4Camber(double.NaN, 0.4, 0.5));
    Check(e.Kind is ErrorKind.NotFinite or ErrorKind.InvalidInput, "a NaN input gives an input error, got " + e.Kind);
    Check(e.Detail.ArgumentPosition == 1, "the argument position is 1, got " + e.Detail.ArgumentPosition);
    Check(e.Detail.Field.Length > 0, "the field is named");
    var bad = Assert<AeroBasicException>(() => Aero.Naca4Camber(-1.0, 0.4, 0.5));
    Check(bad.Kind == ErrorKind.InvalidInput, "an out-of-range input gives InvalidInput, got " + bad.Kind);
    Check(bad.Message.Contains("invalid_input", StringComparison.Ordinal), "the message names the kind: " + bad.Message);
    var singular = Assert<AeroBasicException>(() => Aero.SolveDense([0.0, 0.0, 0.0, 0.0, 0.0, 0.0], 2));
    Check(singular.Kind == ErrorKind.Singular, "a singular system gives Singular, got " + singular.Kind);
    var f32 = Assert<AeroBasicException>(() => Aero.Naca4Camber(float.NaN, 0.4f, 0.5f));
    Check(f32.Kind is ErrorKind.NotFinite or ErrorKind.InvalidInput, "a NaN float input gives an input error");
    Check(Aero.Naca4Camber(0.02, 0.4, 0.5).V0 > 0, "the process goes on after an error");
    Assert<ArgumentException>(() => Aero.VlmGeneral(6.0, 1.0, 0.0, 0.1, 6, 1, Spacing.Equal, 0.0, [], [], new double[42]));
    Check(Aero.Version().Length > 0, "the version is not empty");
}

void Callback()
{
    var boom = new InvalidOperationException("section failed");
    var thrown = Assert<InvalidOperationException>(() =>
        Aero.LiftingLineNonlinear(8.0, 0.4, [0.1], (_, _) => throw boom, 0.1, 1e-6, 10, new double[2]));
    Check(ReferenceEquals(thrown, boom), "the callback exception comes back unchanged");
    var thrown32 = Assert<InvalidOperationException>(() =>
        Aero.LiftingLineNonlinear(8.0f, 0.4f, [0.1f], (_, _) => throw boom, 0.1f, 1e-6f, 10, new float[2]));
    Check(ReferenceEquals(thrown32, boom), "the float callback exception comes back unchanged");
    double[] alpha = [0.1, 0.1, 0.1];
    var linear = Aero.LiftingLineNonlinear(8.0, 0.4, alpha, (_, angle) => 6.0 * angle, 0.5, 1e-9, 200, new double[12]);
    Check(double.IsFinite(linear.V0) && linear.V0 > 0, "the solve with a section function gives a lift");
}

void Loader()
{
    string message = NativeLoader.MissingMessage();
    Check(message.Contains("RICEMATH_AERO_BASIC_LIB", StringComparison.Ordinal), "the message names the variable");
    Check(message.Contains(NativeLoader.ExpectedFileName, StringComparison.Ordinal), "the message names the file");
    Check(NativeLoader.ExpectedFileName.Contains("ricemath_aero_basic_capi", StringComparison.Ordinal), "the file name");
}

void Threads()
{
    var want = Aero.Naca4Surface(0.02, 0.4, 0.12, 0.3, TrailingEdge.Open);
    var bad = new List<string>();
    var workers = Enumerable.Range(0, 4).Select(_ => new Thread(() =>
    {
        for (int i = 0; i < 2000; i++)
        {
            if (Aero.Naca4Surface(0.02, 0.4, 0.12, 0.3, TrailingEdge.Open) != want)
            {
                lock (bad)
                {
                    bad.Add("a thread got another result");
                }

                return;
            }

            try
            {
                Aero.Naca4Camber(double.NaN, 0.4, 0.5);
            }
            catch (AeroBasicException)
            {
            }
        }
    })).ToList();
    workers.ForEach(w => w.Start());
    workers.ForEach(w => w.Join());
    Check(bad.Count == 0, string.Join(",", bad));
}

void ExampleMatchesPage()
{
    string readme = File.ReadAllText(Path.Combine(repo, "csharp/README.md"));
    var block = Regex.Match(readme, "<!-- expected output of C# example -->\\r?\\n```text\\r?\\n(.*?)```", RegexOptions.Singleline);
    Check(block.Success, "the page has the expected output of the example");
    var writer = new StringWriter();
    var saved = Console.Out;
    Console.SetOut(writer);
    try
    {
        ExampleProgram.Run();
    }
    finally
    {
        Console.SetOut(saved);
    }

    Check(writer.ToString().ReplaceLineEndings("\n") == block.Groups[1].Value.ReplaceLineEndings("\n"), "the example output differs from the page: " + writer);
}

static T Assert<T>(Action action)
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
