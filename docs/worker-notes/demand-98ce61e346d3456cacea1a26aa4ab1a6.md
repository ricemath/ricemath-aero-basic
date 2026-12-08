# Worker notes: AERO-README-FOR-RUST-USERS
Rewrite README.md for crates.io users: crate name, intro, Install, Example, guide links, tables, Other languages, Citations.
Remove publish-state and owner lines. Add tests/readme_for_users.rs. Keep doc_examples copy in sync. Run gate.
- README rewritten via script (facts copied verbatim); doc_examples heading string updated to 'What you can calculate'. Next: test file, gate.
- added tests/readme_for_users.rs; running tests
- focused tests pass (17 doc_examples, 6 readme_for_users); running gate
- 2026-12-08T13:31:05Z launcher: no commit for 60 s; 120 s elapsed. Files changed so far: README.md, docs/worker-notes/demand-98ce61e346d3456cacea1a26aa4ab1a6.md, tests/doc_examples.rs, tests/readme_for_users.rs.
- gate exit 0, GATE GREEN. Done.
