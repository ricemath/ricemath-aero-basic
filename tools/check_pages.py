"""Check the user pages: plain words of every function, Languages line, footer, banned text.

Standard library only. Run it with `--self-test` for the built-in cases. A page is checked only
when it has the line `<!-- user-page -->`.
"""

import re
import sys
import tempfile
from pathlib import Path

BASE = "https://github.com/ricemath/ricemath-aero-basic/blob/main/"
CONSTRUCTION = BASE + "docs/pages/under-construction.md#"
MARK = "<!-- user-page -->"
LATER = {
    "Go": "go", "R": "r", "Perl": "perl", "Java": "java", "Ada": "ada", "Kotlin": "kotlin",
    "Fortran": "fortran", "MATLAB and Octave": "matlab", "C# and .NET": "csharp",
    "Excel": "excel", "PHP": "php", "Swift": "swift", "Visual Basic": "vb",
}  # fmt: skip


def _later(label: str) -> str:
    return f"[{label} (under construction)]({CONSTRUCTION}{LATER[label]})"


LANGUAGES = "**Languages:** " + " | ".join(
    [
        f"[Rust]({BASE}README.md)",
        _later("Go"),
        f"[Python]({BASE}python/README.md)",
        f"[JavaScript and TypeScript]({BASE}wasm/js/README.md)",
        f"[C]({BASE}docs/c-api.md)",
        f"[R]({BASE}r/README.md)",
        *[f"[Java]({BASE}java/README.md)" if label == "Java" else _later(label)
          for label in list(LATER)[2:]],
    ]
)
MATLAB_BAR = LANGUAGES.replace(
    _later("MATLAB and Octave"), f"[MATLAB and Octave]({BASE}docs/matlab.md)"
)
GO_BAR = LANGUAGES.replace(_later("Go"), f"[Go]({BASE}go/README.md)")
EXCEL_BAR = LANGUAGES.replace(_later("Excel"), f"[Excel]({BASE}docs/excel.md)")
ADA_BAR = LANGUAGES.replace(_later("Ada"), f"[Ada]({BASE}docs/ada.md)")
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
    "factory-progress", "dev-0", "PLAN.md", "mutants", "lint standard", "fixture",
    "route O", "route X", "not yet published", "names no overlap",
)  # fmt: skip
PAGE_GLOBS = ("README.md", "python/README.md", "wasm/js/README.md", "go/README.md",
              "r/README.md", "java/README.md", "docs/*.md", "docs/pages/*.md")  # fmt: skip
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
            block = [line[len(PLAIN) :].strip()]
            for more in lines[i + 1 :]:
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


def field_faults(name: str, text: str, names: list[str]) -> list[str]:
    """Return the faults of the per-function sections: each needs the 7 bold fields."""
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


def _bars(name: str) -> tuple[str, ...]:
    """Return the Languages lines that a page may have."""
    if name == "go/README.md":
        return (GO_BAR,)
    if name.endswith("docs/excel.md"):
        return (EXCEL_BAR,)
    if name == "docs/ada.md":
        return (ADA_BAR,)
    if name.endswith("matlab.md"):
        return (MATLAB_BAR,)
    return (LANGUAGES, MATLAB_BAR)


def check_page(name: str, text: str, plain: dict[str, str]) -> list[str]:
    """Return the faults of one user page."""
    errors = []
    matlab = name.endswith("matlab.md")
    excel = name.endswith("docs/excel.md")
    bars = _bars(name)
    if not any(bar in text for bar in bars):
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
    if matlab or excel or name in ("go/README.md", "docs/ada.md"):
        errors += field_faults(name, text, [fn for fn in plain if norm(fn) not in skip])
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
    reference_text = reference.read_text(encoding="utf-8")
    ref = sections(reference_text)
    rust_only = {
        norm(match.group(1))
        for part in re.split(r"^(?=#{1,6} )", reference_text, flags=re.MULTILINE)
        if (match := re.match(r"### +`?([A-Za-z_][A-Za-z0-9_]*)", part))
        and "**Availability:** Rust only." in part.splitlines()
    }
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
            name = page.relative_to(root).as_posix()
            found = sections(text)
            required = {
                fn: words for fn, words in plain.items()
                if name == "README.md" or norm(fn) not in rust_only or norm(fn) in found
            }
            errors += check_page(name, text, required)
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
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        (root / "docs" / "pages").mkdir(parents=True)
        (root / "python").mkdir()
        rust_ref = ref.replace(
            "### roof_pitch\n", "### roof_pitch\n\n**Availability:** Rust only.\n"
        )
        (root / FUNCTIONS).write_text(rust_ref, encoding="utf-8")
        (root / "README.md").write_text(page, encoding="utf-8")
        foreign = root / "python" / "README.md"
        foreign.write_text(hidden, encoding="utf-8")
        if check_root(root, funcs):
            failures.append("Rust-only function must not require a foreign language section")
        (root / "README.md").write_text(hidden, encoding="utf-8")
        if not any("README.md: no section for roof_pitch" in e for e in check_root(root, funcs)):
            failures.append("Rust-only function must still require a Rust section")
        (root / "README.md").write_text(page, encoding="utf-8")
        foreign.write_text(page.replace("a slope", "a size"), encoding="utf-8")
        if not any("python/README.md: the plain words of roof_pitch differ" in e
                   for e in check_root(root, funcs)):
            failures.append("Existing foreign language sections must still match the reference")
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
