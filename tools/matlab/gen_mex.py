"""Generate the MEX table and wrappers; options: --check, --list, --list-skipped."""

import difflib
import re
import sys
from collections.abc import Iterator
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "matlab/generated"
COPYRIGHT = "Copyright (c) 2026 Kevin J. Rice"
SCALAR = {"double": "d", "int32_t": "i", "uint32_t": "u"}
WRAP = "+ricemath/+aerobasic/"


def declarations() -> Iterator[tuple[str, list[list[str]], bool]]:
    """Read double exports and their input types, excluding fixed functions."""
    text = (ROOT / "capi/include/ricemath_aerobasic.h").read_text()
    for name, raw in re.findall(r"^int32_t rm_aerobasic_(\w+)\(([^)]*)\);$", text, re.MULTILINE):
        if name == "error_kind" or name.endswith("_f32"):
            continue
        args = [part.strip().replace("*", "* ").rsplit(None, 1) for part in raw.split(",")]
        yield name, args[:-2], args[-2] == ["double *", "out"]


def documentation() -> dict[str, Any]:
    """Read input units, result fields and help from the C API document."""
    info = {}
    for sec in re.split(r"^### `", (ROOT / "docs/c-api.md").read_text(), flags=re.MULTILINE)[1:]:
        rows = re.findall(r"^  \| `(\w+)` \| `[^`]*` \| ([^|]*) \| ([^|]*) \|", sec, re.MULTILINE)
        result = re.search(r"^- \*\*Result:\*\* Return code\. (.*)$", sec, re.MULTILINE)
        text = result[1] if result else ""
        info[sec.split("`", 1)[0]] = (
            {name: f"{meaning.strip()} Unit: {unit.strip()}." for name, unit, meaning in rows},
            re.findall(r"`out\[\d+\]` = (\w+)", text) or ["value"],
            text,
        )
    info["thwaites_theta"] = (
        {
            "x": "Stations. Unit: length. From zero, increasing; at least two.",
            "u": "Edge speeds. Unit: length/time. Positive, finite; same length as x.",
            "nu": "Kinematic viscosity. Unit: length²/time. Positive, finite.",
        },
        ["value"],
        "Gives the momentum thickness at the last flow station.",
    )
    info["thwaites_lambda"] = (
        {
            "theta": "Momentum thickness. Unit: length. Nonnegative, finite.",
            "nu": "Kinematic viscosity. Unit: length²/time. Positive, finite.",
            "dudx": "Edge speed gradient. Unit: 1/time. Finite.",
        },
        ["value"],
        "Gives the pressure-gradient parameter from momentum thickness.",
    )
    info["thwaites_l_cb"] = (
        {"lambda": "Pressure-gradient parameter. Unit: 1. See the model range."},
        ["value"],
        "Gives the laminar shear correlation.",
    )
    info["thwaites_h_cb"] = (
        {"lambda": "Pressure-gradient parameter. Unit: 1. See the model range."},
        ["value"],
        "Gives the laminar shape factor.",
    )
    info["kp_delta_star_ratio"] = (
        {"lambda": "Pressure-gradient parameter. Unit: 1. See the model range."},
        ["value"],
        "Gives the displacement thickness divided by layer thickness.",
    )
    info["kp_theta_ratio"] = (
        {"lambda": "Pressure-gradient parameter. Unit: 1. See the model range."},
        ["value"],
        "Gives the momentum thickness divided by layer thickness.",
    )
    info["kp_wall_shear_parameter"] = (
        {"lambda": "Pressure-gradient parameter. Unit: 1. See the model range."},
        ["value"],
        "Gives the wall shear parameter of the quartic profile.",
    )
    info["head_h1_cb"] = (
        {"h": "Shape factor. Unit: 1. Above 1.1 for Head; above 1 for skin friction, finite."},
        ["value"],
        "Gives the turbulent entrainment shape parameter.",
    )
    info["head_entrainment_f_cb"] = (
        {"h1": "Entrainment shape parameter. Unit: 1. Above 3, finite."},
        ["value"],
        "Gives the turbulent entrainment function.",
    )
    info["ludwieg_tillmann_cf"] = (
        {
            "h": "Shape factor. Unit: 1. Above 1.1 for Head; above 1 for skin friction, finite.",
            "re_theta": "Momentum-thickness Reynolds number. Unit: 1. Positive, finite.",
        },
        ["value"],
        "Gives the turbulent skin-friction coefficient.",
    )
    for name in ("lifting_line_general", "lifting_line_nonlinear", "vlm_general"):
        info[name] = (
            {},
            ["CL", "CDi", "CM" if name == "vlm_general" else "Cl"],
            "General wing coefficients. Angles use radians; coefficients have no unit.",
        )
    return info


