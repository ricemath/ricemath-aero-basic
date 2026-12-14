Reduce the existing batch API change to the 400-line implementation and test budget.
Read repository rules and the current batch implementation before editing.
Preserve scalar bit equality, typed length errors, and all existing test cases.
Run focused Rust tests and the declared project gate after the reduction.
Baseline batch tests passed (3 tests, 0.33 s); the 525-line total includes duplicated user documentation.
Consolidated three-input fixture replay and length-error assertions; reduced repeated API and user-page prose.
Kept all three APIs and test cases; shared exact bit conversion, fixture replay, and length-error assertions.
Focused tests (0.30 s), clippy, specification, and user-page checks passed; starting the complete declared gate.
The full gate has passed fixtures, specs, formatting, Rust/C/JavaScript/Python lint and is running the workspace suites.
Gate reached WebAssembly replay (2,896 equal-bit rows), then npm failed on its read-only cache; rerunning with a temporary cache.
