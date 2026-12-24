# X36: VLM cosine spacing, camber, dihedral, chordwise rows, moment coefficient

Checked on 2026-12-15 against the head of this branch. Search of `src/` finds no such VLM code.
`src/vlm.rs` has one function, `vlm(aspect_ratio, taper, sweep, alpha, n, work) -> [CL, CDi]`.
Its doc says: equal strip widths, one chordwise row, flat wing, no camber, no moment.

## Built (Rust only, 2026-12-22)

New module `src/vlm_general.rs`, spec `spec/vlm_general.yaml`, tests `tests/vlm_general.rs`, reference
values `tests/data/vlm_general.tsv` from `tools/oracle/gen_vlm_general.py` (mpmath). `vlm` is unchanged.
The new API is public through `ricemath_aero_basic::vlm_general`; it is not re-exported at the
crate root, whose API remains compatible with existing language-coverage checks.
Signatures for the later language tasks:

```text
pub enum Spacing { Equal, Cosine }
pub struct VlmOptions<'a, T> { pub spacing: Spacing, pub dihedral: T, pub camber_slope: &'a [T], pub moment_ref: [T; 2] }
impl<T: Float> VlmOptions<'_, T> { pub fn plain() -> Self }
pub fn vlm_general<T: Float>(aspect_ratio: T, taper: T, sweep: T, alpha: T, strips: usize, rows: usize,
    options: &VlmOptions<'_, T>, work: &mut [T]) -> Result<[T; 3], Error>   // [CL, CDi, CM]
```

Ranges: `strips` even in 2..=100, `rows` 1..=8, `strips * rows <= 200`, `|dihedral| <= 1.2`,
`camber_slope` empty or `strips * rows` values in [-1, 1] (panel `k * rows + r`), `work` at least
`N (N + 1)`, `N = strips * rows`. Error names: aspect_ratio, taper, sweep, alpha, strips, rows,
dihedral, camber_slope, moment_ref, work.

Go, C ABI (`capi/`), wasm, MATLAB, Excel, Python, Ada and Perl: nothing added in this task; the next
tasks do that.

## Left out, with the reason

- Camber as surface displacement: camber enters only through the control-point normals (small camber).
  The task asks for slopes given by the caller.
- Force on the trailing legs and a wake that follows the free stream: not modelled (wake along `x`).
- Odd `strips` (a strip would straddle the dihedral kink at `y = 0`).

## Native and WebAssembly ports (2026-12-22)

Go and Ada now provide all functions of this note as native ports. WebAssembly/JavaScript and the Excel add-in provide `vlm_general` and `lifting_line_general`. The nonlinear section-callback solver is native-only: the import-free wasm ABI and worksheet calls have no callback channel. Existing plain solvers are unchanged. Reference files are replayed in place at the Rust test tolerances.

## C, Java and Python bindings

C, Java and both Python backends now provide `vlm_general`, `lifting_line_general` and `lifting_line_nonlinear` in double and single precision. Python returns a `WingMoment` named tuple; Java returns a `WingMoment` or `WingMomentF` record. Callback exceptions return to the caller after the solver has returned. MATLAB and Octave also provide the two noncallback functions in both precisions; their numeric MEX gateway has no section-function callback channel. The other language bindings remain continuation work.

MATLAB and Octave now also provide `lifting_line_nonlinear`: the section curve is a function handle called from the gateway, and an error in it is reported as `ricemath:aerobasic:callback`. COBOL does not yet have the expanded wing and NACA functions of this note.
