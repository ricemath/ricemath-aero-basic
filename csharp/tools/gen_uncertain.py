"""Write csharp/src/Uncertain.g.cs from the uncertainty header of the C library.

Standard library only. Run it from the repository root: python3 -I csharp/tools/gen_uncertain.py
Each _propagate function of the header gets a Propagate method over spans and an overload with the
name of the plain method that takes Measured arguments.
"""

import re
from pathlib import Path

hdr = Path("capi/include/ricemath_aero_basic_uncertain.h").read_text()
LB, RB = "{", "}"


def pascal(n: str) -> str:
    """Give the PascalCase form of a snake_case name."""
    return n.title().replace("_", "")


def camel(n: str) -> str:
    """Give the camelCase form of a snake_case name."""
    s = pascal(n)
    return s[:1].lower() + s[1:]


def split_params(args: str) -> list[tuple[str, str]]:
    """Split a C parameter list into (type, name) pairs."""
    out = []
    for raw in args.split(","):
        a = raw.strip()
        found = re.search(r"(\w+)$", a)
        if found is None:
            msg = f"no parameter name in {a!r}"
            raise ValueError(msg)
        name = found.group(1)
        out.append((a[: len(a) - len(name)].strip().replace(" *", "*"), name))
    return out


prop = {}
for m in re.finditer(r"int32_t rm_aerobasic_(\w+?)_propagate\(([^)]*)\);", hdr):
    prop[m.group(1)] = split_params(m.group(2))
meas = {}
for m in re.finditer(r"int32_t rm_aero_basic_(\w+?)_u\(([^)]*)\);", hdr):
    meas[m.group(1)] = split_params(m.group(2))
results = {}
for m in re.finditer(r"typedef struct \{([^}]*)\} rm_aero_basic_(\w+)_result;", hdr):
    results[m.group(2)] = re.findall(r"rm_measured_out (\w+);", m.group(1))

DOC = {
    "values": "The nominal inputs, in the order of the plain function.",
    "stdDevs": "The standard deviations, in the same order. 0 is an exact input.",
    "corr": "The correlation matrix, row by row, or an empty span for independent inputs.",
}


def tag(decl: str, text: str) -> str:
    """Give the param tag of a parameter declaration."""
    return f'    /// <param name="{decl.rsplit(None, 1)[-1]}">{text}</param>'


