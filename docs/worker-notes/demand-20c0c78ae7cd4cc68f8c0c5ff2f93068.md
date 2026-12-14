Implement the five remaining MATLAB slice and buffer wrappers through the C gateway.
Read the plan, provenance and existing generator before changing code; write shape tests first.
Preserve the C ABI and perform every numeric computation in the C library.
Run focused Octave tests, generator checks and the repository gate; record any blocker.
Confirmed all five exports exist; wrappers will hide scratch storage, accept vectors/counts and return column buffers. Existing Rust fixture-results output supplies expected bits without hand-written fixtures.
