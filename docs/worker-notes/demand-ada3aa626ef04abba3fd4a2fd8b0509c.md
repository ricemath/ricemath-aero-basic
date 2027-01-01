Continue the existing uncertainty implementation and resolve retained review findings.
Read repository scope and inspect README placement and link rules first.
Make only necessary corrections, then run focused Rust and packaging checks.
The full gate is reserved for factory validation under the session instructions.
Inspection: README footer is already last; propagation-method link is still relative. Started focused README/link tests with mw-test; bare file arguments were rejected, so used the cargo command form.
Focused Rust and C-page tests are building; preparing an offline crate archive to verify the README contracts in the packaged artifact as well. No numerical implementation or fixtures changed.
Changed the README propagation-method link to the full repository HTTPS URL; footer already ends correctly. Generator and bibliography checks pass. mw-test requires --full for explicit Rust targets; C page test is now pages.rs, not user_page.rs.
