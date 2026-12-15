Read the repository plan and rules, then inspect the current Go port and task sources.
Add failing tests before implementing the missing NACA4, Joukowski, and bisection behavior.
Keep changes within the six Go task files plus this required worker record.
Run focused Go tests and the declared project gate; record any remaining blocker.
The task files are already present in the inherited head; compared their implementation and test coverage with the named Rust sources. Focused race tests are running; next fill the missing edge-case coverage within the row size limit.
