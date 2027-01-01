# Copyright (c) 2026 Kevin J. Rice
"""Basic aerodynamics: airfoil geometry, thin airfoils, panels, lifting line and vortex lattice.

The compiled pyo3 module `_native_pyo3` serves the package. Without it, the ctypes layer over the
C library does. `BACKEND` names the layer in use; RICEMATH_AERO_BASIC_BACKEND=ctypes selects the
ctypes layer. RICEMATH_AERO_BASIC_PYO3 can name a folder that holds a built `_native_pyo3` module.
"""

import os
from contextlib import suppress
from importlib import import_module
from types import ModuleType

from . import _types, _uncertain
from ._number_forms import _install

_folder = os.environ.get("RICEMATH_AERO_BASIC_PYO3")
if _folder and _folder not in __path__:
    __path__.append(_folder)


def _select() -> tuple[str, ModuleType]:
    """Give the name and the module of the layer that serves the package."""
    if os.environ.get("RICEMATH_AERO_BASIC_BACKEND") != "ctypes":
        with suppress(ImportError):
            return "pyo3", import_module(__name__ + "._native_pyo3")
    return "ctypes", import_module(__name__ + "._ctypes")


BACKEND, _layer = _select()
__version__ = _layer.__version__
globals().update({name: getattr(_types, name) for name in _types.CLASSES})
globals().update({name: _uncertain.wrap(name, call) for name, call in _install(_layer).items()})
globals()["__all__"] = [*_types.CLASSES, *_types.FORMS]
