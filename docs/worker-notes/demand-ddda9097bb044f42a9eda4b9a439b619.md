Read the repository plan and binding requirements before making changes.
Check the existing Java API, tests, user page, and required Java tools.
Implement missing binding behavior within the task scope and validate with focused tests and the project gate.
Java 25 is available; the Java directory is absent. Subsequent commands failed before execution with sandbox mount errors; checking whether execution can resume.
The initial test failed with the absent API. Added all header wrappers, typed records, confined call memory, loader fallbacks and structured errors; running focused compilation and binding checks.
Focused compilation found the expected FFM restricted-call warnings; annotated only the three native boundaries with reasons. Added replay for both float precisions, route O/X bounds, reference errors and boundary-layer references.
