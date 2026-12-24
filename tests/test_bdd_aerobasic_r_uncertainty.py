# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/aerobasic_r_uncertainty.feature (R sources and the R tests)."""

import re
import shutil
import subprocess
import time
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
FEATURE = (ROOT / "tests/features/aerobasic_r_uncertainty.feature").read_text()
R_SOURCE = (ROOT / "r/R/uncertain.R").read_text()
R_PLAIN = (ROOT / "r/R/aerobasic.R").read_text()
C_SOURCE = (ROOT / "r/src/init.c").read_text()
R_TEST = ROOT / "r/tests/testthat/test-uncertain.R"

SCENARIOS = (
    "Plain R calls remain unchanged",
    "R propagates measured inputs",
    "R preserves correlations across calls",
    "R rejects invalid measured inputs",
    "R reports limits and corners",
    "R reports unavailable outputs",
    "R changes respect execution guardrails",
)
IN_SCOPE = [
    "naca4_thickness",
    "naca4_camber",
    "naca4_surface",
    "naca4_thickness_max",
    "joukowski_point",
    "joukowski_lift",
    "joukowski_cp",
    "elliptic_wing",
    "naca5_constants",
    "naca5_camber",
    "naca5_surface",
    "thin_naca4",
    "thin_naca4_fourier",
    "thwaites_lambda",
    "thwaites_l_cb",
    "thwaites_h_cb",
    "kp_delta_star_ratio",
    "kp_theta_ratio",
    "kp_wall_shear_parameter",
    "head_h1_cb",
    "head_entrainment_f_cb",
    "ludwieg_tillmann_cf",
    "naca5_reflex_camber",
    "naca5_reflex_surface",
    "naca6_mean_line",
    "naca6_mean_line_g_h",
]


def test_feature_has_every_scenario() -> None:
    """Scenario: all scenarios of the feature file are named and tested in R."""
    for name in SCENARIOS:
        assert f"Scenario: {name}" in FEATURE
    assert len(re.findall(r"^\s*Scenario:", FEATURE, re.MULTILINE)) == len(SCENARIOS)
    text = R_TEST.read_text()
    for name in SCENARIOS[:-1]:
        assert f'test_that("{name}"' in text


def test_plain_r_calls_remain_unchanged() -> None:
    """Scenario: Plain R calls remain unchanged (no new dependency, plain path first)."""
    description = (ROOT / "r/DESCRIPTION").read_text()
    assert not re.search(r"^(Imports|Depends):", description, re.MULTILINE)
    assert "useDynLib" in (ROOT / "r/NAMESPACE").read_text()
    # The uncertain path starts only when an argument is an object or a list.
    assert "is.object(a) || is.list(a)" in R_PLAIN
    assert "args <- unlist(args, use.names = FALSE)" in R_PLAIN


def test_every_in_scope_function_is_covered() -> None:
    """Scenario: R propagates measured inputs (every in-scope function has a table row)."""
    for name in IN_SCOPE:
        assert f'list("{name}"' in R_SOURCE
        assert f"ROW({name}," in C_SOURCE
        assert re.search(rf"^{name} <- function", R_PLAIN, re.MULTILINE)


def test_invalid_inputs_and_plain_only_functions() -> None:
    """Scenario: R rejects invalid measured inputs (std_dev text, type error for batches)."""
    assert "invalid_input (std_dev)" in R_SOURCE
    assert "aerobasic_type_error" in R_SOURCE
    for name in (
        "solve_dense",
        "hess_smith",
        "thwaites_theta",
        "lifting_line_nonlinear",
    ):
        assert f'.reject_u("{name}"' in R_PLAIN


def test_limits_and_unavailable_outputs() -> None:
    """Scenarios: R reports limits and corners; R reports unavailable outputs."""
    assert '"near_limit"' in R_SOURCE
    assert "unavailable" in R_SOURCE
    assert "NA_real_" in R_SOURCE


def test_r_tests_finish_under_one_minute() -> None:
    """Scenario: R changes respect execution guardrails (run the R tests when R is present)."""
    rscript = shutil.which("Rscript")
    if rscript is None:
        pytest.skip("Rscript is not installed")
    check = subprocess.run(
        [
            rscript,
            "-e",
            "quit(status = !requireNamespace('ricemathaerobasic', quietly = TRUE))",
        ],
        check=False,
        capture_output=True,
    )
    if check.returncode != 0:
        pytest.skip("the R package is not installed")
    start = time.monotonic()
    done = subprocess.run(
        [
            rscript,
            "-e",
            "testthat::test_file('r/tests/testthat/test-uncertain.R', package = 'ricemathaerobasic')",
        ],
        check=False,
        capture_output=True,
        cwd=ROOT,
        timeout=60,
    )
    assert done.returncode == 0, done.stdout.decode() + done.stderr.decode()
    assert time.monotonic() - start < 60
