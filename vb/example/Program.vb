Imports System
Imports RiceMath.AeroBasic

Module Program
    Sub Main()
        ' A NACA 2412 section: half thickness and camber at 30% of the chord.
        Dim half As Double = Aero.Naca4Thickness(0.12, 0.3, TrailingEdge.Open)
        Dim camber As Values2(Of Double) = Aero.Naca4Camber(0.02, 0.4, 0.3)
        Console.WriteLine("half thickness: {0:F5}", half)
        Console.WriteLine("camber: {0:F5}, slope: {1:F5}", camber.V0, camber.V1)

        ' An elliptic wing: lift coefficient and induced drag coefficient.
        Dim wing As Values2(Of Double) = Aero.EllipticWing(8.0, 2 * Math.PI, 0.05)
        Console.WriteLine("wing: {0:F5}, {1:F5}", wing.V0, wing.V1)

        ' The plain functions take SI units: change knots and feet with the unit helpers first.
        Dim cas As Double = Aero.KnotsToMs(250.0)
        Dim altitude As Double = Aero.FeetToM(35000.0)
        Console.WriteLine("true airspeed: {0:F5} m/s", Aero.TasFromCasAtAltitude(cas, altitude))

        ' A bad input throws one exception type.
        Try
            Aero.Naca4Camber(-1.0, 0.4, 0.3)
        Catch failure As AeroBasicException
            Console.WriteLine("error kind: {0}, argument {1}, field {2}", failure.Kind, failure.Detail.ArgumentPosition, failure.Detail.Field)
        End Try
    End Sub
End Module
