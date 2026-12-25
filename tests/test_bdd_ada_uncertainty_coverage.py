# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/ada_uncertainty_coverage.feature.

The tool keeps no short list: every C uncertain form has an Ada form, so the list is empty.
"""

import importlib.util
from pathlib import Path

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


def missing() -> list[str]:
    """Return the names that the coverage tool prints now."""
    path = ROOT / "tools" / "ada_uncertainty_coverage.py"
    spec = importlib.util.spec_from_file_location("ada_uncertainty_coverage", path)
    if spec is None or spec.loader is None:
        raise ImportError(path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.missing(ROOT / "capi" / "include", ROOT / "ada")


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
