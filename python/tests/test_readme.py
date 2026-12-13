# Copyright (c) 2026 Kevin J. Rice
"""The PyPI page python/README.md: section order, runnable examples and absolute links."""

import re
import subprocess
import sys
import tomllib

from support import ROOT

README = ROOT / "python/README.md"
MAIN = "https://github.com/ricemath/ricemath-aero-basic/blob/main/"
ORDER = [
    "Install",
    "Quick start",
    "Functions",
    "Errors",
    "Number types",
    "Accuracy",
    "Release notes",
    "Help",
]


def blocks(text: str, language: str) -> list[str]:
    """Give the code blocks of a language."""
    return re.findall(rf"^```{language}\n(.*?)^```", text, re.MULTILINE | re.DOTALL)


def test_section_order() -> None:
    """The top sections come in the stated order, and the page ends with the user-page mark."""
    text = README.read_text(encoding="utf-8")
    assert re.findall(r"^## (.+)$", text, re.MULTILINE) == ORDER
    assert text.rstrip().endswith("<!-- user-page -->")


def test_examples_print_the_text_after_them() -> None:
    """Each Python example runs and prints the text block that follows it."""
    text = README.read_text(encoding="utf-8")
    python, shown = blocks(text, "python"), blocks(text, "text")
    assert len(python) == len(shown) > 1
    for code, expected in zip(python, shown, strict=True):
        child = subprocess.run(
            [sys.executable, "-"], input=code, cwd=ROOT, capture_output=True, text=True, check=False
        )
        assert (child.returncode, child.stderr) == (0, "")
        assert child.stdout == expected


def test_links_are_absolute() -> None:
    """Each link is an https link or a link inside the page."""
    text = README.read_text(encoding="utf-8")
    for link in re.findall(r"\]\(([^)]+)\)", text):
        assert link.startswith(("https://", "#")), link


def test_description_is_short() -> None:
    """The PyPI description is one sentence of at most 120 characters."""
    project = tomllib.loads((ROOT / "python/pyproject.toml").read_text(encoding="utf-8"))["project"]
    assert len(project["description"]) <= 120
    assert project["urls"]["Changelog"] == MAIN + "CHANGELOG.md"
