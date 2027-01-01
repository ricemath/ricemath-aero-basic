"""Generate the PHP declarations, the wrapper class and the function part of the page.

It reads the C headers of the capi crate. Standard library only. Run it with `--check`
to compare the files on disk with the generated text, and exit 1 on a difference.
"""

import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HEADERS = ("ricemath_aerobasic.h", "ricemath_aero_basic_uncertain.h")
DECL = ROOT / "php" / "src" / "declarations.h"
WRAP = ROOT / "php" / "src" / "AeroBasic.php"
PAGE = ROOT / "php" / "README.md"
FUNCTIONS = ROOT / "docs" / "pages" / "functions.md"
BEGIN = "<!-- functions: begin (made by tools/gen_php.py) -->"
END = "<!-- functions: end -->"
NOTICE = "DO NOT EDIT: made by tools/gen_php.py from the C headers."
PREFIX = re.compile(r"^rm_aero_?basic_")
SUFFIX = re.compile(r"(_propagate)?(_f32)?(_u)?$")
REAL = {"double": "double", "float": "float"}
OUT_SIZE = {"solve_dense": "$n", "naca4_nodes": "2 * $outLen"}
LEN_DIV = {"nodes": 2}
RETURNED = {"cp"}


@dataclass
class Arg:
    """One C argument."""

    ctype: str
    name: str


@dataclass
class Func:
    """One C function."""

    name: str
    ret: str
    args: list[Arg]
    comment: str
    short: str = field(default="")


def split_args(text: str) -> list[str]:
    """Split an argument list at the commas outside brackets."""
    parts, depth, cur = [], 0, ""
    for ch in text:
        depth += ch == "("
        depth -= ch == ")"
        if ch == "," and depth == 0:
            parts.append(cur.strip())
            cur = ""
        else:
            cur += ch
    if cur.strip():
        parts.append(cur.strip())
    return [p for p in parts if p != "void"]


def parse_arg(text: str) -> Arg:
    """Parse one C argument into its type and name."""
    call = re.match(r"(.*?)\(\*(\w+)\)\((.*)\)$", text)
    if call:
        return Arg(f"{call.group(1).strip()}(*)({call.group(3)})", call.group(2))
    match = re.match(r"(.*?)(\w+(?:\[\d+\])?)$", text)
    if match is None:
        message = f"cannot parse the argument: {text}"
        raise ValueError(message)
    return Arg(match.group(1).strip(), match.group(2))


def read_headers() -> str:
    """Return the text of both headers."""
    inc = ROOT / "capi" / "include"
    return "\n".join((inc / h).read_text(encoding="utf-8") for h in HEADERS)


def parse_functions(text: str) -> list[Func]:
    """Return the functions of the header text."""
    funcs: list[Func] = []
    lines = text.splitlines()
    for i, line in enumerate(lines):
        match = re.match(r"^(int32_t |const char \*)(\w+)\((.*)\);$", line)
        if not match:
            continue
        prev = lines[i - 1] if i else ""
        comment = prev[3:-3] if prev.startswith("/* ") and prev.endswith(" */") else ""
        args = [parse_arg(a) for a in split_args(match.group(3))]
        func = Func(match.group(2), match.group(1).strip(), args, comment)
        func.short = PREFIX.sub("", func.name)
        funcs.append(func)
    return funcs


def parse_types(text: str) -> dict[str, list[Arg]]:
    """Return the struct types, each one time, in order of first sight."""
    found: dict[str, list[Arg]] = {}
    for body, name in re.findall(r"typedef struct \{(.*?)\} (\w+);", text, re.DOTALL):
        members = [parse_arg(raw.strip()) for raw in body.split(";") if raw.strip()]
        found.setdefault(name, members)
    return found


def decl_arg(a: Arg) -> str:
    """Return the C text of one argument."""
    if "(*)" in a.ctype:
        head, tail = a.ctype.split("(*)", 1)
        return f"{head}(*{a.name}){tail}"
    return f"{a.ctype} {a.name}".replace("* ", "*").replace(" *", " *")


def declarations(funcs: list[Func], types: dict[str, list[Arg]]) -> str:
    """Return the text of declarations.h."""
    out = [f"/* {NOTICE} */"]
    for name, members in types.items():
        out.append("typedef struct {")
        out.extend(f"  {m.ctype} {m.name};" for m in members)
        out.append(f"}} {name};")
    for f in funcs:
        parts = [decl_arg(a) for a in f.args]
        args = ", ".join(parts) or "void"
        out.append(f"{f.ret} {f.name}({args});".replace("char * ", "char *"))
    return "\n".join(out) + "\n"


