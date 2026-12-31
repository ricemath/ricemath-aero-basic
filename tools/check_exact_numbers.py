# Exact numbers use integer fractions; cited marks measurements, exact-ok marks limits/constants.
"""Reject rounded Rust decimal literals in the explicitly scoped source files."""

from __future__ import annotations

import argparse
import re
import sys
from fractions import Fraction
from itertools import groupby
from operator import itemgetter
from pathlib import Path
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from collections.abc import Iterator

ROOT = Path(__file__).resolve().parent.parent
TOKEN = re.compile(
    r"(?P<test>^[ \t]*#\[cfg\(test\)\][ \t]*\r?$)"
    r"|(?P<comment>//[^\n]*)"
    r"|(?P<block>/\*)"
    r'|(?P<raw>(?:br|cr|r)\#*")'
    r'|(?P<string>(?:b|c)?"(?:\\.|[^"\\])*")'
    r"|(?P<char>b?'(?:\\(?:u\{[0-9a-fA-F_]+\}|x[0-9a-fA-F]{2}|.)|[^'\\\n])')"
    r"|(?P<base>0[xob][A-Za-z0-9_]+)"
    r"|(?P<number>[0-9][0-9_]*(?:\.(?![.A-Za-z_])[0-9_]*)?"
    r"(?:[eE][+-]?[0-9][0-9_]*)?(?:f(?:32|64)|[iu](?:8|16|32|64|128|size))?)"
    r"|(?P<identifier>[A-Za-z_][A-Za-z0-9_]*)"
    r"|(?P<space>\s)"
    r"|(?P<other>\.\.=|\.\.|.)",
    re.MULTILINE | re.DOTALL,
)
BLOCK = re.compile(r"/\*|\*/")
SUFFIX = re.compile(r"f(?:32|64)$")
MARK = re.compile(r"//\s*(cited-begin|exact-ok-begin|cited|exact-ok):\s*(.*)$")
END = re.compile(r"//\s*(cited|exact-ok)-end\s*$")
Event = tuple[int, str, str]


def block_end(text: str, start: int) -> int:
    """Skip a block comment, including arbitrarily nested block comments."""
    depth = 1
    for match in BLOCK.finditer(text, start):
        depth += 1 if match.group() == "/*" else -1
        if depth == 0:
            return match.end()
    return len(text)


def token_end(text: str, match: re.Match[str]) -> int:
    """Find the end of a token that can contain Rust-looking text."""
    if match.lastgroup == "block":
        return block_end(text, match.end())
    if match.lastgroup == "raw":
        closing = '"' + "#" * match.group().count("#")
        end = text.find(closing, match.end())
        return len(text) if end == -1 else end + len(closing)
    return match.end()


def decimal(literal: str) -> bool:
    """Distinguish floating decimal literals from integer literals."""
    if re.search(r"[iu](?:8|16|32|64|128|size)$", literal):
        return False
    return bool(SUFFIX.search(literal)) or any(char in literal for char in ".eE")


def events(text: str) -> Iterator[Event]:
    """Yield decimal literals and line comments outside ignored Rust tokens."""
    position, line, previous = 0, 1, ""
    while position < len(text):
        match = TOKEN.match(text, position)
        if match is None or match.lastgroup == "test":
            return
        kind, value = match.lastgroup, match.group()
        end = token_end(text, match)
        if kind == "comment" or (kind == "number" and previous != "." and decimal(value)):
            yield line, str(kind), value
        if kind not in {"space", "comment", "block"}:
            previous = value
        line += text.count("\n", position, end)
        position = end


def exact(literal: str) -> bool:
    """Test the unrounded decimal value for a power-of-two denominator."""
    value = Fraction(SUFFIX.sub("", literal).replace("_", ""))
    denominator = value.denominator
    return denominator & (denominator - 1) == 0


def marks(comments: list[str], active: set[str]) -> tuple[bool, list[str]]:
    """Update region marks and reject a mark without its required explanation."""
    permitted = False
    errors = []
    for comment in comments:
        mark, end = MARK.fullmatch(comment), END.fullmatch(comment)
        if mark:
            name, reason = mark.groups()
            if not reason.strip():
                errors.append(f"mark {name}: needs text")
            elif name.endswith("-begin"):
                active.add(name.removesuffix("-begin"))
            else:
                permitted = True
        elif end:
            active.discard(end[1])
    return permitted or bool(active), errors


