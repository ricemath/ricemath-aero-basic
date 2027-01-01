"""Check the user pages.

It checks the plain words of every function, the Languages line, the footer
and the banned text. Standard library only. Run it with `--self-test` for the
built-in cases. A page is checked only when it has the line `<!-- user-page -->`.
"""

import re
import sys
import tempfile
from pathlib import Path

BASE = "https://github.com/ricemath/ricemath-aero-basic/blob/main/"
MARK = "<!-- user-page -->"
LATER = {
    "Go": "go",
    "R": "r",
    "Perl": "perl",
    "Java": "java",
    "Ada": "ada",
    "Kotlin": "kotlin",
    "Fortran": "fortran",
    "MATLAB and Octave": "matlab",
    "C# and .NET": "csharp",
    "Excel": "excel",
    "PHP": "php",
    "Swift": "swift",
    "Visual Basic": "vb",
}


DONE = {
    "Go": "go/README.md",
    "Perl": "docs/perl.md",
    "Ada": "docs/ada.md",
    "Fortran": "fortran/README.md",
    "Kotlin": "kotlin/README.md",
    "PHP": "php/README.md",
    "Swift": "swift/README.md",
    "Visual Basic": "vb/README.md",
    "MATLAB and Octave": "docs/matlab.md",
    "Excel": "docs/excel.md",
}


def _entry(label: str) -> str:
    return f"[{label}]({BASE}{DONE[label]})"


LANGUAGES = "**Languages:** " + " | ".join(
    [
        f"[Rust]({BASE}README.md)",
        _entry("Go"),
        f"[Python]({BASE}python/README.md)",
        f"[JavaScript and TypeScript]({BASE}wasm/js/README.md)",
        f"[C]({BASE}docs/c-api.md)",
        f"[R]({BASE}r/README.md)",
        *[
            f"[Java]({BASE}java/README.md)"
            if label == "Java"
            else f"[C# and .NET]({BASE}csharp/README.md)"
            if label == "C# and .NET"
            else _entry(label)
            for label in list(LATER)[2:]
        ],
        f"[COBOL]({BASE}cobol/README.md)",
    ]
)
FIELDS = ("In plain words", "Call", "Inputs", "Result", "Errors", "Example", "Method")
FOOTER = (
    "---\n"
    "**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, "
    "who makes this library.\n\n"
    "Copyright (c) 2026 Kevin J. Rice. Licensed under the "
    f"[MIT licence]({BASE}LICENSE-MIT) or the "
    f"[Apache Licence 2.0]({BASE}LICENSE-APACHE), at your option.\n\n" + MARK
)
BANNED = (
    "factory-progress",
    "dev-0",
    "PLAN.md",
    "mutants",
    "lint standard",
    "fixture",
    "route O",
    "route X",
    "not yet published",
    "names no overlap",
)
PAGE_GLOBS = (
    "README.md",
    "python/README.md",
    "wasm/js/README.md",
    "go/README.md",
    "r/README.md",
    "java/README.md",
    "csharp/README.md",
    "cobol/README.md",
    "kotlin/README.md",
    "php/README.md",
    "swift/README.md",
    "vb/README.md",
    "docs/*.md",
    "docs/pages/*.md",
    "docs/guide/numbers-with-an-uncertainty.md",
)
FUNCTIONS = "docs/pages/functions.md"
# These pages must have a section for every function of FUNCTIONS, or its name
# on the line "Not in this language". They are checked even without MARK.
LANGUAGE_PAGES = (
    "python/README.md",
    "docs/c-api.md",
    "r/README.md",
    "csharp/README.md",
    "fortran/README.md",
    "go/README.md",
    "kotlin/README.md",
    "php/README.md",
    "swift/README.md",
    "vb/README.md",
)
PREPARING = "<!-- package: in preparation -->"
PLAIN = "**In plain words:**"


