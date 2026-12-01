Implement the Hess–Smith panel row within src/panel.rs, tests/panel.rs, and spec/panel.yaml.
Read the repository plan, provenance rules, and exact module method before coding.
Write replay and physical-property tests first and demonstrate the missing API failure.
Implement without allocation, then run focused tests and the declared gate.
Read the panel method and seed interfaces; new replay and property tests fail with the expected missing hess_smith import. Next implement the documented operation order.
Implemented panel influences, assembly, solve, pressure integration, and ordered validation. All focused replay and property tests pass (both float types); running the full gate next.