def check_text(text: str, filename: str) -> list[str]:
    """Return diagnostics with source locations for all refused literals and marks."""
    errors: list[str] = []
    active: set[str] = set()
    for line, group in groupby(events(text), key=itemgetter(0)):
        entries = list(group)
        comments = [value for _, kind, value in entries if kind == "comment"]
        permitted, faults = marks(comments, active)
        errors.extend(f"{filename}:{line}: {fault}" for fault in faults)
        errors.extend(
            f"{filename}:{line}: literal {value} is not exact; use a fraction or mark"
            for _, kind, value in entries
            if kind == "number" and not permitted and not exact(value)
        )
    return errors


def passing_cases() -> tuple[str, ...]:
    """List every required passing form and additional lexical edge cases."""
    return (
        "1.0 / 3.0",
        "0.5 + 1.5 + 0.125 + 1e3 + 1e0 + 2.0e1",
        "0.1; // cited: Smith 1990",
        "// cited-begin: Smith 1990\n0.1\n0.2\n// cited-end",
        "1e-18; // exact-ok: stop limit",
        "// exact-ok-begin: formula 4/405\n0.3\n// exact-ok-end",
        "7; 0xFF; 0b1; 0o7; 1_000",
        "pair.0 + pair.1.0; 1..2; 1.max(2); 3u8",
        '"0.1"; // 0.1',
        "/* 0.1 /* 0.1 */ 0.1 */",
        'r#"0.3"#',
        "3f64 + 2_f32 + 1_000.5",
        "#[cfg(test)]\n0.3",
        "fn f<'a>(x: &'a f64) {}",
        "'0'; '\\''; '\\u{31}'; b'1'; 1usize; 0x1f64; 0b1_0u8",
        'br##"0.1 " # // cited:"##; c"0.1"; "escaped \\" 0.1"',
        "/*\n#[cfg(test)]\n*/\n1.0",
        '"\n#[cfg(test)]\n"; 1.0',
        "1..=2; 1.abs(); 1.0f32; 1_000.5_f64; 0.000_976_562_5",
        "// cited-begin: source\n// exact-ok-begin: formula\n// cited-end\n0.1",
    )


def failing_cases() -> tuple[str, ...]:
    """List every required failing form and attempts to hide unmarked numbers."""
    return (
        "0.3333333333333333",
        "0.1_f64",
        "0.1f32",
        "1e-7",
        "2.5e-3",
        "3.1_41",
        "1_000.1",
        "1.1e0",
        "0.1; // cited:",
        "0.1; // exact-ok:",
        "// cited-begin:",
        "// exact-ok-begin:",
        "// cited-begin: source\n0.1\n// cited-end\n0.1",
        "0.1; // note: cited: x",
        "// exact-ok-begin: formula\n0.1\n// exact-ok-end\n0.1",
        'r#"0.1"#; 0.1',
        "/* /* 0.1 */ */ 0.1",
        '"// cited: source"; 0.1',
        "/* // cited: source */ 0.1",
        "fn f<'a>(x: &'a f64) { let y = 0.1; }",
        '"\n#[cfg(test)]\n"; 0.1',
        "/*\n#[cfg(test)]\n*/\n0.1",
        "1.max(0.1); 1..0.1; pair.0 + 0.1",
        "0.1; // cited:   ",
    )


def self_test() -> None:
    """Verify acceptance, rejection, exact diagnostics, and ignored lexical contexts."""
    for text in passing_cases():
        assert not check_text(text, "memory.rs"), repr(text)
    for text in failing_cases():
        assert check_text(text, "memory.rs"), repr(text)
    expected = "memory.rs:2: literal 0.3333333333333333 is not exact; use a fraction or mark"
    assert check_text("\n0.3333333333333333", "memory.rs") == [expected]
    assert check_text("/*\n*/\n0.1", "memory.rs") == [
        "memory.rs:3: literal 0.1 is not exact; use a fraction or mark"
    ]
    print("check_exact_numbers self-test: ok")


def check_scope() -> list[str]:
    """Read paths relative to the repository root and check each existing file."""
    errors = []
    for entry in (ROOT / "tools/exact_scope.txt").read_text(encoding="utf-8").splitlines():
        if not entry:
            continue
        path = ROOT / entry
        if not path.is_file():
            errors.append(f"{entry}: not a file")
            continue
        errors.extend(check_text(path.read_text(encoding="utf-8"), entry))
    return errors


def main() -> int:
    """Run the in-memory self-test or the scoped source check."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        self_test()
        return 0
    try:
        errors = check_scope()
    except (OSError, UnicodeError) as error:
        print(f"check_exact_numbers: {error}", file=sys.stderr)
        return 1
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print("check_exact_numbers: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