def camel(name: str) -> str:
    """Return the lower camel case of a snake case name."""
    head, *rest = name.split("_")
    return head + "".join(p[:1].upper() + p[1:] for p in rest)


def base_name(short: str) -> str:
    """Return the name of the plain function that a form belongs to."""
    return SUFFIX.sub("", short)


def php_type(a: Arg) -> str:
    """Return the PHP type of a scalar argument."""
    return "float" if a.ctype in REAL else "int"


class Emitter:
    """Build the PHP method of one function."""

    def __init__(self, func: Func, types: dict[str, list[Arg]]) -> None:
        """Keep the function and the struct types."""
        self.f = func
        self.types = types
        self.params: list[str] = []
        self.pre: list[str] = []
        self.call: list[str] = []
        self.arrays: list[str] = []
        self.returned: list[str] = []
        self.out = ""

    def ctype_of(self) -> str:
        """Return `double` or `float` for the function."""
        small = "_f32" in self.f.name
        return "float" if small else "double"

    def array_arg(self, a: Arg, *, const: bool) -> None:
        """Add an array argument that the caller gives."""
        var = camel(a.name)
        elem = a.ctype.replace("const ", "").replace("*", "").strip()
        self.params.append(f"array ${var}")
        self.pre.append(f"${var}C = Marshal::buffer('{elem}', count(${var}), ${var});")
        self.call.append(f"${var}C")
        self.arrays.append(var)
        if not const and a.name in RETURNED:
            self.returned.append(var)

    def length_arg(self, a: Arg) -> bool:
        """Add a length argument that follows an array; return False if it is none."""
        stem = a.name[:-4] if a.name.endswith("_len") else ""
        var = camel(stem)
        if a.name == "out_len":
            self.params.append("int $outLen")
            self.call.append("$outLen")
            return True
        if a.name == "len" and self.arrays:
            self.call.append(f"count(${self.arrays[0]})")
        elif var in self.arrays:
            div = LEN_DIV.get(stem, 1)
            self.call.append(f"intdiv(count(${var}), {div})" if div > 1 else f"count(${var})")
        else:
            return False
        return True

    def out_arg(self, a: Arg) -> None:
        """Add the output buffer of a plain function."""
        elem = a.ctype.replace("*", "").strip()
        size = OUT_SIZE.get(base_name(self.f.short))
        if size is None:
            found = re.search(r"(\d+) values?\b", self.f.comment)
            if found is None:
                message = f"no output size for {self.f.name}"
                raise ValueError(message)
            size = found.group(1)
        self.out = size
        self.pre.append(f"$out = Marshal::buffer('{elem}', {size});")
        self.call.append("$out")

    def struct_out(self, a: Arg) -> str:
        """Add the output struct of an uncertain function; return its type."""
        ctype = a.ctype.replace("*", "").strip()
        self.pre.append(f"$out = Library::ffi()->new('{ctype}');")
        self.call.append("FFI::addr($out)")
        return ctype

    def scalar_arg(self, a: Arg) -> None:
        """Add a plain scalar argument."""
        var = camel(a.name)
        if a.ctype.startswith("rm_measured"):
            self.params.append(f"Measured ${var}")
            self.pre.append(f"${var}C = Marshal::measured('{a.ctype}', ${var});")
            self.call.append(f"${var}C")
        else:
            self.params.append(f"{php_type(a)} ${var}")
            self.call.append(f"${var}")

    def add_arg(self, a: Arg) -> str:
        """Add one C argument; return the output struct type when it is one."""
        kind = ""
        if a.name == "detail":
            self.call.append("FFI::addr($d)")
        elif a.name == "out" and a.ctype.startswith(("rm_measured_out", "rm_aero_basic")):
            kind = self.struct_out(a)
        elif a.name == "out":
            self.out_arg(a)
        elif "(*)" in a.ctype:
            self.params.append("callable $" + camel(a.name))
            self.call.append(f"\\Closure::fromCallable(${camel(a.name)})")
        elif a.ctype == "void *":
            self.call.append("null")
        elif a.ctype.endswith("*"):
            self.array_arg(a, const=a.ctype.startswith("const"))
        elif not (a.ctype == "size_t" and self.length_arg(a)):
            self.scalar_arg(a)
        return kind

    def build(self) -> str:
        """Return the PHP method of the function."""
        func = self.f
        if "_propagate" in func.name:
            return self.propagate()
        kinds = [self.add_arg(a) for a in func.args]
        kind = next((k for k in kinds if k), "")
        if func.ret != "int32_t" or not any(a.name == "detail" for a in func.args):
            return self.simple()
        if kind:
            ret = "MeasuredOut" if kind.startswith("rm_measured_out") else "MeasuredResult"
            names = php_list([m.name for m in self.types[kind]])
            tail = (
                "Marshal::measuredOut($out)"
                if ret == "MeasuredOut"
                else f"Marshal::fields($out, {names})"
            )
        else:
            ret = "Values"
            extra = ", ".join(f"'{v}' => Marshal::read(${v}C, count(${v}))" for v in self.returned)
            more = f", [{extra}]" if extra else ""
            tail = f"new Values(Marshal::read($out, {self.out}){more})"
        body = (
            "$code = " + self.invoke() + "\n        Marshal::check($code, $d);\n"
            f"        return {tail};"
        )
        return self.render(ret, body, detail=True)

    def invoke(self) -> str:
        """Return the call of the C function."""
        return f"$f->{self.f.name}({', '.join(self.call)});"

    def simple(self) -> str:
        """Return a method of a C function with no detail struct."""
        ret = "string" if self.f.ret.startswith("const") else "int"
        body = f"return $f->{self.f.name}({', '.join(self.call)});"
        return self.render(ret, body, detail=False)

    def propagate(self) -> str:
        """Return the method of a propagate function."""
        found = re.search(r"\((\d+) outputs?\)", self.f.comment)
        count = found.group(1) if found else "1"
        elem = self.ctype_of()
        names = [a.name for a in self.f.args]
        first, mid = names.index("values"), names.index("out")
        before = [camel(n) for n in names[:first]]
        after = [camel(n) for n in names[names.index("corr") + 1 : mid]]
        params = [f"int ${n}" for n in before]
        params += ["array $values", "array $stdDevs"]
        params += [f"int ${n}" for n in after]
        params += ["?array $corr = null", "bool $gradient = false"]
        self.params = params
        pre = "[" + ", ".join(f"${n}" for n in before) + "]"
        post = "[" + ", ".join(f"${n}" for n in after) + "]"
        body = (
            f"return Marshal::propagate('{self.f.name}', '{elem}', {count},\n"
            f"            $values, $stdDevs, $corr, $gradient, {pre}, {post});"
        )
        return self.render("Propagated", body, detail=False, plain=True)

    def render(self, ret: str, body: str, *, detail: bool, plain: bool = False) -> str:
        """Return the PHP text of the method."""
        name = camel(self.f.short)
        head = f"    /** Calls {self.f.name}. */\n"
        sig = f"    public static function {name}({', '.join(self.params)}): {ret}\n    {{\n"
        lines = []
        if not plain:
            lines.append("$f = Library::ffi();")
        if detail:
            lines.append("$d = Library::ffi()->new('RmAerobasicErrorDetail');")
        lines += self.pre
        lines.append(body)
        text = "\n".join(("        " + ln if not ln.startswith("        ") else ln) for ln in lines)
        return head + sig + text + "\n    }\n"


