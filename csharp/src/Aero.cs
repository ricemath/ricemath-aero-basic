using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace RiceMath.AeroBasic;

public static unsafe partial class Aero
{
    /// <summary>Gives the version of the C library.</summary>
    /// <returns>The version text, for example <c>0.1.2</c>.</returns>
    public static string Version() => Marshal.PtrToStringUTF8(Native.rm_aerobasic_version()) ?? string.Empty;

    internal static string KindName(int code) =>
        Marshal.PtrToStringUTF8(Native.rm_aerobasic_error_kind_name(code)) ?? "UNKNOWN_ERROR";

    internal static int KindOf(int code) => Native.rm_aerobasic_error_kind(code);

    private static nuint Size(int value)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(value);
        return (nuint)value;
    }

    // Called by the C library. An exception must not cross the C call: keep it, and give NaN so that the solve stops.
    [UnmanagedCallersOnly(CallConvs = [typeof(CallConvCdecl)])]
    private static double SectionF64(nuint station, double angle, void* context) =>
        Section(station, angle, context, double.NaN);

    [UnmanagedCallersOnly(CallConvs = [typeof(CallConvCdecl)])]
    private static float SectionF32(nuint station, float angle, void* context) =>
        Section(station, angle, context, float.NaN);

    private static T Section<T>(nuint station, T angle, void* context, T stop)
    {
        var state = (CallbackState<T>)GCHandle.FromIntPtr((nint)context).Target!;
        if (state.Failed)
        {
            return stop;
        }

        try
        {
            return state.Function((int)station, angle);
        }
        catch (Exception exception)
        {
            state.Capture(exception);
            return stop;
        }
    }
}
