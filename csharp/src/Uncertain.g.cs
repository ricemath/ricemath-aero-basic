// Uncertain calls. Generated from capi/include/ricemath_aero_basic_uncertain.h.
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace RiceMath.AeroBasic;

internal static unsafe partial class Native
{
    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial nint rm_aero_basic_note_text(uint note);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_l_cb_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_h_cb_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kp_delta_star_ratio_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kp_theta_ratio_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kp_wall_shear_parameter_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_head_h1_cb_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_head_entrainment_f_cb_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_ludwieg_tillmann_cf_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_lambda_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_joukowski_cp_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thin_naca4_fourier_propagate(double* values, double* stdDevs, double* corr, uint n, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_thickness_propagate(double* values, double* stdDevs, double* corr, int te, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_camber_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_surface_propagate(double* values, double* stdDevs, double* corr, int te, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_thickness_max_propagate(double* values, double* stdDevs, double* corr, int te, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_joukowski_point_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_joukowski_lift_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_elliptic_wing_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_constants_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_camber_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_surface_propagate(double* values, double* stdDevs, double* corr, int te, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_reflex_camber_propagate(int designation, double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_reflex_surface_propagate(int designation, double* values, double* stdDevs, double* corr, int te, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_mean_line_g_h_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_mean_line_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thin_naca4_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_impact_pressure_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_cas_from_mach_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_cas_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

    [LibraryImport(Native.Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_total_temperature_propagate(double* values, double* stdDevs, double* corr, NativeMeasuredOut* output, double* outGrad, NativeDetail* detail);

}

/// <content>Calls with a measured number for each input.</content>
public static unsafe partial class Aero
{
    /// <summary>Propagates uncertainty through <c>thwaites_l_cb</c>. 1 output(s), 1 input(s): lambda.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput ThwaitesLCbPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 1);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[1];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_thwaites_l_cb_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 1, ["lambda"]);
        return r[0];
    }

    /// <summary>Gives <c>thwaites_l_cb</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="lambda">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput ThwaitesLCb(Measured lambda)
    {
        ReadOnlySpan<Measured> inputs = [lambda];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return ThwaitesLCbPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>thwaites_h_cb</c>. 1 output(s), 1 input(s): lambda.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput ThwaitesHCbPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 1);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[1];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_thwaites_h_cb_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 1, ["lambda"]);
        return r[0];
    }

    /// <summary>Gives <c>thwaites_h_cb</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="lambda">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput ThwaitesHCb(Measured lambda)
    {
        ReadOnlySpan<Measured> inputs = [lambda];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return ThwaitesHCbPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>kp_delta_star_ratio</c>. 1 output(s), 1 input(s): lambda.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput KpDeltaStarRatioPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 1);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[1];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_kp_delta_star_ratio_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 1, ["lambda"]);
        return r[0];
    }

    /// <summary>Gives <c>kp_delta_star_ratio</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="lambda">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput KpDeltaStarRatio(Measured lambda)
    {
        ReadOnlySpan<Measured> inputs = [lambda];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return KpDeltaStarRatioPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>kp_theta_ratio</c>. 1 output(s), 1 input(s): lambda.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput KpThetaRatioPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 1);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[1];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_kp_theta_ratio_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 1, ["lambda"]);
        return r[0];
    }

    /// <summary>Gives <c>kp_theta_ratio</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="lambda">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput KpThetaRatio(Measured lambda)
    {
        ReadOnlySpan<Measured> inputs = [lambda];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return KpThetaRatioPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>kp_wall_shear_parameter</c>. 1 output(s), 1 input(s): lambda.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput KpWallShearParameterPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 1);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[1];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_kp_wall_shear_parameter_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 1, ["lambda"]);
        return r[0];
    }

