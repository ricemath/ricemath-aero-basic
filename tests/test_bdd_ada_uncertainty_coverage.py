# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/ada_uncertainty_coverage.feature.

The tool keeps no short list: every C uncertain form has an Ada form, so the list is empty.
"""

import importlib.util
import shutil
import tempfile
from pathlib import Path
from types import ModuleType

from test_bdd_ada_uncertainty_forms import missing

ROOT = Path(__file__).resolve().parents[1]

GROUP_2 = {
    "naca5_reflex_camber",
    "naca5_reflex_surface",
    "naca5_surface",
    "naca6_mean_line",
    "naca6_mean_line_g_h",
    "thin_naca4",
    "thin_naca4_fourier",
}
NOT_TECHNICAL = {"", "not written yet"}
SHORT_LIST: dict[str, str] = {}


def test_each_c_uncertain_form_has_an_ada_form_or_a_reason() -> None:
    """Scenario: Each C uncertain form has an Ada form or a reason."""
    assert [n for n in missing() if n not in SHORT_LIST] == []


def test_the_second_group_is_not_in_the_missing_list() -> None:
    """Scenario: Each C uncertain form has an Ada form or a reason (second group)."""
    assert GROUP_2.isdisjoint(missing())


def test_a_reason_that_is_not_technical_is_refused() -> None:
    """Scenario: A reason that is not technical is refused."""
    for name, reason in SHORT_LIST.items():
        assert reason.strip().lower() not in NOT_TECHNICAL, name


def _tool() -> ModuleType:  # one-line justification: loads the coverage tool, no second parser
    path = ROOT / "tools" / "ada_uncertainty_coverage.py"
    spec = importlib.util.spec_from_file_location("ada_uncertainty_coverage", path)
    if spec is None or spec.loader is None:
        raise ImportError(path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def check_list(short_list: dict[str, str]) -> list[str]:
    """Return the entries of a short list that the check refuses."""
    tool = _tool()
    in_c = tool.c_functions(ROOT / "capi" / "include")
    in_ada = tool.ada_functions(ROOT / "ada")
    bad = []
    for name, reason in short_list.items():
        if reason.strip().lower() in NOT_TECHNICAL or name in in_ada or name not in in_c:
            bad.append(name)
    return sorted(bad)


def test_a_removed_form_makes_the_check_fail() -> None:
    """Scenario: A removed form makes the check fail."""
    tool = _tool()
    with tempfile.TemporaryDirectory() as tmp:
        copy = Path(tmp) / "ada"
        shutil.copytree(ROOT / "ada", copy, ignore=shutil.ignore_patterns("obj", "lib"))
        spec = next(copy.rglob("*-naca4.ads"))
        text = spec.read_text(encoding="utf-8")
        spec.write_text(text.replace("Measured", "Removed_Type"), encoding="utf-8")
        found = tool.missing(ROOT / "capi" / "include", copy)
    assert "naca4_camber" in found


def test_an_old_entry_is_refused() -> None:
    """Scenario: An old entry is refused."""
    assert check_list({"naca4_camber": "no"}) == ["naca4_camber"]
    assert check_list({"no_such_function": "no"}) == ["no_such_function"]


def test_an_empty_or_untechnical_reason_is_refused() -> None:
    """Scenario: A reason that is not technical is refused (the check itself)."""
    assert check_list({"x": ""}) == ["x"]
    assert check_list({"y": "Not written yet"}) == ["y"]


def test_the_gate_runs_the_coverage_test() -> None:
    """Scenario: The gate runs the coverage test."""
    gate = (ROOT / "tools" / "gate.sh").read_text(encoding="utf-8")
    line = next(x for x in gate.splitlines() if "test_bdd_ada_uncertainty_coverage.py" in x)
    assert "||" not in line
    assert "set -e" in gate or "set -eu" in gate or "set -euo" in gate
