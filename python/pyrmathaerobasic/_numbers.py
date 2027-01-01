# Copyright (c) 2026 Kevin J. Rice
"""Type-directed number forms, with no eager NumPy or C-library import."""

import ctypes as ct
import functools
import inspect
import math
import sys
from collections.abc import Callable
from fractions import Fraction
from importlib import import_module
from types import ModuleType
from typing import Any, cast

from . import _types


class _Ratio(ct.Structure):
    """The two signed 64-bit fields of the C ratio ABI."""

    _fields_ = (("num", ct.c_int64), ("den", ct.c_int64))


def _is_float32(value: object) -> bool:
    """Recognize NumPy scalars only when the caller already imported NumPy."""
    numpy = sys.modules.get("numpy")
    return numpy is not None and isinstance(value, numpy.float32)


def _leaves(value: object) -> list[Any]:
    """Inspect numeric sequences without consuming iterators or callbacks."""
    if isinstance(value, memoryview):
        return _leaves(value.tolist())
    numpy = sys.modules.get("numpy")
    if numpy is not None and isinstance(value, numpy.ndarray):
        return list(cast("Any", value).flat)
    if isinstance(value, (list, tuple)):
        return [leaf for item in value for leaf in _leaves(item)]
    return [value]


def _checked_float(value: object, *, single: bool = False) -> object:
    """Check exact integer conversion and finite single-precision range."""
    if isinstance(value, bool):
        message = "bool is not a real number argument"
        raise TypeError(message)
    if isinstance(value, (list, tuple)):
        converted = [_checked_float(v, single=single) for v in value]
        constructor = cast("Callable[..., object]", type(value))
        return constructor(*converted) if hasattr(value, "_fields") else constructor(converted)
    if isinstance(value, (int, Fraction)):
        result = float(value)
        if value.denominator == 1 and int(result) != value:
            message = "integer cannot be represented exactly by float"
            raise ValueError(message)
        value = result
    if (
        single
        and isinstance(value, (float, int))
        and math.isfinite(value)
        and abs(value) > float.fromhex("0x1.fffffep127")
    ):
        message = "argument is outside the finite f32 range"
        raise OverflowError(message)
    return value


def _ratio_call(
    name: str, values: tuple, real: list[str], params: list[str], *, exact: bool
) -> object:
    """Call the C ratio form using caller-owned input and output storage."""
    lowlevel = import_module("._ctypes", package=__package__)

    result_type = vars(lowlevel)["_SCALAR"][name][1]
    count = 1 if result_type is float else len(result_type.__annotations__)
    out_type = _Ratio if exact else ct.c_double
    out = (out_type * count)()
    args, kinds = [], []
    for param, value in zip(params, values, strict=True):
        if param in real:
            fraction = Fraction(value)
            if not (
                -(1 << 63) <= fraction.numerator < 1 << 63 and 0 < fraction.denominator < 1 << 63
            ):
                message = "ratio components are outside signed 64-bit range"
                raise OverflowError(message)
            args.append(_Ratio(fraction.numerator, fraction.denominator))
            kinds.append(_Ratio)
        else:
            code = vars(lowlevel)["_CODES"][name][params.index(param)]
            kind = {"i": ct.c_int32, "u": ct.c_uint32, "z": ct.c_size_t}[code]
            args.append(vars(lowlevel)["_whole"](value, 8 * ct.sizeof(kind), signed=code == "i"))
            kinds.append(kind)
    detail = lowlevel.ErrorDetail()
    raw = getattr(lowlevel.LIB, f"rm_aerobasic_{name}_ratio")
    function = ct.cast(
        raw,
        ct.CFUNCTYPE(ct.c_int32, *kinds, ct.POINTER(out_type), ct.POINTER(lowlevel.ErrorDetail)),
    )
    status = function(*args, out, ct.byref(detail))
    if status:
        raise _types.error_of(status, detail.field.decode(), detail.reason.decode(), None)
    result = [Fraction(v.num, v.den) for v in out] if exact else list(out)
    return result[0] if result_type is float else result_type(*result)


def _wrap(
    name: str,
    suffix: str,
    layer: ModuleType,
    spec: tuple[list[str], list[str], str],
) -> Callable:
    """Preserve the plain backend and dispatch only the real argument types."""
    params, real, ratio = spec[:3]
    function = getattr(layer, name + suffix)
    signature = inspect.Signature(
        [inspect.Parameter(p, inspect.Parameter.POSITIONAL_OR_KEYWORD) for p in params]
    )

    @functools.wraps(function)
    def call(*args: object, **kwargs: object) -> object:
        values = signature.bind(*args, **kwargs).args
        leaves = [
            v for p, value in zip(params, values, strict=True) if p in real for v in _leaves(value)
        ]
        if any(isinstance(v, bool) for v in leaves):
            message = "bool is not a real number argument"
            raise TypeError(message)
        single = bool(suffix) or (bool(leaves) and all(_is_float32(v) for v in leaves))
        rational = any(isinstance(v, (int, Fraction)) for v in leaves)
        mixed = any(isinstance(v, float) or _is_float32(v) for v in leaves)
        if rational and not mixed and not single and ratio != "-":
            return _ratio_call(name, values, real, params, exact=ratio == "exact")
        if ratio == "-" and any(isinstance(v, Fraction) for v in leaves):
            message = f"{name}: ratio form needs converted list or callback storage"
            raise TypeError(message)
        converted = tuple(
            _checked_float(v, single=single) if p in real else v
            for p, v in zip(params, values, strict=True)
        )
        return getattr(layer, name + ("_f32" if single else ""))(*converted)

    setattr(call, "__signature__", signature)
    return call
