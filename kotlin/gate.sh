#!/usr/bin/env bash
# Kotlin package gate: generator check, build, tests and the example of the page.
set -euo pipefail
script_dir="${BASH_SOURCE[0]}"
case "$script_dir" in
  */*) script_dir="${script_dir%/*}" ;;
  *) script_dir="." ;;
esac
cd "$script_dir/.."
command -v kotlinc >/dev/null 2>&1 || { echo "SKIPPED: Kotlin: kotlinc is not installed, nothing was tested"; exit 0; }
fail() { echo "Kotlin gate: $*" >&2; exit 1; }
command -v javac >/dev/null 2>&1 || fail "javac is not installed"
command -v java >/dev/null 2>&1 || fail "java is not installed"
kotlinc_real="$(readlink -f "$(command -v kotlinc)")"
stdlib="${kotlinc_real%/*}/../lib/kotlin-stdlib.jar"
test -f "$stdlib" || fail "kotlin-stdlib.jar is not in ../lib beside $kotlinc_real"

echo "== Kotlin: generator check"
python3 -I tools/gen_kotlin.py --check

echo "== Kotlin: C library, Java classes, Kotlin classes"
cargo build --release --offline --locked -p ricemath-aero-basic-capi
lib="$PWD/target/release/libricemath_aero_basic_capi.so"
case "$(uname -s)" in
  Darwin) lib="$PWD/target/release/libricemath_aero_basic_capi.dylib" ;;
  MINGW*|MSYS*) lib="$PWD/target/release/ricemath_aero_basic_capi.dll" ;;
esac
out=target/kotlin
mkdir -p "$out/java" "$out/classes" "$out/example"
gcc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include java/src/test/native_results.c \
  target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm -o "$out/native-results"
javac --release 22 -d "$out/java" $(find java/src/main -name '*.java' | sort)
kotlinc -Werror -jvm-target 22 -cp "$out/java" -d "$out/classes" \
  $(find kotlin/src/main kotlin/src/test -name '*.kt' | sort)

echo "== Kotlin: tests"
cp="$out/java:$out/classes:$stdlib"
run() { java --enable-native-access=ALL-UNNAMED -Dricemath.aero-basic.lib="$lib" -cp "$1" "${@:2}"; }
for t in coverage replay errors page; do
  run "$cp" TestMainKt "$t" "$PWD/$out/native-results"
done

echo "== Kotlin: example of the page"
awk '/^## Example/ { m = 1; next } m == 1 && /^```kotlin$/ { m = 2; next }
  m == 2 && /^```$/ { exit } m == 2 { print }' kotlin/README.md > "$out/example/Example.kt"
test -s "$out/example/Example.kt" || fail "the example is missing from kotlin/README.md"
awk '/^<!-- expected output of Kotlin Example -->$/ { m = 1; next }
  m == 1 && /^```text$/ { m = 2; next }
  m == 2 && /^```$/ { exit } m == 2 { print }' kotlin/README.md > "$out/example/expected.txt"
test -s "$out/example/expected.txt" || fail "the expected output is missing from kotlin/README.md"
kotlinc -Werror -jvm-target 22 -cp "$out/java:$out/classes" -d "$out/example" "$out/example/Example.kt"
run "$cp:$out/example" ExampleKt > "$out/example/actual.txt"
diff -u "$out/example/expected.txt" "$out/example/actual.txt"
echo "Kotlin gate: PASS"
