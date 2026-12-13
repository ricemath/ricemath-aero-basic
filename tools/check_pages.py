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


def _later(name, label, key):
    return f"[{label} (under construction)]({CONSTRUCTION}{key})"


LANGUAGES = (
    "**Languages:** "
    + " | ".join(
        [
            f"[Rust]({BASE}README.md)",
            _later("Go", "Go", "go"),
            f"[Python]({BASE}python/README.md)",
            f"[JavaScript and TypeScript]({BASE}wasm/js/README.md)",
            f"[C]({BASE}docs/c-api.md)",
            _later("R", "R", "r"),
            _later("Perl", "Perl", "perl"),
            _later("Java", "Java", "java"),
            _later("Ada", "Ada", "ada"),
            _later("Kotlin", "Kotlin", "kotlin"),
            _later("Fortran", "Fortran", "fortran"),
            _later("MATLAB", "MATLAB and Octave", "matlab"),
            _later("C#", "C# and .NET", "csharp"),
            _later("Excel", "Excel", "excel"),
            _later("PHP", "PHP", "php"),
            _later("Swift", "Swift", "swift"),
            _later("VB", "Visual Basic", "vb"),
        ]
    )
)

FOOTER = (
    "---\n"
    "**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, "
    "who makes this library.\n\n"
    "Copyright (c) 2026 Kevin J. Rice. Licensed under the "
    f"[MIT licence]({BASE}LICENSE-MIT) or the "
    f"[Apache Licence 2.0]({BASE}LICENSE-APACHE), at your option.\n\n"
    + MARK
)

BANNED = (
    "factory-progress", "dev-0", "PLAN.md", "mutants", "lint standard", "fixture",
    "route O", "route X", "not yet published", "names no overlap",
)
PAGE_GLOBS = ("README.md", "python/README.md", "wasm/js/README.md", "go/README.md",
              "docs/*.md", "docs/pages/*.md")
NO_RELEASE_NOTES = ("functions.md", "under-construction.md")
FUNCTIONS = "docs/pages/functions.md"
PLAIN = "**In plain words:**"


def crate_functions(root):
    """Names of the public functions that the crate root re-exports."""
    text = (root / "src" / "lib.rs").read_text(encoding="utf-8")
    names = []
    for body in re.findall(r"^pub use [^{;]*\{([^}]*)\}", text, re.MULTILINE | re.DOTALL):
        names += [n.strip() for n in body.split(",")]
    for single in re.findall(r"^pub use [\w:]+::(\w+);", text, re.MULTILINE):
        names.append(single)
    return sorted({n for n in names if re.fullmatch(r"[a-z][a-z0-9_]*", n)})


def norm(name):
    return re.sub(r"[^a-z0-9]", "", name.lower())


def sections(text):
    """Map the normalised heading name to (heading level, plain-words paragraph or None)."""
    found = {}
    parts = re.split(r"^(?=#{1,6} )", text, flags=re.MULTILINE)
    for part in parts:
        head = re.match(r"(#{1,6}) +`?([A-Za-z_][A-Za-z0-9_]*)", part)
        if not head:
            continue
        paragraph = None
        lines = part.splitlines()
        for i, line in enumerate(lines):
            if line.startswith(PLAIN):
                block = [line[len(PLAIN):].strip()]
                for more in lines[i + 1:]:
                    if not more.strip():
                        break
                    block.append(more.strip())
                paragraph = " ".join(b for b in block if b)
                break
        found.setdefault(norm(head.group(2)), (len(head.group(1)), paragraph))
    return found


def lookup(found, function):
    key = norm(function)
    return found.get(key) or found.get("new" + key)


def omitted(text):
    names = set()
    for line in re.findall(r"^Not in this language:\s*(.+)$", text, re.MULTILINE):
        names.update(norm(n) for n in re.split(r"[,\s]+", line.strip()) if n)
    return names


def banned_hits(text):
    cut = text.rfind("\n## Technical notes")
    body = text if cut < 0 else text[:cut]
    low = body.lower()
    return [word for word in BANNED if word.lower() in low]


