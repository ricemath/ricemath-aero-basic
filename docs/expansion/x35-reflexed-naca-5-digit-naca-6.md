# X35: reflexed NACA 5-digit and NACA 6-series

Checked on 2026-12-15 against the head of this branch. Search of `src/` for `reflex`, `naca6`
and `6-series` finds no code. `src/naca5.rs` holds only the standard (not reflexed) mean line.

## Built

None.

C ABI (`capi/`) and wasm/TypeScript (`wasm/`): nothing is built in Rust for this part, so no export was added (checked 2026-12-15).

Python (`python/`, ctypes and pyo3): nothing is built in Rust for this part, so no binding was added (checked 2026-12-16).

Ada (`ada/`) and Perl (`perl/`): nothing is built in Rust for this part, so no port and no binding was added (checked 2026-12-16).
Go (`go/`): nothing is built in Rust for this part, so no Go port was added (checked 2026-12-16).
MATLAB/Octave (`matlab/`) and Excel (`excel/` Office.js, `excel-xll/` XLL): nothing is built in Rust for this part, so no function and no add-in entry was added (checked 2026-12-16).

## Already present

- Standard NACA 5-digit mean line: `naca5_constants`, `naca5_camber`, `naca5_surface`
  (`src/naca5.rs`). Not reflexed.

## Left out, with the reason

| Function | Reason |
|---|---|
| Reflexed NACA 5-digit mean line (for example `naca5_reflexed_constants`, `naca5_reflexed_camber`) | See below. |
| NACA 6-series mean line and thickness (for example `naca6_camber`, `naca6_thickness`) | See below. |

Reasons:

1. `PLAN.md` line 51 records the owner decision that reflexed mean lines and the NACA 6-series are
   "later", and line 126 lists them under "Later (not 0.1)". The decision defers them. It does not
   forbid them, so a later row can build them.
2. `PROVENANCE.md` lists no text source for the reflexed 5-digit constants or for the 6-series
   (they are defined in NACA reports that were not read). This run is offline, so no report could
   be read. The values of the reflexed constants and the 6-series ordinates must not come from
   memory.
3. `AGENTS.md` section 2 forbids a row to change `tests/fixtures/`, `tools/` or `tests/common/`.
   The tests need independent fixtures from `tools/oracle` (mpmath), and a typed fixture value is
   forbidden. `AGENTS.md` section 3.1 also forbids a row to edit `src/lib.rs`, so a new public
   module cannot be exported. The scope of this task allows neither.
4. The 6-series needs tabulated or integral-defined data in the original reports. `AGENTS.md`
   section 1.4 allows no data table of unclear licence.

## Needed before a later row can build them

- Owner approval to add the NACA report(s) to `PROVENANCE.md`, with the text read.
- A row that may edit `src/lib.rs`, `tools/oracle/formulas.py` and `tools/oracle/gen_fixtures.py`.
- Then: reflexed 5-digit (two published methods may differ; name each by abbreviation) and the
  6-series, each with units, valid range, citation and one example.

## Update 2026-12-22 (AERO-NACA-FAMILIES-RS)

Built in Rust (sources: `docs/sources/`, rows in `PROVENANCE.md`; all `read: direct`):

```text
pub fn naca5_reflex_constants<T: Float>(designation: u16) -> Result<[T; 3], Error>   // [m, k1, k2/k1]
pub fn naca5_reflex_camber<T: Float>(designation: u16, design_cl: T, x: T) -> Result<[T; 2], Error>
pub fn naca5_reflex_surface<T: Float>(designation: u16, design_cl: T, t: T, x: T, te: TrailingEdge) -> Result<[T; 4], Error>
pub fn naca6_mean_line<T: Float>(a: T, design_cl: T, x: T) -> Result<[T; 2], Error>   // [yc, slope]
pub fn naca6_mean_line_g_h<T: Float>(a: T) -> Result<[T; 2], Error>                   // [g, h]
```

Modules: `ricemath_aero_basic::naca5_reflexed` and `ricemath_aero_basic::naca6` (not re-exported at the
crate root). Ranges: designation in 221, 231, 241, 251 (Table I of Report 537 prints only these);
`a` in [0, 1); `design_cl` in (0, 2]; `x` in [0, 1] (reflexed) or (0, 1] (6-series: infinite slope at 0).

Languages: Go (`go/naca5_reflexed.go`, `go/naca6.go`) and Ada (`Naca5_Reflexed`, `Naca6`) have the five functions as native ports.

Left out, with the reason:

- 6-series thickness forms (`naca6_thickness`) and 6-series surface points: the forms are defined
  by the stored psi and epsilon tables of the source program (TM 4741, p. 5) or by tabulated
  ordinates (Report 824); `AGENTS.md` section 1.4 allows no data table in the crate.
- The 16-series (`a = 1`) and the 6A modified line: the printed equations were not read with
  certainty (the `a = 1` limit has a zero divisor).
- Reflexed designations other than the four printed, and a computed `m` for other positions: Report
  537 gives `m` and `k1` only through the table; no defining condition for `m` was read.

## Language binding progress (2026-12-22)

The C library and Java expose the five Rust functions listed above. WebAssembly,
JavaScript and TypeScript now expose all five for both precisions. The JavaScript
reference tests read the Rust reference files in place, check their bounds and
reject invalid inputs. The JavaScript user page examples run in its package test.
Existing Wasm function numbers remain stable; the new entries are appended.

Python now exposes all five functions in ctypes and pyo3, with shared named result
types, reference replay in both precisions and invalid-input tests.

MATLAB/Octave now has all five generated wrappers with both-precision reference
tests, invalid-input tests and checked page examples. Excel Office.js exposes
all five through the Wasm wrapper, with native-bit and reference checks.

Fortran now has these five functions. Perl, R, COBOL, Excel XLL, Go and Ada still need
these five bindings or native ports, reference replay tests and user page examples. The earlier language
availability notes describe the state before the Rust implementation existed.
The deferred 6-series thickness and other forms listed above remain deferred.

## Perl and R (2026-12-23)

Perl and R now have `naca5_reflex_constants`, `naca5_reflex_camber`, `naca5_reflex_surface`,
`naca6_mean_line`, `naca6_mean_line_g_h`, `vlm_general`, `lifting_line_general` and
`lifting_line_nonlinear`. Their tests read `tests/data/` in place.
