"""Write the generated C# files from the C header.

The files are csharp/src/Native.g.cs, csharp/src/Aero.g.cs and csharp/tests/Dispatch.g.cs.

Standard library only. Run it from the repository root: python3 -I csharp/tools/gen_binding.py
"""

import re
from pathlib import Path

root = Path()
hdr = (root / "capi/include/ricemath_aerobasic.h").read_text()
funcs = []
DECL = re.compile(r"/\* ([^\n]*?) \*/\n(\S[^\n]*?)\b(rm_aerobasic_\w+)\(((?:[^()]|\([^()]*\))*)\);")
for m in DECL.finditer(hdr):
    doc, ret, name, args = m.groups()
    params = []
    for raw in re.split(r",(?![^()]*\))", args):
        a = raw.strip()
        if a == "void":
            continue
        fp = re.search(r"\(\*(\w+)\)", a)
        if fp:
            params.append(("(*", fp.group(1)))
            continue
        pname = re.search(r"(\w+)$", a).group(1)
        t = a[: len(a) - len(pname)].strip().replace(" *", "*")
        params.append((t, pname))
    funcs.append({"doc": doc, "ret": ret.strip(), "name": name, "params": params})


def pascal(n: str) -> str:
    """Return the PascalCase form of a snake_case name."""
    return "".join(p[:1].upper() + p[1:] for p in n.split("_"))


def camel(n: str) -> str:
    """Return the camelCase form of a snake_case name, escaping C# keywords."""
    s = pascal(n)
    s = s[:1].lower() + s[1:]
    keywords = (
        "out", "ref", "in", "params", "base", "event", "object", "string", "lock", "checked",
    )
    return "@" + s if s in keywords else s


def base_of(n: str) -> tuple[str, bool]:
    """Split a C name into the base name and the f32 flag."""
    n = n[len("rm_aerobasic_") :]
    return (n[:-4], True) if n.endswith("_f32") else (n, False)


def xml(s: str) -> str:
    """Escape a string for an XML doc comment."""
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


LB = "{"
RB = "}"
SKIP = ("error_kind", "error_kind_name", "version")

nat = [
    "// Native declarations. Generated from capi/include/ricemath_aerobasic.h.",
    "using System.Runtime.CompilerServices;",
    "using System.Runtime.InteropServices;",
    "",
    "namespace RiceMath.AeroBasic;",
    "",
    "internal static unsafe partial class Native",
    LB,
    '    internal const string Library = "ricemath_aero_basic_capi";',
    "",
]
CT = {
    "double": "double", "float": "float", "int32_t": "int", "uint32_t": "uint", "size_t": "nuint",
    "double*": "double*", "float*": "float*",
    "RmAerobasicErrorDetail*": "NativeDetail*", "void*": "nint",
}  # fmt: skip


def ctype(t: str) -> str:
    """Return the C# interop type of a C parameter type."""
    if "(*" in t:
        return "nint"
    return CT[t.replace("const ", "")]


for f in funcs:
    ps = [f"{ctype(t)} {camel(n)}" for t, n in f["params"]]
    ret = "nint" if "char" in f["ret"] else "int"
    nat.append("    [LibraryImport(Library)]")
    nat.append("    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]")
    nat.append(f'    internal static partial {ret} {f["name"]}({", ".join(ps)});')
    nat.append("")
nat.append(RB)
Path("csharp/src/Native.g.cs").write_text("\n".join(nat) + "\n")

