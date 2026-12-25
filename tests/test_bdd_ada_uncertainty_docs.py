# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/ada_uncertainty_docs.feature."""

from pathlib import Path

from test_bdd_ada_uncertainty_coverage import _tool

ROOT = Path(__file__).resolve().parents[1]


def test_the_user_page_shows_the_uncertainty_forms() -> None:
    """Scenario: The user page shows the uncertainty forms."""
    page = (ROOT / "docs" / "ada.md").read_text(encoding="utf-8").lower()
    names = _tool().c_functions(ROOT / "capi" / "include")
    assert names
    absent = [
        name
        for name in sorted(names)
        if name not in page and ".".join(name.partition("_")[::2]) not in page
    ]
    assert not absent
    assert "plain call" in page
    assert "call with an uncertainty" in page
    assert "std_dev =>" in page
