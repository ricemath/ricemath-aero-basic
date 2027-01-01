Will inspect Excel nonlinear lifting-line and XLL version bindings.
Will implement missing bindings or document an existing name or technical limit.
Will run focused language, coverage, page and generator checks; factory runs full gate.
Excel has an explicit callback limitation in its coverage test and docs; XLL has no version export. Added the XLL version regression test first.
Excel regression fails on the base as expected: missing coverage row. Built the Windows C library and baseline XLL to prove the version regression fails before implementation.
Implemented VERSION with thread-local counted text and documented it. Coverage generator removed exactly the two task names; Excel tests pass. Running XLL runtime, page, generator and lint checks.
Generators, page check, coverage checker self-test, strict C compilation, ESLint and C static checks pass. The first updated XLL run used a stale harness; rebuilding its shared registration metadata fixes that test setup mismatch.
Focused VERSION run passes. Full XLL replay found that reusing own_cases twice changes its coercion counters; replaced that reuse with isolated numeric and error calls. Rebuilding and rerunning.
Full XLL harness passes: 111 registrations, zero failures, zero replay differences. Page checks, all generator checks and exact base comparison pass; each gap list loses only its assigned function. Final focused worker-runner test and diff check remain; full gate is reserved for factory.
Finished all task changes. Focused Node tests, complete XLL harness, C/TypeScript lint, formatting, page and generator checks pass. Full tools/gate.sh intentionally not run under session rules; factory verifies criterion 4.
