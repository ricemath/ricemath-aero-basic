Read the project rules and existing guide structure before editing.
Add up to six missing task guides and an index with question-to-function links.
Keep examples paired with Rust tests; verify repository links and run the project gate.
Found five existing guides; only the dense-solve task group is missing. Added coverage and link checks before writing the page.
The new coverage test failed because the index was absent. Wrote the dense-solve guide, six-page index and exact executable example; fixed README navigation.
All links and example bodies passed. Coverage check initially included the new index navigation as a task; narrowed it to README task bullets and added dense-solve error checks.
Focused tests: 15 passed in 0.02 seconds. Gate found two core-versus-std lint errors in new test signatures; corrected them and rerunning the gate.
Gate lint checks and standard-mode tests pass. The gate is now checking no_std tests, rustdoc and the microcontroller build.
Complete: all six README task groups have guides and index question mappings; README and guide links resolve, all 15 documentation tests pass, and tools/gate.sh ended GATE GREEN.
