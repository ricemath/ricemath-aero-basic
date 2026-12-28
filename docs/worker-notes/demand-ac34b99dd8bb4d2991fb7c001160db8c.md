Read the required plan and located the current dependency claims.
The Rust crate uses ricemath-core for measured values and uncertainty propagation.
I will update only current Rust crate claims, preserving other-language and historical statements.
I will run focused documentation/source checks and relevant gate steps without running the full gate.
The first edit attempt had a quoting error and wrote no source changes; the corrected edit is now in README.md and src/lib.rs.
I am checking the exact diff, existing docs-focused test commands, and whether any release-history text was touched.
Focused checks passed: rustfmt, all 146 doctests, README link test, and dependency-claim/manifest comparison.
The full tools/gate.sh was not run per the packet's time-budget instruction; I am recording the final scope and status.
