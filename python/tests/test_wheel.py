# Copyright (c) 2026 Kevin J. Rice
"""The installed wheel. Run it only in an environment that has the wheel and not the source tree."""

import importlib.machinery
import importlib.metadata
import re
import struct
import tomllib
from pathlib import Path

import pyrmathaerobasic as aero
from support import LAYERS, ROOT, layer

PACKAGE = Path(aero.__file__).resolve().parent


def test_the_package_is_the_installed_one() -> None:
    """The package is in site-packages and has the version of the project."""
    project = tomllib.loads((ROOT / "python/pyproject.toml").read_text(encoding="utf-8"))["project"]
    assert PACKAGE.parent.name == "site-packages"
    assert importlib.metadata.version("pyrmathaerobasic") == project["version"] == aero.__version__
    assert importlib.metadata.requires("pyrmathaerobasic") is None


def test_both_layers_load_the_files_of_the_wheel() -> None:
    """The compiled module and the C library come from the package folder."""
    pyo3, ctypes_layer = map(layer, LAYERS)
    module = Path(pyo3.__file__ or "").resolve()
    assert aero.BACKEND == "pyo3"
    assert module.parent == PACKAGE
    assert module.name.endswith(tuple(importlib.machinery.EXTENSION_SUFFIXES))
    library = Path(vars(vars(ctypes_layer)["LIB"])["_name"])  # the path that ctypes loaded
    assert library.parent == PACKAGE / "_lib"
    assert pyo3.__version__ == ctypes_layer.__version__
    args = (0.12, 0.3, 0)
    assert struct.pack("d", aero.naca4_thickness(*args)) == struct.pack(
        "d", pyo3.naca4_thickness(*args)
    )


def test_the_wheel_is_abi3_and_has_types_and_licences() -> None:
    """The tag is cp311-abi3; the stub, the marker and the licence texts are in the wheel."""
    distribution = importlib.metadata.distribution("pyrmathaerobasic")
    wheel = distribution.read_text("WHEEL") or ""
    assert re.search(r"^Tag: cp311-abi3-", wheel, re.MULTILINE), wheel
    names = {path.name for path in distribution.files or []}
    assert {"__init__.pyi", "py.typed", "LICENSE-MIT", "LICENSE-APACHE"} <= names
