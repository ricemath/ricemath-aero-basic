# pyrmathaerobasic wheels

## Platforms

The workflow `.github/workflows/wheels.yml` builds these wheels with maturin:

| Operating system | CPU | Runner | Wheel platform tag | Python tag |
|---|---|---|---|---|
| Linux | x86_64 | `ubuntu-24.04` | `manylinux_*_x86_64` | `cp311-abi3` |
| Linux | aarch64 | `ubuntu-24.04-arm` | `manylinux_*_aarch64` | `cp311-abi3` |
| macOS 11.0 or newer | x86_64 | `macos-15-intel` | `macosx_11_0_x86_64` | `cp311-abi3` |
| macOS 11.0 or newer | arm64 | `macos-15` | `macosx_11_0_arm64` | `cp311-abi3` |
| Windows | AMD64 | `windows-2022` | `win_amd64` | `cp311-abi3` |

The workflow sets `manylinux: auto`, so maturin selects the manylinux version.
There is no musllinux wheel and no source distribution.

## Python versions

Each wheel uses the stable ABI from Python 3.11.
One wheel serves Python 3.11 and all later versions on its platform.
Free-threaded Python 3.13 and 3.14 do not load a stable ABI wheel.

## Contents of a wheel

- `pyrmathaerobasic/_native_pyo3`: the compiled pyo3 module.
- `pyrmathaerobasic/_ctypes.py`: the ctypes layer, and `pyrmathaerobasic/_lib/`: its C library (`.so`, `.dylib` or `.dll`).
- `pyrmathaerobasic/__init__.pyi` and `py.typed`: the types for a type checker.
- The licence texts.

## Tests of each wheel

The workflow installs each wheel in a new virtual environment on its own platform.
It runs the tests outside the repository folder, so the wheel uses only its own files.
Both layers replay each fixture row, and the bits must equal the result of the Rust core on that platform.