def php_list(items: list[str]) -> str:
    """Return a PHP array literal of strings."""
    return "[" + ", ".join(f"'{i}'" for i in items) + "]"


def wrapper(funcs: list[Func], types: dict[str, list[Arg]]) -> str:
    """Return the text of AeroBasic.php."""
    head = (
        "<?php\n"
        f"// {NOTICE}\n"
        "declare(strict_types=1);\n\n"
        "namespace RiceMath\\AeroBasic;\n\n"
        "use FFI;\n\n"
        "/** The functions of the C library, one static method for each C function. */\n"
        "final class AeroBasic\n{\n"
    )
    # The forms of this language come with its own task.
    body = "\n".join(
        Emitter(f, types).build()
        for f in funcs
        if not (
            f.name.endswith(("_ratio", "_i64"))
            and any(p.name == f.name.rsplit("_", 1)[0] for p in funcs)
        )
    )
    return head + body + "}\n"


def plain_words(lines: list[str]) -> str | None:
    """Return the paragraph that follows the plain-words label, or None."""
    label = "**In plain words:**"
    for i, line in enumerate(lines):
        if line.startswith(label):
            block = [line[len(label) :].strip()]
            for more in lines[i + 1 :]:
                if not more.strip():
                    break
                block.append(more.strip())
            return " ".join(b for b in block if b)
    return None


def norm(name: str) -> str:
    """Compare names without case and without underscores."""
    return re.sub(r"[^a-z0-9]", "", name.lower())


