#!/usr/bin/env python3
"""Fail when a page a user reads has the name of a task or of a plan row.

Reads README.md, CHANGELOG.md, */README.md, docs/*.md, docs/pages, docs/guide,
docs/validation, the citation fields of spec/ and the doc comments of src/.
Does not read cobol/, code blocks, PROVENANCE.md, PLAN.md, docs/planning,
docs/expansion or docs/sources. The key `row:` of a spec file stays.
Standard library only. Use --self-test to run the self-test.
"""
import re
import sys
from pathlib import Path

# Work notes that no page links to: path -> reason.
WORK_NOTES: dict[str, str] = {}

PLAN_ROW = re.compile(r"\bplan rows?\b", re.I)
TASK_NAME = re.compile(r"\bAERO(?:-[A-Z0-9]+){3,}")
ROW_TASK = re.compile(r"\b(?:Row|task) AERO-[A-Z0-9]+")
CITATION_KEYS = ("source", "via", "read", "locator", "note")


def faults_in(line: str) -> list[str]:
    out = []
    if PLAN_ROW.search(line):
        out.append("plan row")
    if TASK_NAME.search(line):
        out.append("task name")
    if ROW_TASK.search(line):
        out.append("Row/task before a name")
    return out


def scan_markdown(text: str) -> list[tuple[int, str, str]]:
    hits = []
    fenced = False
    for n, line in enumerate(text.splitlines(), 1):
        if line.lstrip().startswith(("```", "~~~")):
            fenced = not fenced
            continue
        if fenced:
            continue
        for f in faults_in(line):
            hits.append((n, f, line.strip()))
    return hits


def scan_spec(text: str) -> list[tuple[int, str, str]]:
    hits = []
    key = re.compile(r"^\s*(?:-\s+)?(" + "|".join(CITATION_KEYS) + r"):")
    for n, line in enumerate(text.splitlines(), 1):
        if key.match(line):
            for f in faults_in(line):
                hits.append((n, f, line.strip()))
    return hits


def scan_rust(text: str) -> list[tuple[int, str, str]]:
    hits = []
    for n, line in enumerate(text.splitlines(), 1):
        if line.lstrip().startswith(("///", "//!")):
            for f in faults_in(line):
                hits.append((n, f, line.strip()))
    return hits


def targets(root: Path):
    md = [root / "README.md", root / "CHANGELOG.md"]
    md += sorted(root.glob("*/README.md"))
    md += sorted((root / "docs").glob("*.md"))
    for d in ("pages", "guide", "validation"):
        md += sorted((root / "docs" / d).rglob("*.md"))
    for p in md:
        rel = p.relative_to(root).as_posix()
        if p.is_file() and rel not in WORK_NOTES:
            yield p, scan_markdown
    for p in sorted((root / "spec").glob("*.yaml")):
        yield p, scan_spec
    for p in sorted((root / "src").rglob("*.rs")):
        yield p, scan_rust


def check(root: Path) -> list[str]:
    out = []
    for p, scan in targets(root):
        text = p.read_text(encoding="utf-8")
        for n, f, line in scan(text):
            out.append(f"{p.relative_to(root).as_posix()}:{n}: {f}: {line}")
    return out


def self_test() -> list[str]:
    bad = []
    if not scan_markdown("the plan row FLUID-7 names it"):
        bad.append("plan row not found")
    if not scan_markdown("Plan rows are here"):
        bad.append("plan rows not found")
    if not scan_markdown("in task AERO-AIRSPEED-CONVERSIONS-AND-VISCOSITY-RS"):
        bad.append("task name not found")
    if not scan_markdown("Row AERO-X writes it"):
        bad.append("Row AERO- not found")
    if scan_markdown("the name RM-STATUS-CODE-OK is COBOL"):
        bad.append("COBOL name flagged")
    if scan_markdown("```\nplan row\n```\n"):
        bad.append("code block read")
    if scan_spec("row: AERO-NACA-FAMILIES-RS\n"):
        bad.append("key row flagged")
    if not scan_spec('    via: "the plan row X"\n'):
        bad.append("spec via not found")
    if scan_rust("let x = 1; // plan row\n"):
        bad.append("code comment read")
    if not scan_rust("//! the plan row X\n"):
        bad.append("doc comment not found")
    return bad


def main() -> None:
    if "--self-test" in sys.argv:
        bad = self_test()
        for b in bad:
            print("self-test fault:", b)
        sys.exit(1 if bad else 0)
    out = check(Path(__file__).resolve().parent.parent)
    for line in out:
        print(line)
    sys.exit(1 if out else 0)


if __name__ == "__main__":
    main()
