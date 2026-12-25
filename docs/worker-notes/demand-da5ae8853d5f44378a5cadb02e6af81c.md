start: read AGENTS.md, check go/ first for 7 airspeed fns, then others.
go: add 7 AtAltitude fns in go/airspeed.go over StandardAtmosphere; test in go/airspeed_test.go
go code+tests done (committed by snapshot). next: go coverage test + docs/go.md, then ada, wasm, excel
go done (code, test, coverage test, docs/go.md, CHANGELOG). next: wasm
wasm: adding fn 41-47 in wasm/src/lib.rs, js table, d.ts, tests, docs
wasm rust done+cargo test pass. next: js table, d.ts, mjs test, docs/wasm.md
wasm built, values got; writing README sections + wasm/tests/airspeed_altitude.mjs + gate line
wasm: docs, test, gate line done; running node tests
wasm committed. next excel
fixture_results.rs expanded += 41..47 (replay.mjs needs a line per function); then excel ts+register+json+docs+test
excel code+docs+tests pass; adding excel coverage test, then ada
excel done+committed. ada: remaining, turn budget low; trying airspeed seven only, else PARTIAL
FINAL: go, wasm, excel done and tested. Ada not started (no atmosphere/airspeed package exists; 15 fns + coverage test + docs need own run). PARTIAL.
