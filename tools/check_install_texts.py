"""Reject stale registry-availability claims on current user pages."""

import re
import sys
from pathlib import Path

REGISTRY_CLAIM = re.compile(
    r"\bnot\s+(?:yet\s+)?(?:on|in)\s+"
    r"(?:NuGet|Maven\s+Central|npm|CPAN|PyPI|crates\.io)\b",
    re.IGNORECASE,
)
INSTALL_COMMAND = re.compile(
    r"(?:cargo\s+add|dotnet\s+add\s+package|Maven:\s+add|"
    r"Gradle:\s+`implementation|npm\s+install|cpanm\s+|"
    r"alr\s+with|go\s+get)"
)


def user_pages(root: Path) -> list[Path]:
    """List current user pages, excluding historical and planning material."""
    pages = [root / "README.md"]
    pages.extend(sorted((root / "docs").glob("*.md")))
    pages.extend(sorted((root / "docs/pages").glob("*.md")))
    pages.append(root / "docs/guide/numbers-with-an-uncertainty.md")
    pages.extend(sorted(root.glob("*/README.md")))
    pages.append(root / "wasm/js/README.md")
    return [path for path in pages if path.is_file()]


def faults(name: str, text: str) -> list[str]:
    """Return registry claims and malformed install fallbacks in one page."""
    errors = []
    for number, line in enumerate(text.splitlines(), 1):
        # Platform availability tables are intentionally allowed to list gaps.
        if line.lstrip().startswith("|"):
            continue
        if REGISTRY_CLAIM.search(line):
            errors.append(f"{name}:{number}: registry availability claim: {line.strip()}")
    fallback = "If the registry does not have this version, build it from the source:"
    position = text.find(fallback)
    if position >= 0 and not INSTALL_COMMAND.search(text[:position]):
        errors.append(f"{name}: install command must come before the source build steps")
    return errors


def self_test() -> int:
    """Check that registry claims and install ordering are detected."""
    found = faults("sample/README.md", "The package is not on NuGet yet.")
    if len(found) != 1 or "sample/README.md:1" not in found[0]:
        print("check_install_texts: self-test failed", file=sys.stderr)
        return 1
    if faults("sample/README.md", "If the registry does not have this version, build it."):
        print("check_install_texts: install fallback was rejected", file=sys.stderr)
        return 1
    if not faults(
        "sample/README.md",
        "If the registry does not have this version, build it from the source:",
    ):
        print("check_install_texts: missing install command was accepted", file=sys.stderr)
        return 1
    print("check_install_texts: self-test ok")
    return 0


def main(argv: list[str]) -> int:
    """Run the self-test or check all current user pages."""
    if argv == ["--self-test"]:
        return self_test()
    if argv:
        print("usage: check_install_texts.py [--self-test]", file=sys.stderr)
        return 2
    root = Path(__file__).resolve().parent.parent
    errors = [
        issue
        for path in user_pages(root)
        for issue in faults(
            path.relative_to(root).as_posix(), path.read_text(encoding="utf-8")
        )
    ]
    print("\n".join(["check_install_texts: " + ("ERROR" if errors else "ok"), *errors]))
    return 1 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
