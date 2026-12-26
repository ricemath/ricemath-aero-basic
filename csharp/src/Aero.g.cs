// Public functions. Generated from capi/include/ricemath_aerobasic.h.
using System.Runtime.InteropServices;

namespace RiceMath.AeroBasic;

/// <summary>The functions of the library. Each C function has a static method.</summary>
public static unsafe partial class Aero
{
    /// <summary>Solves a dense system in caller equation units; overwrites a and writes n solution values to out.</summary>
    public static double[] SolveDense(Span<double> a, int n)
    {
        if (n < 0) throw new ArgumentOutOfRangeException(nameof(n), "n must not be negative.");
        var result = new double[n];
        NativeDetail detail = default;
        fixed (double* pA = &MemoryMarshal.GetReference(a), pOut = result)
        {
            int code = Native.rm_aerobasic_solve_dense(pA, (nuint)a.Length, Size(n), pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return result;
        }
    }

    /// <summary>Solves a dense system in caller equation units; overwrites a and writes n solution values to out.</summary>
    public static float[] SolveDense(Span<float> a, int n)
    {
        if (n < 0) throw new ArgumentOutOfRangeException(nameof(n), "n must not be negative.");
        var result = new float[n];
        NativeDetail detail = default;
        fixed (float* pA = &MemoryMarshal.GetReference(a), pOut = result)
        {
            int code = Native.rm_aerobasic_solve_dense_f32(pA, (nuint)a.Length, Size(n), pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return result;
        }
    }

    /// <summary>Writes the half thickness at x to out (1 value).</summary>
    public static double Naca4Thickness(double t, double x, TrailingEdge te)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca4_thickness(t, x, (int)te, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the half thickness at x to out (1 value).</summary>
    public static float Naca4Thickness(float t, float x, TrailingEdge te)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca4_thickness_f32(t, x, (int)te, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes camber and slope at x to out (2 values).</summary>
    public static Values2<double> Naca4Camber(double m, double p, double x)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca4_camber(m, p, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<double>(pOut[0], pOut[1]);
    }

    /// <summary>Writes camber and slope at x to out (2 values).</summary>
    public static Values2<float> Naca4Camber(float m, float p, float x)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca4_camber_f32(m, p, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<float>(pOut[0], pOut[1]);
    }

    /// <summary>Writes xu, yu, xl, yl at x to out (4 values).</summary>
    public static Values4<double> Naca4Surface(double m, double p, double t, double x, TrailingEdge te)
    {
        double* pOut = stackalloc double[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca4_surface(m, p, t, x, (int)te, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<double>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes xu, yu, xl, yl at x to out (4 values).</summary>
    public static Values4<float> Naca4Surface(float m, float p, float t, float x, TrailingEdge te)
    {
        float* pOut = stackalloc float[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca4_surface_f32(m, p, t, x, (int)te, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<float>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes the x and value of the maximum thickness to out (2 values).</summary>
    public static Values2<double> Naca4ThicknessMax(double t, TrailingEdge te)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca4_thickness_max(t, (int)te, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<double>(pOut[0], pOut[1]);
    }

    /// <summary>Writes the x and value of the maximum thickness to out (2 values).</summary>
    public static Values2<float> Naca4ThicknessMax(float t, TrailingEdge te)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca4_thickness_max_f32(t, (int)te, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<float>(pOut[0], pOut[1]);
    }

    /// <summary>Writes the x and y of the mapped point to out (2 values).</summary>
    public static Values2<double> JoukowskiPoint(double mux, double muy, double theta)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_joukowski_point(mux, muy, theta, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<double>(pOut[0], pOut[1]);
    }

    /// <summary>Writes the x and y of the mapped point to out (2 values).</summary>
    public static Values2<float> JoukowskiPoint(float mux, float muy, float theta)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_joukowski_point_f32(mux, muy, theta, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<float>(pOut[0], pOut[1]);
    }

    /// <summary>Writes the lift values to out (3 values).</summary>
    public static Values3<double> JoukowskiLift(double mux, double muy, double alpha)
    {
        double* pOut = stackalloc double[3];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_joukowski_lift(mux, muy, alpha, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values3<double>(pOut[0], pOut[1], pOut[2]);
    }

    /// <summary>Writes the lift values to out (3 values).</summary>
    public static Values3<float> JoukowskiLift(float mux, float muy, float alpha)
    {
        float* pOut = stackalloc float[3];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_joukowski_lift_f32(mux, muy, alpha, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values3<float>(pOut[0], pOut[1], pOut[2]);
    }

    /// <summary>Writes the pressure coefficient to out (1 value).</summary>
    public static double JoukowskiCp(double mux, double muy, double alpha, double theta)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_joukowski_cp(mux, muy, alpha, theta, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the pressure coefficient to out (1 value).</summary>
    public static float JoukowskiCp(float mux, float muy, float alpha, float theta)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_joukowski_cp_f32(mux, muy, alpha, theta, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the three lifting-line results to out (3 values); work has `work_len` entries.</summary>
    public static Values3<double> LiftingLine(double aspectRatio, double taper, double alphaRoot, double washout, double a0, int n, Span<double> work)
    {
        double* pOut = stackalloc double[3];
        NativeDetail detail = default;
        fixed (double* pWork = &MemoryMarshal.GetReference(work))
        {
            int code = Native.rm_aerobasic_lifting_line(aspectRatio, taper, alphaRoot, washout, a0, Size(n), pWork, (nuint)work.Length, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return new Values3<double>(pOut[0], pOut[1], pOut[2]);
        }
    }

    /// <summary>Writes the three lifting-line results to out (3 values); work has `work_len` entries.</summary>
    public static Values3<float> LiftingLine(float aspectRatio, float taper, float alphaRoot, float washout, float a0, int n, Span<float> work)
    {
        float* pOut = stackalloc float[3];
        NativeDetail detail = default;
        fixed (float* pWork = &MemoryMarshal.GetReference(work))
        {
            int code = Native.rm_aerobasic_lifting_line_f32(aspectRatio, taper, alphaRoot, washout, a0, Size(n), pWork, (nuint)work.Length, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return new Values3<float>(pOut[0], pOut[1], pOut[2]);
        }
    }

    /// <summary>Writes the elliptic-wing results to out (2 values).</summary>
    public static Values2<double> EllipticWing(double aspectRatio, double a0, double alpha)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_elliptic_wing(aspectRatio, a0, alpha, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<double>(pOut[0], pOut[1]);
    }

    /// <summary>Writes the elliptic-wing results to out (2 values).</summary>
    public static Values2<float> EllipticWing(float aspectRatio, float a0, float alpha)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_elliptic_wing_f32(aspectRatio, a0, alpha, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<float>(pOut[0], pOut[1]);
    }

    /// <summary>Writes the two NACA 5-digit constants to out (2 values).</summary>
    public static Values2<double> Naca5Constants(double designCl, double p)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_constants(designCl, p, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<double>(pOut[0], pOut[1]);
    }

    /// <summary>Writes the two NACA 5-digit constants to out (2 values).</summary>
    public static Values2<float> Naca5Constants(float designCl, float p)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_constants_f32(designCl, p, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<float>(pOut[0], pOut[1]);
    }

    /// <summary>Writes camber and slope at x to out (2 values).</summary>
    public static Values2<double> Naca5Camber(double designCl, double p, double x)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_camber(designCl, p, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<double>(pOut[0], pOut[1]);
    }

    /// <summary>Writes camber and slope at x to out (2 values).</summary>
    public static Values2<float> Naca5Camber(float designCl, float p, float x)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_camber_f32(designCl, p, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<float>(pOut[0], pOut[1]);
    }

    /// <summary>Writes xu, yu, xl, yl at x to out (4 values).</summary>
    public static Values4<double> Naca5Surface(double designCl, double p, double t, double x, TrailingEdge te)
    {
        double* pOut = stackalloc double[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_surface(designCl, p, t, x, (int)te, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<double>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes xu, yu, xl, yl at x to out (4 values).</summary>
    public static Values4<float> Naca5Surface(float designCl, float p, float t, float x, TrailingEdge te)
    {
        float* pOut = stackalloc float[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_surface_f32(designCl, p, t, x, (int)te, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<float>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes `out_len` nodes as x, y pairs (`2 * out_len` values) to out.</summary>
    public static void Naca4Nodes(double m, double p, double t, TrailingEdge te, Span<double> output)
    {
        NativeDetail detail = default;
        fixed (double* pOutput = &MemoryMarshal.GetReference(output))
        {
            int code = Native.rm_aerobasic_naca4_nodes(m, p, t, (int)te, pOutput, (nuint)(output.Length / 2), &detail);
            AeroBasicException.ThrowIfError(code, in detail);
        }
    }

    /// <summary>Writes `out_len` nodes as x, y pairs (`2 * out_len` values) to out.</summary>
    public static void Naca4Nodes(float m, float p, float t, TrailingEdge te, Span<float> output)
    {
        NativeDetail detail = default;
        fixed (float* pOutput = &MemoryMarshal.GetReference(output))
        {
            int code = Native.rm_aerobasic_naca4_nodes_f32(m, p, t, (int)te, pOutput, (nuint)(output.Length / 2), &detail);
            AeroBasicException.ThrowIfError(code, in detail);
        }
    }

    /// <summary>Solves the panel flow; nodes are x, y pairs, cp has `nodes_len - 1` entries; writes 3 values to out.</summary>
    public static Values3<double> HessSmith(ReadOnlySpan<double> nodes, double alpha, Span<double> work, Span<double> cp)
    {
        if ((nodes.Length & 1) != 0) throw new ArgumentException("nodes holds x and y pairs.", nameof(nodes));
        double* pOut = stackalloc double[3];
        NativeDetail detail = default;
        fixed (double* pNodes = &MemoryMarshal.GetReference(nodes), pWork = &MemoryMarshal.GetReference(work), pCp = &MemoryMarshal.GetReference(cp))
        {
            int code = Native.rm_aerobasic_hess_smith(pNodes, (nuint)(nodes.Length / 2), alpha, pWork, (nuint)work.Length, pCp, (nuint)cp.Length, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return new Values3<double>(pOut[0], pOut[1], pOut[2]);
        }
    }

    /// <summary>Solves the panel flow; nodes are x, y pairs, cp has `nodes_len - 1` entries; writes 3 values to out.</summary>
    public static Values3<float> HessSmith(ReadOnlySpan<float> nodes, float alpha, Span<float> work, Span<float> cp)
    {
        if ((nodes.Length & 1) != 0) throw new ArgumentException("nodes holds x and y pairs.", nameof(nodes));
        float* pOut = stackalloc float[3];
        NativeDetail detail = default;
        fixed (float* pNodes = &MemoryMarshal.GetReference(nodes), pWork = &MemoryMarshal.GetReference(work), pCp = &MemoryMarshal.GetReference(cp))
        {
            int code = Native.rm_aerobasic_hess_smith_f32(pNodes, (nuint)(nodes.Length / 2), alpha, pWork, (nuint)work.Length, pCp, (nuint)cp.Length, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return new Values3<float>(pOut[0], pOut[1], pOut[2]);
        }
    }

    /// <summary>Writes m, k1 and k2/k1 of a reflexed NACA 5-digit mean line to out (3 values).</summary>
    public static Values3<double> Naca5ReflexConstants(int designation)
    {
        double* pOut = stackalloc double[3];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_reflex_constants(designation, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values3<double>(pOut[0], pOut[1], pOut[2]);
    }

    /// <summary>Writes m, k1 and k2/k1 of a reflexed NACA 5-digit mean line to out (3 values).</summary>
    public static Values3<float> Naca5ReflexConstantsF32(int designation)
    {
        float* pOut = stackalloc float[3];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_reflex_constants_f32(designation, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values3<float>(pOut[0], pOut[1], pOut[2]);
    }

    /// <summary>Writes camber and slope of a reflexed NACA 5-digit mean line at x to out (2 values).</summary>
    public static Values2<double> Naca5ReflexCamber(int designation, double designCl, double x)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_reflex_camber(designation, designCl, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<double>(pOut[0], pOut[1]);
    }

    /// <summary>Writes camber and slope of a reflexed NACA 5-digit mean line at x to out (2 values).</summary>
    public static Values2<float> Naca5ReflexCamber(int designation, float designCl, float x)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_reflex_camber_f32(designation, designCl, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<float>(pOut[0], pOut[1]);
    }

    /// <summary>Writes xu, yu, xl, yl of a reflexed NACA 5-digit section at x to out (4 values).</summary>
    public static Values4<double> Naca5ReflexSurface(int designation, double designCl, double t, double x, TrailingEdge te)
    {
        double* pOut = stackalloc double[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_reflex_surface(designation, designCl, t, x, (int)te, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<double>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes xu, yu, xl, yl of a reflexed NACA 5-digit section at x to out (4 values).</summary>
    public static Values4<float> Naca5ReflexSurface(int designation, float designCl, float t, float x, TrailingEdge te)
    {
        float* pOut = stackalloc float[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca5_reflex_surface_f32(designation, designCl, t, x, (int)te, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<float>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes yc and slope of a NACA 6-series mean line at x to out (2 values).</summary>
    public static Values2<double> Naca6MeanLine(double a, double designCl, double x)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_mean_line(a, designCl, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<double>(pOut[0], pOut[1]);
    }

    /// <summary>Writes yc and slope of a NACA 6-series mean line at x to out (2 values).</summary>
    public static Values2<float> Naca6MeanLine(float a, float designCl, float x)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_mean_line_f32(a, designCl, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<float>(pOut[0], pOut[1]);
    }

    /// <summary>Writes g and h of a NACA 6-series mean line to out (2 values).</summary>
    public static Values2<double> Naca6MeanLineGH(double a)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_mean_line_g_h(a, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<double>(pOut[0], pOut[1]);
    }

    /// <summary>Writes g and h of a NACA 6-series mean line to out (2 values).</summary>
    public static Values2<float> Naca6MeanLineGH(float a)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_mean_line_g_h_f32(a, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<float>(pOut[0], pOut[1]);
    }

    /// <summary>Writes the half thickness and slope of a NACA 6-series section at x to out (2 values); family is 63, 64, 65 or 66.</summary>
    public static Values2<double> Naca6Thickness(int family, double t, double x)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_thickness(family, t, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<double>(pOut[0], pOut[1]);
    }

    /// <summary>Writes the half thickness and slope of a NACA 6-series section at x to out (2 values); family is 63, 64, 65 or 66.</summary>
    public static Values2<float> Naca6Thickness(int family, float t, float x)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_thickness_f32(family, t, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values2<float>(pOut[0], pOut[1]);
    }

    /// <summary>Writes x of the maximum thickness of a NACA 6-series family at t = 0.12 to out (1 value).</summary>
    public static double Naca6ThicknessMax(int family)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_thickness_max(family, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes x of the maximum thickness of a NACA 6-series family at t = 0.12 to out (1 value).</summary>
    public static float Naca6ThicknessMaxF32(int family)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_thickness_max_f32(family, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the leading edge radius of a NACA 6-series section to out (1 value).</summary>
    public static double Naca6LeadingEdgeRadius(int family, double t)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_leading_edge_radius(family, t, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the leading edge radius of a NACA 6-series section to out (1 value).</summary>
    public static float Naca6LeadingEdgeRadius(int family, float t)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_leading_edge_radius_f32(family, t, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes xu, yu, xl, yl of a NACA 6-series section at x to out (4 values).</summary>
    public static Values4<double> Naca6Surface(int family, double t, double a, double designCl, double x)
    {
        double* pOut = stackalloc double[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_surface(family, t, a, designCl, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<double>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes xu, yu, xl, yl of a NACA 6-series section at x to out (4 values).</summary>
    public static Values4<float> Naca6Surface(int family, float t, float a, float designCl, float x)
    {
        float* pOut = stackalloc float[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_naca6_surface_f32(family, t, a, designCl, x, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<float>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes the thin-airfoil results to out (4 values).</summary>
    public static Values4<double> ThinNaca4(double m, double p, double alpha)
    {
        double* pOut = stackalloc double[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_thin_naca4(m, p, alpha, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<double>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes the thin-airfoil results to out (4 values).</summary>
    public static Values4<float> ThinNaca4(float m, float p, float alpha)
    {
        float* pOut = stackalloc float[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_thin_naca4_f32(m, p, alpha, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<float>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes Fourier coefficient n to out (1 value).</summary>
    public static double ThinNaca4Fourier(double m, double p, uint n)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_thin_naca4_fourier(m, p, n, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes Fourier coefficient n to out (1 value).</summary>
    public static float ThinNaca4Fourier(float m, float p, uint n)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_thin_naca4_fourier_f32(m, p, n, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the vortex-lattice lift and induced drag to out (2 values); work has `work_len` entries.</summary>
    public static Values2<double> Vlm(double aspectRatio, double taper, double sweep, double alpha, int n, Span<double> work)
    {
        double* pOut = stackalloc double[2];
        NativeDetail detail = default;
        fixed (double* pWork = &MemoryMarshal.GetReference(work))
        {
            int code = Native.rm_aerobasic_vlm(aspectRatio, taper, sweep, alpha, Size(n), pWork, (nuint)work.Length, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return new Values2<double>(pOut[0], pOut[1]);
        }
    }

    /// <summary>Writes the vortex-lattice lift and induced drag to out (2 values); work has `work_len` entries.</summary>
    public static Values2<float> Vlm(float aspectRatio, float taper, float sweep, float alpha, int n, Span<float> work)
    {
        float* pOut = stackalloc float[2];
        NativeDetail detail = default;
        fixed (float* pWork = &MemoryMarshal.GetReference(work))
        {
            int code = Native.rm_aerobasic_vlm_f32(aspectRatio, taper, sweep, alpha, Size(n), pWork, (nuint)work.Length, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return new Values2<float>(pOut[0], pOut[1]);
        }
    }

    /// <summary>Writes the momentum thickness at the last station to out (1 value); x and u have `len` entries.</summary>
    public static double ThwaitesTheta(ReadOnlySpan<double> x, ReadOnlySpan<double> u, int len, double nu)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        fixed (double* pX = &MemoryMarshal.GetReference(x), pU = &MemoryMarshal.GetReference(u))
        {
            int code = Native.rm_aerobasic_thwaites_theta(pX, pU, Size(len), nu, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return pOut[0];
        }
    }

    /// <summary>Writes the momentum thickness at the last station to out (1 value); x and u have `len` entries.</summary>
    public static float ThwaitesTheta(ReadOnlySpan<float> x, ReadOnlySpan<float> u, int len, float nu)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        fixed (float* pX = &MemoryMarshal.GetReference(x), pU = &MemoryMarshal.GetReference(u))
        {
            int code = Native.rm_aerobasic_thwaites_theta_f32(pX, pU, Size(len), nu, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return pOut[0];
        }
    }

    /// <summary>Writes the Thwaites pressure-gradient parameter to out (1 value).</summary>
    public static double ThwaitesLambda(double theta, double nu, double dudx)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_thwaites_lambda(theta, nu, dudx, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Thwaites pressure-gradient parameter to out (1 value).</summary>
    public static float ThwaitesLambda(float theta, float nu, float dudx)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_thwaites_lambda_f32(theta, nu, dudx, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Thwaites shear correlation l to out (1 value).</summary>
    public static double ThwaitesLCb(double lambda)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_thwaites_l_cb(lambda, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Thwaites shear correlation l to out (1 value).</summary>
    public static float ThwaitesLCb(float lambda)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_thwaites_l_cb_f32(lambda, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the shape factor H of the Thwaites method to out (1 value).</summary>
    public static double ThwaitesHCb(double lambda)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_thwaites_h_cb(lambda, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the shape factor H of the Thwaites method to out (1 value).</summary>
    public static float ThwaitesHCb(float lambda)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_thwaites_h_cb_f32(lambda, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the displacement thickness ratio of the quartic profile to out (1 value).</summary>
    public static double KpDeltaStarRatio(double lambda)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_kp_delta_star_ratio(lambda, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the displacement thickness ratio of the quartic profile to out (1 value).</summary>
    public static float KpDeltaStarRatio(float lambda)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_kp_delta_star_ratio_f32(lambda, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the momentum thickness ratio of the quartic profile to out (1 value).</summary>
    public static double KpThetaRatio(double lambda)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_kp_theta_ratio(lambda, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the momentum thickness ratio of the quartic profile to out (1 value).</summary>
    public static float KpThetaRatio(float lambda)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_kp_theta_ratio_f32(lambda, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the wall shear parameter of the quartic profile to out (1 value).</summary>
    public static double KpWallShearParameter(double lambda)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_kp_wall_shear_parameter(lambda, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the wall shear parameter of the quartic profile to out (1 value).</summary>
    public static float KpWallShearParameter(float lambda)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_kp_wall_shear_parameter_f32(lambda, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Head entrainment shape parameter H1 to out (1 value).</summary>
    public static double HeadH1Cb(double h)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_head_h1_cb(h, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Head entrainment shape parameter H1 to out (1 value).</summary>
    public static float HeadH1Cb(float h)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_head_h1_cb_f32(h, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Head entrainment function F to out (1 value).</summary>
    public static double HeadEntrainmentFCb(double h1)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_head_entrainment_f_cb(h1, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Head entrainment function F to out (1 value).</summary>
    public static float HeadEntrainmentFCb(float h1)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_head_entrainment_f_cb_f32(h1, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Ludwieg-Tillmann skin-friction coefficient to out (1 value).</summary>
    public static double LudwiegTillmannCf(double h, double reTheta)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_ludwieg_tillmann_cf(h, reTheta, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Ludwieg-Tillmann skin-friction coefficient to out (1 value).</summary>
    public static float LudwiegTillmannCf(float h, float reTheta)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_ludwieg_tillmann_cf_f32(h, reTheta, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the vortex-lattice lift, induced drag and moment to out (3 values); spacing is 0 (equal) or 1 (cosine), `moment_ref` is x and z (2 values), `camber_slope` has `camber_slope_len` entries (0 for none); work has `work_len` entries.</summary>
    public static Values3<double> VlmGeneral(double aspectRatio, double taper, double sweep, double alpha, int strips, int rows, Spacing spacing, double dihedral, ReadOnlySpan<double> camberSlope, ReadOnlySpan<double> momentRef, Span<double> work)
    {
        if (momentRef.Length != 2) throw new ArgumentException("momentRef holds x and z.", nameof(momentRef));
        double* pOut = stackalloc double[3];
        NativeDetail detail = default;
        fixed (double* pCamberSlope = &MemoryMarshal.GetReference(camberSlope), pMomentRef = &MemoryMarshal.GetReference(momentRef), pWork = &MemoryMarshal.GetReference(work))
        {
            int code = Native.rm_aerobasic_vlm_general(aspectRatio, taper, sweep, alpha, Size(strips), Size(rows), (int)spacing, dihedral, pCamberSlope, (nuint)camberSlope.Length, pMomentRef, pWork, (nuint)work.Length, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return new Values3<double>(pOut[0], pOut[1], pOut[2]);
        }
    }

    /// <summary>Writes the vortex-lattice lift, induced drag and moment to out (3 values); spacing is 0 (equal) or 1 (cosine), `moment_ref` is x and z (2 values), `camber_slope` has `camber_slope_len` entries (0 for none); work has `work_len` entries.</summary>
    public static Values3<float> VlmGeneral(float aspectRatio, float taper, float sweep, float alpha, int strips, int rows, Spacing spacing, float dihedral, ReadOnlySpan<float> camberSlope, ReadOnlySpan<float> momentRef, Span<float> work)
    {
        if (momentRef.Length != 2) throw new ArgumentException("momentRef holds x and z.", nameof(momentRef));
        float* pOut = stackalloc float[3];
        NativeDetail detail = default;
        fixed (float* pCamberSlope = &MemoryMarshal.GetReference(camberSlope), pMomentRef = &MemoryMarshal.GetReference(momentRef), pWork = &MemoryMarshal.GetReference(work))
        {
            int code = Native.rm_aerobasic_vlm_general_f32(aspectRatio, taper, sweep, alpha, Size(strips), Size(rows), (int)spacing, dihedral, pCamberSlope, (nuint)camberSlope.Length, pMomentRef, pWork, (nuint)work.Length, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return new Values3<float>(pOut[0], pOut[1], pOut[2]);
        }
    }

    /// <summary>Writes lift, induced drag and rolling moment to out (3 values); alpha has `alpha_len` station angles; work has `work_len` entries.</summary>
    public static Values3<double> LiftingLineGeneral(double aspectRatio, double taper, ReadOnlySpan<double> alpha, double a0, Span<double> work)
    {
        double* pOut = stackalloc double[3];
        NativeDetail detail = default;
        fixed (double* pAlpha = &MemoryMarshal.GetReference(alpha), pWork = &MemoryMarshal.GetReference(work))
        {
            int code = Native.rm_aerobasic_lifting_line_general(aspectRatio, taper, pAlpha, (nuint)alpha.Length, a0, pWork, (nuint)work.Length, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return new Values3<double>(pOut[0], pOut[1], pOut[2]);
        }
    }

    /// <summary>Writes lift, induced drag and rolling moment to out (3 values); alpha has `alpha_len` station angles; work has `work_len` entries.</summary>
    public static Values3<float> LiftingLineGeneral(float aspectRatio, float taper, ReadOnlySpan<float> alpha, float a0, Span<float> work)
    {
        float* pOut = stackalloc float[3];
        NativeDetail detail = default;
        fixed (float* pAlpha = &MemoryMarshal.GetReference(alpha), pWork = &MemoryMarshal.GetReference(work))
        {
            int code = Native.rm_aerobasic_lifting_line_general_f32(aspectRatio, taper, pAlpha, (nuint)alpha.Length, a0, pWork, (nuint)work.Length, pOut, &detail);
            AeroBasicException.ThrowIfError(code, in detail);
            return new Values3<float>(pOut[0], pOut[1], pOut[2]);
        }
    }

    /// <summary>Writes lift, induced drag and rolling moment to out (3 values); section is called as section(station, angle, context) and returns the section lift; work has `work_len` entries.</summary>
    public static Values3<double> LiftingLineNonlinear(double aspectRatio, double taper, ReadOnlySpan<double> alpha, Func<int, double, double> section, double damping, double tolerance, uint maxSteps, Span<double> work)
    {
        double* pOut = stackalloc double[3];
        NativeDetail detail = default;
        ArgumentNullException.ThrowIfNull(section);
        var state = new CallbackState<double>(section);
        var handle = GCHandle.Alloc(state);
        void* handlePtr = (void*)GCHandle.ToIntPtr(handle);
        delegate* unmanaged[Cdecl]<nuint, double, void*, double> callback = &SectionF64;
        fixed (double* pAlpha = &MemoryMarshal.GetReference(alpha), pWork = &MemoryMarshal.GetReference(work))
        {
            try
            {
                int code = Native.rm_aerobasic_lifting_line_nonlinear(aspectRatio, taper, pAlpha, (nuint)alpha.Length, (nint)callback, (nint)handlePtr, damping, tolerance, maxSteps, pWork, (nuint)work.Length, pOut, &detail);
                state.Rethrow();
                AeroBasicException.ThrowIfError(code, in detail);
                return new Values3<double>(pOut[0], pOut[1], pOut[2]);
            }
            finally { handle.Free(); }
        }
    }

    /// <summary>Writes lift, induced drag and rolling moment to out (3 values); section is called as section(station, angle, context) and returns the section lift; work has `work_len` entries.</summary>
    public static Values3<float> LiftingLineNonlinear(float aspectRatio, float taper, ReadOnlySpan<float> alpha, Func<int, float, float> section, float damping, float tolerance, uint maxSteps, Span<float> work)
    {
        float* pOut = stackalloc float[3];
        NativeDetail detail = default;
        ArgumentNullException.ThrowIfNull(section);
        var state = new CallbackState<float>(section);
        var handle = GCHandle.Alloc(state);
        void* handlePtr = (void*)GCHandle.ToIntPtr(handle);
        delegate* unmanaged[Cdecl]<nuint, float, void*, float> callback = &SectionF32;
        fixed (float* pAlpha = &MemoryMarshal.GetReference(alpha), pWork = &MemoryMarshal.GetReference(work))
        {
            try
            {
                int code = Native.rm_aerobasic_lifting_line_nonlinear_f32(aspectRatio, taper, pAlpha, (nuint)alpha.Length, (nint)callback, (nint)handlePtr, damping, tolerance, maxSteps, pWork, (nuint)work.Length, pOut, &detail);
                state.Rethrow();
                AeroBasicException.ThrowIfError(code, in detail);
                return new Values3<float>(pOut[0], pOut[1], pOut[2]);
            }
            finally { handle.Free(); }
        }
    }

    /// <summary>Writes temperature K, pressure Pa, density kg/m^3 and speed of sound m/s at geopotential altitude h m to out (4 values).</summary>
    public static Values4<double> StandardAtmosphere(double h)
    {
        double* pOut = stackalloc double[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_standard_atmosphere(h, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<double>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes temperature K, pressure Pa, density kg/m^3 and speed of sound m/s at geopotential altitude h m to out (4 values).</summary>
    public static Values4<float> StandardAtmosphere(float h)
    {
        float* pOut = stackalloc float[4];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_standard_atmosphere_f32(h, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return new Values4<float>(pOut[0], pOut[1], pOut[2], pOut[3]);
    }

    /// <summary>Writes the geopotential altitude in m for geometric altitude z m and earth radius r0 m to out (1 value).</summary>
    public static double GeopotentialAltitude(double z, double r0)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_geopotential_altitude(z, r0, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the geopotential altitude in m for geometric altitude z m and earth radius r0 m to out (1 value).</summary>
    public static float GeopotentialAltitude(float z, float r0)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_geopotential_altitude_f32(z, r0, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the geometric altitude in m for geopotential altitude h m and earth radius r0 m to out (1 value).</summary>
    public static double GeometricAltitude(double h, double r0)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_geometric_altitude(h, r0, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the geometric altitude in m for geopotential altitude h m and earth radius r0 m to out (1 value).</summary>
    public static float GeometricAltitude(float h, float r0)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_geometric_altitude_f32(h, r0, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the geopotential altitude in m of the standard pressure p Pa to out (1 value).</summary>
    public static double PressureAltitude(double p)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_pressure_altitude(p, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the geopotential altitude in m of the standard pressure p Pa to out (1 value).</summary>
    public static float PressureAltitude(float p)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_pressure_altitude_f32(p, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the geopotential altitude in m of the standard density rho kg/m^3 to out (1 value).</summary>
    public static double DensityAltitude(double rho)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_density_altitude(rho, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the geopotential altitude in m of the standard density rho kg/m^3 to out (1 value).</summary>
    public static float DensityAltitude(float rho)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_density_altitude_f32(rho, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Prandtl-Glauert corrected value for an incompressible value and a Mach number to out (1 value).</summary>
    public static double PrandtlGlauert(double value, double mach)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_prandtl_glauert(value, mach, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the Prandtl-Glauert corrected value for an incompressible value and a Mach number to out (1 value).</summary>
    public static float PrandtlGlauert(float value, float mach)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_prandtl_glauert_f32(value, mach, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `impact_pressure_gamma` (SI units) to out (1 value).</summary>
    public static double ImpactPressureGamma(double mach, double staticPressure, double gamma)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_impact_pressure_gamma(mach, staticPressure, gamma, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `impact_pressure_gamma` (SI units) to out (1 value).</summary>
    public static float ImpactPressureGamma(float mach, float staticPressure, float gamma)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_impact_pressure_gamma_f32(mach, staticPressure, gamma, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `impact_pressure` (SI units) to out (1 value).</summary>
    public static double ImpactPressure(double mach, double staticPressure)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_impact_pressure(mach, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `impact_pressure` (SI units) to out (1 value).</summary>
    public static float ImpactPressure(float mach, float staticPressure)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_impact_pressure_f32(mach, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `mach_from_impact_pressure_gamma` (SI units) to out (1 value).</summary>
    public static double MachFromImpactPressureGamma(double qc, double staticPressure, double gamma)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_mach_from_impact_pressure_gamma(qc, staticPressure, gamma, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `mach_from_impact_pressure_gamma` (SI units) to out (1 value).</summary>
    public static float MachFromImpactPressureGamma(float qc, float staticPressure, float gamma)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_mach_from_impact_pressure_gamma_f32(qc, staticPressure, gamma, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `mach_from_impact_pressure` (SI units) to out (1 value).</summary>
    public static double MachFromImpactPressure(double qc, double staticPressure)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_mach_from_impact_pressure(qc, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `mach_from_impact_pressure` (SI units) to out (1 value).</summary>
    public static float MachFromImpactPressure(float qc, float staticPressure)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_mach_from_impact_pressure_f32(qc, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `cas_from_mach` (SI units) to out (1 value).</summary>
    public static double CasFromMach(double mach, double staticPressure)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_cas_from_mach(mach, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `cas_from_mach` (SI units) to out (1 value).</summary>
    public static float CasFromMach(float mach, float staticPressure)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_cas_from_mach_f32(mach, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `mach_from_cas` (SI units) to out (1 value).</summary>
    public static double MachFromCas(double cas, double staticPressure)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_mach_from_cas(cas, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `mach_from_cas` (SI units) to out (1 value).</summary>
    public static float MachFromCas(float cas, float staticPressure)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_mach_from_cas_f32(cas, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `tas_from_mach` (SI units) to out (1 value).</summary>
    public static double TasFromMach(double mach, double temperature)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_tas_from_mach(mach, temperature, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `tas_from_mach` (SI units) to out (1 value).</summary>
    public static float TasFromMach(float mach, float temperature)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_tas_from_mach_f32(mach, temperature, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `mach_from_tas` (SI units) to out (1 value).</summary>
    public static double MachFromTas(double tas, double temperature)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_mach_from_tas(tas, temperature, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `mach_from_tas` (SI units) to out (1 value).</summary>
    public static float MachFromTas(float tas, float temperature)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_mach_from_tas_f32(tas, temperature, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `cas_from_tas` (SI units) to out (1 value).</summary>
    public static double CasFromTas(double tas, double staticPressure, double temperature)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_cas_from_tas(tas, staticPressure, temperature, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `cas_from_tas` (SI units) to out (1 value).</summary>
    public static float CasFromTas(float tas, float staticPressure, float temperature)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_cas_from_tas_f32(tas, staticPressure, temperature, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `tas_from_cas` (SI units) to out (1 value).</summary>
    public static double TasFromCas(double cas, double staticPressure, double temperature)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_tas_from_cas(cas, staticPressure, temperature, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `tas_from_cas` (SI units) to out (1 value).</summary>
    public static float TasFromCas(float cas, float staticPressure, float temperature)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_tas_from_cas_f32(cas, staticPressure, temperature, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `eas_from_mach` (SI units) to out (1 value).</summary>
    public static double EasFromMach(double mach, double staticPressure)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_eas_from_mach(mach, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `eas_from_mach` (SI units) to out (1 value).</summary>
    public static float EasFromMach(float mach, float staticPressure)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_eas_from_mach_f32(mach, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `eas_from_tas` (SI units) to out (1 value).</summary>
    public static double EasFromTas(double tas, double density)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_eas_from_tas(tas, density, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `eas_from_tas` (SI units) to out (1 value).</summary>
    public static float EasFromTas(float tas, float density)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_eas_from_tas_f32(tas, density, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `tas_from_eas` (SI units) to out (1 value).</summary>
    public static double TasFromEas(double eas, double density)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_tas_from_eas(eas, density, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `tas_from_eas` (SI units) to out (1 value).</summary>
    public static float TasFromEas(float eas, float density)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_tas_from_eas_f32(eas, density, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `eas_from_cas` (SI units) to out (1 value).</summary>
    public static double EasFromCas(double cas, double staticPressure)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_eas_from_cas(cas, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `eas_from_cas` (SI units) to out (1 value).</summary>
    public static float EasFromCas(float cas, float staticPressure)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_eas_from_cas_f32(cas, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `dynamic_pressure_gamma` (SI units) to out (1 value).</summary>
    public static double DynamicPressureGamma(double mach, double staticPressure, double gamma)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_dynamic_pressure_gamma(mach, staticPressure, gamma, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `dynamic_pressure_gamma` (SI units) to out (1 value).</summary>
    public static float DynamicPressureGamma(float mach, float staticPressure, float gamma)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_dynamic_pressure_gamma_f32(mach, staticPressure, gamma, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `dynamic_pressure` (SI units) to out (1 value).</summary>
    public static double DynamicPressure(double mach, double staticPressure)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_dynamic_pressure(mach, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `dynamic_pressure` (SI units) to out (1 value).</summary>
    public static float DynamicPressure(float mach, float staticPressure)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_dynamic_pressure_f32(mach, staticPressure, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `dynamic_pressure_from_tas` (SI units) to out (1 value).</summary>
    public static double DynamicPressureFromTas(double tas, double density)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_dynamic_pressure_from_tas(tas, density, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `dynamic_pressure_from_tas` (SI units) to out (1 value).</summary>
    public static float DynamicPressureFromTas(float tas, float density)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_dynamic_pressure_from_tas_f32(tas, density, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `compressibility_ratio` (SI units) to out (1 value).</summary>
    public static double CompressibilityRatio(double mach)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_compressibility_ratio(mach, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `compressibility_ratio` (SI units) to out (1 value).</summary>
    public static float CompressibilityRatio(float mach)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_compressibility_ratio_f32(mach, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `total_temperature` (SI units) to out (1 value).</summary>
    public static double TotalTemperature(double staticTemperature, double mach, double recoveryFactor)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_total_temperature(staticTemperature, mach, recoveryFactor, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `total_temperature` (SI units) to out (1 value).</summary>
    public static float TotalTemperature(float staticTemperature, float mach, float recoveryFactor)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_total_temperature_f32(staticTemperature, mach, recoveryFactor, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `static_temperature` (SI units) to out (1 value).</summary>
    public static double StaticTemperature(double totalTemperature, double mach, double recoveryFactor)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_static_temperature(totalTemperature, mach, recoveryFactor, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `static_temperature` (SI units) to out (1 value).</summary>
    public static float StaticTemperature(float totalTemperature, float mach, float recoveryFactor)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_static_temperature_f32(totalTemperature, mach, recoveryFactor, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `knots_to_ms` (SI units) to out (1 value).</summary>
    public static double KnotsToMs(double knots)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_knots_to_ms(knots, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `knots_to_ms` (SI units) to out (1 value).</summary>
    public static float KnotsToMs(float knots)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_knots_to_ms_f32(knots, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `feet_to_m` (SI units) to out (1 value).</summary>
    public static double FeetToM(double feet)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_feet_to_m(feet, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `feet_to_m` (SI units) to out (1 value).</summary>
    public static float FeetToM(float feet)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_feet_to_m_f32(feet, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `impact_pressure_at_altitude` (SI units) to out (1 value).</summary>
    public static double ImpactPressureAtAltitude(double mach, double altitude)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_impact_pressure_at_altitude(mach, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `impact_pressure_at_altitude` (SI units) to out (1 value).</summary>
    public static float ImpactPressureAtAltitude(float mach, float altitude)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_impact_pressure_at_altitude_f32(mach, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `cas_from_mach_at_altitude` (SI units) to out (1 value).</summary>
    public static double CasFromMachAtAltitude(double mach, double altitude)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_cas_from_mach_at_altitude(mach, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `cas_from_mach_at_altitude` (SI units) to out (1 value).</summary>
    public static float CasFromMachAtAltitude(float mach, float altitude)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_cas_from_mach_at_altitude_f32(mach, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `mach_from_cas_at_altitude` (SI units) to out (1 value).</summary>
    public static double MachFromCasAtAltitude(double cas, double altitude)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_mach_from_cas_at_altitude(cas, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `mach_from_cas_at_altitude` (SI units) to out (1 value).</summary>
    public static float MachFromCasAtAltitude(float cas, float altitude)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_mach_from_cas_at_altitude_f32(cas, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `tas_from_mach_at_altitude` (SI units) to out (1 value).</summary>
    public static double TasFromMachAtAltitude(double mach, double altitude)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_tas_from_mach_at_altitude(mach, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `tas_from_mach_at_altitude` (SI units) to out (1 value).</summary>
    public static float TasFromMachAtAltitude(float mach, float altitude)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_tas_from_mach_at_altitude_f32(mach, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `tas_from_cas_at_altitude` (SI units) to out (1 value).</summary>
    public static double TasFromCasAtAltitude(double cas, double altitude)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_tas_from_cas_at_altitude(cas, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `tas_from_cas_at_altitude` (SI units) to out (1 value).</summary>
    public static float TasFromCasAtAltitude(float cas, float altitude)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_tas_from_cas_at_altitude_f32(cas, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `cas_from_tas_at_altitude` (SI units) to out (1 value).</summary>
    public static double CasFromTasAtAltitude(double tas, double altitude)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_cas_from_tas_at_altitude(tas, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `cas_from_tas_at_altitude` (SI units) to out (1 value).</summary>
    public static float CasFromTasAtAltitude(float tas, float altitude)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_cas_from_tas_at_altitude_f32(tas, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `eas_from_cas_at_altitude` (SI units) to out (1 value).</summary>
    public static double EasFromCasAtAltitude(double cas, double altitude)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_eas_from_cas_at_altitude(cas, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `eas_from_cas_at_altitude` (SI units) to out (1 value).</summary>
    public static float EasFromCasAtAltitude(float cas, float altitude)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_eas_from_cas_at_altitude_f32(cas, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `dynamic_pressure_at_altitude` (SI units) to out (1 value).</summary>
    public static double DynamicPressureAtAltitude(double mach, double altitude)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_dynamic_pressure_at_altitude(mach, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `dynamic_pressure_at_altitude` (SI units) to out (1 value).</summary>
    public static float DynamicPressureAtAltitude(float mach, float altitude)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_dynamic_pressure_at_altitude_f32(mach, altitude, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `sutherland_viscosity` (SI units) to out (1 value).</summary>
    public static double SutherlandViscosity(double t, double muRef, double tRef, double s)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_sutherland_viscosity(t, muRef, tRef, s, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `sutherland_viscosity` (SI units) to out (1 value).</summary>
    public static float SutherlandViscosity(float t, float muRef, float tRef, float s)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_sutherland_viscosity_f32(t, muRef, tRef, s, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `kinematic_viscosity` (SI units) to out (1 value).</summary>
    public static double KinematicViscosity(double mu, double density)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_kinematic_viscosity(mu, density, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `kinematic_viscosity` (SI units) to out (1 value).</summary>
    public static float KinematicViscosity(float mu, float density)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_kinematic_viscosity_f32(mu, density, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `reynolds_number` (SI units) to out (1 value).</summary>
    public static double ReynoldsNumber(double density, double speed, double length, double mu)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_reynolds_number(density, speed, length, mu, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `reynolds_number` (SI units) to out (1 value).</summary>
    public static float ReynoldsNumber(float density, float speed, float length, float mu)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_reynolds_number_f32(density, speed, length, mu, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `reynolds_per_length` (SI units) to out (1 value).</summary>
    public static double ReynoldsPerLength(double mach, double staticPressure, double temperature, double mu)
    {
        double* pOut = stackalloc double[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_reynolds_per_length(mach, staticPressure, temperature, mu, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

    /// <summary>Writes the result of `reynolds_per_length` (SI units) to out (1 value).</summary>
    public static float ReynoldsPerLength(float mach, float staticPressure, float temperature, float mu)
    {
        float* pOut = stackalloc float[1];
        NativeDetail detail = default;
        int code = Native.rm_aerobasic_reynolds_per_length_f32(mach, staticPressure, temperature, mu, pOut, &detail);
        AeroBasicException.ThrowIfError(code, in detail);
        return pOut[0];
    }

}
