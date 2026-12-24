#!/bin/sh
# Builds the C library, the COBOL example with -U calls and the COBOL -U test under target/cobol,
# then runs both. Run from the repository root. Needs cobc (GnuCOBOL 3 or later).
set -eu
command -v cobc >/dev/null 2>&1 || { echo "FAILED: required tool cobc is not installed" >&2; exit 1; }
cargo build --offline --locked --release --manifest-path capi/Cargo.toml
mkdir -p target/cobol
LIB=target/release/libricemath_aero_basic_capi.a
cobc -x -free -I cobol/copy -I capi/include -o target/cobol/rm-uncertain \
  cobol/tests/rm-uncertain.cob cobol/src/scan.c cobol/src/note.c "$LIB" -ldl -lpthread -lm
cobc -x -free -I cobol/copy -I capi/include -o target/cobol/uncertain \
  cobol/examples/uncertain.cob "$LIB" -ldl -lpthread -lm
target/cobol/uncertain | tee target/cobol/uncertain.out
target/cobol/rm-uncertain | tee target/cobol/rm-uncertain.out
grep -q '^COBOL UNCERTAIN PASSED$' target/cobol/rm-uncertain.out
