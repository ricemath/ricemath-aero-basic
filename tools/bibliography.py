"""Bibliography register: check it, or write the files made from it.

Run as `python3 -I tools/bibliography.py --check` or `--write`. Standard library only.
The register is docs/bibliography/works.toml and docs/bibliography/functions.toml; the form is
explained in docs/bibliography/README.md. `--root DIR` points at another tree (the tests use it).
"""

from __future__ import annotations

import argparse
import re
import sys
import tomllib
from pathlib import Path

BASE = "https://github.com/ricemath/ricemath-aero-basic/blob/main/"
RANK = {"none": 0, "via": 1, "direct": 2}
WORK_KINDS = {"paper", "book", "standard", "report", "dataset", "web", "code"}
FN_KINDS = {
    "published",
    "textbook",
    "derived",
    "definition",
    "algorithm",
    "constants",
    "same-as",
}
ROLES = {"formula", "algorithm", "constants", "range", "see-also"}
TRACED = {"formula", "algorithm", "constants"}
BIB_TYPE = {"paper": "article", "book": "book", "report": "techreport"}
MARKS = ("**Derivation.**", "**Definition.**")
PUB_FN = re.compile(r"^(\s*)pub (?:const )?fn (\w+)")
IMPL = re.compile(r"^impl(?:<.*?>)?\s+(.*?)\s*(?:where\b.*)?\{?\s*$")


def load(path: Path) -> dict:
    """Read a TOML file; a missing file is an empty table."""
    return tomllib.loads(path.read_text(encoding="utf-8")) if path.is_file() else {}


def read_list(path: Path) -> dict[str, str]:
    """Read `name<TAB>reason` lines (a line with only a name has an empty reason)."""
    found: dict[str, str] = {}
    if path.is_file():
        for line in path.read_text(encoding="utf-8").splitlines():
            if line.strip() and not line.startswith("#"):
                name, _, reason = line.partition("\t")
                found[name.strip()] = reason.strip()
    return found


def public_functions(root: Path) -> dict[str, str]:
    """Map each public function (`name` or `Type::method`) of src/ to its file."""
    found: dict[str, str] = {}
    for path in sorted((root / "src").rglob("*.rs")):
        owner = None
        for line in path.read_text(encoding="utf-8").splitlines():
            if line.startswith("#[cfg(test)]"):
                break
            head = IMPL.match(line)
            if head:
                text = head.group(1)
                text = text.split(" for ", 1)[1] if " for " in text else text
                kind = re.match(r"[A-Za-z_]\w*", text)
                owner = kind.group(0) if kind else None
            elif line.startswith("}"):
                owner = None
            hit = PUB_FN.match(line)
            if hit and (not hit.group(1) or owner):
                name = hit.group(2) if not hit.group(1) else f"{owner}::{hit.group(2)}"
                found.setdefault(name, path.relative_to(root).as_posix())
    return found


def slugs(path: Path) -> set[str]:
    """Return the anchors of the headings of a Markdown file."""
    found = set()
    if path.is_file():
        for line in path.read_text(encoding="utf-8").splitlines():
            head = re.match(r"#{1,6}\s+(.*?)\s*$", line)
            if head:
                text = re.sub(r"[^\w\s-]", "", head.group(1).lower().replace("`", ""))
                found.add(re.sub(r"\s", "-", text))
    return found


