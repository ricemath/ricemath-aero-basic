# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/aerobasic_matlab.feature (Octave; skipped without the MEX file)."""

import os
import re
import shutil
import subprocess
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
MEX = ROOT / "target/matlab/ricemath_aerobasic_mex.mex"
needs_octave =pytest.mark.skipif(
    shutil.which("octave") is None or not MEX.exists(), reason="Octave or the MEX file is missing"
)


def run_octave(test_file: str) -> str:
    """Run one matlab/tests file through test() and return its pass line."""
    code = (
        "addpath('matlab/src','matlab/generated','target/matlab','matlab/tests');"
        f"[p,t]=test('matlab/tests/{test_file}','quiet');printf('%d of %d\\n',p,t);exit(p~=t);"
    )
    done = subprocess.run(
        [
            "/bin/sh",
            "-c",
            'exec "$OCTAVE" --no-gui --no-window-system --norc --quiet --eval "$CODE"',
        ],
        env={**os.environ, "OCTAVE": str(shutil.which("octave")), "CODE": code},
        cwd=ROOT,
        capture_output=True,
        text=True,
        timeout=50,
        check=False,
    )
    assert done.returncode == 0, done.stdout + done.stderr
    return done.stdout


@needs_octave
def test_plain_calls_remain_unchanged() -> None:
    """Scenario: Plain MATLAB calls remain unchanged."""
    for name in ("test_errors.m", "test_general.m"):
        assert " of " in run_octave(name)


@needs_octave
@pytest.mark.parametrize("name", ["test_measured.m"])
def test_measured_scenarios(name: str) -> None:
    """Scenarios: reference, invalid inputs, limits, corners and unavailable outputs."""
    out = run_octave(name)
    passed, total = re.search(r"(\d+) of (\d+)", out).groups()  # type: ignore[union-attr]
    assert passed == total


def test_page_explains_measured_calls() -> None:
    """Scenario: MATLAB page explains measured calls."""
    text = (ROOT / "docs/matlab.md").read_text()
    quick, measured = text.index("## Quick start"), text.index("## Measured inputs")
    assert quick < measured
    assert "uncertain" not in text[:measured].lower()
    section = text[measured : text.index("## Accuracy")]
    for word in ("Plain calls do not change", "independent", "gradient", "Uncertain"):
        assert word in section
    assert section.index("independent") < section.index("abs(a.gradient")


def test_gate_runs_the_matlab_checks() -> None:
    """Scenario: All aerobasic bindings pass the repository gate."""
    gate = (ROOT / "tools/gate.sh").read_text()
    assert "tools/matlab/gen_mex.py --check" in gate
    assert "run_tests()" in gate
