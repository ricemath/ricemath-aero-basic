# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/ada_uncertainty_coverage.feature.

The comparison is done by tools/ada_uncertainty_coverage.py (no second parser).
"""

import importlib.util
import shutil
import tempfile
from pathlib import Path
from types import ModuleType

ROOT = Path(__file__).resolve().parents[1]
TOOL = ROOT / "tools" / "ada_uncertainty_coverage.py"
HEADERS = ROOT / "capi" / "include"
ADA = ROOT / "ada"
GATE = ROOT / "tools" / "gate.sh"

# Functions with a C uncertainty form that cannot have an Ada form: name -> technical reason.
# "Not written yet" is not a reason. docs/uncertainty-scope.md gives no such function today.
NO_ADA_FORM: dict[str, str] = {}

BAD_REASONS = {"", "not written yet"}


def load_tool() -> ModuleType:
    """Load the comparison tool from its path."""
    spec = importlib.util.spec_from_file_location("ada_uncertainty_coverage", TOOL)
    if spec is None or spec.loader is None:
        raise ImportError(TOOL)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def list_faults(short_list: dict[str, str], header_dir: Path, ada_dir: Path) -> list[str]:
    """Return one message per fault of the short list and of the coverage."""
    tool = load_tool()
    in_c = tool.c_functions(header_dir)
    in_ada = tool.ada_functions(ada_dir)
    faults = []
    for name, reason in sorted(short_list.items()):
        if reason.strip().strip(".").lower() in BAD_REASONS:
            faults.append(f"{name}: reason is empty or not technical")
        if name in in_ada:
            faults.append(f"{name}: has an Ada form, remove it from the short list")
        if name not in in_c:
            faults.append(f"{name}: is not in the C header, remove it from the short list")
    for name in tool.missing(header_dir, ada_dir):
        if name not in short_list:
            faults.append(f"{name}: no Ada uncertainty form and no reason in the short list")
    return faults


def test_each_c_uncertainty_form_has_an_ada_form_or_a_reason() -> None:
    """Scenario: Each C uncertainty form has an Ada form or a reason."""
    assert list_faults(NO_ADA_FORM, HEADERS, ADA) == []


def test_a_removed_form_makes_the_check_fail() -> None:
    """Scenario: A removed form makes the check fail (temporary copy; ada/ unchanged)."""
    tool = load_tool()
    with tempfile.TemporaryDirectory() as tmp:
        copy = Path(tmp, "ada")
        shutil.copytree(ADA, copy)
        spec = copy / "src" / "ricemath_aero_basic-lifting_line.ads"
        text = spec.read_text(encoding="utf-8")
        marker = "   procedure Elliptic_Wing\n     (Aspect_Ratio, A0, Alpha : Measured;"
        assert marker in text
        spec.write_text(text.replace(marker, "   procedure Elliptic_Wing_Gone\n     (Aspect_Ratio, A0, Alpha : Real;"))
        # Fully remove both Measured overloads of Elliptic_Wing so no Measured input is left.
        text = spec.read_text(encoding="utf-8").replace("Alpha : Measured;", "Alpha : Real;")
        spec.write_text(text, encoding="utf-8")
        found = list_faults(NO_ADA_FORM, HEADERS, copy)
        assert any(f.startswith("elliptic_wing") for f in found), found
        assert "elliptic_wing" in tool.missing(HEADERS, copy)


def test_a_reason_that_is_not_technical_is_refused() -> None:
    """Scenario: A reason that is not technical is refused."""
    faults = list_faults({"naca4_thickness": "", "naca4_surface": "Not written yet"}, HEADERS, ADA)
    assert any(f.startswith("naca4_thickness:") and "reason" in f for f in faults), faults
    assert any(f.startswith("naca4_surface:") and "reason" in f for f in faults), faults


def test_an_old_entry_is_refused() -> None:
    """Scenario: An old entry is refused."""
    faults = list_faults(
        {"elliptic_wing": "has a form now", "no_such_function": "a real reason"}, HEADERS, ADA
    )
    assert any(f.startswith("elliptic_wing:") and "Ada form" in f for f in faults), faults
    assert any(f.startswith("no_such_function:") and "C header" in f for f in faults), faults


def test_the_gate_runs_the_coverage_test() -> None:
    """Scenario: The gate runs the coverage test."""
    lines = GATE.read_text(encoding="utf-8").splitlines()
    assert "set -e" in " ".join(lines[:40]) or any(line.startswith("set -") and "e" in line for line in lines)
    run = [line for line in lines if "tests/test_bdd_ada_uncertainty_coverage.py" in line]
    assert run, "gate.sh does not run the coverage test"
    assert all(not line.rstrip().endswith("|| true") for line in run)