class Register:
    """The register of one tree, with the completeness rule."""

    def __init__(self, root: Path) -> None:
        """Load works, functions, gap lists and the public functions of `root`."""
        self.root = root
        bib = root / "docs" / "bibliography"
        self.works = load(bib / "works.toml")
        self.functions = load(bib / "functions.toml")
        self.gaps = read_list(root / "docs" / "missing-citations.txt")
        self.first = read_list(bib / "first-gaps.txt")
        self.public = public_functions(root)
        self.memo: dict[str, bool] = {}

    def entry(self, name: str) -> dict | None:
        """Return the entry of a function, or the entry `Type::*` of its type."""
        if name in self.functions:
            return self.functions[name]
        if "::" in name:
            return self.functions.get(name.partition("::")[0] + "::*")
        return None

    def section(self, entry: dict) -> str:
        """Return the text of the method section of an entry, or an empty text."""
        target, _, anchor = str(entry.get("method", "")).partition("#")
        path = self.root / target
        if not path.is_file() or anchor not in slugs(path):
            return ""
        text = path.read_text(encoding="utf-8")
        parts = re.split(r"^(?=#{1,6}\s)", text, flags=re.MULTILINE)
        for part in parts:
            head = re.match(r"#{1,6}\s+(.*?)\s*$", part.splitlines()[0]) if part else None
            if head and slugs_of(head.group(1)) == anchor:
                return part
        return ""

    def complete(self, name: str, stack: tuple[str, ...] = ()) -> bool:
        """Tell whether a function is complete by the rule of the README."""
        if name in self.memo:
            return self.memo[name]
        entry = self.entry(name)
        if entry is None or name in stack:
            return False
        stack = (*stack, name)
        kind = entry.get("kind")
        ok = all(self.complete(u, stack) for u in entry.get("uses", []))
        if kind == "same-as":
            ok = ok and self.complete(str(entry.get("of", "")), stack)
        elif kind in ("derived", "definition"):
            ok = ok and any(mark in self.section(entry) for mark in MARKS)
        else:
            traced = [r for r in entry.get("refs", []) if r.get("role") in TRACED]
            ok = ok and bool(traced) and all(traced_ok(r) for r in traced)
        self.memo[name] = ok
        return ok


def slugs_of(heading: str) -> str:
    """Return the anchor of one heading text."""
    text = re.sub(r"[^\w\s-]", "", heading.lower().replace("`", ""))
    return re.sub(r"\s", "-", text)


def traced_ok(ref: dict) -> bool:
    """Tell whether a ref is read, directly or by a named work, and has a locator."""
    locator = str(ref.get("locator", "")).strip()
    return ref.get("read") in ("direct", "via") and locator not in ("", "missing")


def check_entry(reg: Register, name: str, entry: dict) -> list[str]:
    """Return the faults of one register entry."""
    errors = []
    if entry.get("kind") not in FN_KINDS:
        return [f"{name}: kind must be one of {sorted(FN_KINDS)}"]
    if entry["kind"] == "same-as":
        target = entry.get("of")
        if target not in reg.public:
            errors.append(f"{name}: `of` names {target}, which does not exist in src/")
        if entry.get("refs"):
            errors.append(f"{name}: a same-as entry has no refs; remove them")
    else:
        target, _, anchor = str(entry.get("method", "")).partition("#")
        if not (target and anchor and (reg.root / target).is_file()):
            errors.append(f"{name}: method must be docs/methods/<module>.md#<heading>")
        elif anchor not in slugs(reg.root / target):
            errors.append(f"{name}: heading #{anchor} is missing in {target}; write the section")
    for ref in entry.get("refs", []):
        errors += check_ref(reg, name, ref)
    for used in entry.get("uses", []):
        if used not in reg.public:
            errors.append(f"{name}: `uses` names {used}, which does not exist in src/")
    return errors


def check_ref(reg: Register, name: str, ref: dict) -> list[str]:
    """Return the faults of one ref of a function."""
    errors = []
    if ref.get("work") not in reg.works:
        errors.append(f"{name}: ref names work {ref.get('work')!r}, which is not in works.toml")
    if ref.get("read") not in RANK:
        errors.append(f"{name}: ref read must be direct, via or none")
    if ref.get("role") not in ROLES:
        errors.append(f"{name}: ref role must be one of {sorted(ROLES)}")
    if ref.get("read") == "via" and ref.get("via") not in reg.works:
        errors.append(f"{name}: read is via, so `via` must be the key of the work that was read")
    if ref.get("read") in ("direct", "via") and not str(ref.get("locator", "")).strip():
        errors.append(f"{name}: a direct or via ref needs a locator (or the word missing)")
    return errors


def check_works(reg: Register) -> list[str]:
    """Return the faults of works.toml."""
    errors = []
    for key, work in reg.works.items():
        if work.get("kind") not in WORK_KINDS:
            errors.append(f"work {key}: kind must be one of {sorted(WORK_KINDS)}")
        errors += [
            f"work {key}: field {field} is missing"
            for field in ("authors", "title", "year", "checked")
            if field not in work
        ]
    return errors


