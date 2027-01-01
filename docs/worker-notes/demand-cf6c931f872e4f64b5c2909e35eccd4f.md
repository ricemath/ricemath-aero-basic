Check all 45 named functions for existing uncertainty forms or justified exclusions.
Add missing forms only where existing coverage does not satisfy the task.
Run focused Rust tests and relevant generated-file checks; the factory runs the full gate.
Confirmed no existing form for the 45 names. Empty CodeGraph index requires direct local reads. Implementing scalar forms and documenting list/correlation exclusions.
- 2027-01-01T01:09:18Z launcher: no commit for 61 s; 123 s elapsed. Files changed so far: docs/worker-notes/demand-cf6c931f872e4f64b5c2909e35eccd4f.md.
- 2027-01-01T01:10:19Z launcher: no commit for 60 s; 184 s elapsed. Files changed so far: docs/worker-notes/demand-cf6c931f872e4f64b5c2909e35eccd4f.md.
Generated 39 scalar/fixed-array wrappers and Monte Carlo tests. Adding the supplied checked-slope helper and running compilation next.
All 39 generated Monte Carlo tests pass, including plain-value bit checks. Four list-input functions have explicit caller-Monte-Carlo reasons. Adding two scalar solver wrappers.
Slope edge/corner tests pass. Bibliography and specs pass for generated forms. Fixed unused import; added generic caller-buffer solver forms and exact-number compliance.
Running 41 Monte Carlo cases after scalar solver additions. Updating generated number-form indexes and checking lint, bibliography and language coverage.
40/41 Monte Carlo cases passed; recovery factor 1 sat on its upper bound. Moved its example to 0.8 without changing tolerance. Adding short analytic gradients through the existing propagation helper.
Bibliography, number-form and exact-number checks pass. Strict gate Ruff found generator template formatting and executable-path issues; fixing without new exceptions. README now lists every new form.
Preserved the pre-existing uncertain_rest tests in an included submodule instead of replacing their coverage. Added f32 bit and zero-spread checks for every generated wrapper.
The 39 generated rustdoc examples pass. f32/exact cases and preserved earlier uncertainty tests are included; final focused regression and strict checks are running.
Strict Rust lint now passes. Expanded analytic treatment to short speed, temperature, viscosity and Reynolds derivatives; final focused run includes the original uncertainty tests and all affected plain modules.
Focused uncertainty suite passes 86 tests. Generated examples, bibliography, number-form indexes, language coverage and formatting pass; final analytic-gradient regression is running. Full gate remains assigned to the factory.
Completed: 41 measured forms, four explicit list-input reasons, 86 uncertainty tests, 47 focused regression tests, four no_std slope tests and 41 rustdoc examples pass. Standard/no_std Clippy and relevant generation, bibliography, fixture, language, exact-number and lint checks pass. Full gate is deferred to the factory as instructed.
