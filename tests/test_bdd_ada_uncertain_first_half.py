# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/ada_uncertain_first_half.feature.

The numeric scenarios run in the Ada test program (ada/tests/uncertain_tests.adb, run by
tools/gate.sh). This file checks the list.
"""

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
WRITTEN = {"elliptic_wing", "naca4_thickness"}


def test_the_first_half_has_ada_forms() -> None:
    """Scenario: The first half has Ada forms (the names written in this task are not listed)."""
    done = subprocess.run(
        [sys.executable, "-I", str(ROOT / "tools" / "ada_uncertainty_coverage.py")],
        capture_output=True, text=True, check=True, timeout=30, cwd=ROOT,
    )
    assert WRITTEN.isdisjoint(done.stdout.split())
