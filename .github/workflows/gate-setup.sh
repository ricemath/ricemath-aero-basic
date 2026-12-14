#!/usr/bin/env bash
# Install prerequisites on the runner; tools/gate.sh remains offline.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."

sudo apt-get update
sudo apt-get install -y build-essential clang-tidy cppcheck
rustup target add thumbv7em-none-eabihf wasm32-unknown-unknown
rustup target add aarch64-unknown-linux-gnu
sudo npm install --global typescript@5.9.3
python3 -m pip install --user --break-system-packages ruff==0.17.6 pytest==9.2.0
cargo fetch --locked
if [ -f capi/Cargo.toml ]; then
  cargo fetch --locked --manifest-path capi/Cargo.toml
fi
if [ -f python/pyo3/Cargo.toml ]; then
  cargo fetch --locked --manifest-path python/pyo3/Cargo.toml
fi
