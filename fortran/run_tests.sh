#!/usr/bin/env bash
# Builds and tests the Fortran package with fpm. Run from anywhere:
#   fortran/run_tests.sh [path of the fixture results file]
# The C library must be built first: cargo build --release -p ricemath-aero-basic-capi
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/.." && pwd)"
export PATH="$PATH:$HOME/.local/rlang/bin"
command -v fpm >/dev/null 2>&1 || { echo "required tool fpm is not installed" >&2; exit 1; }
command -v gfortran >/dev/null 2>&1 || { echo "required tool gfortran is not installed" >&2; exit 1; }
export LIBRARY_PATH="$root/target/release${LIBRARY_PATH:+:$LIBRARY_PATH}"
export LD_LIBRARY_PATH="$root/target/release${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
[ -f "$root/target/release/libricemath_aero_basic_capi.a" ] || { echo "build the C library first" >&2; exit 1; }
if [ -n "${1:-}" ]; then export RICEMATH_AERO_BASIC_RESULTS="$1"; fi
cd "$here"
fpm test --flag "-std=f2018 -Wall -Wextra -Werror -ffp-contract=off" \
  --link-flag "-L$root/target/release -ldl -lpthread -lm"
fpm run --example quickstart --flag "-std=f2018 -Wall -Wextra -Werror" \
  --link-flag "-L$root/target/release -ldl -lpthread -lm"
