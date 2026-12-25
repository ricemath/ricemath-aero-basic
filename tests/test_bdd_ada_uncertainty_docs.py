# Copyright (c) 2026 Kevin J. Rice
"""Scenario of tests/features/ada_uncertainty_docs.feature."""

import importlib.util
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TOOL = ROOT / "tools" / "ada_uncertainty_coverage.py"


def test_the_user_page_shows_the_uncertainty_forms() -> None:
    """Scenario: The user page shows the uncertainty forms."""
    spec = importlib.util.spec_from_file_location("ada_uncertainty_coverage", TOOL)
    assert spec is not None
    assert spec.loader is not None
    tool = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(tool)
    page = (ROOT / "docs" / "ada.md").read_text(encoding="utf-8")
    low = page.lower()
    every = tool.ada_functions(ROOT / "ada")
    # Drop the module-prefixed alias (lifting_line_elliptic_wing) of a plain name.
    names = sorted(n for n in every if not any(o != n and n.endswith("_" + o) for o in every))
    assert names, "no Ada uncertainty form found"
    for name in names:
        assert name in low, f"docs/ada.md does not name {name}"
    assert re.search(r"--  plain\n", page)
    assert re.search(r"--  measured\n", page)
    assert "Std_Dev =>" in page
