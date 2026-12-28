"""Write the Swift wrapper files and the function table of the Swift page.

The two C headers in capi/include are the only input. Run `python3 -I tools/gen_swift.py` to
write the files and `--check` to find a difference. The standard library is enough.
"""

from __future__ import annotations

import re
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HEADERS = ("ricemath_aerobasic.h", "ricemath_aero_basic_uncertain.h")
OUT = ROOT / "swift/Sources/RiceMathAeroBasic"
PAGE = ROOT / "swift/README.md"
FUNCTIONS_PAGE = ROOT / "docs/pages/functions.md"
BEGIN = "<!-- swift-functions:begin -->"
END = "<!-- swift-functions:end -->"
HEAD = "// DO NOT EDIT: written by tools/gen_swift.py from the C headers.\n"
PLAIN = "**In plain words:**"
SPECIAL = (
    "solve_dense",
    "naca4_nodes",
    "hess_smith",
    "lifting_line",
    "vlm",
    "vlm_general",
    "lifting_line_general",
    "thwaites_theta",
    "lifting_line_nonlinear",
)
SCALARS = {"int32_t": "Int32", "uint32_t": "UInt32", "size_t": "Int"}
FLOATS = ("double", "float")

RUNTIME_TEXT = """
import CRiceMathAeroBasic

/// The kind of an error. The first seven kinds come from the C error code.
public enum ErrorKind: Int32, Sendable {
    case invalidInput = 1
    case notFinite = 2
    case notConverged = 3
    case singular = 4
    case nullPointer = 5
    case panic = 6
    case unknownError = 7
    case badStdDev = 8
    case badCorrelation = 9
    case unavailable = 10
}

/// The error that a call throws.
public struct AeroBasicError: Error, Sendable, CustomStringConvertible {
    /// The kind of the error.
    public let kind: ErrorKind
    /// The packed C code.
    public let code: Int32
    /// The one-based position of the argument at fault, or 0.
    public let argument: Int
    /// The name of the C argument at fault.
    public let field: String
    /// The reason in words.
    public let reason: String

    init(kind: ErrorKind, field: String, reason: String) {
        self.kind = kind
        code = kind.rawValue
        argument = 0
        self.field = field
        self.reason = reason
    }

    init(code: Int32, detail: RmAerobasicErrorDetail) {
        var copy = detail
        let kindValue = rm_aerobasic_error_kind(code)
        kind = ErrorKind(rawValue: kindValue) ?? .unknownError
        self.code = code
        argument = Int(code >> 8)
        field = withUnsafeBytes(of: &copy.field) { bytes in
            String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
        }
        reason = withUnsafeBytes(of: &copy.reason) { bytes in
            String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
        }
    }

    public var description: String { "\\(kind): \\(field): \\(reason)" }
}

func check(_ code: Int32, _ detail: RmAerobasicErrorDetail) throws {
    if code != 0 { throw AeroBasicError(code: code, detail: detail) }
}

func checkPropagate(_ values: Int, _ devs: Int, _ corr: Int?, inputs: Int) throws {
    if values != inputs {
        throw AeroBasicError(kind: .invalidInput, field: "values", reason: "wrong count")
    }
    if devs != inputs {
        throw AeroBasicError(kind: .invalidInput, field: "std_devs", reason: "wrong count")
    }
    if let corr, corr != inputs * inputs {
        throw AeroBasicError(kind: .badCorrelation, field: "corr", reason: "wrong count")
    }
}

/// The note of a result with a standard deviation.
public enum Note: UInt32, Sendable {
    /// The result is normal.
    case none = 0
    /// An input is near the limit of its range.
    case nearLimit = 1
    /// The result is not available.
    case unavailable = 2
}

/// An input with a standard deviation (double).
public struct Measured: Sendable {
    public var value: Double
    public var stdDev: Double
    public init(_ value: Double, stdDev: Double = 0) {
        self.value = value
        self.stdDev = stdDev
    }
}

/// An input with a standard deviation (float).
public struct MeasuredF32: Sendable {
    public var value: Float
    public var stdDev: Float
    public init(_ value: Float, stdDev: Float = 0) {
        self.value = value
        self.stdDev = stdDev
    }
}

/// A result with a standard deviation and its note (double).
public struct MeasuredOut: Sendable {
    public let value: Double
    public let stdDev: Double
    public let note: Note
    /// For a near-limit note: the zero-based input at the limit, else nil.
    public let inputIndex: Int?

    init(_ c: rm_measured_out) {
        value = c.value
        stdDev = c.std_dev
        note = Note(rawValue: c.note & 255) ?? .unavailable
        let at = Int((c.note >> 8) & 255) - 1
        inputIndex = at >= 0 ? at : nil
    }
}

/// A result with a standard deviation and its note (float).
public struct MeasuredOutF32: Sendable {
    public let value: Float
    public let stdDev: Float
    public let note: Note
    /// For a near-limit note: the zero-based input at the limit, else nil.
    public let inputIndex: Int?

    init(_ c: rm_measured_out_f32) {
        value = c.value
        stdDev = c.std_dev
        note = Note(rawValue: c.note & 255) ?? .unavailable
        let at = Int((c.note >> 8) & 255) - 1
        inputIndex = at >= 0 ? at : nil
    }
}

/// Result of a propagate call (double): one entry for each output; the gradient has one row
/// of `inputs` numbers for each output.
public struct PropagateResult: Sendable {
    public let outputs: [MeasuredOut]
    public let gradient: [Double]
    public let inputs: Int
}

/// Result of a propagate call (float).
public struct PropagateResultF32: Sendable {
    public let outputs: [MeasuredOutF32]
    public let gradient: [Float]
    public let inputs: Int
}
"""


