using RiceMath.AeroBasic;

namespace RiceMath.AeroBasic.Tests;

/// <summary>The example of csharp/README.md. The page shows its output.</summary>
internal static class ExampleProgram
{
    internal static void Run()
    {
        // A NACA 2412 section: half thickness and camber at 30% of the chord.
        double half = Aero.Naca4Thickness(0.12, 0.3, TrailingEdge.Open);
        Values2<double> camber = Aero.Naca4Camber(0.02, 0.4, 0.3);
        Console.WriteLine($"half thickness: {half:F5}");
        Console.WriteLine($"camber: {camber.V0:F5}, slope: {camber.V1:F5}");

        // An elliptic wing: lift coefficient and induced drag coefficient.
        Values2<double> wing = Aero.EllipticWing(8.0, 2 * Math.PI, 0.05);
        Console.WriteLine($"wing: {wing.V0:F5}, {wing.V1:F5}");

        // The plain functions take SI units: change knots and feet with the unit helpers first.
        double cas = Aero.KnotsToMs(250.0);
        double altitude = Aero.FeetToM(35000.0);
        Console.WriteLine($"true airspeed: {Aero.TasFromCasAtAltitude(cas, altitude):F5} m/s");

        // A bad input throws one exception type.
        try
        {
            Aero.Naca4Camber(-1.0, 0.4, 0.3);
        }
        catch (AeroBasicException error)
        {
            Console.WriteLine($"error kind: {error.Kind}, argument {error.Detail.ArgumentPosition}, field {error.Detail.Field}");
        }
    }
}
