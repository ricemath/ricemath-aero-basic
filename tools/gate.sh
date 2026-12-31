#!/usr/bin/env bash
# The gate: every check of the repository. Run from anywhere: nice -n 10 tools/gate.sh
# Offline on purpose: nothing here may reach the network. The last line of a green run is
# "GATE GREEN". A missing tool or Rust target is an error, never a skip.
set -euo pipefail

step() { printf '\n== %s\n' "$*"; }

fail() { printf 'gate: ERROR: %s\n' "$*" >&2; exit 1; }

require_tool() {
  command -v "$1" >/dev/null 2>&1 || fail "required tool $1 is not installed"
}

require_target() {
  local installed
  installed=$(rustup target list --installed) || fail "cannot list installed Rust targets"
  case $'\n'"$installed"$'\n' in
    *$'\n'"$1"$'\n'*) ;;
    *) fail "required Rust target $1 is not installed (rustup target add $1)" ;;
  esac
}

# uses: OWNER/REPO[/PATH]@<40 hex digits> # TAG
# A missing workflows folder, or a folder with no *.yml, passes.
check_workflow_pins() {
  local dir="${1:-.github/workflows}"
  local workflow line
  local uses_re pinned_re
  [[ -d "$dir" ]] || return 0
  uses_re='^[[:space:]]*(-[[:space:]]*)?uses:[[:space:]]*'
  pinned_re='^[[:space:]]*(-[[:space:]]*)?uses:[[:space:]]+[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)*@[0-9a-fA-F]{40} # [^[:space:]]+[[:space:]]*$'
  shopt -s nullglob
  for workflow in "$dir"/*.yml; do
    while IFS= read -r line || [[ -n "$line" ]]; do
      [[ "$line" =~ ^[[:space:]]*# ]] && continue
      if [[ "$line" =~ $uses_re && ! "$line" =~ $pinned_re ]]; then
        fail "workflow action is not pinned by full commit hash: ${workflow}: ${line}"
      fi
    done < "$workflow"
  done
  shopt -u nullglob
}

# The prerequisite test sources this file so it can call check_workflow_pins.
if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
  return 0
fi

# Tool folders this gate uses, once, before any build.
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH:$HOME/.local/rlang/bin"
if [[ -d "$HOME/.local/opt/gnatcheck/gate-bin" ]]; then
  export PATH="$PATH:$HOME/.local/opt/gnatcheck/gate-bin"
fi
script_dir="${BASH_SOURCE[0]}"
case "$script_dir" in
  */*) script_dir="${script_dir%/*}" ;;
  *) script_dir="." ;;
esac
cd "$script_dir/.."
# A review names the base commit of the change: the steps of the languages that the change does not
# touch are left out first. When a step of this shorter gate fails, the whole gate decides.
if [ "$#" -eq 0 ] && [ -n "${SKYBUILD_REVIEW_BASE:-}" ]; then
  mkdir -p target
  if python3 -I tools/gate_scope.py target/gate-scoped.sh; then
    SCOPED=$(cat target/gate-scoped.sh)
    if env -u SKYBUILD_REVIEW_BASE bash -c "$SCOPED" "$PWD/tools/gate.sh"; then exit 0; fi
    printf '\n== A step of the shorter gate failed: the whole gate runs now\n'
  fi
  unset SKYBUILD_REVIEW_BASE
fi
export CARGO_NET_OFFLINE=true
export RICEMATH_REPO_TESTS=1
J="-j 2"

for tool in c++ cargo clang-tidy cppcheck dotnet g++ gcc gnat gnatcheck gnatformat gnatprove gprbuild javac java javadoc jar node ruff rustup tsc; do
  require_tool "$tool"
done
require_target thumbv7em-none-eabihf
cargo fmt --version >/dev/null || fail "required Rust component rustfmt is not installed"
cargo clippy --version >/dev/null || fail "required Rust component clippy is not installed"
python3 -c 'import pytest' 2>/dev/null || fail "required Python module pytest is not installed"

python3 -I tools/parts.py --write
python3 -I tools/parts.py --check
python3 -I tools/bibliography.py --write
step "gate prerequisite regression tests"
node --test .github/workflows/gate-prerequisites.mjs

step "workflow actions are pinned by full commit hash"
check_workflow_pins .github/workflows

step "vendored shared number crate matches its SNAPSHOT (standard-library check)"
python3 -I tools/check_core_snapshot.py --self-test
python3 -I tools/check_core_snapshot.py

step "tracked files: no scratch, build or compiled leftovers (standard-library check)"
python3 -I tools/check_tracked_scratch.py --self-test
if git rev-parse --git-dir >/dev/null 2>&1; then
  git ls-files -z | tr '\0' '\n' | python3 -I tools/check_tracked_scratch.py --stdin
else
  python3 -I tools/check_tracked_scratch.py
fi

step "npm workflow: publish only from tag npm-v*, dry run by hand (standard-library check)"
python3 -I tools/check_npm_workflow.py --self-test
python3 -I tools/check_npm_workflow.py .github/workflows/npm.yml

step "wheels workflow: publish only from tag py-v*, trusted publishing (standard-library check)"
python3 -I tools/check_wheels_workflow.py --self-test
python3 -I tools/check_wheels_workflow.py

step "version: python/pyproject.toml equals the root Cargo.toml"
python3 -I tools/check_versions.py --self-test
python3 -I tools/check_versions.py

step "user pages: plain words of every function, Languages line, footer (standard-library check)"
python3 -I tools/check_pages.py --self-test
python3 -I tools/check_pages.py

step "user pages: install text remains true after publication"
python3 -I tools/check_install_texts.py --self-test
python3 -I tools/check_install_texts.py

step "user text: no task name or plan row on a page a user reads"
python3 -I tools/check_user_text.py --self-test
python3 -I tools/check_user_text.py

step "third-party notices: NOTICE has the licence texts of the compiled crates (standard-library check)"
python3 -I tools/third_party_notices.py --check

step "release files: CITATION.cff and .zenodo.json"
python3 -I - <<'PY'
import json
import re
from pathlib import Path


def require(condition, message):
    if not condition:
        raise SystemExit(f"gate: ERROR: release files: {message}")


citation = Path("CITATION.cff").read_text(encoding="utf-8")
fields = dict(re.findall(r"^([a-z-]+):[ \t]*(.*)$", citation, re.MULTILINE))
require(fields.get("cff-version") == "1.2.0", "CFF version must be 1.2.0")
require(fields.get("license") == '"MIT OR Apache-2.0"', "CFF license differs")
title = fields.get("title", "").strip()
if title.startswith('"'):
    title = json.loads(title)
elif title.startswith("'") and title.endswith("'"):
    title = title[1:-1].replace("''", "'")
require(isinstance(title, str) and bool(title.strip()), "CFF title is required")
for field, value in re.findall(
    r"^[ \t]*(?:-[ \t]*)?(orcid|doi|date-released):[ \t]*(.*)$",
    citation,
    re.MULTILINE,
):
    require(value.strip() == '""', f"CFF {field} must be absent or an empty string")
zenodo = json.loads(Path(".zenodo.json").read_text(encoding="utf-8"))
require(zenodo.get("title") == title, "titles differ")
require(zenodo.get("license") == "MIT OR Apache-2.0", "Zenodo license differs")
for field in ("doi", "publication_date"):
    require(zenodo.get(field) == "", f"Zenodo {field} must be an empty string")
creators = zenodo.get("creators")
require(isinstance(creators, list) and bool(creators), "Zenodo creators are required")
for creator in creators:
    require(isinstance(creator, dict) and creator.get("orcid") == "",
            "each creator ORCID must be an empty string")
PY