@dataclass
class Func:
    """One C function of a header."""

    name: str
    doc: str
    params: list[tuple[str, str]]


def camel(name: str) -> str:
    """Return the lowerCamelCase form of a snake_case name."""
    head, *rest = name.split("_")
    return head + "".join(p.capitalize() for p in rest)


def pascal(name: str) -> str:
    """Return the UpperCamelCase form of a snake_case name."""
    return "".join(p.capitalize() for p in name.split("_"))


def norm(name: str) -> str:
    """Return a name without case and without underscores."""
    return re.sub(r"[^a-z0-9]", "", name.lower())


def read_headers() -> tuple[list[Func], dict[str, list[tuple[str, str]]]]:
    """Return the functions and the result structs of the headers."""
    funcs: list[Func] = []
    structs: dict[str, list[tuple[str, str]]] = {}
    pattern = re.compile(r"(?:/\* (.*?) \*/\n)?int32_t (\w+)\(((?:[^()]|\([^()]*\))*)\);")
    for header in HEADERS:
        text = (ROOT / "capi/include" / header).read_text(encoding="utf-8")
        typedefs = r"typedef struct \{([^}]*)\} (rm_aero_basic_\w+_result\w*);"
        for body, name in re.findall(typedefs, text):
            structs[name] = re.findall(r"(\w+) (\w+);", body)
        for doc, name, params in pattern.findall(text):
            pairs = []
            for part in (p.strip() for p in params.split(",")):
                found = re.match(r"^(.*?[\s*])(\w+)$", part)
                pairs.append((found.group(1).strip(), found.group(2)) if found else (part, ""))
            funcs.append(Func(name, doc, pairs))
    return funcs, structs


def swift_scalar(ctype: str, *, small: bool) -> str:
    """Return the Swift type of a C scalar type."""
    if ctype in FLOATS:
        return "Float" if small else "Double"
    return SCALARS[ctype]


def is_small(func: Func) -> bool:
    """Tell whether the C function is the float form."""
    return "_f32" in func.name


def swift_name(func: Func, base: str) -> str:
    """Return the Swift name; a float form with no float input gets the suffix F32."""
    float_in = any(t.replace("const ", "").strip("* ") in FLOATS for t, _ in func.params[:-2])
    float_in = float_in or any("measured" in t or t.startswith("const") for t, _ in func.params)
    return camel(base) + ("F32" if is_small(func) and not float_in else "")


