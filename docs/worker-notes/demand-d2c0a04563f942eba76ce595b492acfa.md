Task: clear the cast_possible_truncation exception in src/float.rs without changing results.
Read PLAN.md and repository rules before implementation; inspect the conversion and baseline.
Preserve the public API and arithmetic order, shrink only the matching lint baseline entry.
Validate with focused conversion tests, clippy, lint checks, and the declared project gate.
Initial workspace clippy passed with the one documented cast exception; removing it exposes the targeted failure. Implement explicit integer rounding, since no checked primitive float narrowing conversion is available and new libm calls are forbidden.
