# Install pyrmathaerobasic

## Python versions

The package needs Python 3.11 or newer.
Each platform has one wheel with the tag `cp311-abi3`.
This wheel uses the stable ABI, so it works on Python 3.11 and all later versions.
For the list of platforms, see [the wheel notes](python-wheels.md).

## Install with pip

```sh
pip install pyrmathaerobasic
```

The package has no runtime dependency.
The wheel holds the compiled code, so you do not need a compiler.

## Use a virtual environment

On Linux and macOS:

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install pyrmathaerobasic
```

On Windows (PowerShell):

```sh
py -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install pyrmathaerobasic
```

## Check the installation

Run this code in Python.
It prints the version, the layer in use and the half thickness of a 12 percent section at 30 percent of the chord.

```python
import pyrmathaerobasic as aero

print(aero.__version__, aero.BACKEND)
print(f"{aero.naca4_thickness(0.12, 0.3, aero.TrailingEdge.OPEN):.6f}")
```

The last line of the output is `0.060017`.

## Build from source

Do this procedure only when no wheel matches your platform.

1. Install Rust with `rustup`, and maturin 1.7 or later (below 2).
2. Get a copy of the repository and go to its root folder.
3. Build the C library and copy it into the package:

   ```sh
   cargo build --release --locked -p ricemath-aero-basic-capi
   mkdir -p python/pyrmathaerobasic/_lib
   cp target/release/libricemath_aero_basic_capi.so python/pyrmathaerobasic/_lib/
   ```

   On macOS, the file name ends in `.dylib`.
   On Windows, the file name is `ricemath_aero_basic_capi.dll`.
4. Build the wheel and install it:

   ```sh
   cd python
   maturin build --release --locked --out ../target/wheels
   python3 -m pip install --no-deps --no-index --find-links ../target/wheels pyrmathaerobasic
   ```

## Use a C library that you built

Only the ctypes layer uses the C library. [The Python notes](python-notes.md) describe the two layers.
The variable `RICEMATH_AERO_BASIC_LIB` can name the library file. Set it before you import the package.
Without it, the layer looks in `_lib/` of the package, then in `target/release/` of the repository.
When it finds no file, the import raises `LibraryNotFoundError`, a subclass of `OSError`.
The message gives the locations.

## Uninstall

```sh
python -m pip uninstall pyrmathaerobasic
```
