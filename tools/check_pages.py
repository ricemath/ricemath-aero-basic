"""Check the user pages: plain words of every function, Languages line, footer, banned text.

Standard library only. Run `python3 -I tools/check_pages.py` from the repository root, or with
`--self-test` to run the built-in cases. Only a page with the line `<!-- user-page -->` is checked.
"""

import re
import sys
import tempfile
from pathlib import Path

BASE = "https://github.com/ricemath/ricemath-aero-basic/blob/main/"
CONSTRUCTION = BASE + "docs/pages/under-construction.md#"
MARK = "<!-- user-page -->"
LATER = (
    ("Go", "go"), ("R", "r"), ("Perl", "perl"), ("Java", "java"), ("Ada", "ada"),
    ("Kotlin", "kotlin"), ("Fortran", "fortran"), ("MATLAB and Octave", "matlab"),
    ("C# and .NET", "csharp"), ("Excel", "excel"), ("PHP", "php"), ("Swift", "swift"),
    ("Visual Basic", "vb"),
)  # fmt: skip


def _later(label: str) -> str:
    key = dict(LATER)[label]
    return f"[{label} (under construction)]({CONSTRUCTION}{key})"


LANGUAGES = "**Languages:** " + " | ".join(
    [
        f"[Rust]({BASE}README.md)",
        _later("Go"),
        f"[Python]({BASE}python/README.md)",
        f"[JavaScript and TypeScript]({BASE}wasm/js/README.md)",
        f"[C]({BASE}docs/c-api.md)",
        *[_later(label) for label, _ in LATER[1:]],
    ]
)
FOOTER = (
    "---\n"
    "**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, "
    "who makes this library.\n\n"
    "Copyright (c) 2026 Kevin J. Rice. Licensed under the "
    f"[MIT licence]({BASE}LICENSE-MIT) or the "
    f"[Apache Licence 2.0]({BASE}LICENSE-APACHE), at your option.\n\n" + MARK
)
BANNED = (
    "factory-progress", "dev-0", "PLAN.md", "mutants", "lint standard", "fixture",
    "route O", "route X", "not yet published", "names no overlap",
)  # fmt: skip
PAGE_GLOBS = ("README.md", "python/README.md", "wasm/js/README.md", "go/README.md",
              "docs/*.md", "docs/pages/*.md")  # fmt: skip
FUNCTIONS = "docs/pages/functions.md"
PLAIN = "**In plain words:**"


def crate_functions(root: Path) -> list[str]:
    """Return the names of the public functions that the crate root re-exports."""
    text = (root / "src" / "lib.rs").read_text(encoding="utf-8")
    names: list[str] = []
    for body in re.findall(r"^pub use [^{;]*\{([^}]*)\}", text, re.MULTILINE):
        names += [n.strip() for n in body.split(",")]
    names += re.findall(r"^pub use [\w:]+::(\w+);", text, re.MULTILINE)
    return sorted({n for n in names if re.fullmatch(r"[a-z][a-z0-9_]*", n)})


def norm(name: str) -> str:
    """Compare names without case and without underscores."""
    return re.sub(r"[^a-z0-9]", "", name.lower())


def plain_words(lines: list[str]) -> str | None:
    """Return the paragraph that follows the plain-words label, or None."""
    for i, line in enumerate(lines):
        if line.startswith(PLAIN):
            block = [line[len(PLAIN):].strip()]
            for more in lines[i + 1:]:
                if not more.strip():
                    break
                block.append(more.strip())
            return " ".join(b for b in block if b)
    return None


def sections(text: str) -> dict[str, tuple[int, str | None]]:
    """Map the normalised heading name to (heading level, plain-words paragraph or None)."""
    found: dict[str, tuple[int, str | None]] = {}
    for part in re.split(r"^(?=#{1,6} )", text, flags=re.MULTILINE):
        head = re.match(r"(#{1,6}) +`?([A-Za-z_][A-Za-z0-9_]*)", part)
        if head:
            level = (len(head.group(1)), plain_words(part.splitlines()))
            found.setdefault(norm(head.group(2)), level)
    return found


def omitted(text: str) -> set[str]:
    """Return the names of the line `Not in this language: <names>`."""
    names: set[str] = set()
    for line in re.findall(r"^Not in this language:\s*(.+)$", text, re.MULTILINE):
        names.update(norm(n) for n in re.split(r"[,\s]+", line.strip()) if n)
    return names


def banned_hits(text: str) -> list[str]:
    """Return the banned words found outside a last `## Technical notes` section."""
    cut = text.rfind("\n## Technical notes")
    low = (text if cut < 0 else text[:cut]).lower()
    return [word for word in BANNED if word.lower() in low]


