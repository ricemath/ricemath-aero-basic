namespace RiceMath.AeroBasic;

internal static unsafe partial class Native
{
    // The resolver must be set before the first call into the C library.
    static Native() => NativeLoader.Install();
}
