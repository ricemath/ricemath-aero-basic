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
    family_inputs = {
        "designation": "Reflexed designation. Unit: none. 221, 231, 241 or 251.",
        "design_cl": "Design lift coefficient. Unit: none. Finite in (0, 2].",
        "x": "Chord position. Unit: chord. [0, 1] for reflexed; (0, 1] for 6-series.",
        "t": "Thickness ratio. Unit: chord. Finite in (0, 1].",
        "te": "Trailing edge. Unit: none. 0 open or 1 closed.",
        "a": "Loaded chord fraction. Unit: none. Finite in [0, 1).",
    }
    for name, fields, text in (
        (
            "naca5_reflex_constants",
            ["m", "k1", "k2k1"],
            "Reflexed mean-line constants, dimensionless.",
        ),
        (
            "naca5_reflex_camber",
            ["yc", "slope"],
            "Reflexed mean-line height (chord) and slope (dimensionless).",
        ),
        (
            "naca5_reflex_surface",
            ["xu", "yu", "xl", "yl"],
            "Reflexed surface coordinates in chord units.",
        ),
        (
            "naca6_mean_line",
            ["yc", "slope"],
            "6-series mean-line height (chord) and slope (dimensionless).",
        ),
        ("naca6_mean_line_g_h", ["g", "h"], "6-series constants, dimensionless."),
    ):
        info[name] = (family_inputs, fields, text)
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


BUFFERS.update(
    {
        "lifting_line_general": (
            ["aspect_ratio", "taper", "alpha", "a0"],
            "",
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
                "moment_ref",
            ],
            "",
            "3",
            "",
            ["CL", "CDi", "CM"],
        ),
    }
)


def wing_adapter(name: str) -> str:
    """Generate the expanded wing calls with owned vectors and bounded workspace."""
    lattice = name == "vlm_general"
    lines = [
        f"static int32_t rm_mex_buffer_{name}(const mxArray *p[], int single,",
        "    mxArray **result, RmAerobasicErrorDetail *d)",
        "{",
    ]
    if lattice:
        for i, kind in enumerate("ddddssid", 1):
            lines.append(f"  const double a{i} = rm_scalar(p[{i}], '{kind}');")
        lines += [
            "  const size_t n = (size_t)a5;",
            "  const size_t rows = (size_t)a6;",
            "  const size_t panels = n <= 100 && rows <= 8 ? n * rows : 0;",
            "  const size_t length = panels <= 200 ? rm_work_length(panels) : 0;",
            "  const size_t count = rm_vector_length(p[9]);",
            "  if (rm_vector_length(p[10]) != 2) {",
            '    rm_fail("invalid_input", "moment_ref", "must contain two values");',
            "  }",
            "  mxArray *v = rm_copy_vector(p[9], single);",
            "  mxArray *ref = rm_copy_vector(p[10], single);",
        ]
    else:
        lines += [
            "  const double ar = rm_scalar(p[1], 'd');",
            "  const double taper = rm_scalar(p[2], 'd');",
            "  const double a0 = rm_scalar(p[4], 'd');",
            "  const size_t n = rm_vector_length(p[3]);",
            "  const size_t length = n <= 500 ? rm_work_length(n) : 0;",
            "  mxArray *v = rm_copy_vector(p[3], single);",
        ]
    lines += [
        "  mxArray *work = rm_buffer(length, single);",
        "  mxArray *out = rm_buffer(3, single);",
    ]
    calls = []
    for suffix, real in (("_f32", "float"), ("", "double")):
        if lattice:
            args = [
                *(f"({real})a{i}" for i in range(1, 5)),
                "n",
                "rows",
                "(int32_t)a7",
                f"({real})a8",
                f"(const {real} *)mxGetData(v)",
                "count",
                f"(const {real} *)mxGetData(ref)",
            ]
        else:
            args = [
                f"({real})ar",
                f"({real})taper",
                f"(const {real} *)mxGetData(v)",
                "n",
                f"({real})a0",
            ]
        args += [f"({real} *)mxGetData(work)", "length", f"({real} *)mxGetData(out)", "d"]
        calls.append(f"rm_aerobasic_{name}{suffix}({', '.join(args)})")
    lines += [
        f"  const int32_t code = single ? {calls[0]} : {calls[1]};",
        "  mxDestroyArray(v);",
        "  mxDestroyArray(work);",
    ]
    if lattice:
        lines.append("  mxDestroyArray(ref);")
    last = "CM" if lattice else "Cl"
    lines += [
        f'  const char *keys[] = {{"CL", "CDi", "{last}"}};',
        "  *result = rm_pack(out, 3, keys, NULL);",
        "  return code;",
        "}",
    ]
    return "\n".join(lines)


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


def buffer_adapter(name: str, inputs: list[list[str]]) -> str:
    """Generate buffer ownership and pack the C result into MATLAB values."""
    if name in {"vlm_general", "lifting_line_general"}:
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
    for name in ("vlm_general", "lifting_line_general"):
        info.setdefault(name, ({}, [], ""))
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
