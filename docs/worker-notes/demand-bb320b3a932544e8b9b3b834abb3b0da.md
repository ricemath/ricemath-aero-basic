This attempt addresses the reported pyright failure in the lifting-line reference generator.
Read the repository plan and provenance rules before changing code.
Preserve numerical results; verify the focused type check and run the declared gate.
Reproduced both pyright errors before editing; converted the formatted mpmath value to str before joining. Regenerated references: numerical TSV unchanged, generator hash refreshed. Focused Rust tests and full gate are running.
All six focused Rust tests passed in 0.54 seconds, and generator ruff checks passed. Full gate passed fixture hashes, specs, Rust lint checks, and ARM64 tests; continuing through binding checks.
Pyright now reports 0 errors, 0 warnings, 0 informations. Gate passed Rust tests, doctests, documentation, no_std build, and wasm replay; awaiting remaining language checks.
Gate stopped at wasm README npm pack because the default npm cache is read-only. Rerunning the same gate with npm_config_cache in writable /tmp; no source changes needed.