def strip_c(name: str) -> str:
    """Return the function name without prefix and float suffix."""
    base = re.sub(r"^rm_aero_?basic_", "", name)
    return re.sub(r"(_f32)?(_u)?$", "", base) if name.endswith("_u") else re.sub(r"_f32$", "", base)


def doc_lines(func: Func) -> str:
    """Return the doc comment of a wrapper."""
    return f"/// {func.doc}\n/// C function: `{func.name}`.\n"


def values_count(func: Func) -> int:
    """Return N of '(N values)' in the comment of a function."""
    found = re.search(r"\((\d+) values?\)", func.doc)
    if not found:
        message = f"{func.name}: the comment has no value count"
        raise ValueError(message)
    return int(found.group(1))


def render_plain(func: Func) -> str:
    """Return the Swift text of a plain function with scalar inputs."""
    small = is_small(func)
    real = swift_scalar("float", small=small)
    base = strip_c(func.name)
    count = values_count(func)
    args, call = [], []
    for ctype, name in func.params[:-2]:
        args.append(f"{camel(name)}: {swift_scalar(ctype, small=small)}")
        call.append(camel(name))
    ret = real if count == 1 else f"[{real}]"
    init = f"var out: {real} = 0"
    if count != 1:
        init = f"var out = [{real}](repeating: 0, count: {count})"
    return (
        f"{doc_lines(func)}public func {swift_name(func, base)}({', '.join(args)}) "
        f"throws -> {ret} {{\n"
        f"    {init}\n    var detail = RmAerobasicErrorDetail()\n"
        f"    let code = {func.name}({', '.join([*call, '&out', '&detail'])})\n"
        "    try check(code, detail)\n    return out\n}\n"
    )


def measured_type(ctype: str) -> str:
    """Return the Swift type of a measured C type."""
    return "MeasuredF32" if ctype.endswith("_f32") else "Measured"


def render_uncertain(func: Func) -> str:
    """Return the Swift text of a measured (_u) function."""
    small = is_small(func)
    base = strip_c(func.name)
    args, call = [], []
    for ctype, name in func.params[:-2]:
        label = camel(name)
        if ctype.startswith("rm_measured"):
            args.append(f"{label}: {measured_type(ctype)}")
            call.append(f"{ctype}(value: {label}.value, std_dev: {label}.stdDev)")
        else:
            args.append(f"{label}: {swift_scalar(ctype, small=small)}")
            call.append(label)
    out_c = func.params[-2][0].rstrip("* ").strip()
    if out_c.startswith("rm_measured_out"):
        ret, zero, make = "MeasuredOutF32" if small else "MeasuredOut", f"{out_c}()", "MeasuredOut"
        make = ret
    else:
        ret = struct_name(out_c)
        zero, make = f"{out_c}()", ret
    return (
        f"{doc_lines(func)}public func {swift_name(func, base)}({', '.join(args)}) "
        f"throws -> {ret} {{\n"
        f"    var out = {zero}\n    var detail = RmAerobasicErrorDetail()\n"
        f"    let code = {func.name}({', '.join([*call, '&out', '&detail'])})\n"
        f"    try check(code, detail)\n    return {make}(out)\n}}\n"
    )


def struct_name(c_name: str) -> str:
    """Return the Swift name of a result struct of a measured call."""
    return pascal(re.sub(r"^rm_aero_basic_", "", c_name))


def render_struct(name: str, fields: list[tuple[str, str]]) -> str:
    """Return the Swift text of a result struct of a measured call."""
    small = name.endswith("_f32")
    swift = struct_name(name)
    out_t = "MeasuredOutF32" if small else "MeasuredOut"
    lines = [
        f"/// Result of a measured call: one {out_t} for each output.",
        f"public struct {swift}: Sendable {{",
    ]
    lines += [f"    public let {camel(f)}: {out_t}" for _, f in fields]
    lines += [f"    init(_ c: {name}) {{"]
    lines += [f"        {camel(f)} = {out_t}(c.{f})" for _, f in fields]
    lines += ["    }", "}", ""]
    return "\n".join(lines)


