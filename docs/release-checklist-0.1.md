# Release checklist 0.1 (owner steps; nothing is published by this file)

## Steps for the first publish

1. Remove the line `publish = false` from `Cargo.toml`.
2. Run `tools/gate.sh`; its last line must be `GATE GREEN`.
3. Run `cargo package --offline --locked --list` and compare it with the list below.
4. Run `cargo publish --dry-run`.
5. Run `cargo publish`.
6. Tag `v0.1.0`.

## Package file list

Not run in the factory session: `cargo package --offline --locked --list --allow-dirty` was refused
there (no permission), and `cargo` is not on the PATH of that session. The list below is `git ls-files`
at this commit. `Cargo.toml` has no `include` or `exclude` key, so cargo packs every tracked file; step 3
must confirm it. The owner replaces this list with the real output.

- `.cargo/config.toml`, `.github/workflows/gate-prerequisites.mjs`, `.gitignore`
- `AGENTS.md`, `CHANGELOG.md`, `CITATION.cff`, `CLAUDE.md`, `Cargo.lock`, `Cargo.toml`
- `LICENSE-APACHE`, `LICENSE-MIT`, `NOTICE`, `PLAN.md`, `PROVENANCE.md`, `README.md`
- `deny.toml`, `rust-toolchain.toml`
- `docs/release-checklist-0.1.md`, `docs/validation-report.json`
- `spec/`: `joukowski.yaml`, `lifting_line.yaml`, `linalg.yaml`, `naca4.yaml`, `naca5.yaml`,
  `nodes.yaml`, `panel.yaml`, `thin_airfoil.yaml`, `vlm.yaml`
- `src/`: `error.rs`, `float.rs`, `joukowski.rs`, `lib.rs`, `lifting_line.rs`, `linalg.rs`, `naca4.rs`,
  `naca5.rs`, `nodes.rs`, `panel.rs`, `solve.rs`, `thin_airfoil.rs`, `vlm.rs`
- `tests/`: `common/mod.rs`, `joukowski.rs`, `lifting_line.rs`, `linalg.rs`, `naca4.rs`, `naca5.rs`,
  `nodes.rs`, `panel.rs`, `replay_guard.rs`, `thin_airfoil.rs`, `validation_report.rs`, `vlm.rs`
- `tests/fixtures/`: `MANIFEST`, `cases.tsv`, `cases_f32.tsv`
- `tools/`: `check_fixtures.py`, `check_specs.py`, `gate.sh`, `lint/` (7 files), `oracle/` (4 files)

`tests/fixtures/` and `tools/` are in the package by this list, because no `include` or `exclude` key is
set. The owner may add an `exclude` for them; that is an owner decision, not made here.

## crates.io package

`Cargo.toml` now has an `include` key, so the section "Package file list" above is out of date: the
package holds only the paths of `include`. The gate step `crates.io package: file list and size` checks
the list of `cargo package --list --allow-dirty --offline` and the size of a gzip tar archive of it.

Output line of the gate step:

    crates.io package: 67 files, archive 185281 bytes

Extra paths of `include` (outside `src/`, `tests/`, `examples/` and the release files), each read by a
test; the gate step holds them in the tuple `EXTRA`:

- `/docs/guide/**`: `tests/doc_examples.rs` (`include_str!` of the six guide pages; `docs/guide/index.md`
  and the folder are read with `std::fs`).
- `/docs/validation-report.json`: `tests/validation_report.rs` (`std::fs::read_to_string`).
- `/PLAN.md`, `/docs/c-api.md`, `/docs/wasm.md`, `/spec/**`: `tests/doc_examples.rs`, test
  `readme_and_guide_links_resolve` (each link target of `README.md` and of the guide pages must exist).

Owner steps for trusted publishing (after the first publish by hand):

1. crates.io, crate `ricemath-aero-basic`, Settings, Trusted Publishing: add GitHub with repository
   `ricemath/ricemath-aero-basic-rust`, workflow `release.yml`, environment `crates-io`.
2. GitHub, repository settings, Environments: add the environment `crates-io` with required reviewers.
3. Remove `publish = false` from `Cargo.toml` before the tag of a version that the workflow publishes.
   The workflow `.github/workflows/release.yml` runs on a pushed tag `v*`, checks that the tag is `v`
   plus the version of `Cargo.toml`, and publishes nothing for a version that is on crates.io. It has
   never run.

Proof of the packed files (run once, not a gate step):

- `cargo package --allow-dirty --offline`, last line:
  ``Finished `dev` profile [unoptimized + debuginfo] target(s) in 1.80s``
- `cargo test --offline` in a copy of `target/package/ricemath-aero-basic-0.1.0/` in a temporary folder
  outside the repository: exit 0, 20 lines `test result: ok.`, last line:
  `all doctests ran in 0.47s; merged doctests compilation took 0.44s`. The temporary folder was removed.

## Open points of PLAN.md ("Not measured or not done in the seed")

- The float mirror uses the C library of the host; the crate uses `libm` (factor 4 covers the difference).
- No comparison with worked examples of the books or with tabulated section data.
- The MSRV (1.85) has no 1.85 toolchain build.
- No CI workflow file: adding one is an owner step.
- Speed is not measured.

(The point "the stub methods were not written in the seed session" is closed: every row is written.)

## Owner decisions (the seven adjustments to the plan row FLUID-7)

1. No standard atmosphere in 0.1 (no wrapper of another crate; the 1976 layer table is data not read).
2. NACA 5-digit: standard mean lines only; `m` and `k1` computed, not copied from the printed table.
3. Panel method: Hess-Smith only; the linear-strength vortex panel method is later.
4. Vortex lattice: one chordwise row, equal strips, flat wing, planar wake.
5. Lifting line: straight, symmetric, trapezoidal wing with linear twist; symmetric terms only.
6. No viscous or compressible effects.
7. The books of Katz and Plotkin, Abbott and von Doenhoff, Anderson and the NACA reports were not read.
