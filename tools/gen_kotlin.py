"""Write the Kotlin wrapper files, the list of C functions that Kotlin lacks, and the page table.

The Java sources are the input. The C headers tell which C function each Java method calls.
Run `python3 -I tools/gen_kotlin.py` to write the files and `--check` to find a difference.
"""

from __future__ import annotations

import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
JAVA = ROOT / "java/src/main/java/com/ricemath/aerobasic"
KOTLIN = ROOT / "kotlin/src/main/kotlin/com/ricemath/aerobasic/kotlin"
HEADERS = ("ricemath_aerobasic.h", "ricemath_aero_basic_uncertain.h")
TSV = ROOT / "kotlin/not-in-this-package.tsv"
PAGE = ROOT / "kotlin/README.md"
FUNCTIONS_PAGE = ROOT / "docs/pages/functions.md"
BEGIN = "<!-- kotlin-functions:begin -->"
END = "<!-- kotlin-functions:end -->"
HEAD = "// DO NOT EDIT: written by tools/gen_kotlin.py from the Java sources.\n"
PACKAGE = "package com.ricemath.aerobasic.kotlin\n"
KOTLIN_TYPES = {
    "double": "Double",
    "float": "Float",
    "int": "Int",
    "double[]": "DoubleArray",
    "float[]": "FloatArray",
    "String": "String",
    "void": "Unit",
    "boolean": "Boolean",
    "long": "Long",
    "AeroBasicException.Kind": "ErrorKind",
    "AeroBasic.Spacing": "Spacing",
    "AeroBasic.Section": "Section",
    "AeroBasic.SectionF": "SectionF",
}
BASE_TYPES = ("Measured", "UncertainResult", "UncertainOutput", "Warning", "AeroBasicException")
PLAIN = "**In plain words:**"
DOC = r"(?:/\*\*((?:(?!\*/).)*)\*/\s*)?"
FILE_NAME = '@file:JvmName("Functions")'


@dataclass
class Method:
    """One public static Java method."""

    ret: str
    name: str
    params: list[tuple[str, str]]
    doc: str
    c_key: str
    kind: str = "plain"
    c_name: str = ""


@dataclass
class Record:
    """One public record, enum or interface nested in AeroBasic."""

    name: str
    doc: str
    fields: list[str] = field(default_factory=list)


def camel_to_snake(name: str) -> str:
    """Return the snake_case form of a lowerCamelCase name."""
    return re.sub(r"(?<=[a-z0-9])([A-Z])", lambda m: "_" + m.group(1).lower(), name).lower()


def norm(name: str) -> str:
    """Return a name without case and without underscores."""
    return re.sub(r"[^a-z0-9]", "", name.lower())


def clean_doc(text: str) -> str:
    """Return KDoc text for a Javadoc comment body."""
    text = re.sub(r"\{@code ([^}]*)\}", r"`\1`", text)
    text = re.sub(r"\{@link ([^}]*)\}", r"`\1`", text)
    text = re.sub(r"</?[a-z]+>", "", text)
    return re.sub(r"\s+", " ", text).strip()


def parse_doc(raw: str) -> str:
    """Turn a Javadoc comment into KDoc lines."""
    body = [re.sub(r"^\s*\*? ?", "", line) for line in raw.strip().strip("/*").splitlines()]
    text = "\n".join(body).strip()
    head, *tags = re.split(r"\n?@", text)
    lines = [clean_doc(head)]
    for item in tags:
        word, _, rest = item.partition(" ")
        if word in ("param", "throws"):
            lines.append("@" + word + " " + clean_doc(rest))
        elif word == "return":
            lines.append("@return " + clean_doc(rest))
    return "\n".join(line for line in lines if line.strip())


def split_params(text: str) -> list[tuple[str, str]]:
    """Return (type, name) pairs of a Java parameter list."""
    pairs = []
    stripped = [part.strip() for part in text.split(",")]
    for part in (p for p in stripped if p):
        kind, _, name = part.rpartition(" ")
        pairs.append((kind.strip(), name))
    return pairs


def parse_java(text: str) -> list[Method]:
    """Read the public static methods of AeroBasic.java."""
    pattern = re.compile(
        DOC + r"public static ([\w\[\]<>.]+) (\w+)\(([^)]*)\) \{(.*?)\n    \}",
        re.DOTALL,
    )
    methods = []
    for m in pattern.finditer(text):
        literal = re.search(r'"([a-z0-9_]+)"', m.group(5))
        methods.append(
            Method(
                m.group(2),
                m.group(3),
                split_params(m.group(4)),
                parse_doc(m.group(1) or ""),
                literal.group(1) if literal else "",
            )
        )
    return methods


def parse_records(text: str) -> list[Record]:
    """Read the nested records, enums and interfaces of AeroBasic.java."""
    out = []
    pattern = re.compile(
        DOC + r"public (?:record|enum|interface) (\w+)(?:\(([^)]*)\))?", re.DOTALL
    )
    for m in pattern.finditer(text):
        doc = parse_doc(m.group(1) or "").split("\n")[0]
        out.append(Record(m.group(2), doc or f"The Java type {m.group(2)}."))
    return out


