start: read AGENTS.md, check go/ada/wasm/excel for 4 _u airspeed functions, add missing with tests
go: using Propagate+Inputs from go/uncertain*.go; plan airspeed_uncertain.go
go done (airspeed_uncertain.go + test pass); next wasm, ada, excel, docs
wasm: SHAPES+apply arms added in wasm/src/measured.rs; next build check, JS test, ada, excel, docs
wasm done+committed (node test pass)
excel: generator extended to functions_air.ts, 4 _u added+registered, functions.json regen; now docs/excel.md sections + other docs + ada
excel done+committed; next ada, then docs pages (functions.md, go/ada/wasm pages, CHANGELOG)
ada: already has 4 Measured forms+test; no change. next docs
docs done (functions.md, go.md, wasm.md, ada.md, excel.md, CHANGELOG); next run focused checks and commit
final: focused checks green (go test, wasm lib+node, excel tests, tsc, check_pages/specs/fixtures). committing
