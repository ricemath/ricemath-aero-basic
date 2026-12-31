"""Check the rustdoc sections of every public function in src/**/*.rs.

Each `pub fn` needs the sections Usage, Examples and See also, and Errors when
it returns a Result. The script prints file:line and the missing sections, and
exits 1 when any is missing. Standard library only.
Run: python3 -I tools/lint/check_fn_docs.py [--self-test]
"""

import re
import sys
from pathlib import Path

FN_RE = re.compile(r"^\s*pub\s+(?:const\s+)?fn\s+\w+")
SECTION_RE = re.compile(r"^\s*///\s*#\s+(.+?)\s*$")


def signature(lines: list[str], start: int) -> str:
    """Return the text of the signature, from the fn line to the first brace or semicolon."""
    parts = []
    for line in lines[start:]:
        parts.append(line)
        if "{" in line or line.rstrip().endswith(";"):
            break
    return " ".join(parts).split("{")[0]


def doc_sections(lines: list[str], index: int) -> set[str]:
    """Return the section titles of the doc block above the line at index."""
    sections: set[str] = set()
    for line in reversed(lines[:index]):
        stripped = line.strip()
        if not stripped:
            break
        match = SECTION_RE.match(line)
        if match:
            sections.add(match.group(1))
        elif not (stripped.startswith(("///", "#["))):
            break
    return sections


def check_text(text: str) -> list[tuple[int, str, list[str]]]:
    """Return (line number, function line, missing sections) for each fault."""
    lines = text.splitlines()
    faults = []
    for index, line in enumerate(lines):
        if re.match(r"^\s*#\[cfg\(test\)\]", line):
            break
        if not FN_RE.match(line):
            continue
        need = ["Usage", "Examples", "See also"]
        returns = signature(lines, index).partition("->")[2]
        if "Result" in returns:
            need.insert(1, "Errors")
        have = doc_sections(lines, index)
        missing = [name for name in need if name not in have]
        if missing:
            faults.append((index + 1, line.strip(), missing))
    return faults


def self_test() -> None:
    """Check the checker on small inputs."""
    ok = "/// # Usage\n/// # Examples\n/// # See also\n#[inline]\npub fn d() {}\n"
    err = "/// # Usage\npub fn b() -> Result<(), E> {}\n"
    assert not check_text(ok)
    assert check_text(err)[0][2] == ["Errors", "Examples", "See also"]
    assert check_text("pub fn c() {}\n")[0][2] == ["Usage", "Examples", "See also"]
    print("check_fn_docs self-test ok")


def main() -> int:
    """Check every source file and return the exit code."""
    if "--self-test" in sys.argv:
        self_test()
        return 0
    root = Path(__file__).resolve().parent.parent.parent
    bad = 0
    for path in sorted((root / "src").rglob("*.rs")):
        # Generated forms link to the documentation of their plain function.
        if "generated" in path.relative_to(root / "src").parts:
            continue
        for number, text, missing in check_text(path.read_text(encoding="utf-8")):
            print(f"{path.relative_to(root)}:{number}: missing {', '.join(missing)}: {text}")
            bad += 1
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
