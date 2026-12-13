"""Build python/README.md from readme.template.md: copy text, run the examples, fill the outputs."""

import os
import re
import subprocess
import sys
import textwrap
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import check_pages  # noqa: E402

template = (ROOT / "docs/worker-notes/readme.template.md").read_text(encoding="utf-8")
functions = (ROOT / "docs/pages/functions.md").read_text(encoding="utf-8")

library = functions.split("\n## In plain words\n", 1)[1].split("\n## ", 1)[0].strip()
sections = check_pages.sections(functions)
template = template.replace("@@LANGUAGES@@", check_pages.LANGUAGES)
template = template.replace("@@LIBRARY@@", library)
template = template.replace("@@FOOTER@@", check_pages.FOOTER)
template = re.sub(
    r"@@PLAIN:(\w+)@@", lambda m: sections[check_pages.norm(m.group(1))][1], template
)

env = dict(os.environ, PYTHONPATH=str(ROOT / "python"))
out = []
pos = 0
pattern = re.compile(r"^( *)```python\n((?:(?!```).)*?)^\1```\n((?:(?!```).)*?)^\1```text\n\1@@OUT@@\n", re.M | re.S)
while True:
    match = pattern.search(template, pos)
    if not match:
        break
    indent, code, between = match.group(1), match.group(2), match.group(3)
    code = textwrap.dedent(code)
    run = subprocess.run(
        [sys.executable, "-"], input=code, capture_output=True, text=True, env=env, check=True
    )
    assert run.stderr == "", run.stderr
    printed = textwrap.indent(run.stdout, indent)
    head = template[match.start() : match.start(3)] + between
    replacement = head + f"{indent}```text\n{printed}"
    template = template[: match.start()] + replacement + template[match.end() :]
    pos = match.start() + len(replacement)
(ROOT / "python/README.md").write_text(template, encoding="utf-8")
print("blocks run; leftover placeholders:", template.count("@@"))
