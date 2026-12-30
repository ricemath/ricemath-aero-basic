# Changelog
- A review (`SKYBUILD_REVIEW_BASE` set to the base commit) runs only the gate steps of the languages that the change touched (`tools/gate_scope.py`, with the shared steps kept); when a step of that shorter gate fails, the whole gate runs. The merge gate, without the variable, runs every step as before.
- The Fortran user page has a complete program in its `## Example` section (the file `fortran/example/quickstart.f90`) with its output and the compile and run commands; `tests/fortran_readme_example.rs` compiles the page's program with gfortran against the C library, runs it, and fails when the output differs from the page.
- Add the pages `kotlin/README.md`, `php/README.md`, `swift/README.md` and `vb/README.md` (package in preparation), link them in the Languages line, and add a gate step for each language that runs its `gate.sh` when it exists.
- The shared C library now names itself by its file name (SONAME on Linux, `@rpath` install name on macOS) instead of a folder of the build machine, so a program linked with it starts on another computer; the release workflow checks this and runs the library from a folder with no build folder.
- The README examples test (`tests/doc_examples.rs`) compares the `host:` line of `rustc -vV` with the running processor and system. When rustc builds for another system (an emulated platform job), it prints one `skipped:` line and returns; on a native machine every README example is built and checked. With `RICEMATH_REPO_TESTS=1` a skip is a failure.
- The gate and the release CI now test the crate package as a user gets it: `tools/gate.sh` unpacks it and runs `cargo test` there with no python3, node or git, and `release-ci.yml` does the same on each system. Tests of the repository itself (documents, other programs) stay out of the package and run in the gate only.
- The measured-value types (`Measured`, `Uncertain`, `Warning`, `WarningKind`, `Unavailable`, `Field`) are now the types of the shared ricemath-core crate (alias `num_core`), so a measured value can go into another ricemath library; `Fraction` is re-exported for `Measured::from_fraction`. Rust API change for release 0.2.0: `Measured::new` gives `num_core::measured::UncertainError`, which has `From` into the `UncertainError` of this library with the same texts. Results, C structs and the other language packages do not change.
- Add the NACA 6-series thickness forms (`NACA6_THICKNESS`, `NACA6_THICKNESS_MAX`, `NACA6_LEADING_EDGE_RADIUS`, `NACA6_SURFACE`) to Excel, with a replay of the printed-coordinate file and an invalid-input test.
- Add the NACA 6-series thickness forms (`naca6_thickness`, `naca6_thickness_max`, `naca6_leading_edge_radius`, `naca6_surface`) to Go and Ada, with replay and invalid-input tests, and `a = 1` for the mean line of both.
- Build the Go package `go/cgo` only with the tag `ricemath_capi`, so `go build ./...` and `go test ./...` of the released module `ricemath.com/aero-basic` work without the C library; the gate runs the C comparison with `-tags ricemath_capi`.
- Add the NACA 6-series thickness forms of the families 63, 64, 65 and 66 (`naca6_thickness`, `naca6_thickness_max`, `naca6_leading_edge_radius`, `naca6_surface`) and the mean line for `a = 1`.
- Add the airspeed functions for numbers with an uncertainty (`mach_from_impact_pressure_u`, `cas_from_mach_u`, `tas_from_cas_u`, `total_temperature_u`) to Go, WebAssembly/JavaScript and the Excel add-in over JavaScript; Ada already had them (checked, no change).
- Add Ada `Measured` overloads of `Mach_From_Impact_Pressure`, `Cas_From_Mach`, `Tas_From_Cas` and `Total_Temperature`, so the Ada coverage test passes for the four new C uncertain forms.
- Add C uncertainty exports (`_u` and `_propagate`, double and float) and bindings with tests for `mach_from_impact_pressure_u`, `cas_from_mach_u`, `tas_from_cas_u` and `total_temperature_u` across C, C#, Java, Python, Perl, MATLAB/Octave, R, Fortran, COBOL and Excel XLL.
- The gate step "Ada: gnatcheck" removes the old `gnatcheck.out`, and when gnatcheck fails it prints each finding (file, line, column and rule text) of that report, or its output and the report path when there is none.
- Add the 40 airspeed, atmosphere, unit and viscosity functions (`cas_from_mach` to `total_temperature`, `standard_atmosphere`) to the Excel XLL, with a replay of `tests/fixtures/airspeed.tsv` and `tests/fixtures/atmosphere.tsv`, an invalid-input test for each, and a coverage test that reads the C header.
- Add the 37 airspeed, temperature, unit, viscosity and boundary-layer correlation functions (`cas_from_mach` to `total_temperature`, `thwaites_l_cb`, `head_h1_cb`), `kinematic_viscosity` and four measured forms to Fortran, with `test/airspeed.f90` (replay of `tests/fixtures/airspeed.tsv` and `x38_boundary_layer.tsv`) and `test/coverage.f90` (header coverage).
- Add the 34 airspeed, temperature, unit and viscosity functions (`cas_from_mach` to `total_temperature`) to Java, with `AirspeedTest`, which replays `tests/fixtures/airspeed.tsv`, and the header coverage test of `BindingTest` without an exception list.
- Add the 34 airspeed, temperature, unit and viscosity functions (`cas_from_mach` to `total_temperature`) to Perl, with a replay test of `tests/fixtures/airspeed.tsv` and a test that reads the C header and fails when a function is not in Perl.
- Add the 34 airspeed, temperature, unit and viscosity functions (`cas_from_mach` to `total_temperature`) to R, with a replay test of `tests/fixtures/airspeed.tsv` and a test that reads the C header and fails when a function is not in R.
- Add eight `_at_altitude` airspeed functions (impact pressure, calibrated, true and equivalent airspeed, Mach number, dynamic pressure) to Go, Ada, WebAssembly and Excel, with header coverage tests.
- Add the Ada package `Atmosphere` (standard atmosphere, geopotential and geometric altitude, pressure and density altitude, Prandtl-Glauert) and the eight `_at_altitude` airspeed procedures, with a replay test and a header coverage test (`ada/tests/atmosphere_tests.adb`).
- Add the airspeed, impact pressure and viscosity functions to Go, Ada, JavaScript (WebAssembly) and the Excel add-in (with an optional unit text for speeds), with tests that replay `tests/fixtures/airspeed.tsv`, and pages.
- Add `hess_smith` (Hess-Smith panel method, lift, moment and surface pressure) to Ada as `Panel.Hess_Smith`, with replay and invalid-input tests in `ada/tests/panel_tests.adb`.
- Add the Ada uncertainty forms for every C function that has one, the coverage test `tests/test_bdd_ada_uncertainty_coverage.py` (run by `tools/gate.sh`) and the Ada user page examples of a plain call and a call with an uncertainty.
- Add the measured-input overload of `Naca4.Surface` to Ada (four outputs, seam and near-limit notes), with `Uncertain.Result_List` for functions with more than one output.
- Add measured-input overloads of `Lifting_Line.Elliptic_Wing` and `Naca4.Thickness` to Ada, and `tools/ada_uncertainty_coverage.py`, which lists the functions that the C header has and ada/ lacks.

