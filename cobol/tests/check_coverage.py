"""Check that each function of the C header has a COBOL call or a named reason.

Standard library only. A function has a call when its name is in a .cob file under cobol/.
It has a reason when cobol/README.md has a line `- rm_aerobasic_<name>: <reason>` under the
heading `## Functions the test program does not call`. Run with `--self-test` for the built-in
cases.
"""

import re
import sys
from pathlib import Path

HEADER = "capi/include/ricemath_aerobasic.h"
README = "cobol/README.md"
HEADING = "## Functions the test program does not call"


def header_functions(text: str) -> list[str]:
    """Return the names of the functions that the header declares."""
    return sorted(set(re.findall(r"^[\w ]+?[ *](rm_aerobasic_\w+)\(", text, re.MULTILINE)))


def reasons(readme: str) -> set[str]:
    """Return the names that have a reason line in the section of the README."""
    if HEADING not in readme:
        return set()
    section = readme.split(HEADING, 1)[1].split("\n## ", 1)[0]
    found = re.findall(r"^- `?(rm_aerobasic_\w+)`?: (\S.*)$", section, re.MULTILINE)
    return {name for name, why in found if len(why.split()) >= 3}


def faults(names: list[str], cob_text: str, readme: str) -> list[str]:
    """Return a message for each function with no call and no reason."""
    named = reasons(readme)
    return [
        f"{n}: no CALL in cobol/ and no reason in {README}"
        for n in names
        if not re.search(rf"\b{n}\b", cob_text, re.IGNORECASE) and n not in named
    ]


def self_test() -> list[str]:
    """Run the built-in cases and return the failures."""
    names = header_functions("int32_t rm_aerobasic_a(double x);\nconst char *rm_aerobasic_b(void);")
    failures = []
    if names != ["rm_aerobasic_a", "rm_aerobasic_b"]:
        failures.append(f"header parse: {names}")
    readme = f"{HEADING}\n\n- `rm_aerobasic_b`: no fixture replays it.\n"
    if faults(names, 'CALL STATIC "rm_aerobasic_a"', readme):
        failures.append("call and reason must pass")
    neither = [f"rm_aerobasic_a: no CALL in cobol/ and no reason in {README}"]
    if faults(names, "", readme) != neither:
        failures.append("a function with neither must fail")
    if not faults(names, 'CALL STATIC "rm_aerobasic_a"', f"{HEADING}\n- rm_aerobasic_b: no.\n"):
        failures.append("a reason of fewer than three words must fail")
    return failures


def main() -> None:
    """Run the check, or the self-test with --self-test."""
    if "--self-test" in sys.argv[1:]:
        problems = self_test()
    else:
        root = Path(__file__).resolve().parent.parent.parent
        files = [p for pattern in ("*.cob", "*.c") for p in sorted((root / "cobol").rglob(pattern))]
        cob = "\n".join(p.read_text(encoding="utf-8") for p in files)
        names = header_functions((root / HEADER).read_text(encoding="utf-8"))
        problems = faults(names, cob, (root / README).read_text(encoding="utf-8"))
    print("\n".join(["check_cobol_coverage: " + ("ERROR" if problems else "ok"), *problems]))
    sys.exit(1 if problems else 0)


if __name__ == "__main__":
    main()