step "crates.io package: file list and size"
python3 -I - <<'PY'
import os
import subprocess
import tarfile
import tempfile
from pathlib import Path

ALLOWED = (
    "Cargo.toml", "Cargo.toml.orig", "Cargo.lock", ".cargo_vcs_info.json", "README.md",
    "LICENSE-MIT", "LICENSE-APACHE", "NOTICE", "PROVENANCE.md", "CHANGELOG.md", "CITATION.cff",
)
FOLDERS = ("src/", "tests/", "examples/", "benches/")
# Files outside FOLDERS that a test reads (Cargo.toml `include`, docs/release-checklist-0.1.md).
EXTRA = (
    "PLAN.md", "docs/guide/", "docs/validation-report.json", "docs/c-api.md", "docs/wasm.md",
    "docs/benchmarks.md", "docs/uncertainty-scope.md", "capi/include/",
    "spec/",
)
REQUIRED = ("Cargo.toml", "README.md", "LICENSE-MIT", "LICENSE-APACHE", "src/lib.rs")
LIMIT = 5_000_000


def fail(message):
    raise SystemExit(f"gate: ERROR: crates.io package: {message}")


def allowed(path):
    if path in ALLOWED or path.startswith(FOLDERS):
        return True
    return any(path == extra or (extra.endswith("/") and path.startswith(extra)) for extra in EXTRA)


try:
    listing = subprocess.run(
        ["cargo", "package", "--list", "--allow-dirty", "--offline"],
        capture_output=True, text=True, check=False,
    )
except OSError as error:
    fail(f"cargo package --list cannot run: {error}")
if listing.returncode != 0:
    fail(f"cargo package --list failed (exit {listing.returncode}): {listing.stderr.strip()}")
paths = [line.strip() for line in listing.stdout.splitlines() if line.strip()]
for path in paths:
    if not allowed(path):
        fail(f"path not allowed in the package: {path}")
for path in REQUIRED:
    if path not in paths:
        fail(f"required file not in the package: {path}")
handle, archive = tempfile.mkstemp(suffix=".tar.gz")
os.close(handle)
try:
    with tarfile.open(archive, "w:gz") as tar:
        for path in paths:
            if Path(path).is_file():
                tar.add(path)
    size = Path(archive).stat().st_size
finally:
    os.remove(archive)
if size > LIMIT:
    fail(f"archive is {size} bytes, more than {LIMIT}")
print(f"crates.io package: {len(paths)} files, archive {size} bytes")
PY

step "crates.io package: unpack and run its tests as a user gets it (no python3, node or git)"
python3 -I - "$PWD" <<'PY'
import os
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path

repo = Path(sys.argv[1])
CRATE = "ricemath-aero-basic"


def fail(message):
    raise SystemExit(f"gate: ERROR: package test: {message}")


def run(command, **kwargs):
    return subprocess.run(command, capture_output=True, text=True, check=False, **kwargs)


# Until ricemath-core 0.1.3 is published the checked copy is patched in; cargo package ignores the [patch] table.
patch = []
core_copy = repo / "vendor" / "generated" / "num-core"
if "ricemath-core = { path" in (repo / "Cargo.toml").read_text():
    patch = ["--config", f'patch.crates-io.ricemath-core.path="{core_copy}"']
made = run(["cargo", "package", "--no-verify", "--allow-dirty", "--offline", *patch], cwd=repo)
if made.returncode != 0:
    fail(f"cargo package failed (exit {made.returncode}): {made.stderr.strip()}")
crates = sorted((repo / "target" / "package").glob(f"{CRATE}-*.crate"))
if len(crates) != 1:
    fail(f"expected exactly one .crate file of {CRATE}, found {len(crates)}")
work = Path(tempfile.mkdtemp(prefix="aero-package-test-"))
try:
    unpacked = work / "unpacked"
    unpacked.mkdir()
    with tarfile.open(crates[0], "r:gz") as tar:
        tar.extractall(unpacked)
    roots = [p for p in unpacked.iterdir() if p.is_dir()]
    if len(roots) != 1:
        fail("the package has not exactly one top folder")
    bindir = work / "bin"
    bindir.mkdir()
    for name in ("cargo", "rustc", "cc", "gcc", "ld", "as", "ar"):
        found = shutil.which(name)
        if found is None:
            fail(f"required tool {name} is not installed")
        os.symlink(found, bindir / name)
    for name in ("python3", "node", "git"):
        stub = bindir / name
        stub.write_text(f"#!/bin/sh\necho 'gate: {name} is not available in the package test' >&2\nexit 127\n")
        stub.chmod(0o755)
    env = {key: value for key, value in os.environ.items() if key not in ("CARGO_TARGET_DIR",)}
    env["PATH"] = str(bindir)
    env["CARGO_TARGET_DIR"] = str(repo / "target" / "package-test")
    # A kept build would hold the folder of an earlier run in env!("CARGO_MANIFEST_DIR").
    shutil.rmtree(repo / "target" / "package-test", ignore_errors=True)
    result = run(["cargo", "test", "--offline", *patch], cwd=roots[0], env=env)
    if result.returncode != 0:
        print(result.stdout)
        print(result.stderr, file=sys.stderr)
        fail(f"cargo test in the unpacked package failed (exit {result.returncode})")
    total = sum(int(n) for n in re.findall(r"test result: ok\. (\d+) passed", result.stdout))
    print(f"package test: {total} tests passed in the unpacked package")
    if total == 0:
        fail("no test ran in the unpacked package")
finally:
    shutil.rmtree(work, ignore_errors=True)
PY

step "fixtures match tests/fixtures/MANIFEST (standard-library check)"
python3 -I tools/check_fixtures.py

step "each public item is in a spec, each spec names a module (standard-library check)"
python3 -I tools/check_specs.py

step "bibliography: register check and its tests (standard library)"
python3 -I tests/bibliography/test_bibliography.py
python3 -I tools/bibliography.py --check

step "cargo fmt --check"
cargo fmt --all --check

step "cargo clippy -D warnings"
cargo clippy --offline --locked $J --workspace --all-targets -- -D warnings

step "cargo clippy with the feature simd (host target)"
cargo clippy --offline --locked $J --workspace --all-targets --features simd -- -D warnings

step "cargo clippy for aarch64-unknown-linux-gnu with the feature simd"
require_target aarch64-unknown-linux-gnu
cargo clippy --offline --locked $J --features simd --target aarch64-unknown-linux-gnu --all-targets -- -D warnings

step "batch tests for ARM64 under qemu-aarch64 with the feature simd"
if command -v qemu-aarch64 >/dev/null 2>&1 && command -v aarch64-linux-gnu-gcc >/dev/null 2>&1; then
  CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=aarch64-linux-gnu-gcc \
    CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_RUNNER="qemu-aarch64 -L /usr/aarch64-linux-gnu" \
    cargo test --offline --locked $J --features simd --target aarch64-unknown-linux-gnu --test batch
else
  echo "SKIPPED: qemu-aarch64 or aarch64-linux-gnu-gcc is not installed"
fi

step "lint standard v1"
python3 -I tools/lint/check_lints.py
python3 -I tools/lint/check_lints.py --self-test
step "public function docs have Usage, Examples, See also (and Errors)"
python3 -I tools/lint/check_fn_docs.py
python3 -I tools/lint/check_fn_docs.py --self-test
step "C library: generated header is current"
python3 -I tools/gen_capi.py --check
python3 -I tools/gen_keep.py --check
step "C library: header is valid C99 and C++11"
printf '#include "ricemath_aerobasic.h"\n' | gcc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include -fsyntax-only -x c -
printf '#include "ricemath_aerobasic.h"\n' | g++ -std=c++11 -Wall -Wextra -Werror -pedantic -I capi/include -fsyntax-only -x c++ -
step "C library: C99 smoke test"
require_tool cc
cargo build --offline --locked $J --release --manifest-path capi/Cargo.toml
mkdir -p target/capi
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include capi/tests/smoke.c target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm -o target/capi/smoke && target/capi/smoke

