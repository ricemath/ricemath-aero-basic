# SVERIF release 0.1 assessment

Assessment date: 2026-12-06. Base: `321a0d9fc665a7c956a4a7d61979c29bb6b5cb67`.
Grade **D**: a reproduced main-range numerical bound miss, plus three edge/precision contract defects.
Production code, specs, shared test helpers and committed fixtures are unchanged.
The base has `tools/sverif/fresh_points.py` but lacks `tests/sverif.rs` and its generated TSV;
this assessment adds the missing test harness and generated references.

Evidence keys: R = existing module test replays (both types, all O/X fixture rows) plus
`tests/sverif.rs::{fresh_f64,fresh_f32}` against independently generated 60-digit O values.
910 generated component rows (455 per type) cover all 18 functions; 908 remain enabled and two form F7. The new reader applies exactly the common replay O/X inequalities; common's reader is private,
so retained fixture checks call `common::replay` and fresh rows use the same inequalities locally.
A yes records the finite cases actually checked, not a proof over the real domain.
SKIPPED records any incomplete part of a statement; all such gaps belong to F6 (B).

| Statement | Result | Evidence |
|---|---|---|
| D1.1 | yes | `spec/naca4.yaml` signatures; `tests/naca4.rs` compiles both generic instantiations and result layouts; fresh dispatch uses root exports. |
| D1.2 | yes | `spec/linalg.yaml` signatures; `tests/linalg.rs` compiles both generic instantiations and result layouts; fresh dispatch uses root exports. |
| D1.3 | yes | `spec/thin_airfoil.yaml` signatures; `tests/thin_airfoil.rs` compiles both generic instantiations and result layouts; fresh dispatch uses root exports. |
| D1.4 | yes | `spec/naca5.yaml` signatures; `tests/naca5.rs` compiles both generic instantiations and result layouts; fresh dispatch uses root exports. |
| D1.5 | yes | `spec/joukowski.yaml` signatures; `tests/joukowski.rs` compiles both generic instantiations and result layouts; fresh dispatch uses root exports. |
| D1.6 | yes | `spec/panel.yaml` signatures; `tests/panel.rs` compiles both generic instantiations and result layouts; fresh dispatch uses root exports. |
| D1.7 | yes | `spec/nodes.yaml` signatures; `tests/nodes.rs` compiles both generic instantiations and result layouts; fresh dispatch uses root exports. |
| D1.8 | yes | `spec/lifting_line.yaml` signatures; `tests/lifting_line.rs` compiles both generic instantiations and result layouts; fresh dispatch uses root exports. |
| D1.9 | yes | `spec/vlm.yaml` signatures; `tests/vlm.rs` compiles both generic instantiations and result layouts; fresh dispatch uses root exports. |
| D1.10 | yes | `src/lib.rs` re-exports; `VERSION = env!("CARGO_PKG_VERSION")`; `TrailingEdge` has Open/Closed. |
| D1.11 | yes | `src/float.rs`: private Sealed supertrait implemented only for f32/f64; unit tests exercise constants, conversions and libm operations. |
| D1.12 | yes | `src/lib.rs` pub use inventory matches 18 spec numerical items; shared Float/Error/TrailingEdge/VERSION classified in PLAN D1/D3 and scope. |
| D1.13 | yes | `rg -n 'todo!|unimplemented!|panic!' src/` exits 1 with no matches; nine specs say implemented; bodies contain methods. |
| D1.14 | SKIPPED | F6: no independent upstream aerodynamics source supplied or approved for reading; public-function crosswalk unresolved. |
| D1.15 | yes | PLAN scope adjustments 1–6 and Later explicitly retain all exclusions; crate module docs describe implemented models. |
| D1.16 | yes | Cargo.toml publish=false, only libm, no dev-dependencies; src/lib.rs forbids unsafe; gate checks std/no_std and embedded build; source uses caller storage. |
| D2.1 | yes | R: `naca4_thickness` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.2 | yes | R: `naca4_camber` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.3 | yes | R: `naca4_surface` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.4 | yes | R: `naca4_thickness_max` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.5 | yes | R: `solve_dense` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.6 | no | F7 (D): fresh alpha_l0 misses the unchanged independent bound;  R: `thin_naca4` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.7 | yes | R: `thin_naca4_fourier` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.8 | yes | R: `naca5_constants` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.9 | yes | R: `naca5_camber` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.10 | yes | R: `naca5_surface` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.11 | yes | R: `joukowski_point` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.12 | yes | R: `joukowski_lift` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.13 | yes | R: `joukowski_cp` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.14 | yes | R: `hess_smith` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.15 | yes | R: `naca4_nodes` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.16 | yes | R: `lifting_line` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.17 | yes | R: `elliptic_wing` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.18 | yes | R: `vlm` rows; oracle formulas and target-rounded inputs, independently measured mirror k. Existing fixtures additionally carry S agreement metadata; fresh S recomputation is limited (F6). |
| D2.19 | no | F3 (C): `thickness_f32_rounds_once` differs by one output bit; NACA coefficients are converted to T before arithmetic. |
| D2.20 | yes | `src/solve.rs::bisect`; naca4/naca5/joukowski root call paths; `src/linalg.rs::eliminate` partial pivoting; fresh dense matrices include row swap. |
| D3.1 | SKIPPED | F6: fixture error rows and unit tests do not exhaust every special value at every scalar/slice position for both types. |
| D3.2 | SKIPPED | F6: module tests check argument order but not every pair across all 18 functions; solve_dense checks n before earlier a. |
| D3.3 | no | F2 (C): accepted positive p can underflow p*p and return Ok containing NaN/infinity; tiny_camber_does_not_return_nonfinite_ok. |
| D3.4 | SKIPPED | F6: existing continuity and fresh branch probes do not cover adjacent target floats on both sides for every fresh p/type. |
| D3.5 | SKIPPED | F6: fixtures cover x=0,1,1e-30 and tiny t, but fresh subnormal surface/thickness bounds are incomplete. |
| D3.6 | SKIPPED | F6: tests/naca5.rs accepts range ends and rejects outside values; not all adjacent-representable neighbors are exercised. |
| D3.7 | SKIPPED | F6: tests/naca5.rs::mean_line_is_continuous_at_m checks f64 including p ends; full independent f32 neighbor matrix absent. |
| D3.8 | SKIPPED | F6: thin tests cover high orders and errors; extreme valid p independent bounds are not exhaustive. |
| D3.9 | yes | tests/linalg.rs replay and src/linalg.rs unit errors: zero count, bad length, singular, overflow result; body validates every matrix entry. |
| D3.10 | no | F1 (C): dense_dimension_does_not_panic panics at src/linalg.rs:54 on usize::MAX with empty slice. |
| D3.11 | SKIPPED | F6: Joukowski fixture endpoints/errors and fresh regular angles; full adjacent-neighbor and largest-angle matrix absent. |
| D3.12 | SKIPPED | F6: exact 0/0 returns NotFinite (tests/doc_examples.rs); no independent tight-bound near-cusp sweep. |
| D3.13 | yes | tests/panel.rs::invalid_inputs_follow_argument_order and assembly_overflow_is_not_finite; src/panel.rs validates nodes, alpha, work, cp. |
| D3.14 | yes | tests/nodes.rs::invalid_inputs_are_checked_in_argument_order_before_writing and maximum_panel_count_is_accepted; src/nodes.rs validates lengths before subtraction. |
| D3.15 | SKIPPED | F6: lifting-line fixture/error tests cover ordinary domain, n=1 and surplus work; no complete fresh n=500 endpoint/neighbor matrix. |
| D3.16 | yes | tests/doc_examples.rs::guide_edge_inputs_return_documented_results; tests/lifting_line.rs::elliptic_drag_identity_including_zero_and_negative_lift. |
| D3.17 | SKIPPED | F6: tests/vlm.rs::input_errors and fixtures cover range errors; no complete fresh n=500 endpoint/neighbor matrix. |
| D3.18 | no | F2 (C): f32 valid minimum-subnormal p returns nonfinite Ok; the Error contract requires NotFinite for nonfinite results. |
| D3.19 | SKIPPED | F6: InvalidInput, Singular, NotFinite witnesses exist; no proven public NotConverged witness/reachability classification for all root paths. |
| D3.20 | SKIPPED | F6: panel/lifting-line/VLM surplus-work tests and node no-write errors exist; every fresh buffer/subslice combination is not checked. |
| D4.1 | yes | `tests/naca4.rs`: thickness_scales_with_t_and_the_mean_line_is_continuous; oracle fixture routes supply independent numerical checks. |
| D4.2 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.3 | yes | `tests/naca4.rs`: thickness_scales_with_t_and_the_mean_line_is_continuous; oracle fixture routes supply independent numerical checks. |
| D4.4 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.5 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.6 | yes | `tests/thin_airfoil.rs`: thin_airfoil properties and flat-plate fixtures; oracle fixture routes supply independent numerical checks. |
| D4.7 | yes | `tests/thin_airfoil.rs`: moment properties and Fourier fixture integrals; oracle fixture routes supply independent numerical checks. |
| D4.8 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.9 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.10 | yes | `tests/joukowski.rs`: flat_plate_chord_and_lift; trailing_edge_and_zero_circulation; oracle fixture routes supply independent numerical checks. |
| D4.11 | yes | `tests/joukowski.rs`: symmetric_pressure_at_zero_incidence; trailing_edge_and_zero_circulation; oracle fixture routes supply independent numerical checks. |
| D4.12 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.13 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.14 | yes | `tests/panel.rs`: symmetric_lift_and_stagnation_pressure; oracle fixture routes supply independent numerical checks. |
| D4.15 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.16 | yes | `tests/nodes.rs`: symmetric_geometry_f64_and_f32; cambered_nodes_follow_lower_then_upper_surface; oracle fixture routes supply independent numerical checks. |
| D4.17 | yes | `tests/lifting_line.rs`: induced_drag_identity_and_span_efficiency; oracle fixture routes supply independent numerical checks. |
| D4.18 | yes | `tests/lifting_line.rs`: untwisted_lift_is_linear_in_angle; oracle fixture routes supply independent numerical checks. |
| D4.19 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.20 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.21 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.22 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D4.23 | SKIPPED | F6: related fixture/property checks exist, but the complete fresh independent property protocol in dod.md was not executed; do not infer it from numerical replay. |
| D5.1 | no | F5 (B): historical inventory claim is stale: capi/src/lib.rs exists on assessed base and exposes all 18 functions in both types. |
| D5.2 | yes | Base tracked inventory has no wasm/, go/ or python/ binding surface; absent surfaces excluded, no defect assigned. |
| D5.3 | yes | Base tracked inventory has no wasm/, go/ or python/ binding surface; absent surfaces excluded, no defect assigned. |
| D5.4 | yes | Base tracked inventory has no wasm/, go/ or python/ binding surface; absent surfaces excluded, no defect assigned. |
| D5.5 | yes | Base tracked inventory has no wasm/, go/ or python/ binding surface; absent surfaces excluded, no defect assigned. |
| D5.6 | SKIPPED | F5/F6 (B): all 18 C function twins and kind/version exports present; 37 boundary tests pass, but use core results rather than independent O/X expectations and omit non-InvalidInput mappings. |
| D5.7 | yes | Only present capi assessed. No absent binding or pending binding function graded as missing. |
| D6.1 | SKIPPED | F6: public function Usage docs and module docs give units/ranges; per-function completeness of every normalization is not independently certified. |
| D6.2 | no | F4 (B): Float, Error, TrailingEdge and VERSION have no item examples; function doctests exist and pass, trait members have short semantics. |
| D6.3 | no | F4 (B): only thin_naca4_fourier explicitly states f64 intermediates; e.g. naca4_thickness Usage/Errors omit f32 evaluation rule. |
| D6.4 | no | F4 (B): nine spec citations honestly use read:none and locator:missing; shared public types/constants have no equivalent citation classification. |
| D6.5 | yes | Public Errors/Usage sections document buffers/order, zero-lift efficiency and singular cusp; Error is non_exhaustive; fn-doc checker exits 0. |
| D6.6 | yes | Crate and module docs distinguish inviscid models and standard computed five-digit constants; PLAN/PROVENANCE state exclusions and unread sources. |
| D7.1 | yes | python3 -I tools/check_fixtures.py verifies MANIFEST; generator sources compute references without crate calls; protected fixture paths unchanged. |
| D7.2 | yes | Oracle imports mpmath/numpy/scipy only, DPS=60; local approved versions 1.4.1/2.5.5/1.18.1; no Rust/binding subprocess in routes. |
| D7.3 | yes | Read nine module replay tests: all 18 functions, both types, common::replay; validation_report_matches_committed_output verifies row totals. |
| D7.4 | yes | common::replay checks abs(y-o)<=k*eps*scale and X triangle bound, rejects NaN; fresh reader additionally requires finite output; mirror alone sets k. |
| D7.5 | yes | Module properties have assertions, error rows compare variant/name through common; four new ignored tests each name demonstrated C finding. |
| D7.6 | SKIPPED | F6: fresh O cases span all 18 functions/both types, but full D3 special-value and D4 independent property protocols remain incomplete. |
| D7.7 | SKIPPED | Gate running; replace with final exit and last line before handoff. |