def crate_functions(root: Path) -> list[str]:
    """Return the names of the public functions that the crate root re-exports."""
    text = (root / "src" / "lib.rs").read_text(encoding="utf-8")
    names: list[str] = []
    for body in re.findall(r"^pub use [^{;]*\{([^}]*)\}", text, re.MULTILINE):
        names += [n.strip() for n in body.split(",")]
    names += re.findall(r"^pub use [\w:]+::(\w+);", text, re.MULTILINE)
    # Generated forms share the user-page contract of the plain function.
    generated = set()
    for path in (root / "src/generated").glob("*.rs"):
        text = path.read_text(encoding="utf-8")
        generated.update(re.findall(r"^pub fn (\w+)", text, re.MULTILINE))
    return sorted({n for n in names if re.fullmatch(r"[a-z][a-z0-9_]*", n)} - generated)


def norm(name: str) -> str:
    """Compare names without case and without underscores."""
    return re.sub(r"[^a-z0-9]", "", name.lower())


def plain_words(lines: list[str]) -> str | None:
    """Return the paragraph that follows the plain-words label, or None."""
    for i, line in enumerate(lines):
        if line.startswith(PLAIN):
            block = [line[len(PLAIN) :].strip()]
            for more in lines[i + 1 :]:
                if not more.strip():
                    break
                block.append(more.strip())
            return " ".join(b for b in block if b)
    return None


def sections(text: str) -> dict[str, tuple[int, str | None]]:
    """Map the normalised heading name to (level, plain-words paragraph or None)."""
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


def field_faults(name: str, text: str, names: list[str]) -> list[str]:
    """Return the faults of the per-function sections (each needs 7 bold fields)."""
    errors = []
    for part in re.split(r"^(?=#{1,6} )", text, flags=re.MULTILINE):
        head = re.match(r"### +`?([A-Za-z_][A-Za-z0-9_]*)", part)
        if head and norm(head.group(1)) in {norm(n) for n in names}:
            errors.extend(
                f"{name}: {head.group(1)} has no '**{field}:**' field"
                for field in FIELDS
                if f"**{field}:**" not in part
            )
    return errors


def _bars() -> tuple[str, ...]:
    """Return the Languages lines that a page may have."""
    return (LANGUAGES,)


def check_page(name: str, text: str, plain: dict[str, str]) -> list[str]:
    """Return the faults of one user page."""
    errors = []
    matlab = name.endswith("matlab.md")
    excel = name.endswith("docs/excel.md")
    bars = _bars()
    if not any(bar in text for bar in bars):
        errors.append(f"{name}: the Languages line is missing or differs")
    if FOOTER not in text:
        errors.append(f"{name}: the footer text is missing or differs")
    own = name.endswith(
        (
            "functions.md",
            "under-construction.md",
            "numbers-with-an-uncertainty.md",
            "bibliography.md",
        )
    )
    if not own and "\n## Release notes" not in "\n" + text:
        errors.append(f"{name}: the '## Release notes' section is missing")
    errors += [f"{name}: banned text '{w}'" for w in banned_hits(text)]
    if own or PREPARING in text:
        return errors
    found, skip = sections(text), omitted(text)
    if matlab or excel or name in ("go/README.md", "docs/ada.md"):
        errors += field_faults(name, text, [fn for fn in plain if norm(fn) not in skip])
    for fn, words in plain.items():
        entry = found.get(norm(fn)) or found.get("new" + norm(fn))
        if entry is None and norm(fn) not in skip:
            errors.append(
                f"{name}: no section for {fn} and no 'Not in this language' line"
            )
        elif entry is not None and entry[1] != words:
            errors.append(f"{name}: the plain words of {fn} differ from {FUNCTIONS}")
    return errors


def all_functions(root: Path) -> list[str]:
    """Return every function with a ### header and a plain-words paragraph."""
    text = (root / FUNCTIONS).read_text(encoding="utf-8")
    ref = sections(text)
    names = re.findall(r"^### +`?([A-Za-z_][A-Za-z0-9_]*)", text, re.MULTILINE)
    seen = {}
    for name in names:
        entry = ref.get(norm(name))
        if entry and entry[0] == 3 and entry[1] and not name.endswith("_u"):
            seen.setdefault(norm(name), name)
    return list(seen.values())


def coverage_faults(name: str, text: str, plain: dict[str, str]) -> list[str]:
    """Return the functions that have no section and are not on the omitted line."""
    found, skip = sections(text), omitted(text)
    faults = []
    for fn, words in plain.items():
        key = norm(fn)
        entry = None
        for prefix in ("", "new", "aerobasic", "rmaerobasic"):
            entry = entry or found.get(prefix + key)
        if entry is None and key not in skip:
            faults.append(f"{name}: no section for {fn} and no 'Not in this language' line")
        elif entry is not None and entry[1] != words:
            faults.append(f"{name}: the plain words of {fn} differ from {FUNCTIONS}")
    return faults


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
    errors += language_faults(root)
    return errors