def inputs_count(func: Func) -> int:
    """Return the number of real inputs named in the comment of a propagate call."""
    found = re.search(r"\binputs? ([^;)]+)", func.doc)
    return len(found.group(1).split(",")) if found else 1


def outputs_count(func: Func) -> int:
    """Return the number of outputs named in the comment of a propagate call."""
    found = re.search(r"\((\d+) outputs?", func.doc)
    if not found:
        message = f"{func.name}: the comment names no output count"
        raise ValueError(message)
    return int(found.group(1))


def render_propagate(func: Func) -> str:
    """Return the Swift text of a propagate function."""
    small = is_small(func)
    real = swift_scalar("float", small=small)
    names = [n for _, n in func.params]
    first = names.index("values")
    head, tail = func.params[:first], func.params[first + 3 : -3]
    args, call_head, call_tail = [], [], []
    for ctype, name in head:
        args.append(f"{camel(name)}: {swift_scalar(ctype, small=small)}")
        call_head.append(camel(name))
    args += [f"values: [{real}]", f"stdDevs: [{real}]", f"correlation: [{real}]? = nil"]
    for ctype, name in tail:
        args.append(f"{camel(name)}: {swift_scalar(ctype, small=small)}")
        call_tail.append(camel(name))
    k, rows = inputs_count(func), outputs_count(func)
    row = "rm_measured_out_f32" if small else "rm_measured_out"
    ret = "PropagateResultF32" if small else "PropagateResult"
    out_t = "MeasuredOutF32" if small else "MeasuredOut"
    first_args = ", ".join(call_head)
    first_args += ", " if first_args else ""
    last_args = ", ".join(call_tail) + (", " if call_tail else "")
    name = func.name
    lines = [
        doc_lines(func),
        f"public func {swift_name(func, strip_c(name))}({', '.join(args)}) throws -> {ret} {{",
        f"    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: {k})",
        f"    var out = [{row}](repeating: {row}(), count: {rows})",
        f"    var grad = [{real}](repeating: 0, count: {rows * k})",
        "    var detail = RmAerobasicErrorDetail()",
        "    let code: Int32",
        "    if let correlation {",
        (
            f"        code = {name}({first_args}values, stdDevs, correlation, "
            f"{last_args}&out, &grad, &detail)"
        ),
        "    } else {",
        f"        code = {name}({first_args}values, stdDevs, nil, {last_args}&out, &grad, &detail)",
        "    }",
        "    try check(code, detail)",
        f"    return {ret}(outputs: out.map {{ {out_t}($0) }}, gradient: grad, inputs: {k})",
        "}",
        "",
    ]
    return "\n".join(lines)


