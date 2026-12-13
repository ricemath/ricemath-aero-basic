I will expand the existing Rust README from the approved plain-language catalogue.
I will preserve technical facts and use the existing source and page rules.
I will test README structure and execute its examples against their displayed output.
I will run the declared project gate and record any remaining limitation.
- 2026-12-13T23:18:58Z launcher: no commit for 60 s; 153 s elapsed. Files changed so far: docs/worker-notes/demand-4f01c3afbbba42a2a54a147819fc41b6.md, tests/readme_for_users.rs.
The structure tests fail on the original README; I am adding all 18 contracts and preserving source and validation facts.
All 24 focused tests and the page check pass; 20 extracted programs match generated output. I clarified result units and enum fields before the gate.
The full gate is running. Final review clarified caller buffers and every returned array; no source or fixture code changed.
The gate found one test helper at 81 lines against the 80-line lint limit. I extracted parsing into a helper and added malformed-block checks; rerunning the gate.
The parser now rejects unclosed Rust blocks, missing output blocks and unclosed output. The second full gate is checking the final page and tests.
The second gate passed Rust clippy and lint standard v1 with zero exceptions; the remaining language, numerical and packaging checks are running.
The full gate continues after the C smoke checks; README structure, generated output, provenance and lint checks are complete.
Language lint checks pass. The gate is now running the workspace numerical tests and then no_std, documentation and binding checks.
Workspace test compilation is still in progress with the required two-job CPU limit. No new failure has appeared.
The workspace test step has not emitted a result yet. I am waiting for the gate rather than starting another build.
Workspace tests passed the README, numerical replay and validation-report checks. The gate is continuing through binding tests and no_std validation.
All workspace tests and Rust doctests pass. The no_std test build is still running; no additional edits are needed.
no_std tests, warnings-as-errors documentation and the microcontroller build pass. The gate is now checking WebAssembly and the remaining bindings.
The gate reached the Node README test but npm could not write its default cache (EROFS). I will rerun the unchanged gate with npm_config_cache in /tmp.
The full gate is rerunning with a writable npm cache. The prior run passed through no_std, documentation, microcontroller and WebAssembly numerical checks.
The cache-adjusted gate again passes page checks, all lints and the README tests, including exact stdout comparisons for all 20 examples.
The rerun again passed no_std and WebAssembly comparisons and reached the Node README example with the temporary npm cache.
The Node README example now passes with the temporary npm cache. Python lint passes, and the gate is compiling its existing pyo3 binding.
Python binding lint passed. Its release library is still compiling; all preceding gate checks remain green.
All 100 Python layer and document tests pass. The gate is now building and testing the installed wheel.
Complete: the full gate exited 0 and ended with GATE GREEN, using npm_config_cache=/tmp/aero-pages-rust-npm-cache. All 20 README programs match their generated output; source code and fixtures were unchanged.
