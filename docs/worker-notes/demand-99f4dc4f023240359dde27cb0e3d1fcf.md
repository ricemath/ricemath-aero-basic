Will document the 16 named public functions using the repository specs and implementation.
Keep existing summaries, signatures, behavior, fixtures, and tests unchanged.
Add short usage, error, runnable example, and related-function sections.
Validate with doctests, a documentation build, and the declared project gate.
Read all eight module specs and public implementations; root exports already cover all 16 functions. Next: add concise sections and root-path doctests without changing executable Rust.
- 2026-12-04T17:48:25Z launcher: no commit for 60 s; 121 s elapsed. Files changed so far: docs/worker-notes/demand-99f4dc4f023240359dde27cb0e3d1fcf.md.
Added all required sections and root imports. Clarified propagated matrix errors and checked the panel chord normalization against its implementation; doctests are running.
Focused cargo doctests passed: 19/19. Checking rustdoc with warnings denied and running the complete project gate; no executable code was intentionally changed.
The strict documentation build found redundant explicit targets and ambiguous function/module links; simplified and disambiguated the links, then the build passed with warnings denied.
Finished: all 16 functions have the four ordered sections, root-path doctests, and at most eight Usage lines. The full gate ended GATE GREEN, including std/no_std tests, doctests, strict rustdoc, and the microcontroller build; executable Rust, test files, and fixtures are unchanged.
