# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/ada_uncertain_first_half.feature.

The numeric scenarios run in the Ada test program (ada/tests/uncertain_tests.adb, run by
tools/gate.sh). This file checks the list.
"""

import importlib.util
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
WRITTEN = {"elliptic_wing", "naca4_thickness"}


def test_the_first_half_has_ada_forms() -> None:
    """Scenario: The first half has Ada forms (the names written in this task are not listed)."""
    path = ROOT / "tools" / "ada_uncertainty_coverage.py"
    spec = importlib.util.spec_from_file_location("ada_uncertainty_coverage", path)
    if spec is None or spec.loader is None:
        raise ImportError(path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    assert WRITTEN.isdisjoint(module.missing(ROOT / "capi" / "include", ROOT / "ada"))
