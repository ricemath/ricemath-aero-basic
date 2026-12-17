Plan: add release-ci.yml calling shared platform-tests, switch wheels.yml build job to platform-wheels, add .gitattributes, update tools/check_wheels_workflow.py (owner allowed).
Steps 4 and 5: no Rust test runs python or git, and C strings already use c_char::to_ne_bytes (u8). No change needed.
Step 6: no macos-13/14 runner in the workflows.
