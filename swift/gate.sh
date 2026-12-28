#!/usr/bin/env bash
# Swift package gate: generator check, C library, tests and the example of the page.
set -euo pipefail
script_dir="${BASH_SOURCE[0]}"
case "$script_dir" in
  */*) script_dir="${script_dir%/*}" ;;
  *) script_dir="." ;;
esac
cd "$script_dir/.."
command -v swift >/dev/null 2>&1 || { echo "SKIPPED: Swift: swift is not installed, nothing was tested"; exit 0; }
fail() { echo "Swift gate: $*" >&2; exit 1; }

echo "== Swift: generator check"
python3 -I tools/gen_swift.py --check

echo "== Swift: C library and the reference results of the C library"
cargo build --release --offline --locked -p ricemath-aero-basic-capi
out="$PWD/target/swift-gate"
mkdir -p "$out"
release="$PWD/target/release"
gcc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include java/src/test/native_results.c \
  "$release/libricemath_aero_basic_capi.a" -ldl -lpthread -lm -o "$out/native-results"
"$out/native-results" > "$out/native-results.txt"
test -s "$out/native-results.txt" || fail "the C reference program wrote no result"

scratch="$PWD/target/swift"
flags=(--package-path swift --scratch-path "$scratch" -Xswiftc -warnings-as-errors
  -Xlinker -L -Xlinker "$release" -Xlinker -rpath -Xlinker "$release")

echo "== Swift: build and tests"
swift build "${flags[@]}"
log="$out/test.log"
RICEMATH_NATIVE_RESULTS="$out/native-results.txt" swift test "${flags[@]}" 2>&1 | tee "$log"
if grep -qi "skipped" "$log"; then fail "a test was skipped"; fi
count="$(grep -E 'Executed [0-9]+ tests?' "$log" | tail -n 1 | sed -E 's/.*Executed ([0-9]+) tests?.*/\1/')"
test -n "$count" || fail "no XCTest line 'Executed N tests' in the output"
test "$count" -gt 0 || fail "no test was executed"
grep -E 'Executed [0-9]+ tests?' "$log" | tail -n 1 | grep -q "with 0 failures" || fail "a test failed"
echo "Swift gate: $count tests executed"

echo "== Swift: example of the page"
awk '/^## Example/ { m = 1; next } m == 1 && /^```swift$/ { m = 2; next }
  m == 2 && /^```$/ { exit } m == 2 { print }' swift/README.md > "$out/example.swift"
test -s "$out/example.swift" || fail "the example is missing from swift/README.md"
awk '/^<!-- expected output of Swift Example -->$/ { m = 1; next }
  m == 1 && /^```text$/ { m = 2; next }
  m == 2 && /^```$/ { exit } m == 2 { print }' swift/README.md > "$out/example.expected"
test -s "$out/example.expected" || fail "the expected output is missing from swift/README.md"
diff -u "$out/example.swift" swift/Sources/RiceMathAeroBasicExample/main.swift \
  || fail "the example of the page differs from the program RiceMathAeroBasicExample"
bin="$(swift build "${flags[@]}" --show-bin-path)"
"$bin/RiceMathAeroBasicExample" > "$out/example.actual"
diff -u "$out/example.expected" "$out/example.actual"
echo "Swift gate: PASS"
