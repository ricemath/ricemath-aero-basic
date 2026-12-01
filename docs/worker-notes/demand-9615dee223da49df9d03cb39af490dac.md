Implement the Hess–Smith panel row within src/panel.rs, tests/panel.rs, and spec/panel.yaml.
Read the repository plan, provenance rules, and exact module method before coding.
Write replay and physical-property tests first and demonstrate the missing API failure.
Implement without allocation, then run focused tests and the declared gate.
Read the panel method and seed interfaces; new replay and property tests fail with the expected missing hess_smith import. Next implement the documented operation order.
Implemented panel influences, assembly, solve, pressure integration, and ordered validation. All focused replay and property tests pass (both float types); running the full gate next.
The full gate reached GATE GREEN, including no_std host tests and microcontroller build. Final review aligned property nodes with sine-squared spacing and added overflow-result and surplus-work checks; rerunning the gate after these changes.
Completed: all six panel tests pass, replay counts are 56 rows and 4 errors for each float type, and the final gate exits 0 with GATE GREEN. Fixtures and protected seed files were not edited; spec status is implemented.
