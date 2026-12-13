# Release of the Python package

The workflow `.github/workflows/wheels.yml` builds the wheels of `pyrmathaerobasic`. On a tag `py-v<version>` its
job `publish` uploads them to PyPI with trusted publishing: there is no token and no secret. Nothing is
uploaded by a commit, by a merge, by a Rust tag `v*` or by a manual run, which only builds and tests the wheels.

## Trusted publisher (once, before the first release)

On PyPI, add a trusted publisher with these fields:

| Field | Value |
|---|---|
| PyPI project name | `pyrmathaerobasic` |
| Owner | `ricemath` |
| Repository name | `ricemath-aero-basic` |
| Workflow name | `wheels.yml` |
| Environment name | `pypi` |

## Steps

The Python version is the crate version: `version` in `python/pyproject.toml` equals `version` in the root
`Cargo.toml`, and the gate fails when they differ. The first PyPI release is 0.1.1.

1. Set the new version in the root `Cargo.toml` and in `python/pyproject.toml`, and in the files that the gate names.
2. Merge the change to `main`, and start the workflow `wheels` by hand. All wheel jobs must pass.
3. Push the tag `py-v<version>` on `main`, for example `py-v0.1.1`.
   The job `publish` stops when the tag and the version differ, or when a wheel is missing.
