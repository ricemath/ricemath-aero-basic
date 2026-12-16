# X37: lifting line asymmetric loading, sweep, nonlinear section curve

`src/` had only `lifting_line` and `elliptic_wing` (already present). `PLAN.md` defers the three
items; it does not forbid them. Built in `ricemath_aero_basic::lifting_line`; units, ranges and
examples are in the function docs. Section curves are caller input.

```text
pub fn lifting_line_asymmetric<T: Float>(wing: [T; 5], control: [T; 4], n: usize,
    work: &mut [T]) -> Result<[T; 3], Error>                       // [CL, CDi, Cl]
pub fn lifting_line_nonlinear<T: Float>(wing: [T; 4], alpha_table: &[T], cl_table: &[T],
    n: usize, work: &mut [T]) -> Result<[T; 2], Error>             // [CL, CDi]
pub fn swept_lift_slope<T: Float>(aspect_ratio: T, sweep: T, a0: T) -> Result<T, Error>
```

## Left out, with the reason

- Yawing moment: depends on the axis system and on profile terms; no source was read.
- Falling (post-stall) section curves: the solution is not unique.
- Second sweep method (Polhamus, DATCOM; Kuechemann small sweep): reduces to the same expression.
- Weissinger swept lifting line: a different method; `vlm` covers swept flat wings.
- Root re-export (`AGENTS.md` 3.1), other language bindings and `README.md` (Rust crate only).

## Reference values and sources

`tests/reference/lifting_line_x37.py` (mpmath 1.3.0, 40 digits, LU solve) writes the `.tsv`
beside it and shares no code with the crate. These are not `tests/fixtures/` rows, because a row
may not change that folder or `tools/`. The formulas come from general knowledge; no paper, book
or program code was read, so the values check the arithmetic, not the formulas.
