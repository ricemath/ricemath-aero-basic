# Copyright (c) 2026 Kevin J. Rice
"""Shared parts of the tests: the two layers and the result lines of the Rust core.

tools/gate.sh sets RICEMATH_AERO_BASIC_RESULTS: the output of the Rust example `fixture_results`,
which runs the core over each row of `tests/fixtures/` and writes the bits of each value.
"""

import os
import struct
from importlib import import_module
from math import isqrt
from pathlib import Path
from types import ModuleType

from pyrmathaerobasic import _types

ROOT = Path(__file__).resolve().parents[2]
LAYERS = ("_native_pyo3", "_ctypes")


def layer(name: str) -> ModuleType:
    """Import one layer of the package. A missing layer is an error, never a skip."""
    return import_module(f"pyrmathaerobasic.{name}")


def floats(field: str) -> list[float]:
    """Decode a comma list of 16 hex digits per value; `-` is the empty list."""
    words = [] if field == "-" else field.split(",")
    return [struct.unpack(">d", bytes.fromhex(word))[0] for word in words]


def bits(values: list[float]) -> str:
    """Encode values in the form of the result lines."""
    return ",".join(struct.pack(">d", value).hex() for value in values) or "-"


def rows() -> list[list[str]]:
    """Read the result lines; the last line gives their count."""
    lines = Path(os.environ["RICEMATH_AERO_BASIC_RESULTS"]).read_text(encoding="utf-8").splitlines()
    assert lines[-1] == f"END {len(lines) - 1}"
    return [line.split("\t") for line in lines[:-1]]


def _function_index(row: list[str]) -> int:
    """Account for the two wing functions between the stable and NACA Wasm entries."""
    number = int(row[2])
    return number - 2 if number >= 30 else number


def function_name(row: list[str]) -> str:
    """Give the Python name of the function of a line."""
    return _types.FUNCTION_NAMES[_function_index(row)] + ("_f32" if row[1] == "f32" else "")


def arguments(row: list[str]) -> tuple:
    """Give the Python arguments of a line, which holds the flat list of the WebAssembly module."""
    name, values = _types.FUNCTION_NAMES[_function_index(row)], floats(row[4])
    if name.startswith("naca5_reflex"):
        values[0] = int(values[0])
    if name == "solve_dense":
        n = (isqrt(4 * len(values) + 1) - 1) // 2
        return values, n if n * (n + 1) == len(values) else 0
    if name == "thwaites_theta":
        half = (len(values) - 1) // 2
        return values[1 : 1 + half], values[1 + half :], values[0]
    if name == "hess_smith":
        return values[1:], values[0]
    if name in {"lifting_line", "naca4_nodes", "thin_naca4_fourier", "vlm"}:
        values[-1] = int(values[-1])
    if name in {
        "naca4_thickness",
        "naca4_surface",
        "naca4_thickness_max",
        "naca5_surface",
        "naca5_reflex_surface",
    }:
        values[-1] = int(values[-1])
    if name == "naca4_nodes":
        values[-2] = int(values[-2])
    return tuple(values)


def flatten(result: object) -> list[float]:
    """Give the floats of a result in order."""
    if isinstance(result, float):
        return [result]
    assert isinstance(result, tuple), result
    return [value for item in result for value in flatten(item)]


def outcome(module: ModuleType, row: list[str]) -> tuple[str, int, str]:
    """Call a line through a layer; give the result bits, the status and the argument name."""
    try:
        result = getattr(module, function_name(row))(*arguments(row))
    except _types.AeroBasicError as error:
        return "-", error.status, error.name or "-"
    return bits(flatten(result)), 0, "-"
