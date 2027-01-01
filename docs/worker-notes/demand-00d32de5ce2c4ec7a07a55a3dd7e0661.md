Will inspect Excel nonlinear lifting-line and XLL version bindings.
Will implement missing bindings or document an existing name or technical limit.
Will run focused language, coverage, page and generator checks; factory runs full gate.
Excel has an explicit callback limitation in its coverage test and docs; XLL has no version export. Added the XLL version regression test first.
Excel regression fails on the base as expected: missing coverage row. Built the Windows C library and baseline XLL to prove the version regression fails before implementation.
Implemented VERSION with thread-local counted text and documented it. Coverage generator removed exactly the two task names; Excel tests pass. Running XLL runtime, page, generator and lint checks.