def reference() -> dict[str, dict[str, str]]:
    """Return the first level-3 section of each function of functions.md."""
    text = FUNCTIONS.read_text(encoding="utf-8")
    found: dict[str, dict[str, str]] = {}
    for part in re.split(r"^(?=#{1,6} )", text, flags=re.MULTILINE):
        head = re.match(r"(#{1,6}) +`?([A-Za-z_]\w*)", part)
        if not head or norm(head.group(2)) in found:
            continue
        words = plain_words(part.splitlines())
        level = len(head.group(1))
        info = {"name": head.group(2), "level": str(level), "words": words or ""}
        info["inputs"] = field_text(part, "Inputs")
        info["result"] = field_text(part, "Result")
        found[norm(head.group(2))] = info
    return found


def field_text(part: str, label: str) -> str:
    """Return the text of a bold field of a section on one line."""
    match = re.search(rf"^\*\*{label}:\*\*(.*?)(?=^\*\*|\Z)", part, re.MULTILINE | re.DOTALL)
    if not match:
        return ""
    return " ".join(match.group(1).split())


def short_inputs(text: str) -> str:
    """Return the inputs as short text for a table cell."""
    items = [i.strip() for i in re.split(r"\s-\s(?=`)", " " + text) if i.strip()]
    cells = [re.split(r"(?<=[.])\s", i)[0].rstrip(".") for i in items]
    return "; ".join(cells).replace("|", "/")


def groups(funcs: list[Func]) -> dict[str, list[Func]]:
    """Group the functions by the plain function they belong to."""
    found: dict[str, list[Func]] = {}
    for f in funcs:
        found.setdefault(base_name(f.short), []).append(f)
    return found


def page_region(funcs: list[Func], ref: dict[str, dict[str, str]]) -> str:
    """Return the generated part of the page."""
    # The forms of this language come with its own task.
    grouped = groups(
        [
            f
            for f in funcs
            if not (
                f.name.endswith(("_ratio", "_i64"))
                and any(p.name == f.name.rsplit("_", 1)[0] for p in funcs)
            )
        ]
    )
    rows = ["| PHP calls | Inputs, with unit | Result, with unit |", "|---|---|---|"]
    sections = []
    for base, forms in grouped.items():
        info = ref.get(norm(base), {})
        names = ", ".join(f"`{camel(f.short)}`" for f in forms)
        inputs = short_inputs(info.get("inputs", "")) or "see the section"
        result = info.get("result", "").replace("|", "/") or "see the section"
        rows.append(f"| {names} | {inputs} | {result} |")
        plain = next((f for f in forms if f.short == base), None)
        words = info.get("words")
        if plain and words and info.get("level") == "3" and not base.endswith("_u"):
            sections.append(section(plain, words))
    missing = sorted(
        v["name"]
        for k, v in ref.items()
        if v["level"] == "3"
        and v["words"]
        and not v["name"].endswith("_u")
        and k not in {norm(b) for b in grouped}
    )
    tail = ["Not in this language: " + ", ".join(missing) + "."] if missing else []
    return "\n".join([*rows, "", *tail, "", "## Each function", "", *sections])


def section(func: Func, words: str) -> str:
    """Return the page section of one function."""
    sig = ", ".join(php_sig(a) for a in func.args if is_input(a))
    name = camel(func.short)
    return f"### {name}\n\n**In plain words:** {words}\n\n**Call:** `AeroBasic::{name}({sig})`\n"


def is_input(a: Arg) -> bool:
    """Return True when the caller gives the argument."""
    return a.name not in {"out", "detail", "context", "out_len"} and not (
        a.name.endswith("_len") or a.name == "len"
    )


def php_sig(a: Arg) -> str:
    """Return the PHP text of one input argument."""
    if a.ctype.endswith("*"):
        return f"array ${camel(a.name)}"
    if "(*)" in a.ctype:
        return f"callable ${camel(a.name)}"
    return f"{php_type(a)} ${camel(a.name)}"


def splice(page: str, region: str) -> str:
    """Return the page with the region between the marker lines."""
    start, stop = page.index(BEGIN), page.index(END)
    return page[: start + len(BEGIN)] + "\n\n" + region + "\n" + page[stop:]


def main() -> int:
    """Write the generated files, or compare them with --check."""
    text = read_headers()
    funcs, types = parse_functions(text), parse_types(text)
    page = PAGE.read_text(encoding="utf-8")
    want = {
        DECL: declarations(funcs, types),
        WRAP: wrapper(funcs, types),
    }
    if BEGIN in page:
        want[PAGE] = splice(page, page_region(funcs, reference()))
    stale = [p for p, t in want.items() if not p.is_file() or p.read_text(encoding="utf-8") != t]
    if "--check" in sys.argv[1:]:
        for p in stale:
            print(f"gen_php: {p.relative_to(ROOT)} is not up to date")
        return 1 if stale else 0
    for p in stale:
        p.write_text(want[p], encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
