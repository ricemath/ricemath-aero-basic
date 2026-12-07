# Worker notes: AERO-C-LIBRARY-6-C-API-DOCUMENT-AND-EXAMPLE

Plan: read capi/src/lib.rs, the header and tools/gate.sh; write capi/examples/example.c (C99, <=60 lines);
write docs/c-api.md with the expected-output block from a real run; add a gate step that builds the
example against the static and shared library and diffs with the block; add the README, CHANGELOG and
PLAN lines; run tools/gate.sh; commit.

- Start: reading sources.
- Wrote example.c, docs/c-api.md (placeholder block) and the gate step; clang-tidy flagged a redundant cast, fixed.
- joukowski_lift with mux=-0.1 returned an error; switched to mux=0.1 as in smoke.c; the gate now fails if the example returns nonzero.
- The gate step needs cc (require_tool, no SKIPPED, per the gate's own rule and owner rule on gate tools).
- Filled the block from the gate's diff output; one changed digit (...703 -> ...704) failed the step; put back.
- README, CHANGELOG (new ## Unreleased) and PLAN row lines added; tools/gate.sh exit 0, GATE GREEN. Done.
