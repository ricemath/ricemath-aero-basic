"""Check that each language folder has each function of the C header.

Usage: check_language_functions.py [--write | --self-test | --exports LIBRARY.so]
docs/language-coverage.md has the exceptions: a table with rows `| language | function | reason |`.
The function may be a pattern (`*_u`). A reason such as "later" is refused.
tools/language_gaps/LANGUAGE.txt lists one unfinished function per line for each language.
Lists only become shorter: --write changes only affected files and removes empty ones.
When the folder does not exist, --write creates it from the language sources.
--exports compares the header with the names in the compiled C library.
"""

import os
import re
import shlex
import shutil
import subprocess
import sys
from collections import Counter
from fnmatch import fnmatch
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent.parent
TABLE = "docs/language-coverage.md"
GAPS = "tools/language_gaps"
GAP_HEADER = (
    "# Functions of the C header that this language does not have yet. Write them; add no line.\n"
)
LANGUAGES = {  # folder: the endings of its source files
    "wasm": (".rs", ".js", ".ts", ".mjs"),
    "python": (".py", ".pyi", ".rs"),
    "go": (".go",),
    "ada": (".ads", ".adb"),
    "r": (".R", ".r", ".c"),
    "java": (".java",),
    "csharp": (".cs",),
    "fortran": (".f90", ".F90", ".inc"),
    "cobol": (".cpy", ".cob", ".cbl", ".md"),
    "perl": (".pm", ".pl"),
    "matlab": (".m", ".c"),
    "excel": (".ts", ".js", ".mjs", ".json"),
    "excel-xll": (".c", ".h", ".rs"),
}
SKIP = re.compile(r"(^|/)(tests?|t|examples?|package-tests|target|node_modules|build|obj|man)/")
TEST = re.compile(r"_test\.go$|Test\.java$|(^|/)test_|\.test\.")
NAME = re.compile(r"\b(rm_\w+)\s*\(")
WORD = re.compile(r"[A-Za-z0-9_]+")
HELPER = re.compile(
    r"((status|detail|note|error)_?(message|text|name|kind|kind_name)|status|abi_version"
    r"|settings_(align|size|apply_env\w*)|(scratch|work)_len\w*|last_error\w*)$"
)
ENDINGS = {
    "_u": ("u", "uncertain", "uncertainty", "withuncertainty", "measured"),
    "_propagate": ("propagate", "propagated", "p"),
    "_f32": ("f32", "float32", "single", "f"),
}
BAD_REASON = re.compile(
    r"not written|to ?do|tbd|later|missing|not done|under construction", re.IGNORECASE
)
Row = tuple[str, str, str]


def plain(name: str) -> str:
    """Return a name in lower case without underscores."""
    return name.lower().replace("_", "")


def c_names(root: Path) -> set[str]:
    """Return the names of the functions in the C headers."""
    found: set[str] = set()
    for path in root.glob("capi/include/*.h"):
        text = path.read_text(encoding="utf-8")
        text = re.sub(r"/\*.*?\*/|//[^\n]*|^\s*#.*?$", " ", text, flags=re.DOTALL | re.MULTILINE)
        found |= set(NAME.findall(text))
    return found


def functions(root: Path) -> list[str]:
    """Return the functions without the common start of their C names and without helpers."""
    parts = [name.split("_")[1:] for name in c_names(root)]
    own = {plain(p.stem.removesuffix("_uncertain")) for p in root.glob("capi/include/*.h")}
    own |= {name.removeprefix("ricemath") for name in own}
    for pieces in parts:  # the start `rm_LIBRARY_`, where LIBRARY can have underscores
        size = next((i for i in (3, 2, 1) if "".join(pieces[:i]) in own and len(pieces) > i), 0)
        del pieces[:size]
    while parts:  # another start that nine of ten names have
        first, count = Counter(p[0] for p in parts).most_common(1)[0]
        if count < max(0.9 * len(parts), 3):
            break
        parts = [p[1:] if p[0] == first and len(p) > 1 else p for p in parts]
    return sorted({n for p in parts if not HELPER.fullmatch(n := "_".join(p))})