step "C lint v1"
C_INC="-I capi/include"; C_HEADERS="capi/include/*.h"; C_FILES=$(find capi -name '*.c' 2>/dev/null | sort || true)
if [ -z "$C_FILES" ]; then echo "SKIPPED: no C files"
else
  W="-Wall -Wextra -Wpedantic -Werror"
  cargo build --offline --locked $J --release --manifest-path capi/Cargo.toml
  for f in $C_FILES; do gcc -std=c99 $W -Wconversion -Wsign-conversion -Wshadow -Wstrict-prototypes -Wmissing-prototypes -Wcast-qual -Wcast-align -Wformat=2 -Wundef -Wnull-dereference -Wdouble-promotion -Wvla -fanalyzer $C_INC -c "$f" -o /dev/null; done
  for h in $C_HEADERS; do echo "#include \"$h\"" | gcc -std=c11 $W -fsyntax-only -I . -x c -; echo "#include \"$h\"" | g++ -std=c++11 $W -fsyntax-only -I . -x c++ -; done
  if [ -f capi/tests/smoke.c ]; then gcc -std=c99 -g -fsanitize=address,undefined -fno-sanitize-recover=all $C_INC capi/tests/smoke.c target/release/lib*_capi.a -ldl -lpthread -lm -o target/release/lint-asan; target/release/lint-asan > /dev/null; fi
  clang-tidy --config-file=tools/lint/clang-tidy.yaml --quiet $C_FILES -- -std=c99 $C_INC
  cppcheck --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --suppress=constVariable:capi/tests/smoke.c --std=c99 --quiet $C_INC $C_FILES
fi
step "JavaScript lint v1"
for f in $(find wasm js tools \( -name '*.js' -o -name '*.mjs' \) 2>/dev/null | sort || true); do node --check "$f"; done
node --test tools/lint/check-lints.test.mjs
if [ -n "$(find wasm/js -name '*.js' 2>/dev/null)" ]; then tsc -p tools/lint/tsconfig.lint.json; fi
step "Python lint v1"
ruff check --config tools/lint/ruff-baseline.toml $(find tools tests -name '*.py' | sort)
step "Ada uncertainty coverage test and user page test (from the repository root)"
python3 -m pytest -q -p no:cacheprovider tests/test_bdd_ada_uncertainty_coverage.py tests/test_bdd_ada_uncertainty_docs.py
step "shell lint v1"
for f in $(find tools -name '*.sh' | sort); do bash -n "$f"; done

step "cargo test"
cargo test --offline --locked $J --workspace

step "cargo test --no-default-features (no_std mode on the host)"
cargo test --offline --locked $J --no-default-features

step "cargo doc, warnings are errors"
RUSTDOCFLAGS="-D warnings" cargo doc --offline --locked $J --workspace --no-deps

step "no_std build for a microcontroller target (thumbv7em-none-eabihf)"
cargo build --offline --locked $J --no-default-features --target thumbv7em-none-eabihf