## Findings and reproductions

- **F1 — C; D3.10:** `solve_dense::<f64>(&mut [], usize::MAX)` must return InvalidInput without panic. `src/linalg.rs:54` computes `n + 1` before checked multiplication. Debug execution panics: `attempt to add with overflow`. Ignored witness: `dense_dimension_does_not_panic`.
- **F2 — C; D3.3/D3.18:** `naca4_camber(0.1_f64, 1e-200, 0.0)` accepts its documented domain but returns `Ok([NaN, inf])`. The defining formula at x=0 has yc=0 and slope=2*m/p (about 2e199, representable in f64); p*p underflows in the implementation. At `p=f32::from_bits(1)`, the slope cannot fit f32 and must produce NotFinite rather than nonfinite Ok. Ignored witness: `tiny_camber_does_not_return_nonfinite_ok`. Surface/node callers reuse this mean-line arithmetic and require follow-up checks.
- **F3 — C; D2.19:** for f32 t=0.17, x=0.43, Open, the public thickness result has bits `1034206418`, whereas evaluating the published polynomial with f64 intermediates on the exactly widened inputs and rounding once gives bits `1034206419`. This is a D45 contract failure, within the ordinary numerical tolerance; it is not evidence of a main-range bound failure. Ignored witness: `thickness_f32_rounds_once`. Other coefficient formulas need classification before changing algorithms.
- **F4 — B; D6.2–D6.4:** public Float/Error/TrailingEdge/VERSION lack item examples; most function docs omit f32 policy (the Fourier function is an explicit exception). Specs honestly record unread citations and missing locators, but shared items lack corresponding provenance classification. `python3 -I tools/lint/check_fn_docs.py` exits 0: its section-presence check does not establish these stronger requirements.
- **F5 — B; D5.1/D5.6:** the DOD's historical no-C inventory is stale, not a missing-function defect. `capi/src/lib.rs` exports all 18 numerical functions with f64/f32 twins plus error-kind/name/version. Its `boundary_test!`/`pair!` tests cover every numerical export, output ordering and InvalidInput/null details. They select one success/error fixture and compare success to core Rust calls, not independent O/X values. NotFinite, NotConverged and Singular mappings are implemented but have no boundary-call assertion; kind/name/version exports lack direct behavior tests. No missing binding function is alleged, and absent future surfaces are excluded.
- **F6 — B; all SKIPPED rows:** incomplete independent protocols are listed individually in the table. In particular, no external aerodynamics upstream crosswalk; no exhaustive special-value/neighbor matrix, complete public NotConverged reachability result, fresh high-precision near-cusp sweep, three-level Joukowski panel convergence envelope, or full independently reconstructed panel/VLM residual/property suite. Existing passing fixture/property tests remain enabled. Numerical replay alone does not establish these statements.