CS = {"int32_t": "int", "uint32_t": "uint"}
nat = [
    "// Uncertain calls. Generated from capi/include/ricemath_aero_basic_uncertain.h.",
    "using System.Runtime.CompilerServices;",
    "using System.Runtime.InteropServices;",
    "",
    "namespace RiceMath.AeroBasic;",
    "",
    "internal static unsafe partial class Native",
    LB,
    "    [LibraryImport(Native.Library)]",
    "    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]",
    "    internal static partial nint rm_aero_basic_note_text(uint note);",
    "",
]
api = [
    "/// <content>Calls with a measured number for each input.</content>",
    "public static unsafe partial class Aero",
    LB,
]
for base, ps in prop.items():
    names = [n for t, n in meas[base] if t == "rm_measured"]
    skip = ("const double*", "double*", "rm_measured_out*", "RmAerobasicErrorDetail*")
    exact = [
        (t, n) for t, n in ps if t not in skip and not t.startswith("const double")
    ]
    exact = [(CS[t], n) for t, n in exact]
    outs = results.get(base) or []
    k = len(outs) or 1
    nin = len(names)
    # Native declaration, in the order of the C function.
    npar = []
    for t, n in ps:
        if t.startswith("const double*"):
            npar.append(f"double* {camel(n)}")
        elif t == "double*":
            npar.append("double* outGrad")
        elif t == "rm_measured_out*":
            npar.append("NativeMeasuredOut* output")
        elif t == "RmAerobasicErrorDetail*":
            npar.append("NativeDetail* detail")
        else:
            npar.append(f"{CS[t]} {camel(n)}")
    nat += [
        "    [LibraryImport(Native.Library)]",
        "    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]",
        f"    internal static partial int rm_aerobasic_{base}_propagate({', '.join(npar)});",
        "",
    ]
    meth = pascal(base)
    if k == 1:
        ret = "MeasuredOutput"
        build = "return r[0];"
    else:
        ret = "(" + ", ".join(f"MeasuredOutput {pascal(o)}" for o in outs) + ")"
        build = "return (" + ", ".join(f"r[{i}]" for i in range(k)) + ");"
    pp = []  # public Propagate parameters in C order
    call = []
    for t, n in ps:
        if t.startswith("const double*"):
            role = {"values": "values", "std_devs": "stdDevs", "corr": "corr"}[n]
            pp.append(f"ReadOnlySpan<double> {role}")
            if role != "corr":
                call.append("p" + role[:1].upper() + role[1:])
            else:
                call.append("(corr.IsEmpty ? null : pCorr)")
        elif t in ("int32_t", "uint32_t"):
            ty = "TrailingEdge" if n == "te" else CS[t]
            pp.append(f"{ty} {camel(n)}")
            call.append(f"(int){camel(n)}" if n == "te" else camel(n))
        elif t == "double*":
            call.append("pGrad")
        elif t == "rm_measured_out*":
            call.append("pOut")
        else:
            call.append("&detail")
    qs = ", ".join(f'"{n}"' for n in names)
    api += [
        (
            f"    /// <summary>Propagates uncertainty through <c>{base}</c>. "
            f"{k} output(s), {nin} input(s): {', '.join(names)}.</summary>"
        ),
        *[
            tag(x, "exact choice, as in the plain function")
            if "Span" not in x
            else tag(x, DOC[x.split()[-1]])
            for x in pp
        ],
        (
            "    /// <returns>The output with value, standard deviation, "
            "gradient and warnings.</returns>"
        ),
        f"    public static {ret} {meth}Propagate({', '.join(pp)})",
        "    " + LB,
        f"        Uncertain.CheckSizes(values.Length, stdDevs.Length, corr.Length, {nin});",
        f"        Span<NativeMeasuredOut> o = stackalloc NativeMeasuredOut[{k}];",
        f"        var grad = new double[{k * nin}];",
        "        NativeDetail detail = default;",
        "        int code;",
        (
            "        fixed (double* pValues = &MemoryMarshal.GetReference(values), "
            "pStdDevs = &MemoryMarshal.GetReference(stdDevs), "
            "pCorr = &MemoryMarshal.GetReference(corr), pGrad = grad)"
        ),
        "        fixed (NativeMeasuredOut* pOut = o)",
        "        " + LB,
        f"            code = Native.rm_aerobasic_{base}_propagate({', '.join(call)});",
        "        " + RB,
        "",
        "        AeroBasicException.ThrowIfError(code, in detail);",
        f"        var r = Uncertain.Collect(o, grad, {nin}, [{qs}]);",
        f"        {build}",
        "    " + RB,
        "",
    ]
    # The exact arguments keep their place in the C function.
    ordered = []
    for t, n in meas[base]:
        if t == "rm_measured":
            ordered.append(f"Measured {camel(n)}")
        elif t in ("int32_t", "uint32_t"):
            ordered.append(f"{'TrailingEdge' if n == 'te' else CS[t]} {camel(n)}")
    forward = []
    for t, n in ps:
        if t.startswith("const double*"):
            forward.append({"values": "values", "std_devs": "stdDevs", "corr": "default"}[n])
        elif t in ("int32_t", "uint32_t"):
            forward.append(camel(n))
    vs = ", ".join(camel(n) for n in names)
    api += [
        (
            f"    /// <summary>Gives <c>{base}</c> for measured inputs, "
            "in the order of the plain function.</summary>"
        ),
        *[
            tag(
                x,
                "measured input"
                if x.startswith("Measured")
                else "exact choice, as in the plain function",
            )
            for x in ordered
        ],
        (
            "    /// <returns>The output with value, standard deviation, "
            "gradient and warnings.</returns>"
        ),
        f"    public static {ret} {meth}({', '.join(ordered)})",
        "    " + LB,
        f"        ReadOnlySpan<Measured> inputs = [{vs}];",
        "        double[] values = Uncertain.Values(inputs, false);",
        "        double[] stdDevs = Uncertain.Values(inputs, true);",
        f"        return {meth}Propagate({', '.join(forward)});",
        "    " + RB,
        "",
    ]
nat.append(RB)
api.append(RB)
Path("csharp/src/Uncertain.g.cs").write_text("\n".join(nat) + "\n\n" + "\n".join(api) + "\n")
print(len(prop), "functions")