def spec_faults(reg: Register) -> list[str]:
    """Check each `work:` line of a spec citation against the register."""
    errors = []
    for spec in sorted((reg.root / "spec").glob("*.yaml")):
        text = spec.read_text(encoding="utf-8")
        module = re.search(r"^module:\s*(\S+)", text, re.MULTILINE)
        for raw in re.split(r"^  - source:", text, flags=re.MULTILINE)[1:]:
            block = re.split(r"^\S", raw, flags=re.MULTILINE)[0]
            work = re.search(r"^\s+work:\s*(\S+)", block, re.MULTILINE)
            read = re.search(r"^\s+read:\s*(\S+)", block, re.MULTILINE)
            if not work or not module:
                continue
            key = work.group(1)
            if key not in reg.works:
                errors.append(f"{spec.name}: work {key} is not in works.toml")
                continue
            best = best_read(reg, module.group(1), key)
            if read and RANK.get(read.group(1), 0) > best:
                errors.append(
                    f"{spec.name}: read {read.group(1)} for {key} says more than the register"
                )
    return errors


def best_read(reg: Register, module: str, key: str) -> int:
    """Return the highest read rank of a work in the functions of one module."""
    best = 0
    for name, entry in reg.functions.items():
        if reg.public.get(name, "") == f"src/{module}.rs":
            for ref in entry.get("refs", []):
                if ref.get("work") == key:
                    best = max(best, RANK.get(ref.get("read"), 0))
    return best


def check_coverage(reg: Register) -> list[str]:
    """Return the faults of entries and gap lines against the public functions."""
    errors = []
    for name in sorted(reg.public):
        entry = reg.entry(name)
        if entry is None and name not in reg.gaps:
            errors.append(
                f'{name}: public function has no entry; add ["{name}"] to '
                "docs/bibliography/functions.toml or a line to docs/missing-citations.txt"
            )
        if entry is not None:
            done = reg.complete(name)
            if done and name in reg.gaps:
                errors.append(
                    f"{name}: complete function is in docs/missing-citations.txt; remove the line"
                )
            if not done and name not in reg.gaps:
                errors.append(
                    f"{name}: not complete; add `{name}<TAB>reason` to docs/missing-citations.txt"
                )
    return errors


def check_register(reg: Register) -> list[str]:
    """Return the faults of the register against src/ and the gap lists."""
    errors = check_works(reg) + check_coverage(reg)
    for name, entry in reg.functions.items():
        if name.endswith("::*"):
            if not any(p.startswith(name[:-1]) for p in reg.public):
                errors.append(f"{name}: no such type in src/")
        elif name not in reg.public:
            errors.append(f"{name}: does not exist in src/; remove the entry")
        else:
            errors += check_entry(reg, name, entry)
    for name in reg.gaps:
        if name not in reg.public:
            errors.append(f"{name}: gap list name does not exist in src/; remove the line")
        elif name not in reg.first:
            errors.append(
                f"{name}: not in docs/bibliography/first-gaps.txt, which only gets shorter; "
                "write its entry instead"
            )
    errors += [
        f"{n}: first-gaps.txt name does not exist in src/" for n in reg.first if n not in reg.public
    ]
    return errors + spec_faults(reg)


def short(authors: list[str], year: object) -> str:
    """Return `Surname and others (year)` for a work."""
    name = authors[0].split(",")[0] if authors else "unknown"
    return f"{name}{' and others' if len(authors) > 1 else ''} ({year})"


def read_words(reg: Register, key: str) -> str:
    """Say in plain words what was read of a work."""
    refs = [r for e in reg.functions.values() for r in e.get("refs", []) if r.get("work") == key]
    best = max((RANK.get(r.get("read"), 0) for r in refs), default=0)
    if best == 2:
        return "The author of the code read this work (see the locator of each function)."
    if best == 1:
        via = {r.get("via") for r in refs if r.get("read") == "via"}
        names = ", ".join(
            sorted(
                short(reg.works[v]["authors"], reg.works[v]["year"]) if v in reg.works else str(v)
                for v in via
            )
        )
        return f"Not read itself. It was known only through: {names}. No locator was checked."
    return (
        "No text of this work was read. The entry only records that the method is attributed to it."
    )


def ref_line(reg: Register, ref: dict) -> str:
    """Return one line that names a ref in words."""
    work = reg.works.get(ref.get("work"), {})
    place = ref.get("locator", "missing")
    return (
        f"{short(work.get('authors', []), work.get('year', '?'))}, {place}; read: {ref.get('read')}"
    )


