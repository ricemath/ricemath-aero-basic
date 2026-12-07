#!/usr/bin/env bash
# Builds the npm package folder wasm/js/: the WebAssembly module (wasm32-unknown-unknown, release)
# as wasm/js/aero-basic.wasm, and the licence files and NOTICE of the repository root.
# The copied files are git-ignored. Usage: bash wasm/build-npm.sh (from any folder).
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"
cargo build --locked --release --target wasm32-unknown-unknown --manifest-path wasm/Cargo.toml
cp target/wasm32-unknown-unknown/release/ricemath_aero_basic_wasm.wasm wasm/js/aero-basic.wasm
cp LICENSE-MIT LICENSE-APACHE NOTICE wasm/js/
echo "build-npm: wasm/js/aero-basic.wasm, LICENSE-MIT, LICENSE-APACHE, NOTICE"
