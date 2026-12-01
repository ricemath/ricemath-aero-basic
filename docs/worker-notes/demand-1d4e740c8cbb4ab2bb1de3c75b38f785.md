# Worker notes, AERO-THIN-AIRFOIL
- Plan: fix the retained review finding (clippy: `100_000` without backticks in a doc comment of src/thin_airfoil.rs), then run tools/gate.sh and the focused tests.
- Why: the gate exits 101; the rest of the implementation is already committed.
- 1: read src/thin_airfoil.rs; next: add the backticks.
