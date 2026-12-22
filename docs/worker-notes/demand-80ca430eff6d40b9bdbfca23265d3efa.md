I will check the merged workflow implementation against the pinned template and task criteria.
I will preserve the existing wheel replay and publish job and keep changes within the authorized paths.
I will run focused checks and the project gate, then record the result and any limits.
Template evidence matches all three pinned workflow copies. The focused C workflow tests pass. Next: add regression coverage for the missing guide and stale pilot workflow, then finish the portability skip message.
New regression tests failed on the missing guide and unfinished pilot workflow. Added the adapted guide, removed only the stale task-owned .new file, and made the oracle test report missing Python/mpmath explicitly while failing other generator errors.
Focused platform regressions pass (4/4), and the wheel publish job is byte-for-byte identical to the original. The gate has passed workflow checks, Clippy, ARM64 batch checks and C smoke checks; waiting for the remaining language checks.
The oracle test passes normally and with PATH excluding python3; the latter prints the required SKIP reason. No existing wheel assertions were weakened, and the deleted wheels_manylinux.rs stays deleted; replacement coverage is in gate-prerequisites.mjs.
All 61 Node gate-prerequisite tests pass, including the four new platform checks. Full workspace Rust tests and doctests pass. The gate is continuing through no_std and binding checks; no further source changes are needed so far.
The gate stopped at the wasm README npm-pack test because the default npm cache is read-only. I will rerun with npm_config_cache in the writable temporary directory; no source change is needed.
- 2026-12-22T18:30:20Z launcher: no commit for 60 s; 272 s elapsed. Files changed so far: .github/workflows/gate-prerequisites.mjs, .github/workflows/wheels.yml.new, docs/ci-template.md, docs/perl.md, docs/worker-notes/demand-80ca430eff6d40b9bdbfca23265d3efa.md, perl/Makefile.PL, perl/lib/Math/RiceMath/AeroBasic.pm, perl/t/01-smoke.t, perl/t/21-dist.t, tests/x38_boundary_layer_oracle.rs.
The second gate run passes all 61 prerequisite checks and the wasm npm-pack tests with a writable npm cache. It is now building the Python binding; the original failure was only the cache location.
Python binding Clippy and release builds pass. All 103 Python package tests pass. The gate is building and testing the installed wheel next.
The installed Python wheel passes 96 tests. Perl and R checks pass. The gate is continuing through Excel and the remaining language checks.
Excel lint and all 21 Node tests pass. MATLAB lint and the reported Octave suites pass. The second gate run continues without a new failure.
MATLAB replay completed with zero differences. The Windows XLL build and Wine harness pass with zero failures. The gate has reached Go checks.
The second gate stopped in staticcheck because its default cache is read-only. I will rerun with XDG_CACHE_HOME and Go lint caches in the writable temporary directory, as well as the npm cache.
The final gate rerun uses only writable temporary caches. No workflow, library, fixture or task-plan change was needed for either cache failure.
The third gate run passes Rust, no_std and WebAssembly again. Binding checks continue with temporary caches and no additional edits.
Python package and installed-wheel checks pass again. Perl packaging and later bindings continue; the source changes remain limited to the guide, regressions, stale workflow cleanup and Python SKIP reporting.
Excel passes again, and the gate is completing MATLAB/Octave and XLL before the Go cache check. No new failure has appeared in the third run.
MATLAB and XLL pass again. Go static analysis is now using the redirected writable caches; waiting for completion.
Go lint reports zero issues, and race-detector tests pass. The gate is now checking Go cross builds; temporary cache redirection resolved the prior failure.
Go cross builds pass. Ada build, format, lint and SPARK proof checks reached the AUnit suite. Waiting for the final gate result.
Final: tools/gate.sh exited 0 with last line GATE GREEN. Command environment: npm_config_cache=$TMPDIR/aero-platform-npm-cache XDG_CACHE_HOME=$TMPDIR/aero-platform-cache STATICCHECK_CACHE=$TMPDIR/aero-platform-cache/staticcheck GOLANGCI_LINT_CACHE=$TMPDIR/aero-platform-cache/golangci-lint. All task changes and acceptance checks are complete; no publish, push or tag was run.