- Add the six atmosphere functions to Go (`StandardAtmosphere` and five more) and to the WebAssembly module and JavaScript wrapper, with tests that replay `tests/fixtures/atmosphere.tsv`.
- Add the six atmosphere functions to the C library, C#, Java, Python, Perl, MATLAB and Octave, R and Fortran.
- Add the airspeed, impact pressure and viscosity functions to the C library, C# and MATLAB and Octave, with tests and pages.
- Add the modules `airspeed` and `viscosity`: impact and dynamic pressure, calibrated, true and equivalent airspeed, Mach number, total temperature, Sutherland viscosity and Reynolds number, with standard-altitude and first-order uncertain forms.
- Add the module `atmosphere`: the 1976 standard atmosphere to 84852 m, the altitude maps, pressure and density altitude, and the Prandtl-Glauert correction.
- Add C archives for Windows on ARM64 and for x86-64-v3 and x86-64-v4 (Linux and Windows); the level builds are replayed against the baseline results.
- Add expanded VLM and full-span lifting line to Go and Ada; expose the linear and lattice calls in WebAssembly and Excel.
- Add uncertain-number inputs to the R functions over the C `_propagate` interface.

All notable changes for users of ricemath-aero-basic. Each release has its own header with its date.

## Unreleased

<!-- parts -->
- The GitHub `gate` workflow runs for pushes to `main`, `dev-*` and `release/**` and for tags, not for each `task/...` branch; the task branches keep their gate on the local computer.
- Build a Python source package and wheels for free-threaded Python 3.14t in `wheels.yml` (artifacts `extra-*`, not published).
- Fortran: add the functions kp_delta_star_ratio, kp_theta_ratio, kp_wall_shear_parameter, ludwieg_tillmann_cf, thwaites_lambda and thwaites_theta (measured forms for all but thwaites_theta); COBOL: test call of thwaites_theta; the gate runs the Fortran tests.
- Docs: the guide page "Numbers with an uncertainty", an uncertainty section in the README, and an uncertain-form line for each function in the functions page. Plain calls do not change.
- Perl: measured values need a C library newer than 0.1.2; a missing `_propagate` export throws `LibraryNotFound` saying the C library is too old, and the measured tests skip with that reason unless `RICEMATH_AERO_BASIC_REQUIRE` is set.
- Go: the tests read copies of the fixtures in `go/testdata/`, so `go test ./...` passes in the module alone; the gate has the step "Go: the module alone".
- MATLAB and Octave: the scalar functions accept measured inputs (scalar structs with `value` and `std_dev`) after the plain path finds a nonnumeric argument; results hold `value`, `std_dev` and `gradient`, near-limit cases call `warning` with `ricemath:aerobasic:near_limit`; plain calls do not change.
- Add Fortran measured procedures (module `ricemath_aerobasic_uncertain`, types `measured` and `measured_result`, `aerobasic_note_text`) as same-name generics of the plain procedures, with an optional correlation matrix; plain calls do not change.
- Python: the scalar functions accept uncertain numbers (objects with `nominal` and `std_dev`) after the plain call refuses an argument; add `NearLimitWarning`, the `unavailable` field of results and plain-first stub overloads; plain calls do not change.
- Add Ada measured overloads (`Measured`, `Measured_Result`, `Image` of a note) for the Thwaites, Kays-Pantankar, Head and Ludwieg-Tillmann correlations; plain calls do not change.
- Add the Go `U` and `Propagate` calls for the remaining in-scope functions (elliptic wing, Joukowski, NACA 4-digit, 5-digit, reflexed 5-digit and 6-series, thin airfoil), with a test that fails when a function in scope has none.
- Document the Go calls with uncertainty in docs/go.md, after the plain calls; plain calls do not change.
- Add the optional C header ricemath_aero_basic_uncertain.h with the guarded measured types, the note text function and a `_propagate` export (and `_f32` twin) for each in-scope function.
- Add the measured C calls `rm_aero_basic_<name>_u` and `_f32_u` for each in-scope function to the optional C header: measured inputs in plain order, measured outputs, and a note that the caller must inspect.
- Add the NuGet package RiceMath.AeroBasic with the C library for each platform, and the workflow nuget.yml that builds, replays and publishes it.

