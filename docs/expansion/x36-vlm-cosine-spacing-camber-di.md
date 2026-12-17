# X36: VLM cosine spacing, camber, dihedral, chordwise rows, moment coefficient

Checked on 2026-12-15 against the head of this branch. Search of `src/` finds no such VLM code.
`src/vlm.rs` has one function, `vlm(aspect_ratio, taper, sweep, alpha, n, work) -> [CL, CDi]`.
Its doc says: equal strip widths, one chordwise row, flat wing, no camber, no moment.

## Built

None.

Go (`go/`): no function added, because nothing is listed as built.

C ABI (`capi/`) and wasm/JavaScript/TypeScript (`wasm/`): no export added, because nothing is listed as built.

MATLAB/Octave (`matlab/`) and Excel (`excel/`, `excel-xll/`): no function added, because nothing is listed as built.

Python (`python/`, ctypes and pyo3): no support added, because nothing is listed as built.

Ada (`ada/`) and Perl (`perl/`): no support added, because nothing is listed as built.

## Already present

- `vlm` (`src/vlm.rs`): flat swept tapered wing, equal strips, one chordwise row, `[CL, CDi]`.

## Left out, with the reason

| Function | Reason |
|---|---|
| Cosine strip spacing (for example `vlm_cosine`) | See below. |
| Camber (camber-line slope at the control points) | See below. |
| Dihedral | See below. |
| Several chordwise rows | See below. |
| Moment coefficient (`CM`) | See below. |

Reasons:

1. `PLAN.md` line 55 records the owner decision that these five are "later". The decision defers
   them. It does not forbid them, so a later row can build them.
2. `AGENTS.md` section 2 forbids a row to change `tests/fixtures/`, `tools/` or `tests/common/`, and
   forbids a typed fixture value. The tests need independent mpmath fixtures from `tools/oracle`.
   The scope of this task has no `tests/`, `spec/` or `tools/` path, so no test with a named
   reference value can be added.
3. `AGENTS.md` section 3.1 forbids a row to edit `src/lib.rs`, so a new public function cannot be
   exported. The scope of this task does not allow it.
4. The method source (Katz and Plotkin) was not read (`PROVENANCE.md`, `read: none`). This run is
   offline. The code of AeroSandbox, XFLR5, AVL and other programs must not be written from memory.

## Needed before a later row can build them

- A row whose scope has `src/vlm.rs`, `src/lib.rs`, `tests/vlm.rs`, `spec/vlm.yaml` and the oracle
  generator (`tools/oracle`), so that fixtures come from mpmath.
- Owner approval to add the text source to `PROVENANCE.md`, with the text read.
- Design notes for the later row: strip edges `y_k = -cos(pi k / n)` for cosine spacing; camber
  and dihedral change the control-point normals and the geometry of the bound and trailing legs; the
  moment `CM` is the sum of `Gamma` times the arm about a reference point; several rows need a
  workspace of `(n m) * (n m + 1)` entries.