step "Java: Java 22 API, header coverage, reference replay and Javadoc"
mkdir -p target/java target/java-doc
javac --release 22 -Xlint:all -Werror -d target/java $(find java/src -name '*.java' | sort)
javadoc --release 22 -quiet -Xdoclint:all -Werror -d target/java-doc java/src/main/java/com/ricemath/aerobasic/*.java
java_native_lib="$PWD/target/release/libricemath_aero_basic_capi.so"
case "$(uname -s)" in
  Darwin) java_native_lib="$PWD/target/release/libricemath_aero_basic_capi.dylib" ;;
  MINGW*|MSYS*) java_native_lib="$PWD/target/release/ricemath_aero_basic_capi.dll" ;;
esac
gcc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include java/src/test/native_results.c target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm -o target/java/native-results
java --enable-native-access=ALL-UNNAMED -Dricemath.aero-basic.lib="$java_native_lib" -cp target/java com.ricemath.aerobasic.NativeComparisonTest "$PWD/target/java/native-results"
java --enable-native-access=ALL-UNNAMED -Dricemath.aero-basic.lib="$java_native_lib" -cp target/java com.ricemath.aerobasic.LoaderTest "$java_native_lib"
java --enable-native-access=ALL-UNNAMED -cp target/java com.ricemath.aerobasic.MeasuredTest
java --enable-native-access=ALL-UNNAMED -Dricemath.aero-basic.lib="$java_native_lib" -cp target/java com.ricemath.aerobasic.PropagateTest
for java_test in BindingTest ReplayTest AtmosphereTest AirspeedTest Example; do
  java --enable-native-access=ALL-UNNAMED -Dricemath.aero-basic.lib="$java_native_lib" -cp target/java "com.ricemath.aerobasic.$java_test"
done
awk '/^<!-- expected output of Java Example -->$/ { m = 1; next }
  m == 1 && /^```text$/ { m = 2; next }
  m == 2 && /^```$/ { exit }
  m == 2 { print }' java/README.md > target/java/example.expected
test -s target/java/example.expected || fail "Java example expected output is missing"
java --enable-native-access=ALL-UNNAMED -Dricemath.aero-basic.lib="$java_native_lib" -cp target/java com.ricemath.aerobasic.Example > target/java/example.out
diff -u target/java/example.expected target/java/example.out

step "C# and .NET: build with no package source, format check, header coverage and replay"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1
mkdir -p target/csharp
for cs_project in csharp/src/RiceMath.AeroBasic.csproj csharp/tests/RiceMath.AeroBasic.Tests.csproj; do
  dotnet restore "$cs_project" --source "$PWD/target/csharp/no-package-source"
  dotnet build "$cs_project" -c Release --no-restore
  dotnet format "$cs_project" --verify-no-changes --no-restore
done
cs_native_lib="$PWD/target/release/libricemath_aero_basic_capi.so"
case "$(uname -s)" in
  Darwin) cs_native_lib="$PWD/target/release/libricemath_aero_basic_capi.dylib" ;;
  MINGW*|MSYS*) cs_native_lib="$PWD/target/release/ricemath_aero_basic_capi.dll" ;;
esac
RICEMATH_AERO_BASIC_LIB="$cs_native_lib" dotnet run --project csharp/tests/RiceMath.AeroBasic.Tests.csproj -c Release --no-build --no-restore

step "NuGet package: pack for this platform into target/, check fields and version, replay from the package"
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) cs_rid=linux-x64 ;;
  Linux-aarch64|Linux-arm64) cs_rid=linux-arm64 ;;
  Darwin-x86_64) cs_rid=osx-x64 ;;
  Darwin-arm64) cs_rid=osx-arm64 ;;
  MINGW*|MSYS*) cs_rid=win-x64 ;;
  *) fail "no NuGet runtime folder for this platform" ;;
esac
cs_version=$(sed -n 's/^version = "\([^"]*\)"/\1/p' Cargo.toml | head -n 1)
test -n "$cs_version" || fail "Cargo.toml has no version"
cs_stage="$PWD/target/csharp/native-stage"
cs_feed="$PWD/target/nuget"
cs_cache="$PWD/target/csharp/package-cache"
cs_home="$PWD/target/csharp/replay-home"
mkdir -p "$cs_stage/$cs_rid/native" "$cs_cache"
cp "$cs_native_lib" "$cs_stage/$cs_rid/native/"
cs_pack_dir="$PWD/target/csharp/pack-out"
cs_pack_files=(target/nuget/RiceMath.AeroBasic.*.nupkg target/nuget/RiceMath.AeroBasic.*.snupkg)
for cs_old in "${cs_pack_files[@]}"; do [[ -e "$cs_old" ]] && : > /dev/null; done
dotnet pack csharp/src/RiceMath.AeroBasic.csproj -c Release --no-restore -p:NativeRuntimeDir="$cs_stage" -o "$cs_feed"
cs_package="$cs_feed/RiceMath.AeroBasic.$cs_version.nupkg"
test -f "$cs_package" || fail "the package file for version $cs_version was not made (is the version of csharp/src equal to Cargo.toml?)"
python3 -I - "$cs_package" "$cs_version" "$cs_rid" <<'PY' || fail "NuGet package fields, version or library file are wrong"
import re
import sys
import zipfile
package, version, rid = sys.argv[1:4]
archive = zipfile.ZipFile(package)
names = archive.namelist()
nuspec = archive.read([n for n in names if n.endswith(".nuspec")][0]).decode()
def field(tag):
    match = re.search(r"<%s(?: [^>]*)?>([^<]*)</%s>" % (tag, tag), nuspec)
    return match.group(1).strip() if match else ""
assert field("id") == "RiceMath.AeroBasic", field("id")
assert field("version") == version, (field("version"), version)
assert field("license") == "MIT OR Apache-2.0", field("license")
assert field("readme") == "README.md", field("readme")
assert field("projectUrl").rstrip("/") == "https://ricemath.com", field("projectUrl")
assert re.search(r'<repository [^>]*url="https://github.com/ricemath/ricemath-aero-basic"', nuspec), "repository url"
assert "<dependency " not in nuspec, "the package must have no dependency"
assert "README.md" in names
assert any(n.startswith("runtimes/%s/native/" % rid) for n in names), names
assert any(n.startswith("lib/net10.0/") and n.endswith(".xml") for n in names), "XML documentation"
PY
rm -rf "$cs_cache" "$PWD/target/csharp/RiceMath.AeroBasic.Tests-package"
mkdir -p "$cs_cache"
cs_replay=csharp/tests/RiceMath.AeroBasic.Tests.csproj
dotnet restore "$cs_replay" --source "$cs_feed" --packages "$cs_cache" -p:AeroPackageVersion="$cs_version" -p:RestorePackagesPath="$cs_cache"
dotnet build "$cs_replay" -c Release --no-restore -p:AeroPackageVersion="$cs_version"
env -u RICEMATH_AERO_BASIC_LIB dotnet run --project "$cs_replay" -c Release --no-build --no-restore -p:AeroPackageVersion="$cs_version"

step "NuGet package: csharp/pack.sh builds, checks and replays the package"
bash csharp/pack.sh || fail "csharp/pack.sh failed"

step "Java jar: pom.xml fields and version, jar for this platform, replay from the jar"
python3 -I - <<'PY' || fail "java/pom.xml is not valid or not equal to Cargo.toml"
import re
import xml.etree.ElementTree as ET
ns = {"m": "http://maven.apache.org/POM/4.0.0"}
root = ET.parse("java/pom.xml").getroot()
def text(path):
    node = root.find(path, ns)
    return node.text.strip() if node is not None and node.text else ""
cargo = re.search(r'^version = "([^"]+)"', open("Cargo.toml").read(), re.M).group(1)
assert text("m:groupId") == "com.ricemath"
assert text("m:artifactId") == "ricemath-aero-basic"
assert text("m:version") == cargo, (text("m:version"), cargo)
for field in ("m:name", "m:description", "m:url", "m:scm/m:url", "m:scm/m:connection", "m:developers/m:developer/m:name"):
    assert text(field), field
assert text("m:url") == "https://ricemath.com"
names = " ".join(n.text for n in root.findall("m:licenses/m:license/m:name", ns))
assert "MIT" in names and "Apache" in names
assert root.find("m:dependencies", ns) is None
plugins = " ".join(n.text for n in root.findall(".//m:plugin/m:artifactId", ns))
assert "maven-source-plugin" in plugins and "maven-javadoc-plugin" in plugins
PY
java_platform="$(uname -s | tr 'A-Z' 'a-z')-$(uname -m)"
case "$java_platform" in
  darwin-*) java_platform="macos-${java_platform#darwin-}" ;;
  mingw*|msys*) java_platform="windows-x86_64" ;;
esac
java_platform="${java_platform/arm64/aarch64}"
java_platform="${java_platform/amd64/x86_64}"
mkdir -p "target/java-jar/stage/native/$java_platform" target/java-jar/classes
cp "$java_native_lib" "target/java-jar/stage/native/$java_platform/"
javac --release 22 -Xlint:all -Werror -d target/java-jar/classes $(find java/src/main -name '*.java' | sort)
jar --create --file target/java-jar/ricemath-aero-basic.jar -C target/java-jar/classes . -C target/java-jar/stage native
(
  unset RICEMATH_AERO_BASIC_LIB
  for java_test in ReplayTest BindingTest; do
    java --enable-native-access=ALL-UNNAMED -cp "target/java-jar/ricemath-aero-basic.jar:target/java" "com.ricemath.aerobasic.$java_test"
  done
  java --enable-native-access=ALL-UNNAMED -cp "target/java-jar/ricemath-aero-basic.jar:target/java" com.ricemath.aerobasic.LoaderTest jar
)

step "C library: example of docs/c-api.md, static and shared library, output as in the document"
require_tool cc
cargo build --offline --locked $J --release --manifest-path capi/Cargo.toml
mkdir -p target/capi
awk '/^<!-- expected output of capi\/examples\/example.c -->$/ { m = 1; next }
  m == 1 && /^```text$/ { m = 2; next }
  m == 2 && /^```$/ { exit }
  m == 2 { print }' docs/c-api.md > target/capi/example.expected
test -s target/capi/example.expected || fail "docs/c-api.md has no expected output block after its marker line"
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include capi/examples/example.c target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm -o target/capi/example-static
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include capi/examples/example.c -L target/release -l:libricemath_aero_basic_capi.so -Wl,-rpath,"$PWD/target/release" -o target/capi/example-shared
target/capi/example-static > target/capi/example-static.out || fail "capi/examples/example.c (static) returned an error code"
target/capi/example-shared > target/capi/example-shared.out || fail "capi/examples/example.c (shared) returned an error code"
diff -u target/capi/example.expected target/capi/example-static.out
diff -u target/capi/example.expected target/capi/example-shared.out

step "Fortran: fpm builds and runs all tests of fortran/ (replay, reference, boundary, airspeed, coverage, api, uncertain) and the example"
export PATH="$PATH:$HOME/.local/rlang/bin"
require_tool fpm
require_tool gfortran
cargo build --offline --locked $J --release -p ricemath-aero-basic-capi
mkdir -p target/fortran
cargo run --offline --locked $J --quiet -p ricemath-aero-basic-wasm --example fixture_results > target/fortran/fixture_results.tsv
bash fortran/run_tests.sh "$PWD/target/fortran/fixture_results.tsv"

step "WebAssembly: module builds; types check and fixture replay under Node, same bits as the native build"
require_tool node
require_target wasm32-unknown-unknown
cargo build --offline --locked $J --release --target wasm32-unknown-unknown -p ricemath-aero-basic-wasm
mkdir -p target/wasm
cp target/wasm32-unknown-unknown/release/ricemath_aero_basic_wasm.wasm target/wasm/
node wasm/tests/check-types.mjs target/wasm/ricemath_aero_basic_wasm.wasm
cargo run --offline --locked $J --quiet -p ricemath-aero-basic-wasm --example fixture_results > target/wasm/fixture_results.tsv
cargo run --offline --locked $J --quiet -p ricemath-aero-basic-wasm --example fixture_results -- --expanded > target/wasm/expanded_results.tsv
node wasm/tests/replay.mjs target/wasm/ricemath_aero_basic_wasm.wasm target/wasm/expanded_results.tsv
node wasm/tests/atmosphere.mjs target/wasm/ricemath_aero_basic_wasm.wasm
node wasm/tests/airspeed.mjs target/wasm/ricemath_aero_basic_wasm.wasm
node wasm/tests/naca6.mjs target/wasm/ricemath_aero_basic_wasm.wasm
node --test wasm/tests/readme.mjs wasm/tests/general.mjs
node --test wasm/tests/measured.mjs

step "WebAssembly: example of docs/wasm.md, output as in the document"
require_tool node
require_target wasm32-unknown-unknown
awk '/^<!-- expected output of wasm\/js\/example.mjs -->$/ { m = 1; next }
  m == 1 && /^```text$/ { m = 2; next }
  m == 2 && /^```$/ { exit }
  m == 2 { print }' docs/wasm.md > target/wasm/example.expected
test -s target/wasm/example.expected || fail "docs/wasm.md has no expected output block after its marker line"
node wasm/js/example.mjs target/wasm/ricemath_aero_basic_wasm.wasm > target/wasm/example.out || fail "wasm/js/example.mjs returned an error code"
diff -u target/wasm/example.expected target/wasm/example.out

step "Python: ruff check and ruff format --check (python/)"
ruff check --config tools/lint/ruff.toml python
ruff format --config tools/lint/ruff.toml --check python

step "Python: fmt, clippy and build of the pyo3 module (python/pyo3)"
cargo fmt --manifest-path python/pyo3/Cargo.toml --check
cargo clippy --offline --locked $J --manifest-path python/pyo3/Cargo.toml --target-dir target/pyo3 --all-targets -- -D warnings
cargo build --offline --locked $J --release --manifest-path python/pyo3/Cargo.toml --target-dir target/pyo3
mkdir -p target/pyo3/module
cp target/pyo3/release/lib_native_pyo3.so target/pyo3/module/_native_pyo3.abi3.so
cargo run --offline --locked $J --quiet -p ricemath-aero-basic-wasm --example fixture_results -- --families > target/pyo3/family_results.tsv

step "Python: tests of both layers, fixture replay with the bits of the native build, documents"
# test_wheel.py needs an installed wheel: the next step runs it.
RICEMATH_AERO_BASIC_PYO3="$PWD/target/pyo3/module" RICEMATH_AERO_BASIC_RESULTS="$PWD/target/pyo3/family_results.tsv" \
  PYTHONPATH=python PYTHONDONTWRITEBYTECODE=1 \
  python3 -m pytest -q -p no:cacheprovider --ignore python/tests/test_wheel.py python/tests

step "Python: every public name has a complete type (pyright --verifytypes, 100 percent)"
command -v pyright >/dev/null 2>&1 || fail "required tool pyright is not installed (pip install pyright)"
PYTHONPATH=python pyright --verifytypes pyrmathaerobasic --ignoreexternal \
  || fail "pyright --verifytypes pyrmathaerobasic is below 100 percent"

step "Python: free-threaded feature check, source package content and install without a built C library"
cargo check --offline --locked $J --manifest-path python/pyo3/Cargo.toml --target-dir target/pyo3 --no-default-features --features free-threaded
# The copies of the licence files in python/ (made for the wheel) are also in the package from the root.
rm -f python/LICENSE-MIT python/LICENSE-APACHE python/NOTICE
sdist_dir=$(mktemp -d "$PWD/target/sdist-run-XXXXXX")
(cd python && CARGO_TARGET_DIR="$PWD/../target/pyo3" maturin sdist --out "$sdist_dir")
python3 -I - "$sdist_dir" <<'PY'
import sys
import tarfile
from pathlib import Path

archive = next(Path(sys.argv[1]).glob("*.tar.gz"))
names = tarfile.open(archive).getnames()
tails = {name.partition("/")[2] for name in names}
for need in ("Cargo.toml", "Cargo.lock", "src/lib.rs", "capi/Cargo.toml", "capi/src/lib.rs",
             "python/pyo3/Cargo.toml", "python/pyo3/Cargo.lock", "python/pyo3/src/lib.rs",
             "python/pyo3/src/keep.rs", "LICENSE-MIT", "LICENSE-APACHE"):
    assert need in tails, f"the source package has no {need}"
bad = [n for n in names if n.endswith((".so", ".dylib", ".dll", ".a", ".lib", ".pyd")) or "/_lib/" in n]
assert not bad, f"built files in the source package: {bad}"
PY
CARGO_NET_OFFLINE=true bash tools/python/sdist_install_check.sh "$sdist_dir" "$PWD/target/pyo3/family_results.tsv"

step "Python: wheel build, install and tests of the installed wheel"
cp LICENSE-MIT LICENSE-APACHE NOTICE python/
mkdir -p python/pyrmathaerobasic/_lib
cp target/release/libricemath_aero_basic_capi.so python/pyrmathaerobasic/_lib/
# A new folder for each run: one wheel and a new virtual environment.
mkdir -p target/wheels
wheel_dir=$(mktemp -d "$PWD/target/wheels/run-XXXXXX")
if command -v maturin >/dev/null 2>&1; then
  (cd python && CARGO_TARGET_DIR="$PWD/../target/pyo3" maturin build --release --offline --locked $J --compatibility linux --out "$wheel_dir")
else
  # The same wheel layout from the module of the step above, with the standard library.
  python3 -I tools/wheel.py build python target/pyo3/module/_native_pyo3.abi3.so "$wheel_dir"
fi
python3 -m venv --without-pip --system-site-packages "$wheel_dir/venv"
"$wheel_dir/venv/bin/python" -I tools/wheel.py install "$wheel_dir"/*.whl
# The wheel carries NOTICE and the two licence files, equal to the root files.
python3 -I - "$wheel_dir"/*.whl <<'PY'
import sys
import zipfile
from pathlib import Path

archive = zipfile.ZipFile(sys.argv[1])
names = archive.namelist()
for name in ("NOTICE", "LICENSE-MIT", "LICENSE-APACHE"):
    members = [n for n in names if n.endswith("/" + name)]
    assert len(members) == 1, f"the wheel has {len(members)} {name} files"
    assert archive.read(members[0]) == Path(name).read_bytes(), f"the wheel {name} differs from the root file"
PY
# Outside the repository folders, with no path variable: the wheel loads its own libraries.
(cd "$wheel_dir" && env -u PYTHONPATH -u RICEMATH_AERO_BASIC_LIB -u RICEMATH_AERO_BASIC_PYO3 \
  RICEMATH_AERO_BASIC_RESULTS="$OLDPWD/target/pyo3/family_results.tsv" PYTHONDONTWRITEBYTECODE=1 \
  venv/bin/python -m pytest -q -p no:cacheprovider --rootdir . \
  "$OLDPWD"/python/tests/test_wheel.py "$OLDPWD"/python/tests/test_replay.py "$OLDPWD"/python/tests/test_api.py)

PATH="$PATH:$HOME/perl5/bin"; export PERL5LIB="$HOME/perl5/lib/perl5${PERL5LIB:+:$PERL5LIB}"

need_tool() { command -v "$1" >/dev/null 2>&1 || { echo "FAILED: missing tool $1"; exit 1; }; }
perl_files=$(find perl -type f \( -name '*.pm' -o -name '*.t' -o -name '*.pl' -o -name Makefile.PL \) | sort)
perl_pm=$(find perl -type f -name '*.pm' | sort)

step "Perl: perl -c and podchecker (perl/)"
need_tool perl; need_tool podchecker
for f in $perl_files; do perl -Iperl/lib -c "$f"; done
for f in $perl_pm; do
  pod_out=$(podchecker -warnings -warnings "$f" 2>&1) || { echo "$pod_out"; exit 1; }
  if printf '%s\n' "$pod_out" | grep -q '^\*\*\* \(ERROR\|WARNING\)'; then echo "$pod_out"; exit 1; fi
done

step "Perl: perlcritic severity 3 with perl/.perlcriticrc"
need_tool perlcritic
perlcritic --profile perl/.perlcriticrc $perl_files
if grep -nE '##[[:space:]]*no[[:space:]]+critic' $perl_files \
  | grep -vE '##[[:space:]]*no[[:space:]]+critic[[:space:]]*\([A-Za-z:]+\)[[:space:]]+--[[:space:]]+[^[:space:]]'; then
  echo "FAILED: ## no critic needs a policy and a reason"; exit 1
fi

step "Perl: perltidy -st shows no change"
need_tool perltidy
for f in $perl_files; do perltidy --profile=perl/.perltidyrc -st "$f" | diff -u "$f" -; done

step "Perl: tests under prove"
need_tool prove
perl -MFFI::Platypus=2.00 -e1 || { echo "FAILED: missing module FFI::Platypus"; exit 1; }
perl -MTest2::V0 -e1 || { echo "FAILED: missing module Test2::V0"; exit 1; }
cargo build --offline --locked $J --release -p ricemath-aero-basic-capi
mkdir -p target/perl
cargo run --offline --locked $J --quiet -p ricemath-aero-basic-wasm --example fixture_results > target/perl/fixture_results.tsv
RICEMATH_AERO_BASIC_LIB="$PWD/target/release/libricemath_aero_basic_capi.so" \
  RICEMATH_AERO_BASIC_REQUIRE=1 RICEMATH_AERO_BASIC_RESULTS="$PWD/target/perl/fixture_results.tsv" prove -I perl/lib -r perl/t

step "Perl: standalone CPAN tarball outside the repository"
need_tool make; need_tool tar
perl_dist_tmp=$(mktemp -d)
perl_unpack_tmp=$(mktemp -d)
cp -R perl "$perl_dist_tmp/dist"
(
  cd "$perl_dist_tmp/dist"
  perl Makefile.PL
  make distcheck
  make dist
)
tar -xzf "$perl_dist_tmp/dist/Math-RiceMath-AeroBasic-v0.1.2.tar.gz" -C "$perl_unpack_tmp"
perl_native_lib="$PWD/target/release/libricemath_aero_basic_capi.so"
case "$(uname -s)" in
  Darwin) perl_native_lib="$PWD/target/release/libricemath_aero_basic_capi.dylib" ;;
  MINGW*|MSYS*) perl_native_lib="$PWD/target/release/ricemath_aero_basic_capi.dll" ;;
esac
(
  cd "$perl_unpack_tmp/Math-RiceMath-AeroBasic-v0.1.2"
  unset RICEMATH_AERO_BASIC_RESULTS
  export RICEMATH_AERO_BASIC_LIB="$perl_native_lib"
  perl Makefile.PL
  make test
)

step "R: install r/ and run testthat (r/)"
require_tool R
require_tool Rscript
Rscript -e 'if (!requireNamespace("testthat", quietly = TRUE)) quit(status = 1)' || fail "required R package testthat is not installed"
cargo build --offline --locked $J --release -p ricemath-aero-basic-capi
mkdir -p target/r/lib
cargo run --offline --locked $J --quiet -p ricemath-aero-basic-wasm --example fixture_results > target/r/fixture_results.tsv
RICEMATH_AERO_BASIC_LIB_DIR="$PWD/target/release" R CMD INSTALL --no-docs --library=target/r/lib r
RICEMATH_AERO_BASIC_RESULTS="$PWD/target/r/fixture_results.tsv" R_LIBS="$PWD/target/r/lib" \
  Rscript -e 'library(testthat); library(ricemathaerobasic); r <- as.data.frame(test_dir("r/tests/testthat", stop_on_failure = FALSE)); if (sum(r$failed) > 0 || any(r$error)) quit(status = 1)'

JS_TOOLS="${RICEMATH_JS_TOOLS:-$HOME/.local/share/ricemath-js-tools}"
export PATH="$JS_TOOLS/node_modules/.bin:$PATH"

step "Excel: functions.json matches the JSDoc"
require_tool node
if [ -f excel/tools/addin.mjs ]; then
  node excel/tools/addin.mjs functions-json --check
else echo "SKIPPED: excel/tools/addin.mjs is not present yet"; fi

step "Excel: tsc --strict --noEmit"
require_tool tsc
tsc -p excel/tsconfig.json --noEmit
[ -d "$JS_TOOLS/node_modules/@types/node" ] || fail "required tool @types/node is not installed"
tsc --noEmit --strict --target ES2022 --module NodeNext --erasableSyntaxOnly \
  --rewriteRelativeImportExtensions --verbatimModuleSyntax --noUncheckedIndexedAccess \
  --types node --typeRoots "$JS_TOOLS/node_modules/@types" excel/tests/*.test.ts

step "Excel: eslint (typescript-eslint strict) and prettier --check"
python3 -I - <<'EXCEL_LINT'
import re
from pathlib import Path

for path in sorted(Path("excel").rglob("*")):
    if path.suffix not in (".ts", ".js", ".mjs"):
        continue
    for line, text in enumerate(path.read_text().splitlines(), 1):
        if re.search(r"(^|\s)(?://|/\*|\*)\s*eslint-disable\b", text) and not re.fullmatch(
            r"\s*// eslint-disable-next-line [@\w/-]+(?:,\s*[@\w/-]+)* -- \S.*", text
        ):
            raise SystemExit(f"{path}:{line}: eslint-disable needs a rule and -- <reason>")
