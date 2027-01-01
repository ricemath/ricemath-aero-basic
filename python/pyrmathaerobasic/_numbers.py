# Copyright (c) 2026 Kevin J. Rice
"""Type-directed number forms, with no eager NumPy or C-library import."""

import ctypes as ct
import functools
import inspect
import math
import sys
from collections.abc import Callable
from fractions import Fraction
from types import ModuleType
from typing import Any

from . import _types


class _Ratio(ct.Structure):
    """The two signed 64-bit fields of the C ratio ABI."""

    _fields_ = (("num", ct.c_int64), ("den", ct.c_int64))


def _is_float32(value: object) -> bool:
    """Recognize NumPy scalars only when the caller already imported NumPy."""
    numpy = sys.modules.get("numpy")
    return numpy is not None and isinstance(value, numpy.float32)


def _leaves(value: Any) -> list[Any]:
    """Inspect numeric sequences without consuming iterators or callbacks."""
    if isinstance(value, (list, tuple)):
        return [leaf for item in value for leaf in _leaves(item)]
    return [value]


def _checked_float(value: Any, *, single: bool = False) -> Any:
    """Check exact integer conversion and finite single-precision range."""
    if isinstance(value, bool):
        message = "bool is not a real number argument"
        raise TypeError(message)
    if isinstance(value, (list, tuple)):
        return type(value)(_checked_float(v, single=single) for v in value)
    if isinstance(value, (int, Fraction)):
        result = float(value)
        if value.denominator == 1 and int(result) != value:
            message = "integer cannot be represented exactly by float"
            raise ValueError(message)
        value = result
    if single and isinstance(value, (float, int)) and math.isfinite(value):
        if abs(value) > float.fromhex("0x1.fffffep127"):
            message = "argument is outside the finite f32 range"
            raise OverflowError(message)
    return value


def _ratio_call(name: str, values: tuple, real: list[str], params: list[str], *, exact: bool) -> Any:
    """Call the C ratio form using caller-owned input and output storage."""
    from . import _ctypes

    result_type = _ctypes._SCALAR[name][1]
    count = 1 if result_type is float else len(result_type.__annotations__)
    out_type = _Ratio if exact else ct.c_double
    out = (out_type * count)()
    args, kinds = [], []
    for param, value in zip(params, values, strict=True):
        if param in real:
            fraction = Fraction(value)
            if not (-(1 << 63) <= fraction.numerator < 1 << 63 and 0 < fraction.denominator < 1 << 63):
                message = "ratio components are outside signed 64-bit range"
                raise OverflowError(message)
            args.append(_Ratio(fraction.numerator, fraction.denominator))
            kinds.append(_Ratio)
        else:
            code = _ctypes._CODES[name][params.index(param)]
            kind = {"i": ct.c_int32, "u": ct.c_uint32, "z": ct.c_size_t}[code]
            args.append(_ctypes._whole(value, 8 * ct.sizeof(kind), signed=code == "i"))
            kinds.append(kind)
    detail = _ctypes.ErrorDetail()
    raw = getattr(_ctypes.LIB, f"rm_aerobasic_{name}_ratio")
    function = ct.cast(raw, ct.CFUNCTYPE(ct.c_int32, *kinds, ct.POINTER(out_type), ct.POINTER(_ctypes.ErrorDetail)))
    status = function(*args, out, ct.byref(detail))
    if status:
        raise _types.error_of(status, detail.field.decode(), detail.reason.decode(), None)
    result = [Fraction(v.num, v.den) for v in out] if exact else list(out)
    return result[0] if result_type is float else result_type(*result)


def _wrap(name: str, suffix: str, layer: ModuleType, params: list[str], real: list[str], ratio: str) -> Callable:
    """Preserve the plain backend and dispatch only the real argument types."""
    function = getattr(layer, name + suffix)
    signature = inspect.Signature([inspect.Parameter(p, inspect.Parameter.POSITIONAL_OR_KEYWORD) for p in params])

    @functools.wraps(function)
    def call(*args: Any, **kwargs: Any) -> Any:
        values = signature.bind(*args, **kwargs).args
        leaves = [v for p, value in zip(params, values, strict=True) if p in real for v in _leaves(value)]
        if any(isinstance(v, bool) for v in leaves):
            message = "bool is not a real number argument"
            raise TypeError(message)
        single = bool(suffix) or bool(leaves) and all(_is_float32(v) for v in leaves)
        rational = any(isinstance(v, (int, Fraction)) for v in leaves)
        mixed = any(isinstance(v, float) or _is_float32(v) for v in leaves)
        if rational and not mixed and not single and ratio != "-":
            return _ratio_call(name, values, real, params, exact=ratio == "exact")
        if ratio == "-" and any(isinstance(v, Fraction) for v in leaves):
            message = f"{name}: ratio form needs converted list or callback storage"
            raise TypeError(message)
        converted = tuple(_checked_float(v, single=single) if p in real else v for p, v in zip(params, values, strict=True))
        return getattr(layer, name + ("_f32" if single else ""))(*converted)

    call.__signature__ = signature
    return call
