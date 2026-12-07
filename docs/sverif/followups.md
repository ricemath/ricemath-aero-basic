KEY_TAIL: SVERIF-FIX-R2-1-PRECISION-DOC-TRUTH
TITLE: Make Precision docs match f64 intermediates
SIZE: m
DEPENDS_ON: none
TEXT:
F8; turn on tests/sverif.rs::precision_docs_match_f64_intermediates. The `# Precision` sections of naca4_thickness, naca4_surface, naca4_thickness_max and thin_naca4_fourier say that f32 inputs use f32 arithmetic with no promotion to f64, but the bodies use f64 intermediates and round once to the caller type. Correct the documentation only; do not change a computational body. Keep tests under one minute; no whole-board reads; no Petri change.
Files it may change: src/naca4.rs, src/thin_airfoil.rs, tests/doc_examples.rs, tests/sverif.rs
Pass when: `tools/gate.sh` exits 0 and its last line is `GATE GREEN`.
CRITERIA:
1. Given the rustdoc of naca4_thickness, naca4_surface, naca4_thickness_max and thin_naca4_fourier, when the `# Precision` section is read, then it states that the published coefficients or integrals are evaluated with f64 intermediates and rounded once to T (tests/sverif.rs::precision_docs_match_f64_intermediates, enabled and passing).
2. Given the other 14 numerical functions, when their docs are read, then their Precision sections are unchanged and tests/doc_examples.rs::numerical_public_docs_state_precision still passes.
3. Given the head, when src/ is compared with the base, then only `///` documentation lines differ.