EXCEL_LINT
require_tool eslint
[ -d "$JS_TOOLS/node_modules/typescript-eslint" ] || fail "required tool typescript-eslint is not installed"
eslint --config excel/eslint.config.mjs --max-warnings 0 excel/src excel/tests
require_tool prettier
prettier --config excel/package.json --check excel

step "Excel: manifest check"
if [ -f excel/manifest.xml ]; then
  node excel/tools/addin.mjs check-manifest
else echo "SKIPPED: excel/manifest.xml is not present yet"; fi

step "Excel: custom functions under Node over the wasm module"
require_tool node
require_target wasm32-unknown-unknown
[ -f target/wasm/ricemath_aero_basic_wasm.wasm ] || fail "required wasm module is not built"
RICEMATH_AERO_BASIC_WASM="$PWD/target/wasm/ricemath_aero_basic_wasm.wasm" \
  RICEMATH_AERO_BASIC_RESULTS="$PWD/target/wasm/expanded_results.tsv" \
  node --experimental-strip-types --test excel/tests/*.test.ts

step "Excel: add-in build"
if [ -f excel/tools/addin.mjs ]; then
  require_tool tsc
  node excel/tools/addin.mjs build target/excel/dist
else echo "SKIPPED: excel/tools/addin.mjs is not present yet"; fi

step "MATLAB: generated files match the C header"
python3 -I tools/matlab/gen_mex.py --check
step "MATLAB: miss_hit mh_style, mh_lint, mh_metric --ci (matlab/)"
M_T0=$SECONDS
for t in mh_style mh_lint mh_metric; do
  need_tool "$t"
  if [ "$t" = mh_metric ]; then "$t" --ci matlab; else "$t" matlab; fi
done
if grep -rnE 'mh:ignore_style' matlab --include='*.m' | grep -vE 'mh:ignore_style[[:space:]]+--[[:space:]]+[^[:space:]]'; then
  echo "FAILED: mh:ignore_style needs a reason after --"; exit 1
fi
if grep -rnE 'pragma[[:space:]]+Justify' matlab --include='*.m' | grep -vE 'Justify\([^,]+,[^,]+,[[:space:]]*"[^"]+"\)'; then
  echo "FAILED: pragma Justify needs a reason"; exit 1
fi
echo "MATLAB lint seconds: $((SECONDS - M_T0))"
step "MATLAB: MEX gateway C lint"
need_tool mkoctfile
M_OCT="$(mkoctfile -p OCTINCLUDEDIR)"
M_FLAGS="-Icapi/include -Imatlab/src -Imatlab/generated -isystem $M_OCT"
gcc -std=c99 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow -Wstrict-prototypes -Wmissing-prototypes -Wcast-qual -Wcast-align -Wformat=2 -Wundef -Wnull-dereference -Wdouble-promotion -Wvla -fanalyzer $M_FLAGS -c matlab/src/mex_core.c -o /dev/null
if command -v clang-tidy >/dev/null 2>&1; then clang-tidy --config-file=tools/lint/clang-tidy.yaml --quiet matlab/src/mex_core.c -- -std=c99 $M_FLAGS; else echo "FAILED: missing tool clang-tidy"; exit 1; fi
if command -v cppcheck >/dev/null 2>&1; then cppcheck --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --std=c99 --quiet -Icapi/include -Imatlab/src -Imatlab/generated matlab/src/mex_core.c; else echo "FAILED: missing tool cppcheck"; exit 1; fi
step "MATLAB: mkoctfile --mex build and Octave tests"
M_T1=$SECONDS
need_tool octave
cargo build --offline --locked $J --release -p ricemath-aero-basic-capi
mkdir -p target/matlab
CFLAGS="-std=c99 -Wall -Wextra -Werror" mkoctfile --mex -Icapi/include -Imatlab/src -Imatlab/generated matlab/src/mex_core.c target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm -o target/matlab/ricemath_aerobasic_mex.mex
cargo run --offline --locked $J --quiet -p ricemath-aero-basic-wasm --example fixture_results -- --families > target/matlab/fixture_results.tsv
RICEMATH_AERO_BASIC_RESULTS="$PWD/target/matlab/fixture_results.tsv" octave --no-gui --no-window-system --norc --quiet --eval "addpath('matlab/src', 'matlab/generated', 'target/matlab', 'matlab/tests'); exit(run_tests())"
echo "MATLAB build and test seconds: $((SECONDS - M_T1))"
step "XLL: capi static library (windows-gnu)"
XLL_CC=x86_64-w64-mingw32-gcc
XLL_TARGET=x86_64-pc-windows-gnu
need_tool "$XLL_CC"
[ -d "$(rustc --print sysroot)/lib/rustlib/$XLL_TARGET" ] || { echo "FAILED: missing Rust target $XLL_TARGET"; exit 1; }
XLL_T0=$SECONDS
XLL_FLAGS="-std=c11 -O2 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow -Wstrict-prototypes -Wmissing-prototypes -Wcast-qual -Wcast-align -Wformat=2 -Wundef -Wnull-dereference -Wdouble-promotion -Wvla -Icapi/include -Iexcel-xll/src"
cargo build --offline --locked $J --release --target "$XLL_TARGET" -p ricemath-aero-basic-capi
step "XLL: cross build with -Werror"
XLL_LIB="target/$XLL_TARGET/release/libricemath_aero_basic_capi.a"
XLL_NATIVE="$(cargo rustc --offline --locked $J --release --target "$XLL_TARGET" -p ricemath-aero-basic-capi --crate-type staticlib -- --print native-static-libs 2>&1 | sed -n 's/.*native-static-libs: //p' | head -n 1)"
[ -n "$XLL_NATIVE" ] || XLL_NATIVE="-lkernel32 -ladvapi32 -lntdll -luserenv -lws2_32 -lbcrypt -ldbghelp -lsynchronization"
mkdir -p target/xll
$XLL_CC $XLL_FLAGS -shared -static-libgcc excel-xll/src/xll.c "$XLL_LIB" $XLL_NATIVE -o target/xll/ricemath_aerobasic.xll
$XLL_CC $XLL_FLAGS -static-libgcc excel-xll/tests/harness.c "$XLL_LIB" $XLL_NATIVE -o target/xll/harness.exe
step "XLL: clang-tidy and cppcheck"
need_tool clang-tidy
need_tool cppcheck
XLL_INC=/usr/x86_64-w64-mingw32/include
clang-tidy --config-file=excel-xll/.clang-tidy --quiet excel-xll/src/xll.c excel-xll/tests/harness.c -- --target=x86_64-w64-mingw32 -isystem "$XLL_INC" -std=c11 -Icapi/include -Iexcel-xll/src
cppcheck --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --std=c11 --platform=win64 --quiet -Icapi/include -Iexcel-xll/src excel-xll/src/xll.c excel-xll/tests/harness.c
step "XLL: UDF harness under wine"
need_tool wine
cargo run --offline --locked $J --quiet -p ricemath-aero-basic-wasm --example fixture_results > target/xll/fixture_results.tsv
mkdir -p target/xll/wine target/xll/tmp
# Unix socket paths have a fixed byte limit; keep Wine runtime paths independent of checkout depth.
XLL_RUNTIME=$(mktemp -d /tmp/aerobasic-xll-runtime.XXXXXX)
TMPDIR="$XLL_RUNTIME" XDG_RUNTIME_DIR="$XLL_RUNTIME" WINEPREFIX="$PWD/target/xll/wine" WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml=" wine target/xll/harness.exe target/xll/ricemath_aerobasic.xll target/xll/fixture_results.tsv tests/fixtures tests/data
echo "XLL step seconds: $((SECONDS - XLL_T0))"
export PATH="$PATH:$HOME/.local/go/bin:$HOME/.local/bin:$HOME/go/bin"
export GOTOOLCHAIN=local GOPROXY=off GOWORK=off GOFLAGS=
GO_T0=$SECONDS
have_go() {
  command -v go >/dev/null 2>&1 && return 0
  echo "SKIPPED: go is not installed; $1"
  return 1
}
if have_go "Go build and vet"; then
step "Go: build, vet, standard library only (go/)"
test ! -e go/go.sum
! grep -q '^require' go/go.mod
(cd go && go build ./... && go vet ./...)
fi
if have_go "gofumpt and goimports"; then
step "Go: gofumpt -l and goimports -l print nothing"
for GO_FMT in gofumpt goimports; do
  if command -v "$GO_FMT" >/dev/null 2>&1; then
    GO_OUT=$("$GO_FMT" -l go)
    [ -z "$GO_OUT" ] || { printf '%s\n' "$GO_OUT"; fail "$GO_FMT lists files"; }
  else echo "SKIPPED: $GO_FMT is not installed"; fi
done
fi
if have_go "staticcheck and golangci-lint"; then
step "Go: staticcheck and golangci-lint"
if command -v staticcheck >/dev/null 2>&1; then (cd go && staticcheck ./...)
else echo "SKIPPED: staticcheck is not installed"; fi
if command -v golangci-lint >/dev/null 2>&1; then (cd go && golangci-lint run ./...)
else echo "SKIPPED: golangci-lint is not installed"; fi
fi
if have_go "Go tests"; then
step "Go: tests with the race detector, benchmarks once"
if command -v cc >/dev/null 2>&1; then
  # The C comparison needs the tag ricemath_capi; without it the cgo files are left out and the tests would skip silently.
  test -n "$(cd go && go list -tags ricemath_capi -f '{{join .CgoFiles " "}}' ./cgo)" || fail "go/cgo has no cgo files with the tag ricemath_capi"
  (cd go && CGO_ENABLED=1 go test -tags ricemath_capi -race -count=1 ./... && CGO_ENABLED=1 go test -tags ricemath_capi -run '^$' -bench . -benchtime 1x ./...)
else
  echo "SKIPPED: cc is not installed; Go race detector and cgo package"
  (cd go && CGO_ENABLED=0 go test -count=1 ./... && CGO_ENABLED=0 go test -run '^$' -bench . -benchtime 1x ./...)
fi
fi
if have_go "Go: the module alone"; then
step "Go: the module alone"
GO_ALONE=$(mktemp -d)
cp -R go "$GO_ALONE/go"
(cd "$GO_ALONE/go" && CGO_ENABLED=0 go build ./... && CGO_ENABLED=0 go vet ./... \
  && CGO_ENABLED=0 go test -count=1 -v ./... >"$GO_ALONE/test.log" 2>&1) || { cat "$GO_ALONE/test.log"; echo "FAIL: Go module alone"; exit 1; }
GO_SKIPS=$(grep -c -e '--- SKIP' "$GO_ALONE/test.log" || true)
GO_ALLOWED=$(grep -c 'module alone: ../Cargo.toml' "$GO_ALONE/test.log" || true)
GO_REPO_ONLY=$(grep -c 'module alone: the originals' "$GO_ALONE/test.log" || true)
if grep -e '--- SKIP' "$GO_ALONE/test.log" | grep -qi 'replay'; then
  echo "FAIL: a replay test was skipped in the module alone"; exit 1
fi
if [ "$GO_SKIPS" -ne $((GO_ALLOWED + GO_REPO_ONLY)) ]; then
  grep -e '--- SKIP' "$GO_ALONE/test.log"; echo "FAIL: an unexpected test was skipped in the module alone"; exit 1
fi
echo "Go module alone: ok, $GO_SKIPS skipped (repository files only)"
rm -rf "$GO_ALONE"
fi
if have_go "Go cross builds"; then
step "Go: cross builds linux/arm64 darwin/arm64 windows/amd64 js/wasm, big-endian linux/s390x"
for GO_PAIR in linux/arm64 darwin/arm64 windows/amd64 js/wasm linux/s390x; do
  (cd go && CGO_ENABLED=0 GOOS="${GO_PAIR%/*}" GOARCH="${GO_PAIR#*/}" go build ./...)