def adapter(name: str, inputs: list[list[str]], *, single: bool) -> str:
    """Generate a precision-specific adapter to the shared argument representation."""
    suffix, real = ("_f32", "float") if single else ("", "double")
    args = [f"({real if ty == 'double' else ty})a[{i}]" for i, (ty, _) in enumerate(inputs)]
    return (
        f"static int32_t rm_mex_{name}{suffix}(const double *a, {real} *out,\n"
        "    RmAerobasicErrorDetail *d)\n{\n"
        f"  return rm_aerobasic_{name}{suffix}({', '.join([*args, 'out', 'd'])});\n}}\n"
    )


# Buffer sizes follow docs/c-api.md; counts are checked before any allocation.
BUFFERS = {
    "lifting_line_general": (
        ["aspect_ratio", "taper", "alpha", "a0"],
        "dddd",
        "3",
        "",
        ["CL", "CDi", "Cl"],
    ),
    "lifting_line_nonlinear": (
        ["aspect_ratio", "taper", "alpha", "section", "damping", "tolerance", "max_steps"],
        "ddddddd",
        "3",
        "",
        ["CL", "CDi", "Cl"],
    ),
    "vlm_general": (
        [
            "aspect_ratio",
            "taper",
            "sweep",
            "alpha",
            "strips",
            "rows",
            "spacing",
            "dihedral",
            "camber_slope",
            "xref",
            "zref",
        ],
        "ddddssidd dd".replace(" ", ""),
        "3",
        "",
        ["CL", "CDi", "CM"],
    ),
    "thwaites_theta": (["x", "u", "nu"], "ddd", "1", "", ["value"]),
    "solve_dense": (["a", "n"], "ds", "n <= len ? n : 0", "", ["value"]),
    "lifting_line": (
        ["aspect_ratio", "taper", "alpha_root", "washout", "a0", "n"],
        "ddddds",
        "3",
        "n <= 500 ? rm_work_length(n) : 0",
        ["CL", "CDi", "e"],
    ),
    "naca4_nodes": (["m", "p", "t", "te", "out_len"], "dddis", "2 * n", "", ["value"]),
    "hess_smith": (
        ["nodes", "alpha"],
        "dd",
        "3",
        "rm_work_length(n)",
        ["cl_circulation", "cl_pressure", "cm_origin", "cp"],
    ),
    "vlm": (
        ["aspect_ratio", "taper", "sweep", "alpha", "n"],
        "dddds",
        "2",
        "n <= 500 ? rm_work_length(n) : 0",
        ["CL", "CDi"],
    ),
}


