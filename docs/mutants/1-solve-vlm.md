Previously uncaught: 14; killed by this row: 11; equivalent: 3.

The locations below use current function names and expressions because line numbers
have moved since the original mutation run.

| Location | Mutation | Reason |
|---|---|---|
| `solve::bisect`, initial bracket, `fa < ZERO` | `<` to `<=` | The earlier `fa == ZERO` return excludes both signed zeros, and comparisons with NaN remain false. |
| `solve::bisect`, initial bracket, `fb > ZERO` | `>` to `>=` | The earlier `fb == ZERO` return excludes both signed zeros, and comparisons with NaN remain false. |
| `joukowski::joukowski_lift`, upper search bound, `3 * FRAC_PI_2` | `*` to `+` | Both bounds bracket the same leading-edge stationary point and bisection terminates at that point rather than at the supplied bound. |

The regression tests exercise these other mutations:

| Location | Mutation | Test and observable outcome |
|---|---|---|
| `linalg::eliminate`, `v > best` | `>` to `>=` | `equal_pivot_magnitudes_keep_the_first_row` checks the retained first row and the exact solution in the caller's buffer. |
| `naca4::camber`, `x < p` | `<` to `<=` | `naca4_branch_point_uses_the_trailing_segment` checks finite exact camber and zero slope when the unused leading-branch denominator would underflow. |
| `naca5::mean_line`, `x < m` | `<` to `<=` | `naca5_branch_point_has_the_trailing_segment_slope` checks identical slope bits at the join and on the linear trailing segment. |
| `solve::bisect`, residual tie, `fa.abs() <= fb.abs()` | `<=` to `>` | `adjacent_endpoints_with_equal_residuals_choose_low` checks the lower endpoint's bits and exactly two evaluations. |
| `solve::bisect`, `fm < ZERO` | `<` to `<=` | `exact_midpoint_stops_after_three_evaluations` checks exact-root termination after three evaluations. |
| `solve::bisect`, `fm > ZERO` | `>` to `>=` | `exact_midpoint_stops_after_three_evaluations` checks exact-root termination after three evaluations. |
| `vlm::check`, workspace limit | `<` to `>` | `workspace_validation_at_the_exact_limit` checks acceptance at and above the limit and rejection one slot below it. |
| `vlm::check`, `n * (n + 1)` | outer `*` to `+` | `workspace_validation_at_the_exact_limit` rejects five slots for two strips, which require six. |
| `vlm::check`, `n * (n + 1)` | outer `*` to `/` | `workspace_validation_at_the_exact_limit` rejects five slots for two strips, which require six. |
| `vlm::check`, `n * (n + 1)` | inner `+` to `*` | `workspace_validation_at_the_exact_limit` rejects five slots for two strips, which require six. |
| `vlm::check`, `n * (n + 1)` | inner `+` to `-` | `workspace_validation_at_the_exact_limit` rejects five slots for two strips, which require six. |

Integration tests are in `tests/mutants_1_solve_vlm.rs`; private-function tests
are inside the `#[cfg(test)]` modules of `src/solve.rs` and `src/vlm.rs`.
The VLM helper tests check its own validation contract: the public solver also
has a checked slice access that independently rejects insufficient workspace.

Validation: cargo-mutants 27.1.0, filtered to the exact 14 listed mutations,
reported **11 caught, 3 missed, no timeouts**; the three missed mutations are
listed in the equivalence table above. The focused run used the full Rust test
suite, including doctests. `tools/gate.sh` exited 0 with `GATE GREEN`; the five
new integration tests together took 0.10 seconds in the focused cargo test run.

The unfiltered 631-mutation sweep was started but has not completed. Its command
wrapper exited on interruption while the mutation worker retained its output
lock, so the subsequent `--iterate --cargo-test-arg=--tests` run is waiting for
that lock. A completed unfiltered rerun remains outstanding; no claim of full
631-mutation verification is made here.