done
(cd go && CGO_ENABLED=0 GOOS=linux GOARCH=s390x go vet ./...)
fi
echo "Go step seconds: $((SECONDS - GO_T0))"
ADA_T0=$SECONDS
ADA_TESTS_GPR="$PWD/target/ada/tests.gpr"
mkdir -p target/ada
cat >"$ADA_TESTS_GPR" <<GPR
with "aunit";
with "$PWD/ada/ricemath_aero_basic.gpr";
project Tests is
   for Source_Dirs use ("$PWD/ada/tests", "$PWD/ada/examples");
   for Object_Dir use "$PWD/target/ada/tests";
   for Exec_Dir use "$PWD/target/ada/tests";
   for Main use ("test_runner.adb");
   package Compiler is
      for Default_Switches ("Ada") use ("-gnat2022", "-gnatwa", "-gnatwe", "-gnata", "-gnatVa", "-gnatVF", "-ffp-contract=off", "-O1");
   end Compiler;
end Tests;
GPR
export ADA_OBJ_DIR="$PWD/target/ada"
mkdir -p target/ada/tests target/ada/lib
gprls -P "$ADA_TESTS_GPR" -u >/dev/null || fail "required tool AUnit is not installed (project aunit not found)"
step "Ada: build with warnings as errors (ada/)"
gprbuild -q -P ada/ricemath_aero_basic.gpr
step "Ada: gnatformat --check"
gnatformat --check -P ada/ricemath_aero_basic.gpr
step "Ada: gnatcheck"
# gnatcheck -q writes its findings only to gnatcheck.out in the object folder, so a failed
# run prints them here. An old report is removed first, so no earlier finding is printed.
GNATCHECK_OUT="$ADA_OBJ_DIR/lib/gnatcheck.out"
rm -f "$GNATCHECK_OUT"
if ! gnatcheck_console=$(gnatcheck -q -P ada/ricemath_aero_basic.gpr 2>&1); then
  findings=""
  if [[ -f "$GNATCHECK_OUT" ]]; then
    findings=$(grep -E '^[^[:space:]]+\.(ads|adb|ada|gpr):[0-9]+:[0-9]+:' "$GNATCHECK_OUT" || true)
  fi
  if [[ -n "$findings" ]]; then
    printf 'gnatcheck findings (file:line:column: rule text):\n%s\n' "$findings"
  else
    printf 'gnatcheck: no finding with a file, line and column in %s\n' "$GNATCHECK_OUT"
    printf 'gnatcheck output:\n%s\n' "$gnatcheck_console"
  fi
  fail "Ada: gnatcheck reported rule violations (report: $GNATCHECK_OUT)"
