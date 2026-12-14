Implement the batch API with scalar lane kernels and exact scalar results.
Read the plan and module definitions to select arithmetic candidates.
Write failing batch tests first, then implement typed length checks and lane errors.
Update the specifications and required user pages, then run the project gate.
The new batch test failed on missing exports as required; implemented three scalar dispatch APIs with length checks before writes.
Clippy and page checks pass; full gate started. Optional Go, MATLAB and Excel pages are absent; no empty pages will be added.
Focused tests now pass in 0.32 seconds with direct f32/f64 to_bits checks and distinct valid lane inputs. Gate has passed page, spec, fixture and lint checks and reached workspace tests.
Candidate rationale for the launcher commit message: choose thickness (Horner polynomial and sqrt), camber (piecewise arithmetic), elliptic wing (fixed arithmetic); leave out surface (robust hypot), searches, transcendental methods and matrix solvers. docs/benchmarks.md lists every public numerical candidate separately.
Workspace tests and all 27 rustdoc examples passed, including the batch API; gate now runs the no_std host tests. New source and batch tests total 355 lines, with six new files including this required note.
No_std host tests, rustdoc with warnings denied, and the microcontroller build passed. Gate now checks WebAssembly and remaining bindings. Consolidated the changelog entries under its existing Unreleased heading.
Gate stopped at the WebAssembly README npm-pack test because the default npm cache is read-only. Rerunning the unchanged gate with npm_config_cache set to a writable temporary directory.
Strengthened fixture replay to return an actual batch lane to the oracle checks after bit comparisons. The second gate passes formatting, clippy, specs, pages and C lint with the writable npm cache.
Second gate passed workspace and no_std tests with actual batch outputs, plus microcontroller and WebAssembly builds; waiting for the npm README package test and final checks.
The npm README test now passes with a temporary cache. Gate is building the Python extension; no code failures remain. Final source and batch test count is 361 lines.
Complete: npm_config_cache=/tmp/aero-batch-npm-cache nice -n 10 tools/gate.sh exited 0 and ended GATE GREEN. Rust, no_std, microcontroller, WebAssembly, Python wheels, Perl and MATLAB checks passed; candidate rationale is ready for the launcher commit message.
