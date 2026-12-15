#!/bin/bash
# Local check helper for the Excel add-in row.
export PATH="$HOME/.local/share/ricemath-js-tools/node_modules/.bin:$PATH"
cd "$(dirname "$0")/../.."
node excel/tools/addin.mjs functions-json && grep -c '"id"' excel/generated/functions.json
prettier --config excel/package.json --write excel >/dev/null
node excel/tools/addin.mjs functions-json --check && node excel/tools/addin.mjs check-manifest
node --experimental-strip-types --test excel/tests/addin.test.ts 2>&1 | tail -25
tsc -p excel/tsconfig.json --noEmit
eslint --config excel/eslint.config.mjs --max-warnings 0 excel/src excel/tests
node excel/tools/addin.mjs build target/excel/dist && find target/excel/dist -type f