def spellings(name: str) -> set[str]:
    """Return the names that another language can have for a function."""
    out = {""}
    again = True
    while again:
        again = False
        for ending, words in ENDINGS.items():
            if name.endswith(ending):
                name, again = name.removesuffix(ending), True
                out = {word + rest for word in words for rest in out}
    return {plain(name) + rest for rest in out}


def names(root: Path, language: str) -> set[str]:
    """Return the names in the sources of a language, also without the start of the C name."""
    found: set[str] = set()
    folder = root / language
    for path in folder.rglob("*"):
        name = str(path.relative_to(folder))
        if path.suffix not in LANGUAGES[language] or SKIP.search(name) or TEST.search(name):
            continue
        words = {path.stem, *WORD.findall(path.read_text(encoding="utf-8", errors="replace"))}
        if language == "ada":  # the package is the part of the name: Joukowski.Point
            package = path.stem.rsplit("-", 1)[-1]
            words |= {f"{package}_{word}" for word in words}
        for word in words:
            pieces = word.split("_")
            found |= {plain("_".join(pieces[i:])) for i in range(min(len(pieces), 6))}
    return found


def exceptions(root: Path) -> list[Row]:
    """Return the rows of the table of exceptions."""
    path = root / TABLE
    text = path.read_text(encoding="utf-8") if path.is_file() else ""
    rows = [[c.strip(" `") for c in x.strip("| ").split("|", 2)] for x in text.splitlines()]
    return [(r[0], r[1], r[2]) for r in rows if len(r) == 3 and r[0] in LANGUAGES]


def absent(all_names: list[str], have: dict[str, set[str]]) -> set[tuple[str, str]]:
    """Return each language with each function that it does not have."""
    return {(x, n) for x, there in have.items() for n in all_names if not spellings(n) & there}


def check(lost: set[tuple[str, str]], rows: list[Row], gaps: set[tuple[str, str]]) -> list[str]:
    """Return the functions with no reason and no gap line, and the lines that are wrong."""
    out = [f"{x}: {f}: this is no reason: {why}" for x, f, why in rows if BAD_REASON.search(why)]
    excused = {(x, n) for x, n in lost if any(x == r[0] and fnmatch(n, r[1]) for r in rows)}
    out += [f"{x}: {n} is absent" for x, n in sorted(lost - excused - gaps)]
    out += [f"{x}: {n} is there: run --write" for x, n in sorted(gaps - (lost - excused))]
    unused = [r for r in rows if not any(x == r[0] and fnmatch(n, r[1]) for x, n in lost)]
    return out + [f"{r[0]}: {r[1]}: the exception is not necessary" for r in unused]


def read_gaps(path: Path) -> set[tuple[str, str]]:
    """Read the per-language lists, rejecting the old shared file and unknown languages."""
    if path.with_suffix(".txt").exists():
        msg = (
            "tools/language_gaps.txt is obsolete. After taking the version of the base, run "
            "`git rm tools/language_gaps.txt` and "
            "`python3 -I tools/check_language_functions.py --write`. Never join both sides."
        )
        raise ValueError(msg)
    out: set[tuple[str, str]] = set()
    if not path.exists():
        return out
    for file in sorted(path.iterdir()):
        if file.suffix != ".txt" or file.stem not in LANGUAGES or not file.is_file():
            msg = f"{file.name}: not a language gap file; expected LANGUAGE.txt from LANGUAGES"
            raise ValueError(msg)
        for line in file.read_text(encoding="utf-8").splitlines():
            name = line.strip()
            if not name or name.startswith("#"):
                continue
            if not WORD.fullmatch(name):
                msg = f"{file.name}: invalid function name: {name}"
                raise ValueError(msg)
            out.add((file.stem, name))
    return out


