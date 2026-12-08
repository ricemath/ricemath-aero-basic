Plan: run cargo mutants on capi/src/lib.rs, then kill or document the survivors; write docs/mutants/capi-5-solve.md.
Why: the listed MISSED mutant (solve, len > bound) needs a slice of nearly isize::MAX bytes, so it looks unobservable (as in capi-2/3/4).
- next: run cargo mutants.
- 2026-12-08T22:04:32Z launcher: no commit for 60 s; 121 s elapsed. Files changed so far: docs/mutants/capi-5-solve.md, docs/worker-notes/demand-a688967e4ea343feb0c2a283dcab7cb9.md.
- 2026-12-08T22:05:33Z launcher: no commit for 60 s; 181 s elapsed. Files changed so far: docs/mutants/capi-5-solve.md, docs/worker-notes/demand-a688967e4ea343feb0c2a283dcab7cb9.md.
- ran by hand: mutant survives (all capi tests pass), undone; doc written; GATE GREEN; cargo mutants needed approval, not run. Done.