def buffer_prelude(name: str) -> str:
    """Generate input validation and counts before allocating any buffers."""
    args, kinds, _, _, _ = BUFFERS[name]
    vector = name in {"solve_dense", "hess_smith"}
    lines = [
        f"static int32_t rm_mex_buffer_{name}(const mxArray *p[], int single,",
        "    mxArray **result, RmAerobasicErrorDetail *d)",
        "{",
        f"  double a[{len(args)}] = {{0}};",
    ]
    for i, kind in enumerate(kinds):
        if not (vector and i == 0):
            lines.append(f"  a[{i}] = rm_scalar(p[{i + 1}], '{kind}');")
    if vector:
        lines.append("  const size_t len = rm_vector_length(p[1]);")
    if name == "hess_smith":
        lines += [
            "  if (len % 2 != 0) {",
            '    rm_fail("invalid_input", "hess_smith", "nodes must be x, y pairs");',
            "  }",
        ]
    count = "len / 2" if name == "hess_smith" else f"(size_t)a[{len(args) - 1}]"
    lines += [f"  const size_t n = {count};"]
    if name == "naca4_nodes":
        lines += [
            "  if (n > 100001) {",
            '    rm_fail("invalid_input", "naca4_nodes", "node count exceeds 100001");',
            "  }",
        ]
    return "\n".join(lines)


def buffer_calls(name: str, inputs: list[list[str]]) -> list[str]:
    """Build the two precision-specific C argument lists from the header."""
    args, _, _, work, _ = BUFFERS[name]
    if name == "naca4_nodes":
        inputs = [*inputs[:-1], ["size_t", "out_len"]]
    calls = []
    for single, real in ((True, "float"), (False, "double")):
        actual = []
        for ty, arg in (*inputs, ["double *", "out"]):
            if arg in {"a", "nodes"}:
                value = f"({real} *)mxGetData(v)"
            elif arg in {"out", "work", "cp"}:
                value = f"({real} *)mxGetData({arg})"
            elif arg in {"a_len", "nodes_len", "work_len", "cp_len"}:
                value = {
                    "a_len": "len",
                    "nodes_len": "n",
                    "work_len": work,
                    "cp_len": "n > 0 ? n - 1 : 0",
                }[arg]
            elif arg == "out_len":
                value = "n"
            else:
                value = f"({real if ty == 'double' else ty})a[{args.index(arg)}]"
            actual.append(value)
        # naca4_nodes has out before out_len, unlike fixed-output functions.
        if name == "naca4_nodes":
            actual = [*actual[:-2], actual[-1], actual[-2]]
        calls.append(f"rm_aerobasic_{name}{'_f32' if single else ''}({', '.join([*actual, 'd'])})")
    return calls


def theta_adapter() -> str:
    """Generate the two-vector adapter with a shared station count."""
    return """static int32_t rm_mex_buffer_thwaites_theta(const mxArray *p[], int single,
    mxArray **result, RmAerobasicErrorDetail *d)
{
  const size_t n = rm_vector_length(p[1]);
  if (n != rm_vector_length(p[2])) {
    rm_fail("invalid_input", "x", "x and u need the same length, at least 2");
  }
  const double nu = rm_scalar(p[3], 'd');
  mxArray *x = rm_copy_vector(p[1], single);
  mxArray *u = rm_copy_vector(p[2], single);
  mxArray *out = rm_buffer(1, single);
  const int32_t code = single ? rm_aerobasic_thwaites_theta_f32(
      (const float *)mxGetData(x), (const float *)mxGetData(u), n, (float)nu,
      (float *)mxGetData(out), d) : rm_aerobasic_thwaites_theta(
      (const double *)mxGetData(x), (const double *)mxGetData(u), n, nu,
      (double *)mxGetData(out), d);
  mxDestroyArray(x);
  mxDestroyArray(u);
  const char *keys[] = {"value"};
  *result = rm_pack(out, 1, keys, NULL);
  return code;
}"""