def write_gaps(path: Path, lost: set[tuple[str, str]], rows: list[Row]) -> None:
    """Shrink existing lists and write only changed languages; initialize a missing folder."""
    previous = read_gaps(path)
    now = {(x, n) for x, n in lost if not any(x == r[0] and fnmatch(n, r[1]) for r in rows)}
    if path.exists():
        now &= previous
    path.mkdir(parents=True, exist_ok=True)
    for language in LANGUAGES:
        file = path / f"{language}.txt"
        wanted = {name for lang, name in now if lang == language}
        before = {name for lang, name in previous if lang == language}
        if not wanted:
            file.unlink(missing_ok=True)
        elif wanted != before:
            text = GAP_HEADER + "".join(n + "\n" for n in sorted(wanted))
            file.write_text(text, encoding="utf-8")


def self_test(all_names: list[str], have: dict[str, set[str]]) -> list[str]:
    """Take one function away from each language; the check must name it."""
    gap_self_test()
    out = []
    for language, there in have.items():
        name = next((n for n in all_names if spellings(n) & there), None)
        if name is None:
            out.append(f"self-test: {language}: no function was found")
            continue
        lost = absent(all_names, {language: there - spellings(name)})
        if f"{language}: {name} is absent" not in check(lost, [], set()):
            out.append(f"self-test: {language}: the absent function {name} was not found")
    return out


def gap_file_self_test(root: Path) -> None:
    """Given shared gaps, when lists shrink, then only the changed language is written."""
    path = root / "tools/language_gaps"
    pairs = {("go", "first"), ("java", "first"), ("go", "second")}
    write_gaps(path, pairs, [])
    assert path.is_dir(), "gap lists must be a folder with one file per language"
    assert read_gaps(path) == pairs
    assert {p.name for p in path.iterdir()} == {"go.txt", "java.txt"}
    assert (path / "go.txt").read_text(encoding="utf-8") == GAP_HEADER + "first\nsecond\n"
    other = path / "java.txt"
    other.write_text(GAP_HEADER + "# Keep these bytes.\nfirst\n", encoding="utf-8")
    before, stamp = other.read_bytes(), other.stat().st_mtime_ns
    lost = pairs - {("go", "first")}
    assert "go: first is there: run --write" in check(lost, [], read_gaps(path))
    write_gaps(path, lost | {("go", "new"), ("ada", "new")}, [])
    assert read_gaps(path) == lost, "--write must not add a line or a language"
    assert "go: new is absent" in check(lost | {("go", "new")}, [], read_gaps(path))
    assert other.read_bytes() == before
    assert other.stat().st_mtime_ns == stamp, "unchanged files must not be written"
    write_gaps(path, {("java", "first")}, [])
    assert not (path / "go.txt").exists(), "a language with no gaps has no file"
    write_gaps(path, {("java", "first")}, [("java", "first", "technical limitation")])
    assert not list(path.iterdir()), "technical exceptions must remove their gap lines"
    write_gaps(path, pairs, [])
    assert not list(path.iterdir()), "an empty existing folder must stay empty"


def gap_error_self_test(root: Path) -> None:
    """Given invalid registry paths, when read or written, then the registry is rejected."""
    path = root / "tools/language_gaps"
    for name in ("unknown.txt", "go.md", "go"):
        bad = path / name
        bad.write_text("first\n", encoding="utf-8")
        for action in (lambda: read_gaps(path), lambda: write_gaps(path, set(), [])):
            try:
                action()
            except ValueError as error:
                message = str(error)
            else:
                message = ""
            assert name in message, "an invalid language file must be rejected"
        bad.unlink()
    old = path.with_suffix(".txt")
    old.write_text("first: go\n", encoding="utf-8")
    for action in (lambda: read_gaps(path), lambda: write_gaps(path, set(), [])):
        try:
            action()
        except ValueError as error:
            message = str(error)
        else:
            message = ""
        assert "git rm tools/language_gaps.txt" in message
        assert "python3 -I tools/check_language_functions.py --write" in message
    old.unlink()


