using System.Reflection;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace RiceMath.AeroBasic;

/// <summary>Finds the C library: the file of the variable, then the library of the package, then the system search.</summary>
public static class NativeLoader
{
    /// <summary>The name of the environment variable that holds the path of the C library file.</summary>
    public const string VariableName = "RICEMATH_AERO_BASIC_LIB";

    /// <summary>Gets the file name that the loader expects on this system.</summary>
    public static string ExpectedFileName =>
        RuntimeInformation.IsOSPlatform(OSPlatform.Windows) ? "ricemath_aero_basic_capi.dll"
        : RuntimeInformation.IsOSPlatform(OSPlatform.OSX) ? "libricemath_aero_basic_capi.dylib"
        : "libricemath_aero_basic_capi.so";

    /// <summary>Gives the text of the error when no library is found.</summary>
    /// <returns>A message that names the variable and the expected file.</returns>
    public static string MissingMessage() =>
        $"The C library of ricemath-aero-basic was not found. Set the environment variable {VariableName} " +
        $"to the full path of the file {ExpectedFileName}, or put that file where the system finds it.";

    [ModuleInitializer]
    internal static void Install() =>
        NativeLibrary.SetDllImportResolver(typeof(NativeLoader).Assembly, Resolve);

    internal static IntPtr Resolve(string name, Assembly assembly, DllImportSearchPath? path)
    {
        if (name != Native.Library)
        {
            return IntPtr.Zero;
        }

        string? given = Environment.GetEnvironmentVariable(VariableName);
        if (!string.IsNullOrEmpty(given))
        {
            if (NativeLibrary.TryLoad(given, out IntPtr fromVariable))
            {
                return fromVariable;
            }

            throw new DllNotFoundException($"{VariableName} is set to '{given}', but that file cannot be loaded. {MissingMessage()}");
        }

        string packaged = Path.Combine(AppContext.BaseDirectory, "runtimes", PackageFolder(), "native", ExpectedFileName);
        if (File.Exists(packaged) && NativeLibrary.TryLoad(packaged, out IntPtr fromPackage))
        {
            return fromPackage;
        }

        if (NativeLibrary.TryLoad(ExpectedFileName, assembly, path, out IntPtr fromSystem))
        {
            return fromSystem;
        }

        throw new DllNotFoundException(MissingMessage());
    }

    private static string PackageFolder()
    {
        string os = RuntimeInformation.IsOSPlatform(OSPlatform.Windows) ? "win"
            : RuntimeInformation.IsOSPlatform(OSPlatform.OSX) ? "osx" : "linux";
        return os + "-" + RuntimeInformation.ProcessArchitecture.ToString().ToLowerInvariant();
    }
}
