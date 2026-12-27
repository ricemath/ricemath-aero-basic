#!/usr/bin/env bash
# Fetch what the offline gate needs from the repository. The tools come from the shared gate image.
set -euo pipefail
cd "$(dirname "$0")/../.."
for lock in $(git ls-files '*Cargo.lock'); do
  folder=$(dirname "$lock")
  cargo fetch --locked --manifest-path "$folder/Cargo.toml"
done
# Package downloads for the Excel add-in checks, read from this prefix by the offline gate.
JS_TOOLS="${RICEMATH_JS_TOOLS:-$HOME/.local/share/ricemath-js-tools}"
npm install --prefix "$JS_TOOLS" --no-save --package-lock=false \
  typescript@5.9.3 eslint@9.39.5 typescript-eslint@8.74.0 \
  prettier@3.10.2 @types/node@22.20.7
