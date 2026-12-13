# Changelog

## Unreleased

- `python/`: the Python package `pyrmathaerobasic` (pyo3 module and ctypes layer, abi3 wheels from Python
  3.11), its tests and documents, and the workflow `wheels.yml`, which publishes to PyPI on a tag `py-v*`.
- Version 0.1.1 in the whole tree, the version of the crate on crates.io.
- `capi/`: a C library of 39 functions (not published), its header, C smoke, replay and thread tests,
  and `docs/c-api.md` with an example whose output the gate compares.
- `wasm/`: a WebAssembly module of 18 functions and a JavaScript wrapper (private, not published), a
  fixture replay with the bits of the native build, and `docs/wasm.md` with an example the gate runs.

## 0.1.0 (not yet published)

- Release 0.1 items: `thin_naca4`, `thin_naca4_fourier`, `naca5_constants`, `naca5_camber`,
  `naca5_surface`, `joukowski_point`, `joukowski_lift`, `joukowski_cp`, `hess_smith`, `naca4_nodes`,
  `lifting_line`, `elliptic_wing` and `vlm`, with replay and property tests.
- Root re-exports of every item, and the validation report (`tests/validation_report.rs`,
  `docs/validation-report.json`): the largest route O error of each item, f64 and f32.
- Version 0.1.0; `publish = false` stays until the owner publishes (`docs/release-checklist-0.1.md`).
- Repository seeded (gate with lint standard v1, rules, licences, plan).
- Shared API: the sealed `Float` trait (f32, f64, libm), `Error`, a private bisection solver, and
  `solve_dense`, a dense linear solve in a caller buffer.
- `naca4_thickness`, `naca4_camber`, `naca4_surface`, `naca4_thickness_max` and `TrailingEdge`: the
  NACA 4-digit geometry, with unit tests and the replay of every fixture row (f64 and f32).
- Stub modules and specs for thin-airfoil theory, the NACA 5-digit mean line, the Joukowski airfoil,
  the Hess-Smith panel method, panel nodes, lifting-line theory and the vortex lattice; fixtures for all
  of them from an mpmath oracle, an independent mpmath route and numpy and scipy values; fixture, spec
  and lint checks in the gate.
