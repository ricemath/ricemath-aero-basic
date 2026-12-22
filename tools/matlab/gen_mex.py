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
                "  const 
KIT NOTE, NOT FILE CONTENT: this output was shortened by the kit; the file on disk is whole; show a part with sed -n A,Bp FILE (kit removed 10452 bytes)
