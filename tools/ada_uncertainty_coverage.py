# Copyright (c) 2026 Kevin J. Rice
"""List the C uncertain forms that the Ada specs lack.

A function counts when it has a _u or _propagate form in the C headers but no Measured
overload in the Ada specs. Reads both trees on each run and stores nothing.

usage: ada_uncertainty_coverage.py [HEADER_DIR] [ADA_DIR]
Defaults: capi/include and ada (relative to the repository root).
Prints one name per line, in alphabetical order. The _f32 form counts with its f64 form.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
C_FORM = re.compile(r"\brm_aero_?basic_(\w+?)(?:_f32)?(?:_u|_propagate)\s*\(")
DECL = re.compile(r"\b(?:procedure|function)\s+([A-Za-z]\w*)", re.IGNORECASE)


def c_functions(header_dir: Path) -> set[str]:
    """Names with an uncertain form in the headers (comments removed)."""
    names: set[str] = set()
    for path in sorted(header_dir.rglob("*.h")):
        text = path.read_text(encoding="utf-8")
        text = re.sub(r"/\*.*?\*/", " ", text, flags=re.DOTALL)
        text = re.sub(r"//[^\n]*", " ", text)
        names.update(m.group(1).lower() for m in C_FORM.finditer(text))
    return names


def declaration_end(text: str, start: int) -> int:
    """Index of the ';' that ends the declaration at start (outside parentheses)."""
    depth = 0
    for i in range(start, len(text)):
        ch = text[i]
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        elif ch == ";" and depth <= 0:
            return i
    return len(text)


def ada_functions(ada_dir: Path) -> set[str]:
    """Names declared in a spec with a parameter list that has a Measured input."""
    names: set[str] = set()
    for path in sorted(ada_dir.rglob("*.ads")):
        text = re.sub(r"--[^\n]*", "", path.read_text(encoding="utf-8"))
        for m in DECL.finditer(text):
            params = text[m.end() : declaration_end(text, m.end())]
            if re.search(r"\bMeasured\b", params, re.IGNORECASE):
                names.add(m.group(1).lower())
                # The C name carries the module: naca4_thickness is Naca4.Thickness.
                module = path.stem.rsplit("-", 1)[-1].lower()
                names.add(f"{module}_{m.group(1).lower()}")
    return names


def missing(header_dir: Path, ada_dir: Path) -> list[str]:
    """Sorted names in the headers that the Ada specs do not have."""
    return sorted(c_functions(header_dir) - ada_functions(ada_dir))


def main(argv: list[str]) -> int:
    """Print the missing names, one per line."""
    header_dir = Path(argv[1]) if len(argv) > 1 else ROOT / "capi" / "include"
    ada_dir = Path(argv[2]) if len(argv) > 2 else ROOT / "ada"
    for name in missing(header_dir, ada_dir):
        print(name)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
