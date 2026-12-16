# X37: lifting line asymmetric loading, sweep, nonlinear section curve

Checked on 2026-12-15. A search of `src/` found only `lifting_line` and `elliptic_wing` (straight,
symmetric, linear section curve). `PLAN.md` records asymmetric loading, sweep corrections and a
nonlinear section curve as "later": deferred, not forbidden.

## Built (`src/lifting_line.rs`, path `ricemath_aero_basic::lifting_line`)

```text
pub fn lifting_line_asymmetric<T: Float>(wing: [T; 5], control: [T; 4], n: usize,
    work: &mut [T]) -> Result<[T; 3], Error>                       // [CL, CDi, Cl]
pub fn lifting_line_nonlinear<T: Float>(wing: [T; 4], alpha_table: &[T], cl_table: &[T],
    n: usize, work: &mut [T]) -> Result<[T; 2], Error>             // [CL, CDi]
pub fn swept_lift_slope<T: Float>(aspect_ratio: T, sweep: T, a0: T) -> Result<T, Error>
```

- `wing` is `[aspect_ratio, taper, alpha_root, washout, a0]`; the nonlinear function has no `a0`.
- `control` is `[aileron, eta_inner, eta_outer, roll_rate]`.
- Units, ranges, signs, workspace sizes and one example of each are in the function docs.
- The section curve is a caller input: the crate holds no section data.

## Already present

- `lifting_line`, `elliptic_wing`.

## Left out, with the reason

| Item | Reason |
|---|---|
| Yawing moment `Cn` | It depends on the axis system and on profile terms in roll; no source was read. |
| Falling (post-stall) section curves | The lifting-line solution is then not unique. `cl_table` must not decrease. |
| Second sweep method (Polhamus, DATCOM) | At Mach 0 it is algebraically the same as Helmbold-Diederich. Kuechemann's small-sweep form reduces to the same expression too. |
| Swept lifting line with a spanwise solution (Weissinger) | A different method (lifting surface with one chord point); `vlm` covers swept flat wings. |
| Root re-export in `src/lib.rs` | `AGENTS.md` 3.1: a function row does not edit it. Use the module path. |
| C, WebAssembly, Python and other bindings, `README.md` | Rust crate only (task step 2). |

## Reference values and sources

- `tests/reference/lifting_line_x37.py` (mpmath 1.3.0, 40 digits, LU solve) writes
  `tests/reference/lifting_line_x37.tsv`. It shares no code with the crate. No value is typed.
- The files are not in `tests/fixtures/`, because a row may not change that folder or `tools/`.
  So the new items have no fixture rows of the routes O and X. The spec lists them under the
  existing module spec.
- The formulas were written from general knowledge of the lifting-line theory and of the
  Helmbold-Diederich formula. No paper, book or program code was read (`read: none`). The mpmath
  values check the arithmetic of these formulas, not the formulas against a publication.
