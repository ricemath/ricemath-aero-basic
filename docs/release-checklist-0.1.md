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
