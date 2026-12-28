#!/usr/bin/env bash
# Gate of the PHP package: the declarations, the C library, the tests and the example of the page.
set -euo pipefail
here="${BASH_SOURCE[0]}"
case "$here" in */*) here="${here%/*}" ;; *) here="." ;; esac
cd "$here/.."

command -v php >/dev/null 2>&1 || { echo "SKIPPED: PHP: php is not installed, nothing was tested"; exit 0; }

fail() { echo "PHP gate: $*" >&2; exit 1; }

php -r 'exit(PHP_VERSION_ID >= 80200 ? 0 : 1);' || fail "PHP is older than 8.2 ($(php -r 'echo PHP_VERSION;'))"
php -r 'exit(extension_loaded("ffi") ? 0 : 1);' || fail "the PHP extension ffi is not loaded"

python3 -I tools/gen_php.py --check || fail "php/src or php/README.md is not up to date: run python3 -I tools/gen_php.py"

cargo build --release --offline --locked -p ricemath-aero-basic-capi
lib="$PWD/target/release/libricemath_aero_basic_capi.so"
case "$(uname -s)" in
  Darwin) lib="$PWD/target/release/libricemath_aero_basic_capi.dylib" ;;
  MINGW*|MSYS*) lib="$PWD/target/release/ricemath_aero_basic_capi.dll" ;;
esac
test -f "$lib" || fail "the C library was not built: $lib"

# The replay data of the Java step: the same C program, built here into target/php/.
mkdir -p target/php
gcc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include java/src/test/native_results.c \
  target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm -o target/php/native-results

while IFS= read -r file; do
  php -l "$file" >/dev/null || fail "syntax error in $file"
done < <(find php -name '*.php' -not -path 'php/vendor/*' | sort)

export RICEMATH_AERO_BASIC_LIB="$lib"
for test in coverage errors loader page; do
  php -d ffi.enable=1 "php/tests/$test.php"
done
php -d ffi.enable=1 php/tests/replay.php "$PWD/target/php/native-results"
echo "PHP gate: all tests and the example of the page passed"
