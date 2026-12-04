#!/usr/bin/env python3
"""Check that every public function in src/**/*.rs has the rustdoc sections
Usage, Examples and See also (and Errors when it returns Result).

Prints file:line and the missing sections. Exit 1 when any is missing.
Standard library only. Run: python3 -I tools/lint/check_fn_docs.py [--self-test]
"""
import re
import sys
from pathlib import Path

FN_RE = re.compile(r"^\s*pub\s+(?:const\s+)?fn\s+\w+")
SECTION_RE = re.compile(r"^\s*///\s*#\s+(.+?)\s*$")


def signature(lines, start):
    """Text of the signature from the fn line to the opening brace or semicolon."""
    parts = []
    for line in lines[start:]:
        parts.append(line)
        if "{" in line or line.rstrip().endswith(";"):
            break
    return " ".join(parts).split("{")[0]


def check_text(text):
    """Return a list of (line number, function line, missing sections)."""
    lines = text.splitlines()
    faults = []
    in_test_mod = False
    for i, line in enumerate(lines):
        if re.match(r"^\s*#\[cfg\(test\)\]", line):
            in_test_mod = True
        if in_test_mod or not FN_RE.match(line):
            continue
        sections = set()
        j = i - 1
        while j >= 0:
            s = lines[j].strip()
            if s.startswith("///"):
                m = SECTION_RE.match(lines[j])
                if m:
                    sections.add(m.group(1))
            elif s.startswith("#[") or s == "":
                if s == "":
                    break
            else:
                break
            j -= 1
        need = ["Usage", "Examples", "See also"]
        if "Result" in signature(lines, i).split("->", 1)[-1] and "->" in signature(lines, i):
            need.insert(1, "Errors")
        missing = [n for n in need if n not in sections]
        if missing:
            faults.append((i + 1, line.strip(), missing))
    return faults


def self_test():
    good = "/// # Usage\n/// # Errors\n/// # Examples\n/// # See also\npub fn a() -> Result<(), E> {}\n"
    bad = "/// # Usage\npub fn b() -> Result<(), E> {}\n"
    none = "pub fn c() {}\n"
    assert not check_text(good)
    assert check_text(bad)[0][2] == ["Errors", "Examples", "See also"]
    assert check_text(none)[0][2] == ["Usage", "Examples", "See also"]
    assert not check_text("/// # Usage\n/// # Examples\n/// # See also\n#[inline]\npub fn d() {}\n")
    print("check_fn_docs self-test ok")


def main():
    if "--self-test" in sys.argv:
        self_test()
        return 0
    root = Path(__file__).resolve().parent.parent.parent
    bad = 0
    for path in sorted((root / "src").rglob("*.rs")):
        for line_no, text, missing in check_text(path.read_text(encoding="utf-8")):
            print(f"{path.relative_to(root)}:{line_no}: missing {', '.join(missing)}: {text}")
            bad += 1
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
