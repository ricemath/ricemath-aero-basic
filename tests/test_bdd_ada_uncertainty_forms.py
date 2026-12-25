# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/ada_uncertainty_forms.feature.

The numeric scenarios run in the Ada test program (ada/tests/uncertain_tests.adb, run by
tools/gate.sh): the routines "measured joukowski", "measured naca4 camber and max" and "measured
naca5". This file checks the list of names and that the Ada routines are registered.
"""

import importlib.util
from types import ModuleType
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GROUP = {
    "joukowski_cp",
    "joukowski_lift",
    "joukowski_point",
    "naca4_camber",
    "naca4_thickness_max",
    "naca5_camber",
    "naca5_constants",
}
ROUTINES = (
    "measured joukowski f64",
    "measured joukowski f32",
    "measured naca4 camber and max",
    "measured naca5",
)


def missing() -> list[str]:
    """Return the names that the coverage tool prints now."""
    path = ROOT / "tools" / "ada_uncertainty_coverage.py"
    spec = importlib.util.spec_from_file_location("ada_uncertainty_coverage", path)
    if spec is None or spec.loader is None:
        raise ImportError(path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.missing(ROOT / "capi" / "include", ROOT / "ada")


def test_the_first_group_is_not_in_the_missing_list() -> None:
    """Scenario: The first group is not in the missing list."""
    assert GROUP.isdisjoint(missing())


def test_no_name_of_the_group_is_in_a_short_list() -> None:
    """Scenario: The first group is not in the missing list (no short-list entry)."""
    text = (ROOT / "tests" / "test_bdd_ada_uncertainty_list.py").read_text(
        encoding="utf-8"
    )
    assert not any(name in text for name in GROUP)


def test_the_ada_routines_of_the_group_are_registered() -> None:
    """Scenarios: values, correlated, seam and near-limit cases run in the Ada test program."""
    text = (ROOT / "ada" / "tests" / "uncertain_tests.adb").read_text(encoding="utf-8")
    for routine in ROUTINES:
        assert f'"{routine}"' in text
    for case in (
        "point bits",
        "camber seam corner",
        "naca5 camber seam",
        "cp trailing edge",
    ):
        assert f'"{case}"' in text


GROUP_2 = {
    "naca5_reflex_camber",
    "naca5_reflex_surface",
    "naca5_surface",
    "naca6_mean_line",
    "naca6_mean_line_g_h",
    "thin_naca4",
    "thin_naca4_fourier",
}
ROUTINES_2 = (
    "measured naca6",
    "measured thin airfoil",
    "measured naca5 surface",
    "measured naca5 reflexed",
)


def test_the_second_group_is_not_in_the_missing_list() -> None:
    """Scenario: The second group is not in the missing list."""
    assert GROUP_2.isdisjoint(missing())


def test_the_ada_routines_of_the_second_group_are_registered() -> None:
    """Scenarios: values, correlated, seam and near-limit cases run in the Ada test program."""
    text = (ROOT / "ada" / "tests" / "uncertain_tests.adb").read_text(encoding="utf-8")
    for routine in ROUTINES_2:
        assert f'"{routine}"' in text