SPECIAL_TEXT = """
/// Solves a dense system in caller equation units. `a` is copied; the result has `n` values.
/// C function: `rm_aerobasic_solve_dense{S}`.
public func solveDense(_ a: [{T}], n: Int) throws -> [{T}] {
    var matrix = a
    var out = [{T}](repeating: 0, count: n)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_solve_dense{S}(&matrix, matrix.count, n, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes `count` nodes of a NACA 4-digit section as x, y pairs (`2 * count` values).
/// C function: `rm_aerobasic_naca4_nodes{S}`.
public func naca4Nodes(m: {T}, p: {T}, t: {T}, te: Int32, count: Int) throws -> [{T}] {
    var out = [{T}](repeating: 0, count: 2 * count)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_nodes{S}(m, p, t, te, &out, count, &detail)
    try check(code, detail)
    return out
}

/// Solves the panel flow. `nodes` are x, y pairs. The result holds 3 values and the pressure
/// coefficient of each panel.
/// C function: `rm_aerobasic_hess_smith{S}`.
public func hessSmith(nodes: [{T}], alpha: {T}) throws -> HessSmithResult{F} {
    let count = nodes.count / 2
    var work = [{T}](repeating: 0, count: count * (count + 1))
    var cp = [{T}](repeating: 0, count: max(0, count - 1))
    var out = [{T}](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_hess_smith{S}(
        nodes, count, alpha, &work, work.count, &cp, cp.count, &out, &detail)
    try check(code, detail)
    return HessSmithResult{F}(values: out, pressureCoefficients: cp)
}

/// Writes the three lifting-line results (lift, induced drag, root moment) for `n` terms.
/// C function: `rm_aerobasic_lifting_line{S}`.
public func liftingLine(
    aspectRatio: {T}, taper: {T}, alphaRoot: {T}, washout: {T}, a0: {T}, n: Int
) throws -> [{T}] {
    var work = [{T}](repeating: 0, count: n * (n + 1))
    var out = [{T}](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_lifting_line{S}(
        aspectRatio, taper, alphaRoot, washout, a0, n, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the vortex-lattice lift and induced drag for `n` strips.
/// C function: `rm_aerobasic_vlm{S}`.
public func vlm(aspectRatio: {T}, taper: {T}, sweep: {T}, alpha: {T}, n: Int) throws -> [{T}] {
    var work = [{T}](repeating: 0, count: n * (n + 1))
    var out = [{T}](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_vlm{S}(
        aspectRatio, taper, sweep, alpha, n, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the vortex-lattice lift, induced drag and moment. `momentRef` holds x and z.
/// C function: `rm_aerobasic_vlm_general{S}`.
public func vlmGeneral(
    aspectRatio: {T}, taper: {T}, sweep: {T}, alpha: {T}, strips: Int, rows: Int,
    spacing: Spacing, dihedral: {T}, camberSlope: [{T}] = [], momentRef: [{T}] = [0, 0]
) throws -> [{T}] {
    guard momentRef.count == 2 else {
        throw AeroBasicError(kind: .invalidInput, field: "moment_ref", reason: "two values")
    }
    let panels = strips * rows
    var work = [{T}](repeating: 0, count: panels * (panels + 1))
    var out = [{T}](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_vlm_general{S}(
        aspectRatio, taper, sweep, alpha, strips, rows, spacing.rawValue, dihedral,
        camberSlope, camberSlope.count, momentRef, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes lift, induced drag and rolling moment for the station angles in `alpha`.
/// C function: `rm_aerobasic_lifting_line_general{S}`.
public func liftingLineGeneral(
    aspectRatio: {T}, taper: {T}, alpha: [{T}], a0: {T}
) throws -> [{T}] {
    var work = [{T}](repeating: 0, count: alpha.count * (alpha.count + 1))
    var out = [{T}](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_lifting_line_general{S}(
        aspectRatio, taper, alpha, alpha.count, a0, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes lift, induced drag and rolling moment. `section` gets the zero-based station and the
/// angle in radians and returns the section lift. The call stops at `maxSteps` steps.
/// C function: `rm_aerobasic_lifting_line_nonlinear{S}`.
public func liftingLineNonlinear(
    aspectRatio: {T}, taper: {T}, alpha: [{T}], damping: {T}, tolerance: {T}, maxSteps: UInt32,
    section: @escaping (Int, {T}) -> {T}
) throws -> [{T}] {
    let box = SectionBox{F}(section)
    var work = [{T}](repeating: 0, count: alpha.count * (alpha.count + 1))
    var out = [{T}](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = withExtendedLifetime(box) {
        rm_aerobasic_lifting_line_nonlinear{S}(
            aspectRatio, taper, alpha, alpha.count,
            { station, angle, context in
                Unmanaged<SectionBox{F}>.fromOpaque(context!).takeUnretainedValue()
                    .body(station, angle)
            },
            Unmanaged.passUnretained(box).toOpaque(), damping, tolerance, maxSteps,
            &work, work.count, &out, &detail)
    }
    try check(code, detail)
    return out
}

/// Writes the momentum thickness at the last station; `x` and `u` have the same length.
/// C function: `rm_aerobasic_thwaites_theta{S}`.
public func thwaitesTheta(x: [{T}], u: [{T}], nu: {T}) throws -> {T} {
    guard x.count == u.count else {
        throw AeroBasicError(kind: .invalidInput, field: "u", reason: "x and u differ in length")
    }
    var out: {T} = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thwaites_theta{S}(x, u, x.count, nu, &out, &detail)
    try check(code, detail)
    return out
}
"""