def header_names() -> list[str]:
    """Return the names of the C functions of the two headers."""
    names: set[str] = set()
    for header in HEADERS:
        text = (ROOT / "capi/include" / header).read_text(encoding="utf-8")
        names.update(re.findall(r"\b(rm_aero_?basic_\w+)\(", text))
    return sorted(names)


def classify(methods: list[Method]) -> None:
    """Set the kind and the C name of each method."""
    for m in methods:
        types = [t for t, _ in m.params]
        small = any(t in ("float", "float[]") for t in types)
        base = re.sub(r"_f32$", "", m.c_key)
        if m.name.endswith("Propagate") and "double[]" in types:
            m.kind = "propagate"
            m.c_name = f"rm_aerobasic_{base}_propagate"
        elif "Measured" in types:
            m.kind = "measured"
            m.c_name = f"rm_aero_basic_{base}_u"
        elif m.c_key:
            m.c_name = f"rm_aerobasic_{base}" + ("_f32" if small else "")


def kotlin_type(java: str) -> str:
    """Return the Kotlin type of a Java type."""
    if java in KOTLIN_TYPES:
        return KOTLIN_TYPES[java]
    return java.removeprefix("AeroBasic.")


def render_method(m: Method, known: set[str]) -> str:
    """Return the Kotlin text of one wrapper function."""
    params = []
    for kind, name in m.params:
        text = f"{name}: {kotlin_type(kind)}"
        if m.kind == "propagate" and name == "correlation":
            text = f"{name}: DoubleArray? = null"
        params.append(text)
    lines = ["/**"]
    doc = (m.doc or f"Calls AeroBasic.{m.name}.").split("\n")
    if m.c_name in known:
        doc.insert(1, f"C function: `{m.c_name}`.")
    lines.extend(f" * {line}" for line in doc)
    lines.append(" */")
    args = ", ".join(name for _, name in m.params)
    result = kotlin_type(m.ret)
    tail = "" if result == "Unit" else f": {result}"
    head = f"fun {m.name}({', '.join(params)}){tail}"
    lines.append(f"{head} = AeroBasic.{m.name}({args})")
    return "\n".join(lines)


def render_functions(methods: list[Method], known: set[str]) -> str:
    """Return the text of Functions.kt."""
    body = "\n\n".join(render_method(m, known) for m in methods)
    return (
        f"{HEAD}{FILE_NAME}\n\n{PACKAGE}\n"
        "import com.ricemath.aerobasic.AeroBasic\n"
        "import com.ricemath.aerobasic.Measured\n"
        "import com.ricemath.aerobasic.UncertainResult\n\n"
        f"{body}\n"
    )


def render_types(records: list[Record]) -> str:
    """Return the text of Types.kt."""
    lines = [
        f"{HEAD}{PACKAGE}",
        "import com.ricemath.aerobasic.AeroBasic",
        "import com.ricemath.aerobasic.AeroBasicException",
        "",
    ]
    for name in BASE_TYPES:
        lines += [
            f"/** The Java type `{name}`. */",
            f"typealias {name} = com.ricemath.aerobasic.{name}",
            "",
        ]
    lines += ["/** The kind of an error. */", "typealias ErrorKind = AeroBasicException.Kind", ""]
    for rec in records:
        lines += [f"/** {rec.doc} */", f"typealias {rec.name} = AeroBasic.{rec.name}", ""]
    lines += [
        "/**",
        " * Makes a measured input.",
        " * @param value the nominal value",
        " * @param stdDev the standard deviation; the default 0.0 means an exact input",
        " */",
        "fun measured(value: Double, stdDev: Double = 0.0): Measured = Measured(value, stdDev)",
    ]
    return "\n".join(lines) + "\n"


def tsv_text(names: list[str], covered: set[str]) -> str:
    """Return the text of not-in-this-package.tsv."""
    rows = []
    for name in names:
        if name in covered:
            continue
        if name.endswith("_f32_u"):
            reason = "The Java package has no float form of an uncertain call."
        elif name.endswith("_propagate_f32"):
            reason = "The Java package has no float form of a propagate call."
        else:
            reason = "The Java package has no method for this C function."
        rows.append(f"{name}\t{reason}")
    return "\n".join(rows) + ("\n" if rows else "")


def function_sections() -> dict[str, dict[str, str]]:
    """Read plain words, inputs and result of each function of functions.md."""
    text = FUNCTIONS_PAGE.read_text(encoding="utf-8")
    found: dict[str, dict[str, str]] = {}
    for part in re.split(r"^(?=#{1,6} )", text, flags=re.MULTILINE):
        head = re.match(r"### +`?([a-z][a-z0-9_]*)`?\s*$", part.split("\n")[0])
        words = re.search(r"\*\*In plain words:\*\* ([^\n]+(?:\n[^\n]+)*?)(?:\n\n|\Z)", part)
        if head and words and not head.group(1).endswith("_u"):
            inputs = re.search(r"\*\*Inputs:\*\*\n((?:- [^\n]*\n?)+)", part)
            result = re.search(r"\*\*Result:\*\* ([^\n]+)", part)
            found.setdefault(
                norm(head.group(1)),
                {
                    "name": head.group(1),
                    "words": " ".join(words.group(1).split()),
                    "inputs": inputs.group(1) if inputs else "",
                    "result": result.group(1) if result else "",
                },
            )
    return found