def status_text(reg: Register, name: str) -> str:
    """Return the sentence that states the source status of an entry."""
    entry = reg.entry(name) or {}
    if entry.get("kind") == "same-as":
        text = f"Same method as {entry['of']}."
        if not reg.complete(name):
            text += " " + gap_reason(reg, name)
        return text
    parts = [ref_line(reg, r) for r in entry.get("refs", [])]
    if reg.complete(name):
        if entry.get("kind") in ("derived", "definition"):
            return "Complete: the method page gives the " + (
                "definition."
                if entry["kind"] == "definition"
                else "derivation from stated equations."
            )
        return "Complete. " + "; ".join(parts) + "."
    return gap_reason(reg, name) + (" " + "; ".join(parts) + "." if parts else "")


def gap_reason(reg: Register, name: str) -> str:
    """Return the sentence of an incomplete function."""
    reason = reg.gaps.get(name) or "a source with a locator is missing"
    reason = re.sub(r"(?<![`\w])([a-z0-9]+(?:_[a-z0-9]+)+)(?![`\w])", r"`\1`", reason)
    return "Not complete: " + reason + "."


def render_rustdoc(reg: Register) -> dict[str, str]:
    """Return the new text of each src/ file whose `# References` blocks change."""
    out: dict[str, str] = {}
    files = {reg.public[n] for n in reg.functions if n in reg.public and "::" not in n}
    for rel in sorted(files):
        lines = (reg.root / rel).read_text(encoding="utf-8").split("\n")
        for name in [n for n in reg.functions if reg.public.get(n) == rel and "::" not in n]:
            lines = patch_doc(reg, lines, name)
        text = "\n".join(lines)
        if text != (reg.root / rel).read_text(encoding="utf-8"):
            out[rel] = text
    return out


def patch_doc(reg: Register, lines: list[str], name: str) -> list[str]:
    """Replace the `# References` block above each `pub fn name` in `lines`."""
    entry = reg.functions[name]
    block = ["/// # References", "///"]
    if entry["kind"] != "same-as":
        block += [
            f"/// Method: `{entry['method']}`.",
            "///",
            "/// " + status_text(reg, name),
        ]
    else:
        text = f"Same method as `{entry['of']}`."
        if not reg.complete(name):
            text += " " + gap_reason(reg, name)
        block.append("/// " + text)
    pattern = re.compile(rf"^\s*pub (?:const )?fn {name}\b")
    i = 0
    while i < len(lines):
        if pattern.match(lines[i]):
            top = i
            while top > 0 and lines[top - 1].startswith("#["):
                top -= 1
            first = top
            while first > 0 and lines[first - 1].startswith("///"):
                first -= 1
            if first < top:
                body = lines[first:top]
                if "/// # References" in body:
                    body = body[: body.index("/// # References")]
                    while body and body[-1] == "///":
                        body.pop()
                body = [*body, "///", *block]
                lines[first:top] = body
                i = first + len(body) + (i - top)
        i += 1
    return lines


def bib_entry(key: str, work: dict) -> str:
    """Return the BibTeX text of one work."""
    fields = [
        ("author", " and ".join(work.get("authors", []))),
        ("title", work.get("title")),
        ("year", work.get("year")),
        ("journal" if work.get("kind") == "paper" else "series", work.get("container")),
        ("volume", work.get("volume")),
        ("number", work.get("issue")),
        ("pages", work.get("pages")),
        ("publisher", work.get("publisher")),
        ("edition", work.get("edition")),
        ("doi", work.get("doi")),
        ("url", work.get("url")),
        ("note", f"checked: {work.get('checked')}"),
    ]
    body = ",\n".join(f"  {k} = {{{v}}}" for k, v in fields if v not in (None, ""))
    return f"@{BIB_TYPE.get(str(work.get('kind')), 'misc')}{{{key},\n{body}\n}}\n"


def users_of(reg: Register, key: str) -> list[str]:
    """Return the functions that have a ref to a work."""
    return sorted(
        n for n, e in reg.functions.items() if any(r.get("work") == key for r in e.get("refs", []))
    )


