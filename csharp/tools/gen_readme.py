"""Write the function reference of csharp/README.md into target/csharp/functions.md.

Standard library only. Run it from the repository root: python3 -I csharp/tools/gen_readme.py
It takes inputs from java/README.md, plain words from docs/pages/functions.md and C# calls from Aero.g.cs.
"""

import re
from pathlib import Path

java = Path("java/README.md").read_text(encoding="utf-8")
functions = Path("docs/pages/functions.md").read_text(encoding="utf-8")
gen = Path("csharp/src/Aero.g.cs").read_text(encoding="utf-8")
sigs = {}
for m in re.finditer(r"public static ([^\n(]+?) (\w+)\(([^)]*(?:\([^)]*\)[^)]*)*)\)\s*\n", gen):
    ret, name, args = m.groups()
    if "float" in args or "<float>" in ret or "(float" in args:
        continue
    sigs.setdefault(name.lower(), f"{ret} Aero.{name}({' '.join(args.split())})")

start = java.index("### naca4Thickness")
end = java.index("## C coverage and exceptions")
body = java[start:end]
parts = re.split(r"(?m)^(?=### )", body)
out = []
for part in parts:
    head = re.match(r"### (\w+)", part)
    if not head:
        continue
    name = head.group(1)
    if name in ("errorKind", "errorKindName", "version"):
        continue
    pascal = name[0].upper() + name[1:]
    sig = sigs.get(name.lower())
    section = re.sub(r"(?m)^### \w+", "### " + pascal, part, count=1)
    if sig:
        section = re.sub(r"\*\*Call:\*\* `[^\n]*`\.", f"**Call:** `{sig}`.", section)
    section = section.replace("AeroBasicException", "AeroBasicException").replace("Java", "C#")
    out.append(section.rstrip() + "\n")
Path("target/csharp").mkdir(parents=True, exist_ok=True)
Path("target/csharp/functions.md").write_text("\n".join(out), encoding="utf-8")
print(len(out), "sections")

head = Path("csharp/tools/readme_head.md").read_text(encoding="utf-8")
bar = re.search(r"(?m)^\*\*Languages:\*\*.*$", java).group(0)
bar = re.sub(
    r"\[C# and \.NET \(under construction\)\]\([^)]*\)",
    "[C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md)",
    bar,
)
footer = java[java.index("\n---\n**[justanyone.com]") + 1 :].strip()
example = Path("target/csharp/example.out")
output = (
    example.read_text(encoding="utf-8")
    if example.exists()
    else "half thickness: 0.06002\n"
    "camber: 0.01875, slope: 0.02500\n"
    "wing: 0.25133, 0.00251\n"
    "true airspeed: 219.79122 m/s\n"
    "error kind: InvalidInput, argument 1, field m\n"
)
page = head.replace("@LANGUAGES@", bar).replace("@OUTPUT@", output)
page = page.replace("@FUNCTIONS@", "\n".join(out)).replace("@FOOTER@", footer)

# The Java page groups some functions under nested headings. Normalize the
# canonical descriptions by name so every generated C# section stays aligned.
canonical = {}
for part in re.split(r"^(?=#{1,6} )", functions, flags=re.MULTILINE):
    heading = re.match(r"#{1,6} +`?([A-Za-z_][A-Za-z0-9_]*)", part)
    plain = re.search(
        r"(?m)^\*\*In plain words:\*\* .*?(?=\n\n|\Z)", part, re.DOTALL
    )
    if heading and plain:
        key = re.sub(r"[^a-z0-9]", "", heading.group(1).lower())
        canonical.setdefault(key, plain.group(0))

parts = re.split(r"(?m)^(?=#{1,6} )", page)
for index, part in enumerate(parts):
    heading = re.match(r"#{1,6} +`?([A-Za-z_][A-Za-z0-9_]*)", part)
    if not heading:
        continue
    key = re.sub(r"[^a-z0-9]", "", heading.group(1).lower())
    plain = canonical.get(key)
    if plain is None:
        continue
    if re.search(r"(?m)^\*\*In plain words:\*\*", part):
        parts[index] = re.sub(
            r"(?m)^\*\*In plain words:\*\* .*?(?=\n\n|\Z)",
            plain,
            part,
            count=1,
            flags=re.DOTALL,
        )
    else:
        parts[index] = re.sub(
            r"(?m)^(#{1,6} +[^\n]+\n)", r"\1\n" + plain + "\n", part, count=1
        )
page = "".join(parts)
Path("csharp/README.md").write_text(page, encoding="utf-8")
