Will restore release metadata and CI workflow within the authorized paths.
Will add failing release checks first, then implement the gate step and runner setup.
Will keep citation owner fields blank and verify focused tests plus tools/gate.sh.
Existing 22 prerequisite tests passed; nine new release tests failed before implementation because Zenodo metadata was absent.
Added metadata, CI, runner setup, and isolated standard-library release checks; citation text stays unchanged.
The packet omitted the Rust action hash; used a known full stable action pin with the explicit requested toolchain.
All 31 initial focused tests passed in under one second; full gate started and passed metadata, fixtures, and spec checks.
Added edge cases for nested author ORCID, empty owner fields, invalid metadata, and CI/setup wiring before final gate verification.
First full gate exited zero with GATE GREEN. Review found the optional C API manifest absent; setup now fetches it only when present, with stubbed execution tests for both cases.
Final gate exited zero with GATE GREEN, including all 41 Node tests, Rust tests in both feature modes, lints, docs, and the embedded target build. Shell syntax and whitespace checks passed.
Finished: citation unchanged, owner fields blank, no report moved. CI downloads were not executed because network use is prohibited; setup commands were tested with local stubs. Pre-existing thin-airfoil changes relative to the dependency head were left untouched.
