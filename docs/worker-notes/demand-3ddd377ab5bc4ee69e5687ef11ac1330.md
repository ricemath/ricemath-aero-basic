# Worker notes: AERO-C-LIBRARY-6-C-API-DOCUMENT-AND-EXAMPLE

Plan: read capi/src/lib.rs, the header and tools/gate.sh; write capi/examples/example.c (C99, <=60 lines);
write docs/c-api.md with the expected-output block from a real run; add a gate step that builds the
example against the static and shared library and diffs with the block; add the README, CHANGELOG and
PLAN lines; run tools/gate.sh; commit.

- Start: reading sources.
