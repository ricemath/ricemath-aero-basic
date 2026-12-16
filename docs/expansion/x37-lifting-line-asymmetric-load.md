# X37: lifting line asymmetric loading, sweep, nonlinear section curve

`lifting_line` and `elliptic_wing` were already present; `PLAN.md` defers the three items, it does
not forbid them. Built in `ricemath_aero_basic::lifting_line` (units and ranges in the docs):

```text
pub fn lifting_line_asymmetric<T: Float>(wing: [T; 5], control: [T; 4], n: usize,
    work: &mut [T]) -> Result<[T; 3], Error>                       // [CL, CDi, Cl]
pub fn lifting_line_nonlinear<T: Float>(wing: [T; 4], alpha_table: &[T], cl_table: &[T],
    n: usize, work: &mut [T]) -> Result<[T; 2], Error>             // [CL, CDi]
pub fn swept_lift_slope<T: Float>(aspect_ratio: T, sweep: T, a0: T) -> Result<T, Error>
```

Left out: yawing moment (axis system and profile terms; no source read); falling section curves
(solution not unique); other sweep methods (Polhamus, DATCOM, Kuechemann small sweep reduce to the
same expression); Weissinger (another method; `vlm` covers swept flat wings); root re-export
(`AGENTS.md` 3.1), other bindings and `README.md` (Rust crate only).

Reference values: `tests/reference/lifting_line_x37.py` (mpmath 1.3.0, 40 digits) writes the `.tsv`
and shares no code with the crate. They are not `tests/fixtures/` rows because a row may not change
that folder or `tools/`. The formulas come from general knowledge; no paper, book or program code
was read, so the values check the arithmetic, not the formulas.
