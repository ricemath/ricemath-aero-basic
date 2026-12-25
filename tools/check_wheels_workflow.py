"""Check the publish rules of .github/workflows/wheels.yml. Standard library only.

The wheels workflow runs on a `py-v*` tag or by hand. Only the job `publish` uploads to PyPI, only
for a `py-v*` tag, by trusted publishing. No other workflow publishes to PyPI.
Run with --self-test to check that each broken form is found.
"""

import pathlib
import re
import sys

PACKAGE = "pyrmathaerobasic"
WORKFLOWS = pathlib.Path(".github/workflows")
ACTION = "pypa/gh-action-pypi-publish@"
# Texts of the publish job, in the order in which they must occur.
PUBLISH = (
    "\n    needs: wheels\n",
    "\n    if: startsWith(github.ref, 'refs/tags/py-v')\n",
    f"\n    environment:\n      name: pypi\n      url: https://pypi.org/p/{PACKAGE}\n",
    "\n    permissions:\n      id-token: write\n      contents: read\n",
    "uses: actions/checkout@",
    "uses: actions/download-artifact@",
    "pattern: wheels-*",
    "merge-multiple: true",
    "path: dist",
    "${GITHUB_REF_NAME#py-v}",
    "python/pyproject.toml",
    f"{PACKAGE}-*.whl)",
    f"uses: {ACTION}",
    "packages-dir: dist",
)
EXTRA_JOBS = ["wheels", "sdist", "freethreaded", "publish"]
PLATFORMS = {
    "ubuntu-24.04",
    "ubuntu-24.04-arm",
    "macos-15-intel",
    "macos-15",
    "windows-2025",
    "windows-11-arm",
}


def extra_faults(jobs: str) -> list[str]:
    """Return the faults of the jobs sdist and freethreaded: their artifacts are named extra-*."""
    faults = []
    for job in ("sdist", "freethreaded"):
        body = jobs.partition(f"\n  {job}:\n")[2]
        body = re.split(r"\n  [\w-]+:\n", body)[0]
        names = re.findall(r"^\s+name: (extra-.+|wheels-.+)$", body, re.MULTILINE)
        if not names or any(not name.startswith("extra-") for name in names):
            faults.append(f"{job}: every artifact name must start with extra-")
        if "needs:" in body or "id-token" in body:
            faults.append(f"{job}: must not need another job or ask for id-token")
    if "name: extra-sdist" not in jobs or '"3.14t"' not in jobs:
        faults.append("the jobs must upload extra-sdist and build for Python 3.14t")
    return faults


def check(text: str) -> list[str]:
    """Return the faults of a wheels workflow."""
    faults = []
    triggers = text.partition("\non:\n")[2].partition("\n\n")[0]
    if triggers != '  push:\n    tags: ["py-v*"]\n  workflow_dispatch:':
        faults.append("the triggers must be the tag py-v* and workflow_dispatch")
    if "\npermissions:\n  contents: read\n" not in text:
        faults.append("the workflow permission must be contents: read")
    jobs = text.partition("\njobs:\n")[2]
    if re.findall(r"^  ([\w-]+):$", jobs, re.MULTILINE) != EXTRA_JOBS:
        faults.append("the jobs must be wheels, sdist, freethreaded and publish")
    faults += extra_faults(jobs)
    publish = jobs.partition("\n  publish:\n")[2]
    start = 0
    for part in PUBLISH:
        found = f"\n{publish}".find(part, start)
        if found < 0:
            faults.append(f"publish: missing or at a wrong place: {part.strip()!r}")
        else:
            start = found
    if text.count("id-token") != 1 or text.count(ACTION) != 1:
        faults.append("id-token and the publish action must occur once, in publish")
    if re.search(r"secrets\.|password:|twine|maturin upload|command: upload", text):
        faults.append("trusted publishing needs no secret and no other upload")
    if set(re.findall(r"\{ name: [\w-]+, os: ([\w.-]+),", text)) != PLATFORMS:
        faults.append("the platforms differ from the list of docs/python-wheels.md")
    return faults


def self_test(text: str) -> list[str]:
    """Return the broken forms of the workflow that pass the check."""
    step = r"      - uses: actions/checkout@.*\n        with:\n.*\n"
    checkout = re.search(step + "(?=      - uses: actions/download)", text)
    permission = "    permissions:\n      id-token: write\n"
    changes = {
        "other tag": ('["py-v*"]', '["v*"]'),
        "publish without a tag": ("    if: startsWith(github.ref, 'refs/tags/py-v')\n", ""),
        "other environment": ("      name: pypi\n", "      name: release\n"),
        "no checkout in publish": (checkout.group(0) if checkout else "", ""),
        "token": ("packages-dir: dist", "packages-dir: dist\n          password: x"),
        "id-token in wheels": ("    strategy:\n", permission + "    strategy:\n"),
        "sdist artifact takes the wheels name": ("name: extra-sdist", "name: wheels-sdist"),
        "free-threaded artifact takes the wheels name": ("name: extra-freethreaded-", "name: wheels-ft-"),
        "retired runner": ("os: macos-15,", "os: macos-14,"),
        "no version check": ("${GITHUB_REF_NAME#py-v}", "0"),
    }
    passed = []
    for name, (old, new) in changes.items():
        broken = text.replace(old, new)
        if broken == text or not check(broken):
            passed.append(name)
    return passed


def main() -> int:
    """Check the repository, or run the self-test with --self-test."""
    text = (WORKFLOWS / "wheels.yml").read_text(encoding="utf-8")
    if "--self-test" in sys.argv[1:]:
        faults = [f"self-test: not found: {name}" for name in self_test(text)]
    else:
        faults = check(text)
        faults += [
            f"{path.name} must not publish to PyPI"
            for path in sorted(WORKFLOWS.glob("*.yml"))
            if path.name != "wheels.yml" and "pypi" in path.read_text(encoding="utf-8").lower()
        ]
    for fault in faults:
        print(f"check_wheels_workflow: {fault}", file=sys.stderr)
    if not faults:
        print("check_wheels_workflow: ok")
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
