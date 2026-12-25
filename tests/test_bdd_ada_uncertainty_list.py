# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/ada_uncertainty_list.feature (tools/ada_uncertainty_coverage.py)."""

import importlib.util
from types import ModuleType
import tempfile
from pathlib import Path
from types import ModuleType

ROOT = Path(__file__).resolve().parents[1]
TOOL = ROOT / "tools" / "ada_uncertainty_coverage.py"
HEADER = """
/* rm_aero_basic_ghost_u is only in a comment */
int32_t rm_aero_basic_{n}_u(rm_measured x, rm_measured_out *out, void *d);
int32_t rm_aero_basic_{n}_f32_u(rm_measured_f32 x, rm_measured_out_f32 *out, void *d);
"""


def load_tool() -> ModuleType:
    """Load the tool module from its path."""
    spec = importlib.util.spec_from_file_location("ada_uncertainty_coverage", TOOL)
    if spec is None or spec.loader is None:
        raise ImportError(TOOL)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def run_tool(header: str, spec: str) -> list[str]:
    """Run the tool on temporary header and Ada directories; return the printed names."""
    with tempfile.TemporaryDirectory() as tmp:
        head, ada = Path(tmp, "inc"), Path(tmp, "ada")
        head.mkdir()
        ada.mkdir()
        (head / "x.h").write_text(header, encoding="utf-8")
        (ada / "p-m.ads").write_text(spec, encoding="utf-8")
        return load_tool().missing(head, ada)


def test_a_missing_function_is_listed_once() -> None:
    """Scenario: A missing function is listed once."""
    assert run_tool(HEADER.format(n="wing"), "package P is end P;\n") == ["wing"]


def test_a_name_in_a_comment_is_not_a_form() -> None:
    """Scenario: A name in a comment is not a form."""
    header = "int32_t rm_aerobasic_wing_propagate(const double *v);\n"
    spec = "--  procedure Wing (X : Measured);\npackage P is end P;\n"
    assert run_tool(header, spec) == ["wing"]
    real = "package P is procedure Wing (X : Measured; Ok : out Boolean); end P;\n"
    assert not run_tool(header, real)
