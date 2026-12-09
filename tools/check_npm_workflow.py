"""Check that .github/workflows/npm.yml publishes only on purpose.

Rules (each failure names the file and the line):
  1. A step that runs `npm publish` without `--dry-run` sits in a job that
     runs only for a tag npm-v*, and that job has `environment: npm`.
  2. The publish job has `environment: npm`.
  3. The tag pattern is `npm-v*`.
  4. A tag/version check (npm-v + package.json version) is present.
  5. Every `uses:` names an action pinned by a 40-character commit sha.

Standard library only. Usage:
  python3 tools/check_npm_workflow.py FILE
  python3 tools/check_npm_workflow.py --self-test
"""

import re
import sys
from pathlib import Path

SHA_USES = re.compile(r"^\s*(?:-\s*)?uses:\s*\S+@[0-9a-fA-F]{40}(\s+#\s*\S.*)?\s*$")
ANY_USES = re.compile(r"^\s*(?:-\s*)?uses:\s")
JOB_START = re.compile(r"^  ([A-Za-z0-9_-]+):\s*$")
TAG_PATTERN = re.compile(r"^\s*tags:\s*\[\s*['\"]?npm-v\*['\"]?\s*\]\s*$")
PUBLISH = re.compile(r"\bnpm publish\b")
TAG_CONDITION = "github.ref_type == 'tag'"
TAG_NAME_CONDITION = "startsWith(github.ref_name, 'npm-v')"


def split_jobs(lines: list[str]) -> dict[str, list[tuple[int, str]]]:
    """Map each job name to the (line number, text) pairs of its block."""
    jobs: dict[str, list[tuple[int, str]]] = {}
    current: str | None = None
    in_jobs = False
    for number, line in enumerate(lines, start=1):
        if line.rstrip() == "jobs:":
            in_jobs = True
            continue
        if not in_jobs:
            continue
        match = JOB_START.match(line)
        if match:
            current = match.group(1)
            jobs[current] = []
            continue
        if current is not None:
            jobs[current].append((number, line))
    return jobs


def job_value(block: list[tuple[int, str]], key: str) -> str | None:
    """Return the text after a job-level `key:`, or None when absent."""
    pattern = re.compile(r"^    " + re.escape(key) + r":\s*(.*?)\s*$")
    for _, line in block:
        match = pattern.match(line)
        if match:
            return match.group(1)
    return None


def publish_is_tag_only(block: list[tuple[int, str]]) -> bool:
    """Return True when the job runs only for a tag npm-v* and uses environment npm."""
    condition = job_value(block, "if") or ""
    return (
        job_value(block, "environment") == "npm"
        and TAG_CONDITION in condition
        and TAG_NAME_CONDITION in condition
    )


def pin_errors(lines: list[str], name: str) -> list[str]:
    """Rule 5: every uses: line names a 40-character commit sha."""
    return [
        f"{name}:{number}: action is not pinned by a 40-character sha (rule 5)"
        for number, line in enumerate(lines, start=1)
        if ANY_USES.match(line) and not SHA_USES.match(line)
    ]


def publish_errors(lines: list[str], name: str) -> list[str]:
    """Rules 1 and 2: a real npm publish needs environment npm and a tag-only job."""
    errors: list[str] = []
    for block in split_jobs(lines).values():
        tag_only = publish_is_tag_only(block)
        environment = job_value(block, "environment")
        for number, line in block:
            if line.lstrip().startswith("#") or not PUBLISH.search(line):
                continue
            if "--dry-run" in line:
                continue
            if environment != "npm":
                errors.append(f"{name}:{number}: real npm publish has no environment npm (rule 2)")
            if not tag_only:
                errors.append(
                    f"{name}:{number}: real npm publish can run on workflow_dispatch (rule 1)"
                )
    return errors


def check_text(text: str, name: str = "npm.yml") -> list[str]:
    """Return 'name:line: rule' messages; an empty list means the file is good."""
    lines = text.splitlines()
    errors: list[str] = []
    if not any(TAG_PATTERN.match(line) for line in lines):
        errors.append(f"{name}: tag pattern must be tags: ['npm-v*'] (rule 3)")
    if not any("npm-v" in line and "package.json" in line for line in lines):
        errors.append(f"{name}: tag/version check is missing (rule 4)")
    errors += pin_errors(lines, name)
    errors += publish_errors(lines, name)
    return errors


GOOD = """name: npm
on:
  push:
    tags: ['npm-v*']
  workflow_dispatch:
permissions:
  contents: read
jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
      - name: tag must be npm-v plus the package.json version
        if: github.ref_type == 'tag'
        run: |
          version=$(node -p "require('./wasm/js/package.json').version")
          test "$GITHUB_REF_NAME" = "npm-v$version"
      - name: manual run is a dry run
        if: github.event_name == 'workflow_dispatch'
        run: npm publish --dry-run --access public
        working-directory: wasm/js
  publish:
    needs: build
    if: github.ref_type == 'tag' && startsWith(github.ref_name, 'npm-v')
    runs-on: ubuntu-24.04
    environment: npm
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
      - run: npm publish --provenance --access public
        working-directory: wasm/js
"""

DISPATCH_PUBLISH = GOOD.replace(
    "run: npm publish --dry-run --access public", "run: npm publish --access public"
)
NO_ENVIRONMENT = GOOD.replace("    environment: npm\n", "")
BAD_TAG = GOOD.replace("tags: ['npm-v*']", "tags: ['v*']")
NO_VERSION_CHECK = GOOD.replace("npm-v$version", "x$version").replace("package.json", "pkg.json")
UNPINNED = GOOD.replace(
    "actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683", "actions/checkout@v4"
)

SELF_TEST_CASES = [
    ("good file passes", GOOD, []),
    ("dispatch can publish for real", DISPATCH_PUBLISH, ["can run on workflow_dispatch (rule 1)"]),
    ("publish job has no environment", NO_ENVIRONMENT, ["no environment npm (rule 2)"]),
    ("tag pattern is not npm-v*", BAD_TAG, ["tag pattern must be tags: ['npm-v*'] (rule 3)"]),
    ("tag/version check missing", NO_VERSION_CHECK, ["tag/version check is missing (rule 4)"]),
    ("action not pinned by sha", UNPINNED, ["not pinned by a 40-character sha (rule 5)"]),
]


def self_test() -> int:
    """Run every case; a bad case must name each expected rule, a good case none."""
    failed = 0
    for label, text, expected in SELF_TEST_CASES:
        errors = check_text(text, "self-test")
        if expected:
            matches = all(any(fragment in error for error in errors) for fragment in expected)
        else:
            matches = not errors
        if not matches:
            failed += 1
            print(f"self-test FAILED: {label}: {errors}", file=sys.stderr)
    if failed:
        return 1
    print(f"self-test: {len(SELF_TEST_CASES)} cases ok")
    return 0


def main(argv: list[str]) -> int:
    """Check the workflow file named on the command line, or run the self-test."""
    if argv == ["--self-test"]:
        return self_test()
    if len(argv) != 1:
        print("usage: check_npm_workflow.py FILE | --self-test", file=sys.stderr)
        return 2
    text = Path(argv[0]).read_text(encoding="utf-8")
    errors = check_text(text, argv[0])
    for error in errors:
        print(f"check_npm_workflow: {error}", file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