def wing_adapter(name: str) -> str:
    """Generate full-span wing adapters, containing callback failures until C returns."""
    args, _, _, _, fields = BUFFERS[name]
    lines = [
        f"static int32_t rm_mex_buffer_{name}(const mxArray *p[], int single,",
        "    mxArray **result, RmAerobasicErrorDetail *d)",
        "{",
        "  const double ar = rm_scalar(p[1], 'd');",
        "  const double taper = rm_scalar(p[2], 'd');",
    ]
    if name == "vlm_general":
        lines += [
            "  const double sweep = rm_scalar(p[3], 'd');",
            "  const double alpha = rm_scalar(p[4], 'd');",
            "  const size_t strips = (size_t)rm_scalar(p[5], 's');",
            "  const size_t rows = (size_t)rm_scalar(p[6], 's');",
            "  const int32_t spacing = (int32_t)rm_scalar(p[7], 'i');",
            "  const double dihedral = rm_scalar(p[8], 'd');",
            "  const size_t len = rm_vector_length(p[9]);",
            "  const double xref = rm_scalar(p[10], 'd');",
            "  const double zref = rm_scalar(p[11], 'd');",
            "  const size_t n = strips <= 100 && rows <= 8 ? strips * rows : 0;",
            "  const size_t size = n <= 200 ? rm_work_length(n) : 0;",
            "  mxArray *v = rm_copy_vector(p[9], single);",
        ]
    else:
        lines += [
            "  const size_t n = rm_vector_length(p[3]);",
            "  mxArray *v = rm_copy_vector(p[3], single);",
        ]
        if name == "lifting_line_general":
            lines += [
                "  const double a0 = rm_scalar(p[4], 'd');",
                "  const size_t size = n <= 500 ? rm_work_length(n) : 0;",
            ]
        else:
            lines += [
                "  const double damping = rm_scalar(p[5], 'd');",
                "  const double tolerance = rm_scalar(p[6], 'd');",
                "  const uint32_t steps = (uint32_t)rm_scalar(p[7], 'u');",
                "  const size_t size = n <= 500 ? 2 * n : 0;",
                "  RmSectionContext ctx = {mxDuplicateArray(p[4]), NULL};",
            ]
    lines += [
        "  mxArray *work = rm_buffer(size, single);",
        "  mxArray *out = rm_buffer(3, single);",
    ]
    calls = []
    for small, real in ((True, "float"), (False, "double")):
        prefix = f"({real})ar, ({real})taper, "
        if name == "vlm_general":
            prefix += (
                f"({real})sweep, ({real})alpha, strips, rows, spacing, "
                f"({real})dihedral, (const {real} *)mxGetData(v), len, "
                f"({real})xref, ({real})zref, "
            )
        else:
            prefix += f"(const {real} *)mxGetData(v), n, "
            prefix += (
                f"rm_section_{real}, &ctx, ({real})damping, ({real})tolerance, steps, "
                if name.endswith("nonlinear")
                else f"({real})a0, "
            )
        calls.append(
            f"rm_aerobasic_{name}{'_f32' if small else ''}("
            + prefix
            + f"({real} *)mxGetData(work), size, ({real} *)mxGetData(out), d)"
        )
    lines += [
        f"  const int32_t code = single ? {calls[0]} : {calls[1]};",
        "  mxDestroyArray(v);",
        "  mxDestroyArray(work);",
    ]
    if name.endswith("nonlinear"):
        lines += [
            "  mxDestroyArray(ctx.function);",
            "  if (ctx.failure != NULL) {",
            "    mxArray *failure = ctx.failure;",
            "    mxDestroyArray(out);",
            '    (void)mexCallMATLAB(0, NULL, 1, &failure, "rethrow");',
            "    mxDestroyArray(failure);",
            '    rm_fail("invalid_input", "section", "callback failed");',
            "  }",
        ]
    quoted = ", ".join(f'"{field}"' for field in fields)
    lines += [
        f"  const char *keys[] = {{{quoted}}};",
        "  *result = rm_pack(out, 3, keys, NULL);",
        "  return code;",
        "}",
    ]
    return "\n".join(lines) + "\n"


