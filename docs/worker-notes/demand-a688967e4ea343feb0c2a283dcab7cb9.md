Plan: run cargo mutants on capi/src/lib.rs, then kill or document the survivors; write docs/mutants/capi-5-solve.md.
Why: the listed MISSED mutant (solve, len > bound) needs a slice of nearly isize::MAX bytes, so it looks unobservable (as in capi-2/3/4).
- next: run cargo mutants.