out = [
    "// Public functions. Generated from capi/include/ricemath_aerobasic.h.",
    "using System.Runtime.InteropServices;",
    "",
    "namespace RiceMath.AeroBasic;",
    "",
    "/// <summary>The functions of the library. Each C function has a static method.</summary>",
    "public static unsafe partial class Aero",
    LB,
]
seen = set()
info = {}
for f in funcs:
    base, small = base_of(f["name"])
    if base in SKIP:
        continue
    T = "float" if small else "double"
    ps = f["params"][:-1]
    cs_params, call, fixed, pre = [], [], [], []
    outn = None
    outlen = False
    cb = False
    m = re.search(r"\((\d+) values?\)|writes (\d+) values", f["doc"])
    nvals = int(m.group(1) or m.group(2)) if m else None
    for i, (t, n) in enumerate(ps):
        cn = camel(n)
        if "(*" in t:
            cb = True
            cs_params.append(f"Func<int, {T}, {T}> section")
            call.append("(nint)callback")
        elif n == "context":
            call.append("(nint)handlePtr")
        elif t in ("double", "float"):
            cs_params.append(f"{T} {cn}")
            call.append(cn)
        elif t == "int32_t":
            if n == "te":
                cs_params.append("TrailingEdge te")
                call.append("(int)te")
            elif n == "spacing":
                cs_params.append("Spacing spacing")
                call.append("(int)spacing")
            else:
                cs_params.append(f"int {cn}")
                call.append(cn)
        elif t == "uint32_t":
            cs_params.append(f"uint {cn}")
            call.append(cn)
        elif t == "size_t":
            if n.endswith("_len"):
                prev = ps[i - 1][1]
                if prev == "nodes":
                    call.append("(nuint)(nodes.Length / 2)")
                elif prev == "out":
                    call.append("(nuint)(output.Length / 2)")
                else:
                    call.append(f"(nuint){camel(prev)}.Length")
            else:
                cs_params.append(f"int {cn}")
                call.append(f"Size({cn})")
        elif t.endswith("*"):
            const = t.startswith("const")
            if n == "out":
                if i + 1 < len(ps) and ps[i + 1][1] == "out_len":
                    cs_params.append(f"Span<{T}> output")
                    fixed.append(("output", "pOutput"))
                    call.append("pOutput")
                    outlen = True
                else:
                    outn = "n" if base == "solve_dense" else nvals
                    call.append("pOut")
            else:
                kind = "ReadOnlySpan" if const else "Span"
                cs_params.append(f"{kind}<{T}> {cn}")
                pn = "p" + cn[:1].upper() + cn[1:]
                fixed.append((cn, pn))
                call.append(pn)
                if n == "nodes":
                    pre.append(
                        "if ((nodes.Length & 1) != 0) throw new ArgumentException("
                        '"nodes holds x and y pairs.", nameof(nodes));'
                    )
                if n == "moment_ref":
                    pre.append(
                        "if (momentRef.Length != 2) throw new ArgumentException("
                        '"momentRef holds x and z.", nameof(momentRef));'
                    )
    if outlen:
        ret_type = "void"
    elif outn == "n":
        ret_type = f"{T}[]"
    elif outn == 1:
        ret_type = T
    else:
        ret_type = f"Values{outn}<{T}>"
    meth = pascal(base)
    sig = tuple(p.rsplit(" ", 1)[0] for p in cs_params)
    if (meth, sig) in seen:
        meth += "F32"
    seen.add((meth, sig))
    info[f["name"]] = {
        "method": meth, "params": cs_params, "ret": ret_type, "small": small, "base": base,
    }
    out.append(f'    /// <summary>{xml(f["doc"])}</summary>')
    out.append(f'    public static {ret_type} {meth}({", ".join(cs_params)})')
    out.append("    " + LB)
    out.extend("        " + p for p in pre)
    if outn == "n":
        out.append(
            "        if (n < 0) throw new ArgumentOutOfRangeException("
            'nameof(n), "n must not be negative.");'
        )
        out.append(f"        var result = new {T}[n];")
    elif outn is not None:
        out.append(f"        {T}* pOut = stackalloc {T}[{outn}];")
    out.append("        NativeDetail detail = default;")
    if cb:
        out.append("        ArgumentNullException.ThrowIfNull(section);")
        out.append(f"        var state = new CallbackState<{T}>(section);")
        out.append("        var handle = GCHandle.Alloc(state);")
        out.append("        void* handlePtr = (void*)GCHandle.ToIntPtr(handle);")
        suffix = "F32" if small else "F64"
        out.append(
            f"        delegate* unmanaged[Cdecl]<nuint, {T}, void*, {T}> "
            f"callback = &Section{suffix};"
        )
    # An empty array span keeps a real address, so the C library judges the size
    # and not a null pointer.
    decl = [f"{T}* {pn} = &MemoryMarshal.GetReference({s})" for s, pn in fixed]
    if outn == "n":
        decl.append(f"{T}* pOut = result")
    ind = "        "
    if decl:
        decl_names = ", ".join(d.split(" ", 1)[1] for d in decl)
        out.append(ind + "fixed (" + decl[0].split(" ", 1)[0] + " " + decl_names + ")")
        out.append(ind + LB)
    bi = ind + ("    " if decl else "")
    if cb:
        out.append(bi + "try")
        out.append(bi + LB)
    ci = bi + ("    " if cb else "")
    out.append(ci + f'int code = Native.{f["name"]}({", ".join([*call, "&detail"])});')
    if cb:
        out.append(ci + "state.Rethrow();")
    out.append(ci + "AeroBasicException.ThrowIfError(code, in detail);")
    if outlen:
        pass
    elif outn == "n":
        out.append(ci + "return result;")
    elif outn == 1:
        out.append(ci + "return pOut[0];")
    else:
        values = ", ".join(f"pOut[{k}]" for k in range(outn))
        out.append(ci + f"return new Values{outn}<{T}>(" + values + ");")
    if cb:
        out.append(bi + RB)
        out.append(bi + "finally " + LB + " handle.Free(); " + RB)
    if decl:
        out.append(ind + RB)
    out.append("    " + RB)
    out.append("")
