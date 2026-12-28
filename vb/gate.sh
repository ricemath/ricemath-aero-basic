#!/usr/bin/env bash
# Visual Basic package gate: build with no package source, run the tests and the example of the page.
set -euo pipefail
script_dir="${BASH_SOURCE[0]}"
case "$script_dir" in
  */*) script_dir="${script_dir%/*}" ;;
  *) script_dir="." ;;
esac
cd "$script_dir/.."
command -v dotnet >/dev/null 2>&1 || { echo "SKIPPED: Visual Basic: dotnet is not installed, nothing was tested"; exit 0; }
fail() { echo "Visual Basic gate: $*" >&2; exit 1; }
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1

echo "== Visual Basic: C library"
cargo build --release --offline --locked -p ricemath-aero-basic-capi
lib="$PWD/target/release/libricemath_aero_basic_capi.so"
case "$(uname -s)" in
  Darwin) lib="$PWD/target/release/libricemath_aero_basic_capi.dylib" ;;
  MINGW*|MSYS*) lib="$PWD/target/release/ricemath_aero_basic_capi.dll" ;;
esac
test -f "$lib" || fail "the C library was not built: $lib"

echo "== Visual Basic: build with an empty package source"
nosrc="$PWD/target/vb/nosrc"
mkdir -p "$nosrc"
tests=vb/tests/RiceMath.AeroBasic.Vb.Tests.vbproj
example=vb/example/Example.vbproj
for project in "$tests" "$example"; do
  dotnet restore "$project" -p:RestoreSources="$nosrc"
  dotnet build "$project" -c Release --no-restore -warnaserror
done

echo "== Visual Basic: tests"
RICEMATH_AERO_BASIC_LIB="$lib" dotnet run --project "$tests" -c Release --no-build --no-restore

echo "== Visual Basic: example of the page"
out=target/vb/example
mkdir -p "$out"
awk '/^## Example/ { m = 1; next } m == 1 && /^```vb$/ { m = 2; next }
  m == 2 && /^```$/ { exit } m == 2 { print }' vb/README.md > "$out/page-example.vb"
test -s "$out/page-example.vb" || fail "the example is missing from vb/README.md"
awk '/^<!-- expected output of Visual Basic example -->$/ { m = 1; next }
  m == 1 && /^```text$/ { m = 2; next }
  m == 2 && /^```$/ { exit } m == 2 { print }' vb/README.md > "$out/expected.txt"
test -s "$out/expected.txt" || fail "the expected output is missing from vb/README.md"
diff -u "$out/page-example.vb" vb/example/Program.vb || fail "the example of the page differs from vb/example/Program.vb"
RICEMATH_AERO_BASIC_LIB="$lib" dotnet run --project "$example" -c Release --no-build --no-restore > "$out/actual.txt"
diff -u "$out/expected.txt" "$out/actual.txt"
echo "Visual Basic gate: PASS"
