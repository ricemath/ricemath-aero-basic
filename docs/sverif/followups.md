KEY_TAIL: SVERIF-FIX-1-DENSE-DIMENSIONS
TITLE: Reject unrepresentable dense dimensions
SIZE: m
DEPENDS_ON: none
TEXT:
F1; turn on tests/sverif.rs::dense_dimension_does_not_panic. May change src/linalg.rs and tests/sverif.rs only; validate addition and multiplication before arithmetic or storage access.
Keep tests under one minute; no whole-board reads; no Petri change.
Pass when: `tools/gate.sh` exits 0 and its last line is `GATE GREEN`.
CRITERIA:
1. Given usize boundary dimensions and empty f32/f64 buffers, when solve_dense runs in debug and release, then it returns InvalidInput without panic (tests/sverif.rs::dense_dimension_does_not_panic).
2. Given valid one-equation and pivoted systems, when solve_dense runs, then retained independent replay bounds pass with no allocation (tests/linalg.rs).

KEY_TAIL: SVERIF-FIX-2-NACA4-PRECISION
TITLE: Make NACA geometry finite and honor f32 rounding
SIZE: m
DEPENDS_ON: none
TEXT:
F2, F3; turn on tests/sverif.rs::tiny_camber_does_not_return_nonfinite_ok and thickness_f32_rounds_once. May change src/naca4.rs, src/nodes.rs, tests/naca4.rs, tests/nodes.rs and tests/sverif.rs only. Follow D45 for published coefficients; keep general algorithms in caller type and preserve fixture rules.
Keep tests under one minute; no whole-board reads; no Petri change.
Pass when: `tools/gate.sh` exits 0 and its last line is `GATE GREEN`.
CRITERIA:
1. Given valid tiny positive p, when mean line and dependent geometry are evaluated, then representable outputs satisfy the defining formula and nonrepresentable results return NotFinite (tests/sverif.rs::tiny_camber_does_not_return_nonfinite_ok).
2. Given target-rounded f32 inputs, when published NACA thickness coefficients are evaluated, then f64 intermediates round once and both ignored witnesses are enabled and pass (tests/sverif.rs::thickness_f32_rounds_once).

KEY_TAIL: SVERIF-FIX-3-PUBLIC-DOCS
TITLE: Document precision and shared public item examples
SIZE: m
DEPENDS_ON: none
TEXT:
F4. No ignored numerical test to enable. May change public item docs in src/*.rs and tests/doc_examples.rs only. Classify existing precision behavior honestly; do not change computational bodies or fabricate citations/locators.
Keep tests under one minute; no whole-board reads; no Petri change.
Pass when: `tools/gate.sh` exits 0 and its last line is `GATE GREEN`.
CRITERIA:
1. Given each numerical public function, when its docs are read, then the f32 evaluation policy, units and valid range are explicit (tests/doc_examples.rs).
2. Given Float, Error, TrailingEdge and VERSION, when doctests run, then suitable examples compile and provenance either names a read source or explicitly records missing/inapplicable provenance (tests/doc_examples.rs).

KEY_TAIL: SVERIF-FIX-4-C-ROUTE-TESTS
TITLE: Check present C exports against independent routes
SIZE: m
DEPENDS_ON: none
TEXT:
F5. No ignored numerical test to enable. May change capi/src/lib.rs test module and tests/sverif.rs only. Limits: tests only. Reuse generated independent references and test all present exports; exclude absent future bindings.
Keep tests under one minute; no whole-board reads; no Petri change.
Pass when: `tools/gate.sh` exits 0 and its last line is `GATE GREEN`.
CRITERIA:
1. Given all 18 present C export pairs, when independent O/X rows are replayed, then both types satisfy route bounds and preserve output order (capi/src/lib.rs tests).
2. Given core error witnesses and kind/name/version exports, when C calls run, then InvalidInput, NotFinite, Singular and justified NotConverged mappings, details and unchanged failure outputs are asserted (capi/src/lib.rs tests).

KEY_TAIL: SVERIF-FIX-5-INDEPENDENT-EDGES
TITLE: Complete skipped boundary and property evidence
SIZE: m
DEPENDS_ON: none
TEXT:
F6; address every SKIPPED table entry in docs/sverif/report.md, including upstream availability without forbidden source access. No ignored C-grade test to enable. May change tests/sverif.rs, tools/sverif/fresh_points.py, tests/sverif/generated/fresh_points.tsv and docs/sverif/report.md only. Limits: tests only. Keep protected fixtures/helpers/oracle unchanged and retain every passing probe.
Keep tests under one minute; no whole-board reads; no Petri change.
Pass when: `tools/gate.sh` exits 0 and its last line is `GATE GREEN`.
CRITERIA:
1. Given every scalar/slice input and both float types, when generated special-value, adjacent-boundary, count, error-order and buffer checks run, then all D3 protocols have independent expectations or explicit justified unavailability (tests/sverif.rs).
2. Given the skipped D4 protocols, when independent residuals, pressure integration and three-level convergence checks run, then each statement has observable evidence within independently justified bounds; each new test takes under five seconds (tests/sverif.rs).

KEY_TAIL: SVERIF-FIX-6-THIN-F64-BOUND
TITLE: Resolve fresh thin-airfoil bound misses
SIZE: m
DEPENDS_ON: none
TEXT:
F7; turn on tests/sverif.rs::thin_f64_fresh_bound. May change src/thin_airfoil.rs, tests/thin_airfoil.rs and tests/sverif.rs only. Investigate the closed-form and libm rounding difference without widening bounds or altering protected fixtures/helpers/oracle. If the correct method cannot meet the bound, escalate the function, cases h70/h71 index 0, measured error/bound ratio and method under PLAN fixture rules.
Keep tests under one minute; no whole-board reads; no Petri change.
Pass when: `tools/gate.sh` exits 0 and its last line is `GATE GREEN`.
CRITERIA:
1. Given the two fresh p=0.06 f64 alpha_l0 references, when thin_naca4 runs, then the enabled ignored witness meets unchanged O/X bounds (tests/sverif.rs::thin_f64_fresh_bound).
2. Given all retained f32/f64 thin-airfoil rows and high Fourier orders, when tests run, then all existing checks pass and no protected reference changes (tests/thin_airfoil.rs).
