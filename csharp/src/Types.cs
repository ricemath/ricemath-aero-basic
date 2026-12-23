using System.Runtime.InteropServices;

namespace RiceMath.AeroBasic;

/// <summary>The form of the back edge of an airfoil.</summary>
public enum TrailingEdge
{
    /// <summary>The back edge has a small thickness.</summary>
    Open = 0,

    /// <summary>The back edge is closed to a point.</summary>
    Closed = 1,
}

/// <summary>The spacing of the vortex-lattice rows along the chord.</summary>
public enum Spacing
{
    /// <summary>Equal spacing.</summary>
    Equal = 0,

    /// <summary>Cosine spacing.</summary>
    Cosine = 1,
}

/// <summary>A result with a fixed number of values.</summary>
public interface IValues
{
    /// <summary>Gives the values in order as <see cref="double"/>.</summary>
    /// <returns>A new array.</returns>
    double[] ToDoubles();
}

/// <summary>A result of 2 values.</summary>
/// <typeparam name="T">The number type, <see cref="double"/> or <see cref="float"/>.</typeparam>
/// <param name="V0">The first value.</param>
/// <param name="V1">The second value.</param>
public readonly record struct Values2<T>(T V0, T V1) : IValues
    where T : unmanaged, IConvertible
{
    /// <inheritdoc />
    public double[] ToDoubles() => [Convert.ToDouble(V0), Convert.ToDouble(V1)];
}

/// <summary>A result of 3 values.</summary>
/// <typeparam name="T">The number type, <see cref="double"/> or <see cref="float"/>.</typeparam>
/// <param name="V0">The first value.</param>
/// <param name="V1">The second value.</param>
/// <param name="V2">The third value.</param>
public readonly record struct Values3<T>(T V0, T V1, T V2) : IValues
    where T : unmanaged, IConvertible
{
    /// <inheritdoc />
    public double[] ToDoubles() => [Convert.ToDouble(V0), Convert.ToDouble(V1), Convert.ToDouble(V2)];
}

/// <summary>A result of 4 values.</summary>
/// <typeparam name="T">The number type, <see cref="double"/> or <see cref="float"/>.</typeparam>
/// <param name="V0">The first value.</param>
/// <param name="V1">The second value.</param>
/// <param name="V2">The third value.</param>
/// <param name="V3">The fourth value.</param>
public readonly record struct Values4<T>(T V0, T V1, T V2, T V3) : IValues
    where T : unmanaged, IConvertible
{
    /// <inheritdoc />
    public double[] ToDoubles() =>
        [Convert.ToDouble(V0), Convert.ToDouble(V1), Convert.ToDouble(V2), Convert.ToDouble(V3)];
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct NativeDetail
{
    public int Code;
    public uint Set;
    public ulong Expected;
    public ulong Found;
    public ulong Index;
    public double ExpectedValue;
    public double FoundValue;
    public fixed byte Field[32];
    public fixed byte Reason[128];
}

internal sealed class CallbackState<T>(Func<int, T, T> function)
{
    private System.Runtime.ExceptionServices.ExceptionDispatchInfo? error;

    public Func<int, T, T> Function { get; } = function;

    public bool Failed => error is not null;

    public void Capture(Exception exception) => error = System.Runtime.ExceptionServices.ExceptionDispatchInfo.Capture(exception);

    public void Rethrow() => error?.Throw();
}