def check_page(name: str, text: str, plain: dict[str, str]) -> list[str]:
    """Return the faults of one user page."""
    errors = []
    if LANGUAGES not in text:
        errors.append(f"{name}: the Languages line is missing or differs")
    if FOOTER not in text:
        errors.append(f"{name}: the footer text is missing or differs")
    own = name.endswith(("functions.md", "under-construction.md"))
    if not own and "\n## Release notes" not in "\n" + text:
        errors.append(f"{name}: the '## Release notes' section is missing")
    errors += [f"{name}: banned text '{w}'" for w in banned_hits(text)]
    if own:
        return errors
    found, skip = sections(text), omitted(text)
    for fn, words in plain.items():
        entry = found.get(norm(fn)) or found.get("new" + norm(fn))
        if entry is None and norm(fn) not in skip:
            errors.append(f"{name}: no section for {fn} and no 'Not in this language' line")
        elif entry is not None and entry[1] != words:
            errors.append(f"{name}: the plain words of {fn} differ from {FUNCTIONS}")
    return errors


def check_root(root: Path, functions: list[str]) -> list[str]:
    """Return the faults of functions.md and of every user page under the root."""
    reference = root / FUNCTIONS
    if not reference.is_file():
        return [f"{FUNCTIONS}: the file is missing"]
    ref = sections(reference.read_text(encoding="utf-8"))
    errors, plain = [], {}
    for fn in functions:
        entry = ref.get(norm(fn))
        if entry is None or entry[0] != 3:
            errors.append(f"{FUNCTIONS}: no ### header for {fn}")
        elif not entry[1]:
            errors.append(f"{FUNCTIONS}: no 'In plain words' paragraph for {fn}")
        else:
            plain[fn] = entry[1]
    for page in sorted({p for pattern in PAGE_GLOBS for p in root.glob(pattern)}):
        text = page.read_text(encoding="utf-8")
        if MARK in text:
            errors += check_page(page.relative_to(root).as_posix(), text, plain)
    return errors


def self_test() -> list[str]:
    """Run the built-in cases and return the failures."""
    funcs = ["rafter_length", "roof_pitch"]
    ref = f"# lib\n\n{LANGUAGES}\n\n### rafter_length\n\n{PLAIN} Tells you a length.\n\n"
    ref += f"### roof_pitch\n\n{PLAIN} Tells you a slope.\nIt is short.\n\n{FOOTER}\n"
    page = (f"# Page\n\n{LANGUAGES}\n\n### RafterLength\n\n{PLAIN} Tells you a length.\n\n"
            f"### roofPitch\n\n{PLAIN} Tells you a slope. It is short.\n\n"
            f"## Release notes\n\nNew.\n\n{FOOTER}\n")  # fmt: skip
    hidden = page.replace("### roofPitch", "## x")
    cases = {
        "good": (ref, page, None),
        "missing section": (ref.replace("### roof_pitch", "## other"), page, "roof_pitch"),
        "changed words": (ref, page.replace("a length", "a size"), "differ"),
        "missing footer": (ref, page.replace("Copyright", "Copy"), "footer"),
        "banned text": (ref, page + "\nSee PLAN.md\n", "banned"),
        "banned in notes": (ref, page + "\n## Technical notes\n\nPLAN.md\n", None),
        "no languages": (ref, page.replace(LANGUAGES, ""), "Languages"),
        "no release notes": (ref, page.replace("## Release", "## News"), "Release notes"),
        "function left out": (ref, hidden, "no section"),
        "function listed": (ref, hidden + "\nNot in this language: roof_pitch\n", None),
        "Go New prefix": (ref, page.replace("RafterLength", "NewRafterLength"), None),
    }
    failures = []
    for label, (ref_text, body, expect) in cases.items():
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "docs" / "pages").mkdir(parents=True)
            (root / FUNCTIONS).write_text(ref_text, encoding="utf-8")
            (root / "README.md").write_text(body, encoding="utf-8")
            text = "\n".join(check_root(root, funcs))
        if expect is None and text:
            failures.append(f"case '{label}' must pass: {text}")
        elif expect is not None and (expect not in text or "md:" not in text):
            failures.append(f"case '{label}' must fail with '{expect}': {text or 'no error'}")
    return failures


def main() -> None:
    """Run the check, or the self-test with --self-test."""
    if "--self-test" in sys.argv[1:]:
        failures = self_test()
        print("check_pages: self-test " + ("FAILED" if failures else "ok"))
    else:
        root = Path(__file__).resolve().parent.parent
        failures = check_root(root, crate_functions(root))
        print("check_pages: " + ("ERROR" if failures else "ok"))
    for line in failures:
        print(line)
    if failures:
        sys.exit(1)


if __name__ == "__main__":
    main()
