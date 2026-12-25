# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/ada_uncertainty_docs.feature."""

import importlib.util
from types import ModuleType
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def _tool() -> ModuleType:  # one-line justification: loads the coverage tool, no second parser
    path = ROOT / "tools" / "ada_uncertainty_coverage.py"
    spec = importlib.util.spec_from_file_location("ada_uncertainty_coverage", path)
    if spec is None or spec.loader is None:
        raise ImportError(path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_the_user_page_shows_the_uncertainty_forms() -> None:
    """Scenario: The user page shows the uncertainty forms."""
    page = (ROOT / "docs" / "ada.md").read_text(encoding="utf-8").lower()
    names = _tool().c_functions(ROOT / "capi" / "include")
    assert names
    absent = []
    for name in sorted(names):
        module, _, func = name.partition("_")
        if name not in page and f"{module}.{func}" not in page:
            absent.append(name)
    assert absent == []
    assert "plain call" in page
    assert "call with an uncertainty" in page
    assert "std_dev =>" in page
