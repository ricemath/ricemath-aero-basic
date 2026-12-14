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
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
script_dir="${BASH_SOURCE[0]}"
case "$script_dir" in
  */*) script_dir="${script_dir%/*}" ;;
  *) script_dir="." ;;
esac
cd "$script_dir/.."
export CARGO_NET_OFFLINE=true
J="-j 2"

for tool in c++ cargo clang-tidy cppcheck g++ gcc node ruff rustup tsc; do
  require_tool "$tool"
done
require_target thumbv7em-none-eabihf
cargo fmt --version >/dev/null || fail "required Rust component rustfmt is not installed"
cargo clippy --version >/dev/null || fail "required Rust component clippy is not installed"
python3 -c 'import pytest' 2>/dev/null || fail "required Python module pytest is not installed"

step "gate prerequisite regression tests"
node --test .github/workflows/gate-prerequisites.mjs

step "workflow actions are pinned by full commit hash"
check_workflow_pins .github/workflows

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
FOLDERS = ("src/", "tests/", "examples/")
# Files outside FOLDERS that a test reads (Cargo.toml `include`, docs/release-checklist-0.1.md).
EXTRA = (
    "PLAN.md", "docs/guide/", "docs/validation-report.json", "docs/c-api.md", "docs/wasm.md",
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

step "fixtures match tests/fixtures/MANIFEST (standard-library check)"
python3 -I tools/check_fixtures.py

step "each public item is in a spec, each spec names a module (standard-library check)"
python3 -I tools/check_specs.py

step "cargo fmt --check"
cargo fmt --all --check

step "cargo clippy -D warnings"
cargo clippy --offline --locked $J --workspace --all-targets -- -D warnings

step "lint standard v1"
python3 -I tools/lint/check_lints.py
python3 -I tools/lint/check_lints.py --self-test
step "public function docs have Usage, Examples, See also (and Errors)"
python3 -I tools/lint/check_fn_docs.py
python3 -I tools/lint/check_fn_docs.py --self-test
step "C library: generated header is current"
python3 -I tools/gen_capi.py --check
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
  cppcheck --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --std=c99 --quiet $C_INC $C_FILES
fi
step "JavaScript lint v1"
for f in $(find wasm js tools \( -name '*.js' -o -name '*.mjs' \) 2>/dev/null | sort || true); do node --check "$f"; done
node --test tools/lint/check-lints.test.mjs
if [ -n "$(find wasm/js -name '*.js' 2>/dev/null)" ]; then tsc -p tools/lint/tsconfig.lint.json; fi
step "Python lint v1"
ruff check --config tools/lint/ruff-baseline.toml $(find tools tests -name '*.py' | sort)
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

step "WebAssembly: module builds; types check and fixture replay under Node, same bits as the native build"
require_tool node
require_target wasm32-unknown-unknown
cargo build --offline --locked $J --release --target wasm32-unknown-unknown -p ricemath-aero-basic-wasm
mkdir -p target/wasm
cp target/wasm32-unknown-unknown/release/ricemath_aero_basic_wasm.wasm target/wasm/
node wasm/tests/check-types.mjs target/wasm/ricemath_aero_basic_wasm.wasm
cargo run --offline --locked $J --quiet -p ricemath-aero-basic-wasm --example fixture_results > target/wasm/fixture_results.tsv
node wasm/tests/replay.mjs target/wasm/ricemath_aero_basic_wasm.wasm target/wasm/fixture_results.tsv
node --test wasm/tests/readme.mjs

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

step "Python: tests of both layers, fixture replay with the bits of the native build, documents"
# test_wheel.py needs an installed wheel: the next step runs it.
RICEMATH_AERO_BASIC_PYO3="$PWD/target/pyo3/module" RICEMATH_AERO_BASIC_RESULTS="$PWD/target/wasm/fixture_results.tsv" \
  PYTHONPATH=python PYTHONDONTWRITEBYTECODE=1 \
  python3 -m pytest -q -p no:cacheprovider --ignore python/tests/test_wheel.py python/tests

step "Python: wheel build, install and tests of the installed wheel"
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
# Outside the repository folders, with no path variable: the wheel loads its own libraries.
(cd "$wheel_dir" && env -u PYTHONPATH -u RICEMATH_AERO_BASIC_LIB -u RICEMATH_AERO_BASIC_PYO3 \
  RICEMATH_AERO_BASIC_RESULTS="$OLDPWD/target/wasm/fixture_results.tsv" PYTHONDONTWRITEBYTECODE=1 \
  venv/bin/python -m pytest -q -p no:cacheprovider --rootdir . \
  "$OLDPWD"/python/tests/test_wheel.py "$OLDPWD"/python/tests/test_replay.py "$OLDPWD"/python/tests/test_api.py)

export PATH="$PATH:$HOME/.local/go/bin:$HOME/.local/bin:$HOME/go/bin"
export GOTOOLCHAIN=local GOPROXY=off GOWORK=off GOFLAGS=

have_go() {
  if ! command -v go >/dev/null 2>&1; then
    printf 'SKIPPED: go is not installed; %s\n' "$1"
    return 1
  fi
}

step "Go: build, vet, standard library only (go/)"
if have_go "build and vet"; then
  test ! -e go/go.sum
  ! grep -q '^require' go/go.mod || fail 'Go module must use only the standard library'
  (cd go && go build ./... && go vet ./...)
fi

step "Go: gofumpt -l and goimports -l print nothing"
if have_go "format checks"; then
  for tool in gofumpt goimports; do
    if command -v "$tool" >/dev/null 2>&1; then
      out=$("$tool" -l go)
      [[ -z "$out" ]] || fail "$tool: $out"
    else
      printf 'SKIPPED: %s is not installed\n' "$tool"
    fi
  done
fi

step "Go: staticcheck and golangci-lint"
if have_go "static analysis"; then
  for tool in staticcheck golangci-lint; do
    if command -v "$tool" >/dev/null 2>&1; then
      if [[ "$tool" == staticcheck ]]; then
        (cd go && staticcheck ./...)
      else
        (cd go && golangci-lint run ./...)
      fi
    else
      printf 'SKIPPED: %s is not installed\n' "$tool"
    fi
  done
fi

step "Go: tests with the race detector, benchmarks once"
if have_go "tests and benchmarks"; then
  if command -v cc >/dev/null 2>&1; then
    (cd go && CGO_ENABLED=1 go test -race -count=1 ./... && CGO_ENABLED=1 go test -run '^$' -bench . -benchtime 1x ./...)
  else
    printf 'SKIPPED: cc is not installed; Go race detector and cgo package\n'
    (cd go && CGO_ENABLED=0 go test -count=1 ./... && CGO_ENABLED=0 go test -run '^$' -bench . -benchtime 1x ./...)
  fi
fi

step "Go: cross builds linux/arm64 darwin/arm64 windows/amd64 js/wasm, big-endian linux/s390x"
if have_go "cross builds"; then
  for pair in linux/arm64 darwin/arm64 windows/amd64 js/wasm linux/s390x; do
    (cd go && CGO_ENABLED=0 GOOS="${pair%/*}" GOARCH="${pair#*/}" go build ./...)
  done
  (cd go && CGO_ENABLED=0 GOOS=linux GOARCH=s390x go vet ./...)
fi

printf '\nGATE GREEN\n'