SPECIAL_TYPES = """
final class SectionBox{F} {
    let body: (Int, {T}) -> {T}
    init(_ body: @escaping (Int, {T}) -> {T}) { self.body = body }
}

/// Result of `hessSmith`: three values and the pressure coefficient of each panel.
public struct HessSmithResult{F}: Sendable {
    public let values: [{T}]
    public let pressureCoefficients: [{T}]
}
"""


def render_special() -> str:
    """Return the Swift text of the functions with caller-owned buffers."""
    parts = [HEAD, "import CRiceMathAeroBasic\n"]
    for small in (False, True):
        real, suffix, tag = ("Float", "_f32", "F32") if small else ("Double", "", "")
        parts.extend(
            text.replace("{T}", real).replace("{S}", suffix).replace("{F}", tag)
            for text in (SPECIAL_TYPES, SPECIAL_TEXT)
        )
    parts.append(
        "/// How the panels of `vlmGeneral` are spaced.\n"
        "public enum Spacing: Int32, Sendable {\n    case equal = 0\n    case cosine = 1\n}\n"
    )
    return "\n".join(parts)


def render_runtime() -> str:
    """Return the Swift text of the error, measured and result types."""
    return HEAD + RUNTIME_TEXT


def classify(funcs: list[Func]) -> dict[str, list[Func]]:
    """Group the functions by the kind of wrapper that they need."""
    groups: dict[str, list[Func]] = {
        key: [] for key in ("plain", "u", "propagate", "special", "kind")
    }
    for func in funcs:
        base = re.sub(r"_f32$", "", func.name.removeprefix("rm_aerobasic_"))
        if func.name == "rm_aerobasic_error_kind":
            groups["kind"].append(func)
        elif func.name.startswith("rm_aero_basic_") and func.name.endswith("_u"):
            groups["u"].append(func)
        elif base.endswith("_propagate"):
            groups["propagate"].append(func)
        elif base in SPECIAL:
            groups["special"].append(func)
        else:
            groups["plain"].append(func)
    return groups


def swift_names(groups: dict[str, list[Func]]) -> dict[str, list[str]]:
    """Return the Swift names of each C function, to put in the page table."""
    names: dict[str, list[str]] = {}
    for kind in ("plain", "u", "propagate"):
        for func in groups[kind]:
            suffix = "Propagate" if kind == "propagate" else ""
            base = strip_c(func.name)
            if kind == "propagate":
                base = re.sub(r"_propagate$", "", base)
            names.setdefault(camel(base) + suffix, []).append(kind)
    for func in groups["special"]:
        base = re.sub(r"_f32$", "", func.name.removeprefix("rm_aerobasic_"))
        names.setdefault(camel(base), []).append("plain")
    return names


def function_sections() -> dict[str, dict[str, str]]:
    """Read plain words, inputs and result of each function of functions.md."""
    text = FUNCTIONS_PAGE.read_text(encoding="utf-8")
    found: dict[str, dict[str, str]] = {}
    for part in re.split(r"^(?=#{1,6} )", text, flags=re.MULTILINE):
        head = re.match(r"### +`?([a-z][a-z0-9_]*)`?\s*$", part.split("\n")[0])
        words = re.search(r"\*\*In plain words:\*\* ([^\n]+(?:\n[^\n]+)*?)(?:\n\n|\Z)", part)
        if head and words and not head.group(1).endswith("_u"):
            inputs = re.search(r"\*\*Inputs:\*\*\n((?:- [^\n]*\n?)+)", part)
            result = re.search(r"\*\*Result:\*\* ([^\n]+)", part)
            found.setdefault(
                norm(head.group(1)),
                {
                    "name": head.group(1),
                    "words": " ".join(words.group(1).split()),
                    "inputs": inputs.group(1) if inputs else "",
                    "result": result.group(1) if result else "",
                },
            )
    return found