def buffer_adapter(name: str, inputs: list[list[str]]) -> str:
    """Generate buffer ownership and pack the C result into MATLAB values."""
    if name in {"lifting_line_general", "lifting_line_nonlinear", "vlm_general"}:
        return wing_adapter(name)
    if name == "thwaites_theta":
        return theta_adapter()
    _, _, length, work, fields = BUFFERS[name]
    vector = name in {"solve_dense", "hess_smith"}
    lines = [buffer_prelude(name)]
    if vector:
        lines.append("  mxArray *v = rm_copy_vector(p[1], single);")
    lines.append(f"  mxArray *out = rm_buffer({length}, single);")
    if work:
        lines.append(f"  mxArray *work = rm_buffer({work}, single);")
    if name == "hess_smith":
        lines.append("  mxArray *cp = rm_buffer(n > 0 ? n - 1 : 0, single);")
    calls = buffer_calls(name, inputs)
    lines += [f"  const int32_t code = single ? {calls[0]}", f"      : {calls[1]};"]
    if vector:
        lines.append("  mxDestroyArray(v);")
    if work:
        lines.append("  mxDestroyArray(work);")
    quoted = ", ".join(f'"{f}"' for f in fields)
    lines += [
        f"  const char *keys[] = {{{quoted}}};",
        f"  *result = rm_pack(out, {len(fields)}, keys, "
        + ("cp" if name == "hess_smith" else "NULL")
        + ");",
        "  return code;",
        "}",
    ]
    return "\n".join(lines)


def build() -> tuple[dict[str, str], dict[str, Any], dict[str, str]]:
    """Build all generated text in memory, returning files, bound names and skipped names."""
    bound, skipped, files = {}, {}, {"miss_hit.cfg": "enable: false\n"}
    info = documentation()
    table = [
        "/* Generated by tools/matlab/gen_mex.py. Do not edit by hand. */",
        '#include "ricemath_aerobasic.h"',
        "typedef struct { const char *name; int nin; const char *kinds; int nout;",
        "  const char *const *fields;",
        "  int32_t (*call64)(const double *, double *, RmAerobasicErrorDetail *);",
        "  int32_t (*call32)(const double *, float *, RmAerobasicErrorDetail *);",
        "} RmMexEntry;",
        "#define RM_MEX_MAX_IN 8",
        "#define RM_MEX_MAX_OUT 8",
    ]
    table.append(
        'typedef struct { mxArray *function; mxArray *failure; } RmSectionContext;\nstatic double rm_section_double(size_t station, double angle, void *context)\n{\n  RmSectionContext *ctx = (RmSectionContext *)context;\n  if (ctx->failure != NULL) { return NAN; }\n  mxArray *index = mxCreateDoubleScalar((double)station);\n  mxArray *effective = mxCreateDoubleScalar(angle);\n  mxArray *args[] = {ctx->function, index, effective};\n  mxArray *value = NULL;\n  ctx->failure = mexCallMATLABWithTrap(1, &value, 3, args, "feval");\n  mxDestroyArray(index);\n  mxDestroyArray(effective);\n  double result = NAN;\n  if (ctx->failure == NULL && value != NULL && !mxIsComplex(value) &&\n      !mxIsSparse(value) && (mxIsDouble(value) || mxIsSingle(value)) &&\n      mxGetNumberOfElements(value) == 1) { result = rm_element(value, 0); }\n  if (value != NULL) { mxDestroyArray(value); }\n  return result;\n}\nstatic float rm_section_float(size_t station, float angle, void *context)\n{\n  return (float)rm_section_double(station, (double)angle, context);\n}\n'
    )
    entries = []
    buffer_entries = []
    for name, inputs, output_ok in declarations():
        if name in BUFFERS:
            args, _, _, _, fields = BUFFERS[name]
            bound[name] = args
            table.append(buffer_adapter(name, inputs))
            buffer_entries.append(f'  {{"{name}", {len(args)}, rm_mex_buffer_{name}}},')
            files[WRAP + name + ".m"] = wrapper(
                name,
                args,
                [
                    *[f"{arg}: {info[name][0].get(arg, 'Unit: none.')}" for arg in args],
                    "Slice inputs are real vectors; returned buffers are columns.",
                    "Output: "
                    + (
                        "column vector."
                        if len(fields) == 1
                        else f"struct with fields {', '.join(fields)}."
                    ),
                    "Scratch buffers are allocated by the gateway.",
                ],
            )
            continue
        if not output_ok or any(ty not in SCALAR for ty, _ in inputs):
            skipped[name] = "unsupported argument"
            continue
        bound[name] = inputs
        units, fields, text = info[name]
        table.extend(adapter(name, inputs, single=s) for s in (False, True))
        quoted = ", ".join(f'"{field}"' for field in fields)
        table.append(f"static const char *const rm_mex_fields_{name}[] = {{{quoted}}};")
        kinds = "".join(SCALAR[ty] for ty, _ in inputs)
        entries.append(
            f'  {{"{name}", {len(inputs)}, "{kinds}", {len(fields)}, '
            f"rm_mex_fields_{name}, rm_mex_{name}, rm_mex_{name}_f32}},"
        )
        help_lines = [f"{arg}: {units.get(arg, 'Unit: none.')}" for _, arg in inputs]
        help_lines.extend((text, f"Output fields: {', '.join(fields)}."))
        files[WRAP + name + ".m"] = wrapper(name, [arg for _, arg in inputs], help_lines)
    table.extend(
        (
            f"#define RM_MEX_COUNT {len(entries)}",
            "static const RmMexEntry rm_mex_table[] = {",
            *entries,
            "};",
        )
    )
    table.extend(
        (
            "typedef struct { const char *name; int nin;",
            "  int32_t (*call)(const mxArray **, int, mxArray **, RmAerobasicErrorDetail *);",
            "} RmMexBufferEntry;",
            f"#define RM_MEX_BUFFER_COUNT {len(buffer_entries)}",
            "static const RmMexBufferEntry rm_mex_buffers[] = {",
            *buffer_entries,
            "};",
        )
    )
    files["ricemath_aerobasic_mex_table.h"] = "\n".join(table) + "\n"
    files[WRAP + "version.m"] = wrapper("version", [], ["Output: version text. Errors: none."])
    return files, bound, skipped


