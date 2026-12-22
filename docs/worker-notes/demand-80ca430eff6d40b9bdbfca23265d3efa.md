I will check the merged workflow implementation against the pinned template and task criteria.
I will preserve the existing wheel replay and publish job and keep changes within the authorized paths.
I will run focused checks and the project gate, then record the result and any limits.
Template evidence matches all three pinned workflow copies. The focused C workflow tests pass. Next: add regression coverage for the missing guide and stale pilot workflow, then finish the portability skip message.
New regression tests failed on the missing guide and unfinished pilot workflow. Added the adapted guide, removed only the stale task-owned .new file, and made the oracle test report missing Python/mpmath explicitly while failing other generator errors.
Focused platform regressions pass (4/4), and the wheel publish job is byte-for-byte identical to the original. The gate has passed workflow checks, Clippy, ARM64 batch checks and C smoke checks; waiting for the remaining language checks.
