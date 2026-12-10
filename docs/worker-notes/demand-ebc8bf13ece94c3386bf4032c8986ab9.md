# Worker notes demand-ebc8bf13
- Plan: add top-level env RUSTUP_TOOLCHAIN: 1.100.1 to .github/workflows/npm.yml before permissions:.
- Checker tools/check_npm_workflow.py has no rule an env block breaks; no other file changed.
- 2026-12-10T04:06:05Z launcher: no commit for 60 s; 90 s elapsed. Files changed so far: .github/workflows/npm.yml, docs/worker-notes/demand-ebc8bf13ece94c3386bf4032c8986ab9.md.
- Added top-level env RUSTUP_TOOLCHAIN: 1.100.1 to npm.yml; checker passes unchanged; gate GREEN.
