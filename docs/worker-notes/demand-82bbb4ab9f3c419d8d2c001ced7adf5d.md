Implement the Joukowski row from its existing module contract and spec.
Write replay and mathematical property tests first; confirm missing APIs fail.
Keep changes to the row files plus this required worker record.
Run focused tests in both feature modes, then the declared project gate.
Replay and property tests written first; focused build fails on the three missing imports, as required. Implementing the documented operation order next.
Implemented all three APIs; focused tests pass (7 tests, f64/f32 replays included). Formatting the row and running the full gate next.
Full tools/gate.sh passed with GATE GREEN: fixtures, specs, formatting, clippy, default and no_std tests, doctests, docs, and thumbv7em build. Work complete; no fixture or shared-module edits.