def language_faults(root: Path) -> list[str]:
    """Check the language pages against every function of FUNCTIONS."""
    reference = root / FUNCTIONS
    errors: list[str] = []
    if not reference.is_file():
        return errors
    ref = sections(reference.read_text(encoding="utf-8"))
    plain = {fn: ref[norm(fn)][1] or "" for fn in all_functions(root)}
    plain = {fn: words for fn, words in plain.items() if words}
    for rel in LANGUAGE_PAGES:
        page = root / rel
        text = page.read_text(encoding="utf-8") if page.is_file() else ""
        if text and PREPARING not in text:
            errors += coverage_faults(rel, text, plain)
    return errors


def self_test() -> list[str]:
    """Run the built-in cases and return the failures."""
    funcs = ["rafter_length", "roof_pitch"]
    ref = f"# lib\n\n{LANGUAGES}\n\n### rafter_length\n\n"
    ref += f"{PLAIN} Tells you a length.\n\n"
    ref += f"### roof_pitch\n\n{PLAIN} Tells you a slope.\nIt is short.\n\n{FOOTER}\n"
    page = (
        f"# Page\n\n{LANGUAGES}\n\n### RafterLength\n\n"
        f"{PLAIN} Tells you a length.\n\n"
        f"### roofPitch\n\n{PLAIN} Tells you a slope. It is short.\n\n"
        f"## Release notes\n\nNew.\n\n{FOOTER}\n"
    )
    hidden = page.replace("### roofPitch", "## x")
    cases = {
        "good": (ref, page, None),
        "missing section": (
            ref.replace("### roof_pitch", "## other"),
            page,
            "roof_pitch",
        ),
        "changed words": (ref, page.replace("a length", "a size"), "differ"),
        "missing footer": (ref, page.replace("Copyright", "Copy"), "footer"),
        "banned text": (ref, page + "\nSee PLAN.md\n", "banned"),
        "no languages": (ref, page.replace(LANGUAGES, ""), "Languages"),
        "no release notes": (
            ref,
            page.replace("## Release", "## News"),
            "Release notes",
        ),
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
            shown = text or "no error"
            failures.append(f"case '{label}' must fail with '{expect}': {shown}")
    failures += language_self_test(ref)
    return failures


def language_self_test(ref: str) -> list[str]:
    """Check that a language page must have a section or the omitted line for each function."""
    page = "# Lang\n\n### `rafter_length`\n\n" + f"{PLAIN} Tells you a length.\n\n"
    cases = {
        "language page complete": (page + "Not in this language: roof_pitch.\n", None),
        "language page missing": (page, "no section for roof_pitch"),
        "language page words": (
            page.replace("a length", "a size") + "Not in this language: roof_pitch.\n",
            "plain words of rafter_length",
        ),
    }
    cases["in-preparation page"] = ("# Kotlin\n\n" + PREPARING + "\n", None, "kotlin")
    cases["page without marker or functions"] = ("# Kotlin\n", "no section for", "kotlin")
    failures = []
    for label, case in cases.items():
        body, expect, *folder = case
        folder = folder[0] if folder else "python"
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "docs" / "pages").mkdir(parents=True)
            (root / folder).mkdir()
            (root / FUNCTIONS).write_text(ref, encoding="utf-8")
            (root / folder / "README.md").write_text(body, encoding="utf-8")
            text = "\n".join(language_faults(root))
        if expect is None and text:
            failures.append(f"case '{label}' must pass: {text}")
        elif expect is not None and expect not in text:
            failures.append(f"case '{label}' must fail with '{expect}': {text or 'no error'}")
    return failures


def main() -> None:
    """Run the check, or the self-test with --self-test."""
    if "--self-test" in sys.argv[1:]:
        failures = self_test()
    else:
        root = Path(__file__).resolve().parent.parent
        failures = check_root(root, crate_functions(root))
    print("\n".join(["check_pages: " + ("ERROR" if failures else "ok"), *failures]))
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
