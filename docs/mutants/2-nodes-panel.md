Previously not caught: 2; killed by this row: 2; equivalent: 0.

| Location | Mutation | Observable difference and regression test |
|---|---|---|
| `src/nodes.rs:85`, `naca4_nodes` | `t > T::ONE` to `t >= T::ONE` | The mutant rejects the documented inclusive limit `t = 1`; `thickness_upper_limit_is_inclusive_f64_and_f32` in `tests/mutants_2_nodes_panel.rs` requires successful node generation at that limit. |
| `src/panel.rs:196`, `coefficients` | `y - y0` to `y + y0` | The mutant changes the chord and both nonzero lift coefficients after a vertical translation; `vertical_translation_preserves_lift_and_pressure_f64_and_f32` in `tests/mutants_2_nodes_panel.rs` requires unchanged lift and pressures. |

Neither reported mutant is equivalent. Production source is unchanged.

The thickness test covers both trailing-edge choices, the inclusive limit, a value
below it, and the next representable value above it with an unchanged output buffer
on rejection. The translation test uses an exact dyadic diamond and shifts it by
both positive and negative offsets, preserving panel geometry exactly in both float
types; its reference is the physical invariance of lift and pressure under rigid
translation, without reproducing the chord formula. Existing node fixtures are also
replayed for both float types.
