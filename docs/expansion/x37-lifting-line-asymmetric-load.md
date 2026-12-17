# X37: lifting line asymmetric loading, sweep, nonlinear section curve

Checked on 2026-12-16 against the head of this branch. Search of `src/` finds no such code.
`src/lifting_line.rs` has two functions: `lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n,
work) -> [CL, CDi, e]` and `elliptic_wing(aspect_ratio, a0, alpha) -> [CL, CDi]`. Its doc says:
straight wing, symmetric (odd) terms only, constant section lift slope `a0`.

## Built

None.

Go, C ABI, wasm, Python, Ada, Perl: nothing added, because nothing is listed as built.

AERO-X37-LIFTING-LINE-ASYMMETRIC-LOAD-C (2026-12-16): no C ABI or wasm/JavaScript/TypeScript export added, because this file lists nothing built.

Go (`go/`): nothing is listed as built for this part, so no Go port was added (checked 2026-12-16).

AERO-X37-LIFTING-LINE-ASYMMETRIC-LOAD-ADAPL (2026-12-17): no Ada port and no Perl binding added, because this file lists nothing built.
MATLAB/Octave (`matlab/`), Excel Office.js (`excel/`) and XLL (`excel-xll/`): nothing is listed as built, so no function was added (checked 2026-12-17).

## Already present

- `lifting_line` (`src/lifting_line.rs`): symmetric loading, no sweep, linear section curve.
- `elliptic_wing` (`src/lifting_line.rs`): closed form.

## Left out, with the reason

| Function | Reason |
|---|---|
| Asymmetric loading (aileron; even terms of the Fourier series) | See below. |
| Sweep correction | See below. |
| Nonlinear section lift curve (iterated `a0(alpha)`) | See below. |

1. `PLAN.md` item 5 records the owner decision that these three are "later". It defers them. It does
   not forbid them, so a later row can build them.
2. `AGENTS.md` section 2 forbids a row to change `tests/fixtures/`, `tools/` or `tests/common/`, and
   forbids a typed fixture value. Tests need independent mpmath fixtures from `tools/oracle`. The
   scope of this task has no `tests/`, `spec/` or `tools/oracle` path, so no test with a named
   independent reference value can be added.
3. `AGENTS.md` section 3.1 forbids a row to edit `src/lib.rs` and requires a spec entry in
   `spec/*.yaml`; neither is in scope, so a new item has no export and no spec.
4. The method sources (Prandtl, Anderson, and a text for sweep) are not in `PROVENANCE.md` and were
   not read. This run is offline. The code of AeroSandbox, AVL, XFLR5 or other programs must not be
   written from memory.

## Needed before a later row can build them

- A row whose scope has `src/lifting_line.rs`, `src/lib.rs`, `tests/lifting_line.rs`,
  `spec/lifting_line.yaml` and `tools/oracle`, so that fixtures come from mpmath.
- Owner approval to add the text sources to `PROVENANCE.md`, with the text read.
- Design notes: asymmetric loading uses all `k = 1..n` in `Gamma = 2 b U sum A_k sin(k th)`, with an
  aileron term in the angle `alpha_j` and `n` collocation points over `(0, pi)` (matrix `n x (n+1)`,
  same workspace rule); the rolling moment is proportional to `A_2`. A nonlinear section curve is a
  fixed-point iteration on `cl_j = f(alpha_j - alpha_induced_j)`, with the curve as a caller input
  (no data table in the crate). Sweep changes the induced-angle kernel; if two published methods
  are built, each name carries its method abbreviation.

AERO-X37-LIFTING-LINE-ASYMMETRIC-LOAD-PY (2026-12-17): no Python (ctypes or pyo3) support added, because this file lists nothing built.
