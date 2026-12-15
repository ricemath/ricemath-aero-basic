Read the repository plan and rules, then inspect the current Go port and task sources.
Add failing tests before implementing the missing NACA4, Joukowski, and bisection behavior.
Keep changes within the six Go task files plus this required worker record.
Run focused Go tests and the declared project gate; record any remaining blocker.
The task files are already present in the inherited head; compared their implementation and test coverage with the named Rust sources. Focused race tests are running; next fill the missing edge-case coverage within the row size limit.
Inherited Go race tests passed, including all 928 fixture rows per type. Added the omitted NACA continuity and normal-distance properties; expanding the chord grid and narrowing boundaries. An initial edit used the wrong working directory and changed no files; reapplied it from the checkout root.
Expanded exact NaN payload assertions, both signs for all narrowing classes, 64 samples on both sides of the normal boundary, subnormal ties, and overflow ties. The full gate has passed its prerequisite, Rust lint, fixture-integrity, and C smoke stages and is still running.
Focused expanded tests pass: replay 0.79 seconds and full chord grid 0.18 seconds. The packet requests a thin-airfoil test whose function is absent and whose implementation is outside the six permitted files; preparing a concrete scope question after preserving the applicable test improvements.
