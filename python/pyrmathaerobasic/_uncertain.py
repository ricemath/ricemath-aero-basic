# Copyright (c) 2026 Kevin J. Rice
"""Uncertain numbers for the scalar functions, over the `_propagate` functions of the C library.

A caller's number is any object with numeric `nominal` and `std_dev` attributes. It is looked at
only after the plain call has refused an argument with `TypeError`, so the plain path is unchanged.
If the type also has a method `covariance(other)` (the covariance of the two numbers), the
correlation matrix goes to C. Each available result is `value + sum(g[i] * (x[i] - x[i].nominal))`
in the arithmetic of the caller, so the caller's type keeps the correlations of the results.
"""

import ctypes as ct
import functools
import math
import warnings
from collections.abc import Callable
from importlib import import_module
from operator import index
from types import ModuleType
from typing import Any, SupportsIndex, cast

from . import _types

_SCALAR = {
    "naca4_thickness": ("t x te", float),
    "naca4_camber": ("m p x", _types.Camber),
    "naca4_surface": ("m p t x te", _types.Surface),
    "naca4_thickness_max": ("t te", _types.ThicknessMax),
    "joukowski_point": ("mux muy theta", _types.Point),
    "joukowski_lift": ("mux muy alpha", _types.JoukowskiLift),
    "joukowski_cp": ("mux muy alpha theta", float),
    "elliptic_wing": ("aspect_ratio a0 alpha", _types.WingLift),
    "naca5_constants": ("design_cl p", _types.Naca5Constants),
    "naca5_camber": ("design_cl p x", _types.Camber),
    "naca5_surface": ("design_cl p t x te", _types.Surface),
    "naca5_reflex_camber": ("designation design_cl x", _types.Camber),
    "naca5_reflex_surface": ("designation design_cl t x te", _types.Surface),
    "naca6_mean_line": ("a design_cl x", _types.Camber),
    "naca6_mean_line_g_h": ("a", _types.Naca6MeanLineGH),
    "thin_naca4": ("m p alpha", _types.ThinAirfoil),
    "thin_naca4_fourier": ("m p n", float),
    "thwaites_lambda": ("theta nu dudx", float),
    "thwaites_l_cb": ("lam", float),
    "thwaites_h_cb": ("lam", float),
    "kp_delta_star_ratio": ("lam", float),
    "kp_theta_ratio": ("lam", float),
    "kp_wall_shear_parameter": ("lam", float),
    "head_h1_cb": ("h", float),
    "head_entrainment_f_cb": ("h1", float),
    "ludwieg_tillmann_cf": ("h re_theta", float),
    "mach_from_impact_pressure": ("qc static_pressure", float),
    "cas_from_mach": ("mach static_pressure", float),
    "tas_from_cas": ("cas static_pressure temperature", float),
    "total_temperature": ("static_temperature mach recovery_factor", float),
}
# Functions that keep plain numbers only: a measured argument gets a clear `TypeError`.
_PLAIN_ONLY = (
    "solve_dense",
    "naca4_nodes",
    "hess_smith",
    "thwaites_theta",
    "lifting_line",
    "vlm",
    "naca5_reflex_constants",
    "vlm_general",
    "lifting_line_general",
    "lifting_line_nonlinear",
)
_EXACT = {"designation": ct.c_int32, "te": ct.c_int32, "n": ct.c_uint32}
_NEAR_LIMIT, _UNAVAILABLE = 1, 2
_BAD_STD_DEV, _BAD_CORRELATION, _UNAVAILABLE_STATUS = 8, 9, 10
_FUNCTIONS: dict[tuple[str, str], tuple[Any, Any, Any]] = {}


NearLimitWarning = _types.NearLimitWarning


def _measured(value: object) -> bool:
    """Tell whether a value has the two attributes of an uncertain number."""
    return hasattr(value, "nominal") and hasattr(value, "std_dev")


def _find_measured(value: object, depth: int = 0) -> bool:
    """Tell whether a value, or a short sequence of values, holds an uncertain number."""
    if _measured(value):
        return True
    if depth < 3 and isinstance(value, (list, tuple)):
        return any(_find_measured(item, depth + 1) for item in value)
    return False


