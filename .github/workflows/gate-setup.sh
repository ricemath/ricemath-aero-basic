#!/usr/bin/env bash
# Install prerequisites on the runner; tools/gate.sh remains offline.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."

sudo apt-get update
sudo apt-get install -y build-essential clang-tidy cppcheck gnat gprbuild libaunit-dev gnucobol gfortran fortran-fpm openjdk-22-jdk-headless dotnet-sdk-10.0
# gnatformat, gnatcheck and gnatprove come from Alire: alr toolchain --select and alr install.
alr install gnatformat gnatprove gnatcheck
rustup target add thumbv7em-none-eabihf wasm32-unknown-unknown
rustup target add aarch64-unknown-linux-gnu
sudo npm install --global typescript@5.9.3
JS_TOOLS="${RICEMATH_JS_TOOLS:-$HOME/.local/share/ricemath-js-tools}"
npm install --prefix "$JS_TOOLS" --no-save --package-lock=false \
  typescript@5.9.3 eslint@9.39.5 typescript-eslint@8.74.0 \
  prettier@3.10.2 @types/node@22.20.7
python3 -m pip install --user --break-system-packages ruff==0.17.6 pytest==9.2.0
cargo fetch --locked
if [ -f capi/Cargo.toml ]; then
  cargo fetch --locked --manifest-path capi/Cargo.toml
fi
if [ -f python/pyo3/Cargo.toml ]; then
  cargo fetch --locked --manifest-path python/pyo3/Cargo.toml
fi