out.append(RB)
Path("csharp/src/Aero.g.cs").write_text("\n".join(out) + "\n")

lines = []
for small in (False, True):
    T = "float" if small else "double"
    width = "32" if small else "64"
    lines.append(
        f"    internal static double[] Call{width}(string name, double[] a, TrailingEdge te, int n)"
    )
    lines.append("    " + LB)
    lines.append("        switch (name)")
    lines.append("        " + LB)
    for f in funcs:
        base, sm = base_of(f["name"])
        if sm != small or base in SKIP:
            continue
        if base in (
            "lifting_line_nonlinear", "vlm_general", "lifting_line_general", "thwaites_theta",
        ):
            continue
        d = info[f["name"]]
        meth = d["method"]
        if base == "solve_dense":
            expr = (
                LB + " int size = (int)((Math.Sqrt(1 + 4 * a.Length) - 1) / 2); "
                "if (size * (size + 1) != a.Length) size = 0; "
                f"return Flat(Aero.SolveDense(Conv(a, new {T}[0]), size)); " + RB
            )
        elif base == "hess_smith":
            expr = (
                LB + f" int nodes = (a.Length - 1) / 2; var cp = new {T}[Math.Max(0, nodes - 1)]; "
                f"var head = Aero.HessSmith(Conv(a[1..], new {T}[0]), ({T})a[0], "
                f"new {T}[nodes * (nodes + 1)], cp); "
                "return [.. Flat(head), .. Flat(cp)]; " + RB
            )
        elif base == "naca4_nodes":
            expr = (
                LB + f" var o = new {T}[2 * (n + 1)]; "
                f"Aero.Naca4Nodes(({T})a[0], ({T})a[1], ({T})a[2], te, o); return Flat(o); " + RB
            )
        else:
            args = []
            k = 0
            for p in d["params"]:
                ty, pn = p.rsplit(" ", 1)
                if ty == "TrailingEdge":
                    args.append("te")
                elif pn == "n" and ty == "int":
                    args.append("n")
                elif pn == "n" and ty == "uint":
                    args.append("(uint)n")
                elif pn == "work":
                    args.append(f"new {T}[n * (n + 1)]")
                elif ty == "int":
                    args.append(f"(int)a[{k}]")
                    k += 1
                elif ty == T:
                    args.append(f"({T})a[{k}]")
                    k += 1
                else:
                    raise SystemExit("unhandled " + base + " " + p)
            expr = f'return Flat(Aero.{meth}({", ".join(args)}));'
        lines.append(f'            case "{base}": {expr}')
    lines.append('            default: throw new ArgumentException("unknown function " + name);')
    lines.append("        " + RB)
    lines.append("    " + RB)
    lines.append("")
Path("csharp/tests/Dispatch.g.cs").write_text(
    "// Dispatch of the fixture rows. Generated from capi/include/ricemath_aerobasic.h.\n"
    "using RiceMath.AeroBasic;\n\n"
    "namespace RiceMath.AeroBasic.Tests;\n\ninternal static partial class Dispatch\n"
    + LB + "\n" + "\n".join(lines) + RB + "\n"
)
print(len(funcs), "functions")