def _whole(name: str, value: SupportsIndex, kind: type) -> int:
    """Give an exact integer argument, with the range check of its C type."""
    number = index(value)
    bits = 8 * ct.sizeof(kind)
    low, high = (0, 1 << bits) if kind is ct.c_uint32 else (-(1 << bits - 1), 1 << bits - 1)
    if not low <= number < high:
        message = f"{name}: {number} is not in the range of a {bits}-bit integer"
        raise OverflowError(message)
    return number


def status_error(status: int, field: str, reason: str) -> _types.AeroBasicError:
    """Give the binding error of a status of the uncertainty ABI."""
    if status in (_BAD_STD_DEV, _BAD_CORRELATION):
        return _types.InvalidInputError(_types.ErrorKind.INVALID_INPUT, field, reason)
    if status == _UNAVAILABLE_STATUS:
        return _types.NotFiniteError(_types.ErrorKind.NOT_FINITE, field, reason)
    return _types.error_of(status, field, reason, None)


def _correlation(objects: list) -> list[float] | None:
    """Give the row-major correlation matrix when the numbers expose covariance, else None."""
    if not any(callable(getattr(x, "covariance", None)) for x in objects if x is not None):
        return None
    count = len(objects)
    sigma = [float(x.std_dev) if x is not None else 0.0 for x in objects]
    matrix = [0.0] * (count * count)
    for i, left in enumerate(objects):
        for j, right in enumerate(objects):
            if i == j:
                matrix[i * count + j] = 1.0
            elif left is not None and right is not None and sigma[i] > 0 and sigma[j] > 0:
                cover: Any = getattr(left, "covariance", None)
                if callable(cover):
                    matrix[i * count + j] = cast("float", cover(right)) / (sigma[i] * sigma[j])
    return matrix


def _lowlevel() -> ModuleType:
    """Load the ctypes layer: only a measured call needs the C library."""
    return import_module(__name__.rpartition(".")[0] + "._ctypes")


def _binding(name: str, suffix: str) -> tuple[Any, Any, Any]:
    """Give the C function, the real type and the output struct of a function."""
    lowlevel = _lowlevel()

    real = ct.c_float if suffix else ct.c_double
    names = _SCALAR[name][0].split()
    key = (name, suffix)
    out_type = type(
        "MeasuredOut",
        (ct.Structure,),
        {
            "_fields_": (
                ("value", real),
                ("std_dev", real),
                ("note", ct.c_uint32),
                ("reserved", ct.c_uint32),
            )
        },
    )
    if key not in _FUNCTIONS:
        raw = getattr(lowlevel.LIB, f"rm_aerobasic_{name}_propagate{suffix}")
        types: list = [ct.c_int32] if names[0] == "designation" else []
        types += [ct.POINTER(real)] * 3
        types += [_EXACT[n] for n in names if n in ("te", "n")]
        types += [
            ct.POINTER(out_type),
            ct.POINTER(real),
            ct.POINTER(lowlevel.ErrorDetail),
        ]
        function = ct.cast(raw, ct.CFUNCTYPE(ct.c_int32, *types))
        _FUNCTIONS[key] = (function, out_type, lowlevel.ErrorDetail)
    return _FUNCTIONS[key]


def _gather(name: str, bound: dict[str, Any]) -> tuple[list, list, list, list, list]:
    """Split the arguments into names, nominals, deviations, caller objects and exact values."""
    names, nominal, sigma, objects, exact = [], [], [], [], []
    for position, pname in enumerate(_SCALAR[name][0].split()):
        value = bound[pname]
        if pname in _EXACT:
            if _measured(value):
                message = f"{name}: {pname} is an exact choice and takes no uncertain number"
                raise TypeError(message)
            exact.append((pname, _whole(pname, value, _EXACT[pname])))
            continue
        if _measured(value):
            deviation = float(value.std_dev)
            if not (0.0 <= deviation < math.inf):
                reason = f"std_dev of {pname} must be finite and not negative"
                raise _types.InvalidInputError(
                    _types.ErrorKind.INVALID_INPUT | ((position + 1) << 8),
                    "std_dev",
                    reason,
                )
            names.append(pname)
            nominal.append(float(value.nominal))
            sigma.append(deviation)
            objects.append(value)
        else:
            names.append(pname)
            nominal.append(ct.c_double(value).value)
            sigma.append(0.0)
            objects.append(None)
    return names, nominal, sigma, objects, exact


