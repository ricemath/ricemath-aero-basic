Imports System
Imports System.Collections.Generic
Imports System.Globalization
Imports System.IO
Imports System.Linq
Imports System.Reflection
Imports System.Text.RegularExpressions
Imports RiceMath.AeroBasic

' A console test program: the exit code is not zero when a test fails. No test package is used.
' Each test calls the C# assembly from Visual Basic and compares with the data that the C# tests replay.
Module Program
    Private ReadOnly Failures As New List(Of String)
    Private Checks As Integer
    Private Repo As String = ""

    Private Sub Check(ok As Boolean, what As String)
        Checks += 1
        If Not ok Then Failures.Add(what)
    End Sub

    Private Sub Run(name As String, test As Action)
        Try
            test()
        Catch failure As Exception
            Failures.Add(name & ": " & failure.GetType().Name & ": " & failure.Message)
        End Try
    End Sub

    Function Main(args As String()) As Integer
        Repo = FindRepo()
        Run("numbers", AddressOf Numbers)
        Run("single", AddressOf SingleForm)
        Run("array", AddressOf ArrayForm)
        Run("structure", AddressOf StructureForm)
        Run("measured", AddressOf MeasuredForm)
        Run("rejected", AddressOf Rejected)
        Run("page names", AddressOf PageNames)
        For Each failure As String In Failures.Take(40)
            Console.Error.WriteLine("FAIL " & failure)
        Next
        Console.WriteLine("{0} checks, {1} failures", Checks, Failures.Count)
        Return If(Failures.Count = 0, 0, 1)
    End Function

    Private Function FindRepo() As String
        Dim dir As String = AppContext.BaseDirectory
        While dir IsNot Nothing AndAlso Not File.Exists(Path.Combine(dir, "capi/include/ricemath_aerobasic.h"))
            dir = Path.GetDirectoryName(dir)
        End While
        If dir Is Nothing Then Throw New InvalidOperationException("The repository root was not found.")
        Return dir
    End Function

    Private Function Num(text As String) As Double
        Select Case text
            Case "nan" : Return Double.NaN
            Case "inf" : Return Double.PositiveInfinity
            Case "-inf" : Return Double.NegativeInfinity
            Case Else : Return Double.Parse(text, CultureInfo.InvariantCulture)
        End Select
    End Function

    Private Function Rows(path As String, name As String) As List(Of String())
        Dim result As New List(Of String())
        For Each line As String In File.ReadAllLines(System.IO.Path.Combine(Repo, path))
            If line.Length > 0 AndAlso line(0) <> "#"c Then
                Dim cells As String() = line.Split(ControlChars.Tab)
                If cells(0) = name Then result.Add(cells)
            End If
        Next
        Return result
    End Function

    Private Function Args(cell As String) As Double()
        Return cell.Split(","c).Select(AddressOf Num).ToArray()
    End Function

    ' The bound of the C# replay: k * eps * scale, and the second reference when there is one.
    Private Sub Compare(got As Double, row As String(), eps As Double, what As String)
        Dim o As Double = Num(row(6))
        Dim bound As Double = Num(row(8)) * eps * Num(row(7))
        Check(Math.Abs(got - o) <= bound, what & " differs from the reference: " & String.Join(" ", row) & " got " & got.ToString("R", CultureInfo.InvariantCulture))
    End Sub

    ' Form: numbers only (Double in, Double out).
    Private Sub Numbers()
        Dim count As Integer = 0
        For Each r As String() In Rows("tests/fixtures/cases.tsv", "naca4_thickness")
            If r(5) <> "-" Then Continue For
            Dim a As Double() = Args(r(3))
            Dim te As TrailingEdge = If(r(1) = "closed", TrailingEdge.Closed, TrailingEdge.Open)
            Compare(Aero.Naca4Thickness(a(0), a(1), te), r, Math.Pow(2, -52), "naca4_thickness")
            count += 1
        Next
        Check(count > 0, "naca4_thickness has rows")
        For Each r As String() In Rows("tests/fixtures/airspeed.tsv", "mach_from_impact_pressure")
            Dim a As Double() = Args(r(2))
            Dim want As Double = Num(r(3))
            Check(Math.Abs(Aero.MachFromImpactPressure(a(0), a(1)) - want) <= 1.0E-12 * Math.Abs(want) + 1.0E-300, "airspeed: " & String.Join(" ", r))
            count += 1
        Next
    End Sub

    ' Form: Single in, Single out.
    Private Sub SingleForm()
        Dim count As Integer = 0
        For Each r As String() In Rows("tests/fixtures/cases_f32.tsv", "naca4_thickness")
            If r(5) <> "-" Then Continue For
            Dim a As Double() = Args(r(3))
            Dim te As TrailingEdge = If(r(1) = "closed", TrailingEdge.Closed, TrailingEdge.Open)
            Dim y As Single = Aero.Naca4Thickness(CSng(a(0)), CSng(a(1)), te)
            Compare(CDbl(y), r, Math.Pow(2, -23), "naca4_thickness f32")
            count += 1
        Next
        Check(count > 0, "naca4_thickness f32 has rows")
    End Sub

    ' Form: array in, array out. A linear system: the check is the residual of A x = b.
    Private Sub ArrayForm()
        Dim a As Double() = {2.0, 1.0, 5.0, 1.0, 3.0, 10.0}
        Dim x As Double() = Aero.SolveDense(a, 2)
        Check(x.Length = 2, "SolveDense gives 2 numbers")
        Check(Math.Abs(2.0 * x(0) + x(1) - 5.0) < 1.0E-12 AndAlso Math.Abs(x(0) + 3.0 * x(1) - 10.0) < 1.0E-12, "SolveDense residual")
        Dim xs As Double() = {0.0, 0.5, 1.0}
        Dim us As Double() = {1.0, 1.0, 1.0}
        Check(Aero.ThwaitesTheta(xs, us, 3, 0.00001) > 0.0, "ThwaitesTheta is positive")
    End Sub

    ' Form: structure (record struct with V0 and V1).
    Private Sub StructureForm()
        Dim count As Integer = 0
        For Each r As String() In Rows("tests/fixtures/cases.tsv", "naca4_camber")
            If r(5) <> "-" Then Continue For
            Dim a As Double() = Args(r(3))
            Dim v As Values2(Of Double) = Aero.Naca4Camber(a(0), a(1), a(2))
            Compare(If(r(4) = "0", v.V0, v.V1), r, Math.Pow(2, -52), "naca4_camber")
            count += 1
        Next
        Check(count > 0, "naca4_camber has rows")
    End Sub

    ' Form: measured number with a standard deviation.
    Private Sub MeasuredForm()
        Dim count As Integer = 0
        For Each c As String() In Rows("tests/data/uncertain_reference.tsv", "thin_naca4")
            Dim v As Double() = Args(c(2))
            Dim s As Double() = Args(c(3))
            Dim wantGradient As Double() = Args(c(4))
            Dim wantStdDev As Double = Num(c(5))
            Dim result = Aero.ThinNaca4(New Measured(v(0), s(0)), New Measured(v(1), s(1)), New Measured(v(2), s(2)))
            Dim got As MeasuredOutput = CType(CType(result, System.Runtime.CompilerServices.ITuple)(Integer.Parse(c(1), CultureInfo.InvariantCulture)), MeasuredOutput)
            Check(Agree(got.StdDev, wantStdDev), "std_dev of thin_naca4 output " & c(1))
            Dim gradient As Double() = got.Gradient
            Check(gradient.Length = wantGradient.Length, "gradient length")
            For k As Integer = 0 To Math.Min(gradient.Length, wantGradient.Length) - 1
                Check(Agree(gradient(k), wantGradient(k)), "gradient " & k & " output " & c(1))
            Next
            count += 1
        Next
        Check(count > 0, "thin_naca4 has rows")
        For Each c As String() In Rows("tests/data/uncertain_reference.tsv", "thwaites_l_cb")
            Dim v As Double() = Args(c(2))
            Dim s As Double() = Args(c(3))
            Dim got As MeasuredOutput = Aero.ThwaitesLCb(New Measured(v(0), s(0)))
            Check(Agree(got.StdDev, Num(c(5))), "std_dev of thwaites_l_cb")
        Next
        ' All inputs exact: the standard deviation is 0.
        Dim exact = Aero.Naca4Camber(Measured.Exact(0.02), Measured.Exact(0.4), Measured.Exact(0.3))
        Check(exact.Yc.StdDev = 0.0 AndAlso exact.Yc.Gradient.Length = 3, "exact inputs give std_dev 0")
        ' A bad standard deviation names std_dev.
        Dim kind As ErrorKind = ErrorKind.Unavailable
        Try
            Aero.Naca4Camber(New Measured(0.02, -0.1), Measured.Exact(0.4), Measured.Exact(0.3))
        Catch failure As AeroBasicException
            kind = failure.Kind
        End Try
        Check(kind = ErrorKind.BadStdDev, "a negative standard deviation gives BadStdDev")
    End Sub

    Private Function Agree(got As Double, want As Double) As Boolean
        Return Math.Abs(got - want) <= 1.0E-9 * Math.Max(Math.Abs(want), 1.0E-12)
    End Function

    ' A rejected input: the exception has the kind and the field.
    Private Sub Rejected()
        Dim caught As Boolean = False
        Try
            Aero.Naca4Camber(-1.0, 0.4, 0.3)
        Catch failure As AeroBasicException
            caught = True
            Check(failure.Kind = ErrorKind.InvalidInput, "kind is InvalidInput, got " & failure.Kind.ToString())
            Check(failure.Detail.Field = "m", "field is m, got " & failure.Detail.Field)
            Check(failure.Detail.ArgumentPosition = 1, "argument position is 1")
        End Try
        Check(caught, "a negative camber is rejected")
    End Sub

    ' Each function name of the page exists in the assembly.
    Private Sub PageNames()
        Dim text As String = File.ReadAllText(System.IO.Path.Combine(Repo, "vb/README.md"))
        Dim names As New HashSet(Of String)(GetType(Aero).GetMethods(BindingFlags.Public Or BindingFlags.Static).Select(Function(m) m.Name))
        Dim count As Integer = 0
        For Each m As Match In Regex.Matches(text, "(?m)^### `?([A-Za-z0-9]+)`?$")
            Check(names.Contains(m.Groups(1).Value), "the page names a function that the assembly does not have: " & m.Groups(1).Value)
            count += 1
        Next
        Check(count > 50, "the page has a section for each function")
    End Sub
End Module
