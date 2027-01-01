Repair the reported Pyright call error in the uncertainty generator.
Keep the work packet and generated Rust behavior unchanged.
Check generator freshness, Python lint/type checks, and focused Rust uncertainty tests.
The full project gate is reserved for factory checks by the task instructions.
Reproduced both Pyright errors at the starred render call; replaced it with explicit module/function unpacking. The empty CodeGraph index required direct source inspection. Generated test length is advisory; retain its coverage.
Pyright now reports zero errors; Ruff passes; generator --check reports 39 forms with no stale files. mw-test incorrectly passed Python filenames to cargo, so the focused Rust test is running directly with offline locked dependencies and two jobs.
Ruff formatting and whitespace checks pass. The focused uncertainty suite has passed its completed Monte Carlo and bit-preservation cases; waiting for NACA 6-series cases to finish.
Complete: explicit argument unpacking clears both reported Pyright errors; generator freshness, Ruff lint/format, and git diff --check pass. Direct cargo test --offline --locked -j 2 --test uncertain_rest passed all 86 tests in 32.30 seconds. Full gate deferred to the factory as required; advisory test-line count retained to preserve coverage.