def check_root(root, functions):
    errors = []
    reference = root / FUNCTIONS
    if not reference.is_file():
        return [f"{FUNCTIONS}: the file is missing"]
    ref = sections(reference.read_text(encoding="utf-8"))
    plain = {}
    for fn in functions:
        entry = ref.get(norm(fn))
        if entry is None or entry[0] != 3:
            errors.append(f"{FUNCTIONS}: no ### header for {fn}")
        elif not entry[1]:
            errors.append(f"{FUNCTIONS}: no 'In plain words' paragraph for {fn}")
        else:
            plain[fn] = entry[1]
    pages = sorted({p for pattern in PAGE_GLOBS for p in root.glob(pattern)})
    for page in pages:
        text = page.read_text(encoding="utf-8")
        if MARK not in text:
            continue
        name = page.relative_to(root).as_posix()
        if LANGUAGES not in text:
            errors.append(f"{name}: the Languages line is missing or differs")
        if FOOTER not in text:
            errors.append(f"{name}: the footer text is missing or differs")
        if page.name not in NO_RELEASE_NOTES and "\n## Release notes" not in "\n" + text:
            errors.append(f"{name}: the '## Release notes' section is missing")
        errors += [f"{name}: banned text '{w}'" for w in banned_hits(text)]
        if page.name == "under-construction.md" or name == FUNCTIONS:
            continue
        found = sections(text)
        skip = omitted(text)
        for fn, words in plain.items():
            entry = lookup(found, fn)
            if entry is None:
                if norm(fn) not in skip:
                    errors.append(f"{name}: no section for {fn} (and no 'Not in this language' line)")
            elif entry[1] != words:
                errors.append(f"{name}: the plain words of {fn} differ from {FUNCTIONS}")
    return errors


def self_test():
    funcs = ["rafter_length", "roof_pitch"]
    good_ref = f"# lib\n\n{LANGUAGES}\n\n### rafter_length\n\n{PLAIN} Tells you a length.\n\n"
    good_ref += f"### roof_pitch\n\n{PLAIN} Tells you a slope.\nIt is short.\n\n{FOOTER}\n"
    page = (f"# Page\n\n{LANGUAGES}\n\n### RafterLength\n\n{PLAIN} Tells you a length.\n\n"
            f"### roofPitch\n\n{PLAIN} Tells you a slope. It is short.\n\n"
            f"## Release notes\n\nNew.\n\n{FOOTER}\n")
    cases = {
        "good": (good_ref, page, None),
        "missing section": (good_ref.replace("### roof_pitch", "## other"), page, "roof_pitch"),
        "changed words": (good_ref, page.replace("a length", "a size"), "differ"),
        "missing footer": (good_ref, page.replace("Copyright", "Copy"), "footer"),
        "banned text": (good_ref, page + "\nSee PLAN.md\n", "banned"),
        "banned text in technical notes": (good_ref, page + "\n## Technical notes\n\nPLAN.md\n", None),
        "no languages": (good_ref, page.replace(LANGUAGES, ""), "Languages"),
        "no release notes": (good_ref, page.replace("## Release notes", "## News"), "Release notes"),
        "function left out": (good_ref, page.replace("### roofPitch", "## x"), "no section"),
        "function listed": (
            good_ref, page.replace("### roofPitch", "## x") + "\nNot in this language: roof_pitch\n", None),
        "Go New prefix": (good_ref, page.replace("RafterLength", "NewRafterLength"), None),
    }
    for label, (ref, body, expect) in cases.items():
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "docs" / "pages").mkdir(parents=True)
            (root / FUNCTIONS).write_text(ref, encoding="utf-8")
            (root / "README.md").write_text(body, encoding="utf-8")
            errors = check_root(root, funcs)
        text = "\n".join(errors)
        if expect is None and errors or expect is not None and expect not in text:
            raise SystemExit(f"check_pages: self-test case '{label}' failed: {text or 'no error'}")
        if expect is not None and "README.md" not in text and "functions.md" not in text:
            raise SystemExit(f"check_pages: self-test case '{label}' names no page")
    print("check_pages: self-test ok")


def main():
    if "--self-test" in sys.argv[1:]:
        self_test()
        return
    root = Path(__file__).resolve().parent.parent
    errors = check_root(root, crate_functions(root))
    if errors:
        raise SystemExit("check_pages: ERROR:\n" + "\n".join(errors))
    print("check_pages: ok")


if __name__ == "__main__":
    main()
