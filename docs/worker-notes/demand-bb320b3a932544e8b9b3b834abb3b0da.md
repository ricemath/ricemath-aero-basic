This attempt addresses the reported pyright failure in the lifting-line reference generator.
Read the repository plan and provenance rules before changing code.
Preserve numerical results; verify the focused type check and run the declared gate.
Reproduced both pyright errors before editing; converted the formatted mpmath value to str before joining. Regenerated references: numerical TSV unchanged, generator hash refreshed. Focused Rust tests and full gate are running.
All six focused Rust tests passed in 0.54 seconds, and generator ruff checks passed. Full gate passed fixture hashes, specs, Rust lint checks, and ARM64 tests; continuing through binding checks.
Pyright now reports 0 errors, 0 warnings, 0 informations. Gate passed Rust tests, doctests, documentation, no_std build, and wasm replay; awaiting remaining language checks.
Gate stopped at wasm README npm pack because the default npm cache is read-only. Rerunning the same gate with npm_config_cache in writable /tmp; no source changes needed.
- 2026-12-22T19:36:53Z launcher: no commit for 60 s; 180 s elapsed. Files changed so far: CHANGELOG.md, PLAN.md, PROVENANCE.md, README.md, docs/expansion/x37-lifting-line-asymmetric-load.md, docs/pages/functions.md, docs/worker-notes/demand-bb320b3a932544e8b9b3b834abb3b0da.md, spec/lifting_line_general.yaml, src/lib.rs, src/lifting_line_general.rs, tests/data/lifting_line_general.sha256, tests/data/lifting_line_general.tsv.
The writable npm cache resolved the gate failure. Rerun passed wasm checks and Python installed-wheel tests (96 passed); remaining language binding checks continue.
Gate passed Perl and Excel checks and reached MATLAB/Octave tests. No additional source changes; the type fix and regenerated hash remain the only functional edits.
MATLAB/Octave and XLL passed. Gate then stopped on read-only staticcheck cache; rerunning with XDG_CACHE_HOME and npm cache in /tmp while preserving the existing Go build cache.
Third gate run passed Rust, wasm, and Python source tests again with writable cache directories; continuing the full gate to verify the Go cache fix and remaining steps.
Installed-wheel, Perl, and Excel checks passed again. MATLAB/Octave checks are progressing before XLL and Go; no new code failure has appeared.
Finished: full gate exited 0 with final line GATE GREEN after redirecting npm/XDG caches to /tmp and preserving GOCACHE. Pyright reports zero errors, focused Rust tests all pass, numerical TSV unchanged, and only generator serialization typing/hash changed.
