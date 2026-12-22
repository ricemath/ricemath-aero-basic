Read the repository plan and binding requirements before making changes.
Check the existing Java API, tests, user page, and required Java tools.
Implement missing binding behavior within the task scope and validate with focused tests and the project gate.
Java 25 is available; the Java directory is absent. Subsequent commands failed before execution with sandbox mount errors; checking whether execution can resume.
The initial test failed with the absent API. Added all header wrappers, typed records, confined call memory, loader fallbacks and structured errors; running focused compilation and binding checks.
Focused compilation found the expected FFM restricted-call warnings; annotated only the three native boundaries with reasons. Added replay for both float precisions, route O/X bounds, reference errors and boundary-layer references.
- 2026-12-22T17:29:03Z launcher: no commit for 60 s; 271 s elapsed. Files changed so far: docs/worker-notes/demand-ddda9097bb044f42a9eda4b9a439b619.md, java/src/main/java/com/ricemath/aerobasic/AeroBasic.java, java/src/main/java/com/ricemath/aerobasic/AeroBasicException.java, java/src/main/java/com/ricemath/aerobasic/package-info.java, java/src/test/java/com/ricemath/aerobasic/BindingTest.java, java/src/test/java/com/ricemath/aerobasic/ReplayTest.java.
Focused header coverage and four-thread tests passed; both precisions passed 2934 reference rows. Added the complete Java page, shared language links and required gate steps; checking documentation and remaining C-only functions next.
User-page checks, strict compilation and warning-free Javadoc pass. Added live C comparisons for the six functions without reference rows and stronger error-detail and unchanged-array checks. The full gate is running.