- **F7 — D; D2.6:** fresh f64 thin_naca4 inputs `(0.01, 0.06, 0.03)` and `(0.01, 0.06, -0.07)`, component 0: O `-0.014778714081012568`, X scipy quadrature `-0.014778714081012565`, actual `-0.014778714081012634`; absolute error about 6.6e-17 exceeds the independently measured bound `5.2504539670694926e-17` (k=16, scale=abs(O)). Classified conservatively D because these are ordinary in-domain inputs, despite the very small absolute error. The mirror and Rust operation/libm differences need investigation; this assessment does not establish the cause or widen a tolerance. Ignored witness: `thin_f64_fresh_bound` retains exactly these two component rows; all other fresh rows stay enabled. Fixture-rule escalation evidence: fresh cases h70/h71, index 0, about 1.26 times bound, closed-form thin-airfoil integral method; committed fixtures are unchanged.

## Commands and tools

`cargo public-api` is not installed: API inventory used the permitted `pub use` fallback and all nine specs. `cargo llvm-cov --offline --locked -j 2 --summary-only --workspace` exited 0: workspace lines 95.13%, regions 94.04%, functions 95.59%; coverage is not correctness evidence and predates the completed fresh harness.
The initial system Python lacked mpmath/scipy; local cached approved packages were copied into the disposable target venv. An incompatible cached numpy build was replaced by its locally available compatible build. Versions: mpmath 1.4.1, numpy 2.5.5, scipy 1.18.1. No network/download was needed. No upstream source code was read; provenance restricts these packages to value calls/documentation.
The generator imports the unchanged oracle/formula/mirror modules; references are never taken from Rust. Its last column records available numpy/scipy X values, with `-` for unsupported routes. The first line records their actual versions. Fresh S routes are not recomputed for every tuple; retained fixtures carry S validation metadata.

`nice -n 10 cargo test --offline --locked -j 2 --test sverif -- --ignored` exits 101, intentionally:

```text
running 4 tests
dense_dimension_does_not_panic ... FAILED
thickness_f32_rounds_once ... FAILED
tiny_camber_does_not_return_nonfinite_ok ... FAILED
thin_f64_fresh_bound ... FAILED
src/linalg.rs:54: attempt to add with overflow
thickness_f32_rounds_once: left: 1034206418; right: 1034206419
tiny_camber_does_not_return_nonfinite_ok: assertion failed: result.is_err() || result.unwrap().iter().all(|v| v.is_finite())
thin_f64_fresh_bound: h70/h71 component 0 exceeds O and X bounds as detailed in F7
test result: FAILED. 0 passed; 4 failed
```

The ignored tests are demonstrations of existing defects, not gate failures. They must be enabled by their follow-ups after fixes; no source fix belongs to this assessment.

SVERIF: D 2026-12-06 321a0d9fc665a7c956a4a7d61979c29bb6b5cb67