def render_page(reg: Register, counts: tuple[int, int, int]) -> str:
    """Return docs/pages/bibliography.md."""
    pages = reg.root / "docs" / "pages" / "functions.md"
    text = pages.read_text(encoding="utf-8") if pages.is_file() else ""
    lines = text.split("\n")
    languages = next((ln for ln in lines if ln.startswith("**Languages:**")), "")
    cut = text.rfind("---\n**[justanyone.com]")
    mark = "<!-- user-page -->"
    end = text.find(mark, cut)
    footer = text[cut : end + len(mark)] + "\n" if cut >= 0 and end >= 0 else ""
    total, done, gaps = counts
    out = [
        "# Bibliography",
        "",
        languages,
        "",
        (
            "Each public function lists where its method comes from and how it works "
            "inside. A gap stays visible until it is closed."
        ),
        "",
        (
            f"Public functions: {total}. Complete: {done}. In the gap list: {gaps}. "
            "The method of each function is in `docs/methods/`."
        ),
        "",
    ]
    for key in sorted(reg.works):
        work = reg.works[key]
        out += [
            f"## {work['title']}",
            "",
            (
                f"- Key: `{key}`; kind: {work['kind']}; "
                f"authors: {', '.join(work['authors'])}; year: {work['year']}."
            ),
            f"- Checked: {work['checked']}.",
            f"- What was read: {read_words(reg, key)}",
            "- Functions that use it: "
            + (", ".join(f"`{n}`" for n in users_of(reg, key)) or "none")
            + ".",
            "",
        ]
    return "\n".join(out) + "\n" + footer


def render_functions_page(reg: Register) -> str | None:
    """Return docs/pages/functions.md with one Sources line in each function section."""
    path = reg.root / "docs" / "pages" / "functions.md"
    if not path.is_file():
        return None
    out: list[str] = []
    current = ""
    skip_blank = False
    for line in path.read_text(encoding="utf-8").split("\n"):
        head = re.match(r"### +`?(\w+)", line)
        if head:
            current = head.group(1)
        if skip_blank:
            skip_blank = False
            if line == "":
                continue
        if line.startswith("**Sources:**"):
            skip_blank = True
            continue
        out.append(line)
        entry = reg.entry(current) if current else None
        if line.startswith("**Method:**") and entry is not None:
            method = entry.get("method")
            link = f" Method: [{method}]({BASE}{str(method).split('#')[0]})." if method else ""
            out += ["", f"**Sources:** {status_text(reg, current)}{link}"]
    return "\n".join(out)


def render_readme(reg: Register, counts: tuple[int, int, int]) -> str | None:
    """Return README.md with the line of true counts."""
    path = reg.root / "README.md"
    if not path.is_file():
        return None
    total, done, gaps = counts
    line = (
        f"Bibliography status: {total} public functions; {done} have a complete source "
        f"entry; {gaps} are in the gap list. "
        f"See [the bibliography page]({BASE}docs/pages/bibliography.md)."
    )
    out = [
        ln
        for ln in path.read_text(encoding="utf-8").split("\n")
        if not ln.startswith("Bibliography status:")
    ]
    at = next((i for i, ln in enumerate(out) if ln.startswith("See [PROVENANCE.md]")), None)
    if at is not None:
        out.insert(at, line)
    return "\n".join(out)


def outputs(reg: Register) -> dict[str, str]:
    """Return every file that `--write` makes: path relative to the root, text."""
    total = len(reg.public)
    done = sum(1 for n in reg.public if reg.entry(n) is not None and reg.complete(n))
    counts = (total, done, len(reg.gaps))
    made = {
        "docs/bibliography/works.bib": "\n".join(
            bib_entry(k, reg.works[k]) for k in sorted(reg.works)
        ),
        "docs/pages/bibliography.md": render_page(reg, counts),
    }
    made.update(render_rustdoc(reg))
    extra = {
        "docs/pages/functions.md": render_functions_page(reg),
        "README.md": render_readme(reg, counts),
    }
    made.update({rel: text for rel, text in extra.items() if text is not None})
    return made


def check(root: Path) -> list[str]:
    """Return all faults of the tree: register faults and written files that differ."""
    reg = Register(root)
    errors = check_register(reg)
    if errors:
        return errors
    for rel, text in outputs(reg).items():
        path = root / rel
        if not path.is_file() or path.read_text(encoding="utf-8") != text:
            errors.append(
                f"{rel}: differs from what --write gives; run "
                "python3 -I tools/bibliography.py --write"
            )
    return errors


def write(root: Path) -> list[str]:
    """Write the files; return the register faults (nothing is written when there are any)."""
    reg = Register(root)
    errors = check_register(reg)
    if not errors:
        for rel, text in outputs(reg).items():
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_text(text, encoding="utf-8")
    return errors


def main() -> int:
    """Run `--check` or `--write` and print the faults."""
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write", action="store_true")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    args = parser.parse_args()
    errors = check(args.root) if args.check else write(args.root)
    for error in errors:
        print(f"bibliography: {error}", file=sys.stderr)
    if not errors:
        print("bibliography: ok" if args.check else "bibliography: written")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
