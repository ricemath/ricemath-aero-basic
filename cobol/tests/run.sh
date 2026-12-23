#!/bin/sh
# Builds the C library and the COBOL test program under target/cobol, then runs it.
# Run from the repository root. Needs cobc (GnuCOBOL 3 or later).
set -eu
command -v cobc >/dev/null 2>&1 || { echo "FAILED: required tool cobc is not installed" >&2; exit 1; }
cargo build --offline --locked --release --manifest-path capi/Cargo.toml
mkdir -p target/cobol
cobc -x -free -I cobol/copy -I capi/include -o target/cobol/rm-replay \
  cobol/tests/rm-replay.cob cobol/src/scan.c cobol/src/nonlinear.c \
  target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm
target/cobol/rm-replay | tee target/cobol/rm-replay.out
grep -q '^COBOL TEST PASSED$' target/cobol/rm-replay.out