- Add `lifting_line_nonlinear` to MATLAB and Octave: the section curve is a function handle, and an error in it is reported as `ricemath:aerobasic:callback`.
- Add the reflexed NACA 5-digit, NACA 6-series mean line, `vlm_general`, `lifting_line_general` and `lifting_line_nonlinear` calls to Perl and R, with reference tests.
- Add reflexed NACA 5-digit and NACA 6-series mean-line functions to Go and Ada, with reference tests.

- Pin plain Rust/C signatures and f32/f64 scalar result bits; add scalar timing and an uncertainty scope/seam inventory.

- Add expanded wing bindings in C, Java and both Python backends, with callback error handling and checked examples.
- Add the Excel XLL functions NACA5_REFLEX_CONSTANTS, NACA5_REFLEX_CAMBER, NACA5_REFLEX_SURFACE, NACA6_MEAN_LINE, NACA6_MEAN_LINE_G_H, LIFTING_LINE_GENERAL, LIFTING_LINE_NONLINEAR and VLM_GENERAL to the user page, with reference tests.
- Add reflexed NACA 5-digit and NACA 6-series mean-line calls to Python (ctypes and pyo3), MATLAB/Octave, WebAssembly, JavaScript and Excel Office.js, with reference tests and examples.

- Add Rust reflexed NACA 5-digit mean lines (`naca5_reflexed`: 221, 231, 241, 251) and the NACA 6-series mean line (`naca6`); 6-series thickness forms are left out.

