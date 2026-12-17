Plan: add release-ci.yml calling shared platform-tests, switch wheels.yml build job to platform-wheels, add .gitattributes, update tools/check_wheels_workflow.py (owner allowed).
Steps 4 and 5: no Rust test runs python or git, and C strings already use c_char::to_ne_bytes (u8). No change needed.
Step 6: no macos-13/14 runner in the workflows.
- 2026-12-17T20:37:47Z launcher: no commit for 60 s; 121 s elapsed. Files changed so far: .github/workflows/release-ci.yml, .github/workflows/wheels.yml, docs/worker-notes/demand-933e08aeb94f428fae10fa67f2dc6e82.md, tools/check_wheels_workflow.py.
- 2026-12-17T20:38:48Z launcher: no commit for 60 s; 181 s elapsed. Files changed so far: .github/workflows/release-ci.yml, .github/workflows/wheels.yml, docs/worker-notes/demand-933e08aeb94f428fae10fa67f2dc6e82.md, tools/check_wheels_workflow.py.
- 2026-12-17T20:39:48Z launcher: no commit for 60 s; 242 s elapsed. Files changed so far: .github/workflows/release-ci.yml, .github/workflows/wheels.yml, docs/worker-notes/demand-933e08aeb94f428fae10fa67f2dc6e82.md, tools/check_wheels_workflow.py.