    /// <summary>Gives <c>kp_wall_shear_parameter</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="lambda">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput KpWallShearParameter(Measured lambda)
    {
        ReadOnlySpan<Measured> inputs = [lambda];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return KpWallShearParameterPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>head_h1_cb</c>. 1 output(s), 1 input(s): h.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput HeadH1CbPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 1);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[1];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_head_h1_cb_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 1, ["h"]);
        return r[0];
    }

    /// <summary>Gives <c>head_h1_cb</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="h">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput HeadH1Cb(Measured h)
    {
        ReadOnlySpan<Measured> inputs = [h];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return HeadH1CbPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>head_entrainment_f_cb</c>. 1 output(s), 1 input(s): h1.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput HeadEntrainmentFCbPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 1);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[1];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_head_entrainment_f_cb_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 1, ["h1"]);
        return r[0];
    }

    /// <summary>Gives <c>head_entrainment_f_cb</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="h1">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput HeadEntrainmentFCb(Measured h1)
    {
        ReadOnlySpan<Measured> inputs = [h1];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return HeadEntrainmentFCbPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>ludwieg_tillmann_cf</c>. 1 output(s), 2 input(s): h, re_theta.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput LudwiegTillmannCfPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 2);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[2];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_ludwieg_tillmann_cf_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 2, ["h", "re_theta"]);
        return r[0];
    }

    /// <summary>Gives <c>ludwieg_tillmann_cf</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="h">measured input</param>
    /// <param name="reTheta">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput LudwiegTillmannCf(Measured h, Measured reTheta)
    {
        ReadOnlySpan<Measured> inputs = [h, reTheta];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return LudwiegTillmannCfPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>thwaites_lambda</c>. 1 output(s), 3 input(s): theta, nu, dudx.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput ThwaitesLambdaPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[3];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_thwaites_lambda_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["theta", "nu", "dudx"]);
        return r[0];
    }

    /// <summary>Gives <c>thwaites_lambda</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="theta">measured input</param>
    /// <param name="nu">measured input</param>
    /// <param name="dudx">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput ThwaitesLambda(Measured theta, Measured nu, Measured dudx)
    {
        ReadOnlySpan<Measured> inputs = [theta, nu, dudx];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return ThwaitesLambdaPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>joukowski_cp</c>. 1 output(s), 4 input(s): mux, muy, alpha, theta.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput JoukowskiCpPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 4);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[4];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_joukowski_cp_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 4, ["mux", "muy", "alpha", "theta"]);
        return r[0];
    }

    /// <summary>Gives <c>joukowski_cp</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="mux">measured input</param>
    /// <param name="muy">measured input</param>
    /// <param name="alpha">measured input</param>
    /// <param name="theta">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput JoukowskiCp(Measured mux, Measured muy, Measured alpha, Measured theta)
    {
        ReadOnlySpan<Measured> inputs = [mux, muy, alpha, theta];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return JoukowskiCpPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>thin_naca4_fourier</c>. 1 output(s), 2 input(s): m, p.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <param name="n">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput ThinNaca4FourierPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr, uint n)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 2);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[2];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_thin_naca4_fourier_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), n, pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 2, ["m", "p"]);
        return r[0];
    }

    /// <summary>Gives <c>thin_naca4_fourier</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="m">measured input</param>
    /// <param name="p">measured input</param>
    /// <param name="n">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput ThinNaca4Fourier(Measured m, Measured p, uint n)
    {
        ReadOnlySpan<Measured> inputs = [m, p];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return ThinNaca4FourierPropagate(values, stdDevs, default, n);
    }

    /// <summary>Propagates uncertainty through <c>naca4_thickness</c>. 1 output(s), 2 input(s): t, x.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <param name="te">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput Naca4ThicknessPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr, TrailingEdge te)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 2);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[2];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca4_thickness_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), (int)te, pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 2, ["t", "x"]);
        return r[0];
    }

    /// <summary>Gives <c>naca4_thickness</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="t">measured input</param>
    /// <param name="x">measured input</param>
    /// <param name="te">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput Naca4Thickness(Measured t, Measured x, TrailingEdge te)
    {
        ReadOnlySpan<Measured> inputs = [t, x];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca4ThicknessPropagate(values, stdDevs, default, te);
    }

    /// <summary>Propagates uncertainty through <c>naca4_camber</c>. 2 output(s), 3 input(s): m, p, x.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Yc, MeasuredOutput Slope) Naca4CamberPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[2];
        var grad = new double[6];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca4_camber_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["m", "p", "x"]);
        return (r[0], r[1]);
    }

    /// <summary>Gives <c>naca4_camber</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="m">measured input</param>
    /// <param name="p">measured input</param>
    /// <param name="x">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Yc, MeasuredOutput Slope) Naca4Camber(Measured m, Measured p, Measured x)
    {
        ReadOnlySpan<Measured> inputs = [m, p, x];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca4CamberPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>naca4_surface</c>. 4 output(s), 4 input(s): m, p, t, x.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <param name="te">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Xu, MeasuredOutput Yu, MeasuredOutput Xl, MeasuredOutput Yl) Naca4SurfacePropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr, TrailingEdge te)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 4);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[4];
        var grad = new double[16];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca4_surface_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), (int)te, pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 4, ["m", "p", "t", "x"]);
        return (r[0], r[1], r[2], r[3]);
    }

    /// <summary>Gives <c>naca4_surface</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="m">measured input</param>
    /// <param name="p">measured input</param>
    /// <param name="t">measured input</param>
    /// <param name="x">measured input</param>
    /// <param name="te">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Xu, MeasuredOutput Yu, MeasuredOutput Xl, MeasuredOutput Yl) Naca4Surface(Measured m, Measured p, Measured t, Measured x, TrailingEdge te)
    {
        ReadOnlySpan<Measured> inputs = [m, p, t, x];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca4SurfacePropagate(values, stdDevs, default, te);
    }

    /// <summary>Propagates uncertainty through <c>naca4_thickness_max</c>. 2 output(s), 1 input(s): t.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <param name="te">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput X, MeasuredOutput Y) Naca4ThicknessMaxPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr, TrailingEdge te)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 1);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[2];
        var grad = new double[2];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca4_thickness_max_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), (int)te, pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 1, ["t"]);
        return (r[0], r[1]);
    }

    /// <summary>Gives <c>naca4_thickness_max</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="t">measured input</param>
    /// <param name="te">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput X, MeasuredOutput Y) Naca4ThicknessMax(Measured t, TrailingEdge te)
    {
        ReadOnlySpan<Measured> inputs = [t];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca4ThicknessMaxPropagate(values, stdDevs, default, te);
    }

    /// <summary>Propagates uncertainty through <c>joukowski_point</c>. 2 output(s), 3 input(s): mux, muy, theta.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput X, MeasuredOutput Y) JoukowskiPointPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[2];
        var grad = new double[6];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_joukowski_point_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["mux", "muy", "theta"]);
        return (r[0], r[1]);
    }

    /// <summary>Gives <c>joukowski_point</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="mux">measured input</param>
    /// <param name="muy">measured input</param>
    /// <param name="theta">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput X, MeasuredOutput Y) JoukowskiPoint(Measured mux, Measured muy, Measured theta)
    {
        ReadOnlySpan<Measured> inputs = [mux, muy, theta];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return JoukowskiPointPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>joukowski_lift</c>. 3 output(s), 3 input(s): mux, muy, alpha.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Cl, MeasuredOutput Chord, MeasuredOutput Gamma) JoukowskiLiftPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[3];
        var grad = new double[9];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_joukowski_lift_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["mux", "muy", "alpha"]);
        return (r[0], r[1], r[2]);
    }

    /// <summary>Gives <c>joukowski_lift</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="mux">measured input</param>
    /// <param name="muy">measured input</param>
    /// <param name="alpha">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Cl, MeasuredOutput Chord, MeasuredOutput Gamma) JoukowskiLift(Measured mux, Measured muy, Measured alpha)
    {
        ReadOnlySpan<Measured> inputs = [mux, muy, alpha];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return JoukowskiLiftPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>elliptic_wing</c>. 2 output(s), 3 input(s): aspect_ratio, a0, alpha.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Cl, MeasuredOutput Cdi) EllipticWingPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[2];
        var grad = new double[6];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_elliptic_wing_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["aspect_ratio", "a0", "alpha"]);
        return (r[0], r[1]);
    }

    /// <summary>Gives <c>elliptic_wing</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="aspectRatio">measured input</param>
    /// <param name="a0">measured input</param>
    /// <param name="alpha">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Cl, MeasuredOutput Cdi) EllipticWing(Measured aspectRatio, Measured a0, Measured alpha)
    {
        ReadOnlySpan<Measured> inputs = [aspectRatio, a0, alpha];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return EllipticWingPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>naca5_constants</c>. 2 output(s), 2 input(s): design_cl, p.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput M, MeasuredOutput K1) Naca5ConstantsPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 2);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[2];
        var grad = new double[4];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca5_constants_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 2, ["design_cl", "p"]);
        return (r[0], r[1]);
    }

    /// <summary>Gives <c>naca5_constants</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="designCl">measured input</param>
    /// <param name="p">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput M, MeasuredOutput K1) Naca5Constants(Measured designCl, Measured p)
    {
        ReadOnlySpan<Measured> inputs = [designCl, p];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca5ConstantsPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>naca5_camber</c>. 2 output(s), 3 input(s): design_cl, p, x.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Yc, MeasuredOutput Slope) Naca5CamberPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[2];
        var grad = new double[6];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca5_camber_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["design_cl", "p", "x"]);
        return (r[0], r[1]);
    }

    /// <summary>Gives <c>naca5_camber</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="designCl">measured input</param>
    /// <param name="p">measured input</param>
    /// <param name="x">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Yc, MeasuredOutput Slope) Naca5Camber(Measured designCl, Measured p, Measured x)
    {
        ReadOnlySpan<Measured> inputs = [designCl, p, x];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca5CamberPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>naca5_surface</c>. 4 output(s), 4 input(s): design_cl, p, t, x.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <param name="te">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Xu, MeasuredOutput Yu, MeasuredOutput Xl, MeasuredOutput Yl) Naca5SurfacePropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr, TrailingEdge te)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 4);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[4];
        var grad = new double[16];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca5_surface_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), (int)te, pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 4, ["design_cl", "p", "t", "x"]);
        return (r[0], r[1], r[2], r[3]);
    }

    /// <summary>Gives <c>naca5_surface</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="designCl">measured input</param>
    /// <param name="p">measured input</param>
    /// <param name="t">measured input</param>
    /// <param name="x">measured input</param>
    /// <param name="te">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Xu, MeasuredOutput Yu, MeasuredOutput Xl, MeasuredOutput Yl) Naca5Surface(Measured designCl, Measured p, Measured t, Measured x, TrailingEdge te)
    {
        ReadOnlySpan<Measured> inputs = [designCl, p, t, x];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca5SurfacePropagate(values, stdDevs, default, te);
    }

    /// <summary>Propagates uncertainty through <c>naca5_reflex_camber</c>. 2 output(s), 2 input(s): design_cl, x.</summary>
    /// <param name="designation">exact choice, as in the plain function</param>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Yc, MeasuredOutput Slope) Naca5ReflexCamberPropagate(int designation, ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 2);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[2];
        var grad = new double[4];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca5_reflex_camber_propagate(designation, pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 2, ["design_cl", "x"]);
        return (r[0], r[1]);
    }

    /// <summary>Gives <c>naca5_reflex_camber</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="designation">exact choice, as in the plain function</param>
    /// <param name="designCl">measured input</param>
    /// <param name="x">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Yc, MeasuredOutput Slope) Naca5ReflexCamber(int designation, Measured designCl, Measured x)
    {
        ReadOnlySpan<Measured> inputs = [designCl, x];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca5ReflexCamberPropagate(designation, values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>naca5_reflex_surface</c>. 4 output(s), 3 input(s): design_cl, t, x.</summary>
    /// <param name="designation">exact choice, as in the plain function</param>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <param name="te">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Xu, MeasuredOutput Yu, MeasuredOutput Xl, MeasuredOutput Yl) Naca5ReflexSurfacePropagate(int designation, ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr, TrailingEdge te)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[4];
        var grad = new double[12];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca5_reflex_surface_propagate(designation, pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), (int)te, pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["design_cl", "t", "x"]);
        return (r[0], r[1], r[2], r[3]);
    }

    /// <summary>Gives <c>naca5_reflex_surface</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="designation">exact choice, as in the plain function</param>
    /// <param name="designCl">measured input</param>
    /// <param name="t">measured input</param>
    /// <param name="x">measured input</param>
    /// <param name="te">exact choice, as in the plain function</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Xu, MeasuredOutput Yu, MeasuredOutput Xl, MeasuredOutput Yl) Naca5ReflexSurface(int designation, Measured designCl, Measured t, Measured x, TrailingEdge te)
    {
        ReadOnlySpan<Measured> inputs = [designCl, t, x];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca5ReflexSurfacePropagate(designation, values, stdDevs, default, te);
    }

    /// <summary>Propagates uncertainty through <c>naca6_mean_line_g_h</c>. 2 output(s), 1 input(s): a.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput G, MeasuredOutput H) Naca6MeanLineGHPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 1);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[2];
        var grad = new double[2];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca6_mean_line_g_h_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 1, ["a"]);
        return (r[0], r[1]);
    }

    /// <summary>Gives <c>naca6_mean_line_g_h</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="a">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput G, MeasuredOutput H) Naca6MeanLineGH(Measured a)
    {
        ReadOnlySpan<Measured> inputs = [a];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca6MeanLineGHPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>naca6_mean_line</c>. 2 output(s), 3 input(s): a, design_cl, x.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Yc, MeasuredOutput Slope) Naca6MeanLinePropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[2];
        var grad = new double[6];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_naca6_mean_line_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["a", "design_cl", "x"]);
        return (r[0], r[1]);
    }

    /// <summary>Gives <c>naca6_mean_line</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="a">measured input</param>
    /// <param name="designCl">measured input</param>
    /// <param name="x">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput Yc, MeasuredOutput Slope) Naca6MeanLine(Measured a, Measured designCl, Measured x)
    {
        ReadOnlySpan<Measured> inputs = [a, designCl, x];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return Naca6MeanLinePropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>thin_naca4</c>. 4 output(s), 3 input(s): m, p, alpha.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput AlphaL0, MeasuredOutput Cl, MeasuredOutput CmLe, MeasuredOutput CmC4) ThinNaca4Propagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[4];
        var grad = new double[12];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_thin_naca4_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["m", "p", "alpha"]);
        return (r[0], r[1], r[2], r[3]);
    }

    /// <summary>Gives <c>thin_naca4</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="m">measured input</param>
    /// <param name="p">measured input</param>
    /// <param name="alpha">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static (MeasuredOutput AlphaL0, MeasuredOutput Cl, MeasuredOutput CmLe, MeasuredOutput CmC4) ThinNaca4(Measured m, Measured p, Measured alpha)
    {
        ReadOnlySpan<Measured> inputs = [m, p, alpha];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return ThinNaca4Propagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>mach_from_impact_pressure</c>. 1 output(s), 2 input(s): qc, static_pressure.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput MachFromImpactPressurePropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 2);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[2];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_mach_from_impact_pressure_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 2, ["qc", "static_pressure"]);
        return r[0];
    }

    /// <summary>Gives <c>mach_from_impact_pressure</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="qc">measured input</param>
    /// <param name="staticPressure">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput MachFromImpactPressure(Measured qc, Measured staticPressure)
    {
        ReadOnlySpan<Measured> inputs = [qc, staticPressure];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return MachFromImpactPressurePropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>cas_from_mach</c>. 1 output(s), 2 input(s): mach, static_pressure.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput CasFromMachPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 2);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[2];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_cas_from_mach_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 2, ["mach", "static_pressure"]);
        return r[0];
    }

    /// <summary>Gives <c>cas_from_mach</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="mach">measured input</param>
    /// <param name="staticPressure">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput CasFromMach(Measured mach, Measured staticPressure)
    {
        ReadOnlySpan<Measured> inputs = [mach, staticPressure];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return CasFromMachPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>tas_from_cas</c>. 1 output(s), 3 input(s): cas, static_pressure, temperature.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput TasFromCasPropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[3];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_tas_from_cas_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["cas", "static_pressure", "temperature"]);
        return r[0];
    }

    /// <summary>Gives <c>tas_from_cas</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="cas">measured input</param>
    /// <param name="staticPressure">measured input</param>
    /// <param name="temperature">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput TasFromCas(Measured cas, Measured staticPressure, Measured temperature)
    {
        ReadOnlySpan<Measured> inputs = [cas, staticPressure, temperature];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return TasFromCasPropagate(values, stdDevs, default);
    }

    /// <summary>Propagates uncertainty through <c>total_temperature</c>. 1 output(s), 3 input(s): static_temperature, mach, recovery_factor.</summary>
    /// <param name="values">The nominal inputs, in the order of the plain function.</param>
    /// <param name="stdDevs">The standard deviations, in the same order. 0 is an exact input.</param>
    /// <param name="corr">The correlation matrix, row by row, or an empty span for independent inputs.</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput TotalTemperaturePropagate(ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> corr)
    {
        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, 3);
        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[1];
        var grad = new double[3];
        NativeDetail detail = default;
        int code;
        fixed (double* pValues = &MemoryMarshal.GetReference(values), pStdDevs = &MemoryMarshal.GetReference(stdDevs), pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)
        fixed (NativeMeasuredOut* pOut = o)
        {
            code = Native.rm_aerobasic_total_temperature_propagate(pValues, pStdDevs, (corr.IsEmpty ? null : pCorr), pOut, pGrad, &detail);
        }

        AeroBasicException.ThrowIfError(code, in detail);
        var r = Uncertain.Collect(o, grad, 3, ["static_temperature", "mach", "recovery_factor"]);
        return r[0];
    }

    /// <summary>Gives <c>total_temperature</c> for measured inputs, in the order of the plain function.</summary>
    /// <param name="staticTemperature">measured input</param>
    /// <param name="mach">measured input</param>
    /// <param name="recoveryFactor">measured input</param>
    /// <returns>The output with value, standard deviation, gradient and warnings.</returns>
    public static MeasuredOutput TotalTemperature(Measured staticTemperature, Measured mach, Measured recoveryFactor)
    {
        ReadOnlySpan<Measured> inputs = [staticTemperature, mach, recoveryFactor];
        double[] values = Uncertain.Values(inputs, false);
        double[] stdDevs = Uncertain.Values(inputs, true);
        return TotalTemperaturePropagate(values, stdDevs, default);
    }

}
