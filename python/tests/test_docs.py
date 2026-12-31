# Copyright (c) 2026 Kevin J. Rice
"""The documents of the package: examples, API table, links and project metadata."""

import re
import subprocess
import sys
import tomllib
from pathlib import Path

import pyrmathaerobasic as aero
from support import ROOT

README = ROOT / "python/README.md"
EXAMPLES = ROOT / "docs/pages/examples.md"
GUIDES = [
    ROOT / f"docs/python{name}.md" for name in ("", "-install", "-notes", "-wheels", "-release")
]
PROJECT = tomllib.loads((ROOT / "python/pyproject.toml").read_text(encoding="utf-8"))["project"]
MAIN = "https://github.com/ricemath/ricemath-aero-basic/blob/main/"


def run(code: str) -> str:
    """Run code in a new interpreter and give its output."""
    child = subprocess.run(
        [sys.executable, "-"], input=code, cwd=ROOT, capture_output=True, text=True, check=False
    )
    assert (child.returncode, child.stderr) == (0, ""), code
    return child.stdout


def blocks(text: str, language: str) -> list[str]:
    """Give the code blocks of a language."""
    return re.findall(rf"^```{language}\n(.*?)^```", text, re.MULTILINE | re.DOTALL)


def test_guide_examples_run() -> None:
    """Each Python block of the guides runs."""
    codes = [code for path in GUIDES for code in blocks(path.read_text(encoding="utf-8"), "python")]
    assert len(codes) > 4
    assert run(codes[2]).endswith("\n0.060017\n")
    assert run(codes[1]) == "101325\n-0.75\n"
    for code in codes:
        run(code)


def test_worked_examples_run_and_match_results() -> None:
    """Each Python block of the worked examples prints its adjacent result."""
    text = EXAMPLES.read_text(encoding="utf-8")
    codes = blocks(text, "python")
    expected = blocks(text, "text")
    assert len(codes) == len(expected) == 3
    assert [run(code) for code in codes] == expected


def test_example_program() -> None:
    """The example prints the block of docs/python.md, which equals the block of the C example."""
    expected = blocks((ROOT / "docs/python.md").read_text(encoding="utf-8"), "text")
    assert [run((ROOT / "python/examples/example.py").read_text(encoding="utf-8"))] == expected
    c_text = (ROOT / "docs/c-api.md").read_text(encoding="utf-8")
    marker = "<!-- expected output of capi/examples/example.c -->"
    # The C example has one more line for the airspeed functions; Python gets them in a later task.
    c_block = blocks(c_text.partition(marker)[2], "text")[0]
    c_lines = [x for x in c_block.splitlines(keepends=True) if not x.startswith("tas_from_cas_at")]
    assert ["".join(c_lines)] == expected


def test_api_tables_are_complete() -> None:
    """The tables of docs/python.md name each export, the arguments and the fields."""
    text = (ROOT / "docs/python.md").read_text(encoding="utf-8")
    lines = [line for line in text.splitlines() if line.startswith("| `")]
    named = {name for line in lines for name in re.findall(r"`(\w+)`", line.split(" | ")[0])}
    assert named == set(vars(aero)["__all__"])
    for line in lines:
        name, *cells = re.findall(r"`([^`]+)`", line)
        fields = getattr(getattr(aero, name), "_fields", None)
        if fields:
            assert tuple(cells) == fields


def test_links() -> None:
    """README links are absolute (PyPI shows the page); links to repository files have a target."""
    for path in (README, *GUIDES):
        for link in re.findall(r"\]\(([^)]+)\)", path.read_text(encoding="utf-8")):
            target = link.partition("#")[0]
            if target.startswith(MAIN):
                assert (ROOT / target.removeprefix(MAIN)).is_file(), link
            elif target and not target.startswith("https://"):
                assert path != README, link
                assert (path.parent / target).exists(), link


def test_project_metadata() -> None:
    """The project table of pyproject.toml has the version, the licences and valid links."""
    crate = tomllib.loads((ROOT / "Cargo.toml").read_text(encoding="utf-8"))["package"]
    pyo3 = tomllib.loads((ROOT / "python/pyo3/Cargo.toml").read_text(encoding="utf-8"))["package"]
    assert PROJECT["version"] == crate["version"] == pyo3["version"] == aero.__version__
    assert PROJECT["license"] == crate["license"]
    assert PROJECT["dependencies"] == []
    for name in PROJECT["license-files"]:
        # The copy in python/ is made for the wheel build and is not tracked: the root file counts.
        assert (ROOT / name).is_file()
        copy = ROOT / "python" / name
        assert not copy.exists() or copy.read_bytes() == (ROOT / name).read_bytes()
    for url in PROJECT["urls"].values():
        assert url.startswith(crate["repository"])
        assert not url.startswith(MAIN) or Path(ROOT / url.removeprefix(MAIN)).is_file()


def test_pyo3_crate_has_the_lints_of_the_workspace() -> None:
    """The pyo3 crate is its own workspace: its lint tables equal the root tables."""
    root = tomllib.loads((ROOT / "Cargo.toml").read_text(encoding="utf-8"))["workspace"]
    pyo3 = tomllib.loads((ROOT / "python/pyo3/Cargo.toml").read_text(encoding="utf-8"))
    assert root["exclude"] == ["python/pyo3"]
    assert pyo3["workspace"]["lints"] == root["lints"]
    sources = (ROOT / "python/pyo3/src").glob("*.rs")
    assert not [path for path in sources if "unsafe" in path.read_text(encoding="utf-8")]