def first_sentence(text: str) -> str:
    """Return text up to the first full stop that ends a sentence."""
    cut = re.search(r"\.(?:\s|$)", text)
    return (text[: cut.start()] if cut else text).replace("|", "\\|")


def input_cell(info: dict[str, str] | None, group: list[Method]) -> str:
    """Return the table cell of the inputs, with units."""
    if info and info["inputs"]:
        items = []
        for line in info["inputs"].strip().split("\n"):
            m = re.match(r"- `([^`]+)`: (.*)", line)
            if m:
                items.append(f"`{camel(m.group(1))}`: {first_sentence(m.group(2))}")
        return "; ".join(items)
    first = group[0]
    docs = dict(re.findall(r"@param (\w+) ([^@\n]*)", first.doc))
    cells = (f"`{n}`: {docs.get(n, 'a number')}" for _, n in first.params)
    return "; ".join(cells).replace("|", "\\|")


def camel(name: str) -> str:
    """Return the lowerCamelCase form of a snake_case name."""
    head, *rest = name.split("_")
    return head + "".join(p.capitalize() for p in rest)


def result_cell(info: dict[str, str] | None, group: list[Method]) -> str:
    """Return the table cell of the result, with unit."""
    if info and info["result"]:
        return info["result"].replace("|", "\\|")
    ret = re.search(r"@return ([^@\n]*)", group[0].doc)
    return ret.group(1).strip().replace("|", "\\|") if ret else "no result value"


def page_block(methods: list[Method]) -> str:
    """Return the table and the sections between the page markers."""
    info = function_sections()
    groups: dict[str, list[Method]] = {}
    for m in methods:
        groups.setdefault(re.sub(r"Propagate$", "", m.name), []).append(m)
    lines = [
        "| Function | Inputs, with units | Result, with unit | Forms |",
        "| --- | --- | --- | --- |",
    ]
    for name, group in groups.items():
        entry = info.get(norm(name))
        forms = ["`Double`"] if any("double" in t for m in group for t, _ in m.params) else []
        if any("float" in t for m in group for t, _ in m.params):
            forms.append("`Float`")
        if any(m.kind == "measured" for m in group):
            forms.append("`Measured`")
        if any(m.kind == "propagate" for m in group):
            forms.append("`Propagate`")
        lines.append(
            f"| `{name}` | {input_cell(entry, group)} | {result_cell(entry, group)} "
            f"| {', '.join(forms) or 'plain'} |"
        )
    missing = [i["name"] for k, i in info.items() if k not in {norm(g) for g in groups}]
    row = "| `{}` | not in this package | not in this package | none |"
    lines.extend(row.format(camel(n)) for n in missing)
    lines.append("")
    for key, entry in info.items():
        if key in {norm(g) for g in groups}:
            name = next(g for g in groups if norm(g) == key)
            call = next(m for m in groups[name] if m.kind == "plain" or m is groups[name][0])
            sig = ", ".join(f"{n}: {kotlin_type(t)}" for t, n in call.params)
            lines += [
                f"### {name}",
                "",
                f"{PLAIN} {entry['words']}",
                "",
                f"**Call:** `fun {name}({sig})`.",
                "",
            ]
    if missing:
        lines += ["Not in this language: " + ", ".join(sorted(missing)), ""]
    return "\n".join(lines)


def splice(page: str, block: str) -> str:
    """Put the block between the markers of the page text."""
    start, stop = page.index(BEGIN) + len(BEGIN), page.index(END)
    return page[:start] + "\n\n" + block + "\n" + page[stop:]


def build() -> dict[Path, str]:
    """Return every generated file with its text."""
    source = (JAVA / "AeroBasic.java").read_text(encoding="utf-8")
    methods = parse_java(source)
    classify(methods)
    names = header_names()
    known = set(names)
    covered = {m.c_name for m in methods if m.c_name in known}
    files = {
        KOTLIN / "Functions.kt": render_functions(methods, known),
        KOTLIN / "Types.kt": render_types(parse_records(source)),
        TSV: tsv_text(names, covered),
    }
    if PAGE.is_file() and BEGIN in PAGE.read_text(encoding="utf-8"):
        files[PAGE] = splice(PAGE.read_text(encoding="utf-8"), page_block(methods))
    return files


def main(argv: list[str]) -> int:
    """Write the files, or with --check compare them."""
    files = build()
    check = "--check" in argv
    status = 0
    for path, text in files.items():
        old = path.read_text(encoding="utf-8") if path.is_file() else None
        if old == text:
            continue
        if check:
            sys.stderr.write(f"gen_kotlin: {path.relative_to(ROOT)} differs\n")
            status = 1
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
    return status


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