- Add Rust `vlm_general` and `VlmOptions`: vortex lattice with cosine strips, chordwise rows, camber slopes, dihedral and the pitching moment (`CL`, `CDi`, `CM`).
- Add Rust full-span asymmetric lifting line with rolling moment and a nonlinear section-curve callback.

## 0.1.2 (2026-12-14, Rust and Python)

- JavaScript and TypeScript (npm) 0.1.2: 2026-12-17
- Go 0.1.2: 2026-12-24
- C library archives 0.1.2: 2026-12-17
- New pages. Each function has a section in plain words with its inputs, its result, its errors and an example: `docs/pages/functions.md`.
- Rust: new batch functions `naca4_thickness_batch`, `naca4_camber_batch` and `elliptic_wing_batch`. Each one computes its function for many inputs in one call. Each result has the same bits as the function for one input, or its error.
- Rust: if a slice has the wrong length, a batch call gives `BatchError` and writes nothing. `batch_kernel` gives the name of the code that the batch functions use.
- Rust: the opt-in feature `simd` lets the batch functions use AVX2 or NEON processor steps. The default build does not use it and has no unsafe code.
- Python: no change to the functions or their results.
- A page `docs/pages/under-construction.md` for the languages that have no package yet.

## 0.1.1 (2026-12-08 on crates.io, Rust)

- Python package `pyrmathaerobasic` 0.1.1, on PyPI since 2026-12-13. It has a native pyo3 module and a
  ctypes layer, and works with Python 3.11 and later (abi3 wheels).
- C library: 39 functions, with a header, and a document `docs/c-api.md` that has a worked example. It is
  in this repository only, in no package registry. Build it from a checkout.
- WebAssembly module of 18 functions with a JavaScript wrapper, and a document `docs/wasm.md` with a
  worked example. The npm package `@ricemath/aero-basic` 0.1.0 is on npm since 2026-12-10.
- The version of the Rust crate is 0.1.1.

## 0.1.0 (2026-12-07)

- First release of the Rust crate `ricemath-aero-basic` on crates.io.
- Airfoil shapes: `naca4_thickness`, `naca4_camber`, `naca4_surface`, `naca4_thickness_max` and
  `TrailingEdge` for the NACA 4-digit family; `naca5_constants`, `naca5_camber` and `naca5_surface`
  for the NACA 5-digit family; `naca4_nodes` for panel nodes.
- Thin airfoil theory: `thin_naca4` and `thin_naca4_fourier`.
- Joukowski airfoil: `joukowski_point`, `joukowski_lift` and `joukowski_cp`.
- Panel method: `hess_smith`.
- Finite wings: `lifting_line`, `elliptic_wing` and `vlm`.
- Linear equations: `solve_dense`, a dense solver that works in a buffer that you give it.
- Every function works with `f32` and `f64`, and the crate works without the standard library
  (`no_std`).
- Every function returns an `Error` for a wrong input. It never panics.
- A validation report, `docs/validation-report.json`, with the largest error of each function.
