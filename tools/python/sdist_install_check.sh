#!/usr/bin/env bash
# Usage: sdist_install_check.sh <folder with the .tar.gz> <results file>
# Install the Python source package in a new virtual environment outside the repository, with no built
# C library, check that the ctypes layer loads the file of the pyo3 module, then run the replay test.
set -euo pipefail

folder=${1:?folder with the source package}
results=${2:?results file of the fixture replay}
root=$(cd "$(dirname "$0")/../.." && pwd)
folder=$(cd "$folder" && pwd)
results=$(cd "$(dirname "$results")" && pwd)/$(basename "$results")
archive=$(ls "$folder"/*.tar.gz | head -n 1)
test -f "$archive" || { echo "sdist_install_check: no .tar.gz in $folder" >&2; exit 1; }

work=$(mktemp -d "${TMPDIR:-/tmp}/sdist-check.XXXXXX")
trap 'rm -rf "$work"' EXIT
unset RICEMATH_AERO_BASIC_LIB PYTHONPATH RICEMATH_AERO_BASIC_PYO3
python3 -m venv --system-site-packages "$work/venv"
py="$work/venv/bin/python"
[ -x "$py" ] || py="$work/venv/Scripts/python.exe"

if "$py" -c 'import maturin' 2>/dev/null; then
  "$py" -m pip install --no-deps --no-build-isolation "$archive"
else
  # maturin is a program and no Python module: build the wheel from the unpacked archive.
  mkdir "$work/src" "$work/wheels"
  tar -xzf "$archive" -C "$work/src"
  tree=$(ls -d "$work"/src/*/ | head -n 1)
  (cd "$tree" && maturin build --release --offline --out "$work/wheels")
  "$py" -m pip install --no-deps --no-index --find-links "$work/wheels" pyrmathaerobasic
fi

cd "$work"
"$py" -I - <<'PY'
import importlib.util
import pathlib
import sys

spec = importlib.util.find_spec("pyrmathaerobasic")
assert spec is not None and spec.origin, "pyrmathaerobasic is not installed"
package = pathlib.Path(spec.origin).parent
if (package / "_lib").exists():
    sys.exit("the install has a _lib/ folder: a built C library is in the source package")
from pyrmathaerobasic import _ctypes

module = importlib.util.find_spec("pyrmathaerobasic._native_pyo3").origin
found = _ctypes._find_library()
if found != pathlib.Path(module).resolve():
    sys.exit(f"the ctypes layer found {found}, expected the module file {module}")
_ctypes._load()
print(f"sdist_install_check: ctypes layer loaded {found}")
PY
RICEMATH_AERO_BASIC_RESULTS="$results" PYTHONDONTWRITEBYTECODE=1 \
  "$py" -m pytest -q -p no:cacheprovider --rootdir . "$root/python/tests/test_replay.py"