def wrapper(name: str, args: list[str], help_lines: list[str]) -> str:
    """Generate a wrapper with usage, units, outputs and error help."""
    usage = f"ricemath.aerobasic.{name}({', '.join(args)})"
    help_lines = [
        f"result = {usage}",
        f"[result, err] = {usage}",
        *help_lines,
        *(
            []
            if name in BUFFERS
            else ["Real arrays of one size or scalars broadcast; input shape is kept."]
        ),
        "Single input calls the single precision C export and gives single.",
        ("Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives"),
        "result = [] and err with status, kind_name, message and detail fields.",
        COPYRIGHT,
    ]
    call = ", ".join([f"'{name}'", *args])
    return (
        f"function varargout = {name}({', '.join(args)})\n"
        f"%{name.upper()} Calls the C library.\n"
        + "".join(f"%   {line}\n" for line in help_lines)
        + f"  [varargout{{1:max(nargout, 1)}}] = ricemath_aerobasic_call({call});\nend\n"
    )


def main(argv: list[str]) -> int:
    """Write generated files or report names and reproducibility differences."""
    files, bound, skipped = build()
    if "--list" in argv or "--list-skipped" in argv:
        names = [n for n in bound if n not in BUFFERS] + [n for n in bound if n in BUFFERS]
        listing = names if "--list" in argv else [f"{n}: {r}" for n, r in skipped.items()]
        if listing:
            print("\n".join(listing))
        return 0
    if "--check" in argv:
        actual = {str(p.relative_to(OUT)): p.read_text() for p in OUT.rglob("*") if p.is_file()}
        diff = "".join(
            "".join(
                difflib.unified_diff(
                    actual.get(p, "").splitlines(keepends=True),
                    files.get(p, "").splitlines(keepends=True),
                    p,
                    "generated",
                )
            )
            for p in sorted(actual.keys() | files.keys())
            if actual.get(p) != files.get(p)
        )
        for stale in actual.keys() - files.keys():
            print(f"stale file {stale}")
        sys.stdout.write(diff)
        return int(actual != files)
    for rel, text in files.items():
        path = OUT / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