fi
step "Ada: gnatprove level 2 (silver) on the SPARK units"
gnatprove -q -P ada/ricemath_aero_basic.gpr --level=2 --mode=all --report=fail
step "Ada: AUnit tests for Float and Long_Float"
gprbuild -q -P "$ADA_TESTS_GPR"
"$ADA_OBJ_DIR/tests/test_runner"
gprbuild -q -P "$ADA_TESTS_GPR" general_example.adb
"$ADA_OBJ_DIR/tests/general_example" > target/ada/general-example.out
python3 -I - <<'PYEXAMPLE'
from pathlib import Path
text = Path("docs/ada.md").read_text()
expected = text.split("<!-- expanded wing example output -->", 1)[1].split("```text\n", 1)[1].split("```", 1)[0]
assert Path("target/ada/general-example.out").read_text() == expected
PYEXAMPLE
echo "Ada step seconds: $((SECONDS - ADA_T0))"

step "COBOL: every function of the C header has a call or a named reason (standard-library check)"
python3 -I cobol/tests/check_coverage.py --self-test
python3 -I cobol/tests/check_coverage.py
step "COBOL: GnuCOBOL 3 or later, replay of the test data and one invalid input"
require_tool cobc
cobc --version | head -n 1 | grep -Eq 'GnuCOBOL\) ([3-9]|[1-9][0-9])\.' || fail "required tool cobc must be GnuCOBOL 3 or later"
sh cobol/tests/run.sh
step "Kotlin package tests"
if [ -f kotlin/gate.sh ]; then bash kotlin/gate.sh; else echo "Kotlin: no kotlin/gate.sh, the package is in preparation"; fi
step "PHP package tests"
if [ -f php/gate.sh ]; then bash php/gate.sh; else echo "PHP: no php/gate.sh, the package is in preparation"; fi
step "Swift package tests"
if [ -f swift/gate.sh ]; then bash swift/gate.sh; else echo "Swift: no swift/gate.sh, the package is in preparation"; fi
step "Visual Basic package tests"
if [ -f vb/gate.sh ]; then bash vb/gate.sh; else echo "Visual Basic: no vb/gate.sh, the package is in preparation"; fi
# A step of a task is a file of its own: tools/gate.d/NN-WRITER.sh, in the order of the numbers. It runs in a shell of its own.
for part in tools/gate.d/[0-9][0-9]-*.sh; do
    [ -f "$part" ] || continue
    (. "./$part")
done
printf '\nGATE GREEN\n'