def _note_text(note: int) -> str:
    """Give the static text of the C library for a note."""
    lowlevel = _lowlevel()

    raw = lowlevel.LIB.rm_aero_basic_note_text
    function = ct.cast(raw, ct.CFUNCTYPE(ct.c_char_p, ct.c_uint32))
    return (function(note) or b"").decode()


def _propagate(name: str, suffix: str, bound: dict[str, Any]) -> object:
    """Run the C propagation of a function and build its result."""
    names, nominal, sigma, objects, exact = _gather(name, bound)
    function, out_type, detail_type = _binding(name, suffix)
    real = ct.c_float if suffix else ct.c_double
    result_type = _SCALAR[name][1]
    fields = ("value",) if result_type is float else result_type._fields
    count, rows = len(names), len(fields)
    matrix = _correlation(objects)
    first = [v for n, v in exact if n == "designation"]
    last = [v for n, v in exact if n != "designation"]
    out, grad, detail = (out_type * rows)(), (real * (rows * count))(), detail_type()
    arguments = [
        *first,
        (real * count)(*nominal),
        (real * count)(*sigma),
        (real * (count * count))(*matrix) if matrix else None,
        *last,
        out,
        grad,
        ct.byref(detail),
    ]
    status = function(*arguments)
    if status:
        raise status_error(status, detail.field.decode(), detail.reason.decode())
    values, unavailable = [], {}
    for k, field in enumerate(fields):
        note = out[k].note
        kind = note & 255
        if kind == _UNAVAILABLE:
            unavailable[field] = _note_text(note)
            values.append(None)
            continue
        if kind == _NEAR_LIMIT:
            at = ((note >> 8) & 255) - 1  # the input of a note is counted from 1
            target = names[at] if 0 <= at < count else "unknown"
            text = f"{name}: input {target}: {_note_text(note)}"
            warnings.warn(text, NearLimitWarning, stacklevel=4)
        total = out[k].value
        for j, caller in enumerate(objects):
            if caller is not None:
                total = total + grad[k * count + j] * (caller - caller.nominal)
        values.append(total)
    if unavailable and (rows == 1 or len(unavailable) == rows):
        field = next(iter(unavailable))
        raise status_error(_UNAVAILABLE_STATUS, field, unavailable[field])
    if result_type is float:
        return values[0]
    answer = _result_class(result_type)(*values)
    answer.unavailable = unavailable
    return answer


@functools.cache
def _result_class(result_type: type) -> type:
    """Give a subclass of a result type that can also hold the `unavailable` reasons."""
    return type(result_type.__name__, (result_type,), {"__doc__": result_type.__doc__})


def wrap(name: str, function: Callable) -> Callable:
    """Give the function of a layer the uncertain path; the plain call is tried first."""
    base, suffix = (name[:-4], "_f32") if name.endswith("_f32") else (name, "")
    if base in _SCALAR:
        parameters = _SCALAR[base][0].split()

        @functools.wraps(function)
        def scalar(*args: object, **kwargs: object) -> object:
            try:
                return function(*args, **kwargs)
            except TypeError:
                if not (_find_measured(args) or _find_measured(tuple(kwargs.values()))):
                    raise
                bound = dict(zip(parameters, args, strict=False)) | kwargs
                if sorted(bound) != sorted(parameters) or len(args) > len(parameters):
                    raise
            return _propagate(base, suffix, bound)

        return scalar
    if base in _PLAIN_ONLY:

        @functools.wraps(function)
        def plain_only(*args: object, **kwargs: object) -> object:
            try:
                return function(*args, **kwargs)
            except TypeError as error:
                if _find_measured(args) or _find_measured(tuple(kwargs.values())):
                    message = f"{base} takes plain numbers only, not uncertain numbers"
                    raise TypeError(message) from error
                raise

        return plain_only
    return function