def gap_merge_self_test(root: Path) -> None:
    """Given two language edits, when Git merges them, then both removals survive."""
    git = shutil.which("git")
    if git is None:
        print("language gaps: skip merge self-test (git is absent)")
        return
    env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
    env.update({"GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": os.devnull})

    def run(*args: str) -> str:
        """Run Git only in the temporary repository, independent of user configuration."""
        done = subprocess.run(
            ["/bin/sh"],
            input="exec " + shlex.join([git, *args]) + "\n",
            cwd=root,
            env=env,
            capture_output=True,
            text=True,
            check=True,
            timeout=10,
        )
        return done.stdout.strip()

    path = root / "tools/language_gaps"
    pairs = {(language, name) for language in ("go", "java") for name in ("first", "second")}
    path.rmdir()
    write_gaps(path, pairs, [])
    run("init", "--quiet")
    run("config", "user.name", "Registry test")
    run("config", "user.email", "registry@example.invalid")
    run("config", "commit.gpgsign", "false")
    run("config", "core.hooksPath", str(root / "no-hooks"))
    run("add", "tools/language_gaps")
    run("commit", "--quiet", "-m", "Initial registry")
    base = run("rev-parse", "HEAD")
    run("checkout", "--quiet", "--detach", base)
    write_gaps(path, pairs - {("go", "first")}, [])
    run("add", "tools/language_gaps")
    run("commit", "--quiet", "-m", "Complete Go function")
    left = run("rev-parse", "HEAD")
    run("checkout", "--quiet", "--detach", base)
    write_gaps(path, pairs - {("java", "first")}, [])
    run("add", "tools/language_gaps")
    run("commit", "--quiet", "-m", "Complete Java function")
    run("merge", "--quiet", "--no-edit", left)
    assert read_gaps(path) == pairs - {("go", "first"), ("java", "first")}


def gap_self_test() -> None:
    """Exercise per-language persistence and a real merge in an isolated temporary tree."""
    with TemporaryDirectory(prefix="language-gap-test-", dir=ROOT) as folder:
        root = Path(folder)
        (root / "tools").mkdir()
        gap_file_self_test(root)
        gap_error_self_test(root)
        gap_merge_self_test(root)


def exports(root: Path, library: str) -> list[str]:
    """Compare the names in the header with the names in the compiled library."""
    env = os.environ | {"LIBRARY": library}
    done = subprocess.run(
        ["/bin/sh", "-c", 'exec nm --dynamic --defined-only --format=posix "$LIBRARY"'],
        capture_output=True,
        text=True,
        check=True,
        env=env,
    )
    there = {x.split()[0] for x in done.stdout.splitlines() if x.startswith("rm_")}
    want = c_names(root)
    out = [f"{n} is in the header and not in the library" for n in sorted(want - there)]
    return out + [f"{n} is in the library and not in the header" for n in sorted(there - want)]


def main() -> None:
    """Run the check that the arguments name."""
    all_names, rows, gap_file = functions(ROOT), exceptions(ROOT), ROOT / GAPS
    if not all_names:
        sys.exit("no function in capi/include/")
    have = {x: names(ROOT, x) for x in LANGUAGES if (ROOT / x).is_dir()}
    mode = sys.argv[1] if sys.argv[1:] else ""
    if mode == "--exports":
        errors = exports(ROOT, sys.argv[2])
    elif mode == "--self-test":
        errors = self_test(all_names, have)
    else:
        lost = absent(all_names, have)
        try:
            if mode == "--write":
                write_gaps(gap_file, lost, rows)
            errors = check(lost, rows, read_gaps(gap_file))
        except ValueError as error:
            sys.exit(str(error))
    if errors:
        sys.exit("\n".join(errors))
    print(f"languages: good, {len(all_names)} functions, {len(have)} languages")


if __name__ == "__main__":
    main()