def first_sentence(text: str) -> str:
    """Return text up to the first full stop that ends a sentence."""
    cut = re.search(r"\.(?:\s|$)", text)
    return (text[: cut.start()] if cut else text).replace("|", "\\|")


def input_cell(info: dict[str, str]) -> str:
    """Return the table cell of the inputs, with units."""
    items = []
    for line in info["inputs"].strip().split("\n"):
        found = re.match(r"- `([^`]+)`: (.*)", line)
        if found:
            items.append(f"`{camel(found.group(1))}`: {first_sentence(found.group(2))}")
    return "; ".join(items) or "see the section below"


def page_block(names: dict[str, list[str]]) -> str:
    """Return the table and the sections between the page markers."""
    info = function_sections()
    swift = {norm(re.sub(r"Propagate$", "", n)): n for n in names}
    labels = {
        "plain": "`Double`, `Float`",
        "u": "`Measured`, `MeasuredF32`",
        "propagate": "`Propagate`, `PropagateF32`",
    }
    forms: dict[str, list[str]] = {}
    for name, kinds in names.items():
        key = norm(re.sub(r"Propagate$", "", name))
        for kind in dict.fromkeys(kinds):
            forms.setdefault(key, [])
            if labels[kind] not in forms[key]:
                forms[key].append(labels[kind])
    lines = [
        "| Function | Inputs, with units | Result, with unit | Forms |",
        "| --- | --- | --- | --- |",
    ]
    for key, entry in info.items():
        if key in swift:
            result = entry["result"].replace("|", "\\|") or "see the section below"
            lines.append(
                f"| `{camel(entry['name'])}` | {input_cell(entry)} | {result} "
                f"| {', '.join(forms[key])} |"
            )
        else:
            row = "| `{}` | not in this package | not in this package | none |"
            lines.append(row.format(camel(entry["name"])))
    lines.append("")
    missing = []
    for key, entry in info.items():
        if key in swift:
            lines += [
                f"### {camel(entry['name'])}",
                "",
                f"{PLAIN} {entry['words']}",
                "",
                f"**Forms:** {', '.join(forms[key])}.",
                "",
            ]
        else:
            missing.append(entry["name"])
    if missing:
        lines += ["Not in this language: " + ", ".join(sorted(missing)), ""]
    return "\n".join(lines)


def splice(page: str, block: str) -> str:
    """Put the block between the markers of the page text."""
    start, stop = page.index(BEGIN) + len(BEGIN), page.index(END)
    return page[:start] + "\n\n" + block + "\n" + page[stop:]


def build() -> dict[Path, str]:
    """Return every generated file with its text."""
    funcs, structs = read_headers()
    groups = classify(funcs)
    plain = [HEAD, "import CRiceMathAeroBasic\n"]
    plain += [render_plain(f) for f in groups["plain"]]
    uncertain = [HEAD, "import CRiceMathAeroBasic\n"]
    uncertain += [render_struct(n, f) for n, f in structs.items()]
    uncertain += [render_uncertain(f) for f in groups["u"]]
    uncertain += [render_propagate(f) for f in groups["propagate"]]
    files = {
        OUT / "Runtime.swift": render_runtime(),
        OUT / "Functions.swift": "\n".join(plain),
        OUT / "Uncertain.swift": "\n".join(uncertain),
        OUT / "Special.swift": render_special(),
    }
    if PAGE.is_file() and BEGIN in PAGE.read_text(encoding="utf-8"):
        files[PAGE] = splice(PAGE.read_text(encoding="utf-8"), page_block(swift_names(groups)))
    return files


def main(argv: list[str]) -> int:
    """Write the files, or with --check compare them."""
    files = build()
    check = "--check" in argv
    status = 0
    for path, text in files.items():
        old = path.read_text(encoding="utf-8") if path.is_file() else None
        if old == text:
            continue
        if check:
            sys.stderr.write(f"gen_swift: {path.relative_to(ROOT)} differs\n")
            status = 1
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
    return status


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
