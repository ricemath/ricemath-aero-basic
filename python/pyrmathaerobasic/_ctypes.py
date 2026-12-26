# Copyright (c) 2026 Kevin J. Rice
"""The ctypes layer: every function over the C library of `capi/`."""

import ctypes as ct
import importlib.util
import inspect
import os
import sys
from collections.abc import Callable, Iterable
from operator import index
from pathlib import Path
from typing import Self

from . import _types

PREFIX = "rm_aerobasic_"
VARIABLE = "RICEMATH_AERO_BASIC_LIB"
DETAIL_INDEX = 4
MAX_PANELS = 100_000
MAX_STATIONS = 500


class ErrorDetail(ct.Structure):
    """The C struct `RmAerobasicErrorDetail`."""

    _fields_ = (
        ("code", ct.c_int32),
        ("set", ct.c_uint32),
        ("expected", ct.c_uint64),
        ("found", ct.c_uint64),
        ("index", ct.c_uint64),
        ("expected_value", ct.c_double),
        ("found_value", ct.c_double),
        ("field", ct.c_char * 32),
        ("reason", ct.c_char * 128),
    )


# One letter for each C parameter: r real, p pointer to real, i int32_t, u uint32_t, z size_t.
_CODES = {
    "solve_dense": "pzzp",
    "naca4_thickness": "rrip",
    "naca4_camber": "rrrp",
    "naca4_surface": "rrrrip",
    "naca4_thickness_max": "rip",
    "joukowski_point": "rrrp",
    "joukowski_lift": "rrrp",
    "joukowski_cp": "rrrrp",
    "lifting_line": "rrrrrzpzp",
    "elliptic_wing": "rrrp",
    "naca5_constants": "rrp",
    "naca5_camber": "rrrp",
    "naca5_surface": "rrrrip",
    "naca5_reflex_constants": "ip",
    "naca5_reflex_camber": "irrp",
    "naca5_reflex_surface": "irrrip",
    "naca6_mean_line": "rrrp",
    "naca6_mean_line_g_h": "rp",
    "naca6_thickness": "irrp",
    "naca6_thickness_max": "ip",
    "naca6_leading_edge_radius": "irp",
    "naca6_surface": "irrrrp",
    "naca4_nodes": "rrripz",
    "hess_smith": "pzrpzpzp",
    "thin_naca4": "rrrp",
    "thin_naca4_fourier": "rrup",
    "vlm": "rrrrzpzp",
    "vlm_general": "rrrrzzirpzppzp",
    "lifting_line_general": "rrpzrpzp",
    "lifting_line_nonlinear": "rrpzc vrrupzp".replace(" ", ""),
    "thwaites_theta": "ppzrp",
    "thwaites_lambda": "rrrp",
    "thwaites_l_cb": "rp",
    "thwaites_h_cb": "rp",
    "kp_delta_star_ratio": "rp",
    "kp_theta_ratio": "rp",
    "kp_wall_shear_parameter": "rp",
    "head_h1_cb": "rp",
    "head_entrainment_f_cb": "rp",
    "ludwieg_tillmann_cf": "rrp",
    "standard_atmosphere": "rp",
    "geopotential_altitude": "rrp",
    "geometric_altitude": "rrp",
    "pressure_altitude": "rp",
    "density_altitude": "rp",
    "prandtl_glauert": "rrp",
}

# The functions with scalar arguments only: Python parameters and result type. The core needs a
# work buffer for the last two.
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
    "naca5_reflex_constants": ("designation", _types.Naca5ReflexConstants),
    "naca5_reflex_camber": ("designation design_cl x", _types.Camber),
    "naca5_reflex_surface": ("designation design_cl t x te", _types.Surface),
    "naca6_mean_line": ("a design_cl x", _types.Camber),
    "naca6_mean_line_g_h": ("a", _types.Naca6MeanLineGH),
    "naca6_thickness": ("family t x", _types.Naca6Thickness),
    "naca6_thickness_max": ("family", float),
    "naca6_leading_edge_radius": ("family t", float),
    "naca6_surface": ("family t a design_cl x", _types.Surface),
    "thin_naca4": ("m p alpha", _types.ThinAirfoil),
    "thin_naca4_fourier": ("m p n", float),
    "lifting_line": ("aspect_ratio taper alpha_root washout a0 n", _types.LiftingLine),
    "vlm": ("aspect_ratio taper sweep alpha n", _types.WingLift),
    "thwaites_lambda": ("theta nu dudx", float),
    "thwaites_l_cb": ("lam", float),
    "thwaites_h_cb": ("lam", float),
    "kp_delta_star_ratio": ("lam", float),
    "kp_theta_ratio": ("lam", float),
    "kp_wall_shear_parameter": ("lam", float),
    "head_h1_cb": ("h", float),
    "head_entrainment_f_cb": ("h1", float),
    "ludwieg_tillmann_cf": ("h re_theta", float),
    "standard_atmosphere": ("h", _types.Atmosphere),
    "geopotential_altitude": ("z r0", float),
    "geometric_altitude": ("h r0", float),
    "pressure_altitude": ("p", float),
    "density_altitude": ("rho", float),
    "prandtl_glauert": ("value mach", float),
}


def _module_file() -> Path | None:
    """Give the file of the pyo3 module, found without an import, or None."""
    try:
        spec = importlib.util.find_spec(f"{__package__}._native_pyo3")
    except (ImportError, ValueError):
        return None
    return Path(spec.origin) if spec is not None and spec.origin else None


def _find_library() -> Path:
    """Give the path of the C library: the variable, the wheel, the repository build, the module."""
    name = {
        "darwin": "libricemath_aero_basic_capi.dylib",
        "win32": "ricemath_aero_basic_capi.dll",
    }.get(sys.platform, "libricemath_aero_basic_capi.so")
    here = Path(__file__).resolve().parent
    configured = os.environ.get(VARIABLE)
    bundled = here / "_lib" / name
    built = here.parents[1] / "target" / "release" / name
    module = _module_file()
    candidates = [bundled, built] + ([module] if module else [])
    for path in [Path(configured)] if configured else candidates:
        if path.is_file():
            return path.resolve()
    message = (
        f"{VARIABLE}={configured!r}; wheel library={bundled}; repository library={built}; "
        f"pyo3 module file={module}"
    )
    raise _types.LibraryNotFoundError(message)


def _load() -> ct.CDLL:
    """Load the C library and declare the type of each function."""
    lib = ct.CDLL(str(_find_library()))
    for suffix, real in (("", ct.c_double), ("_f32", ct.c_float)):
        types = {
            "r": real,
            "p": ct.POINTER(real),
            "c": ct.CFUNCTYPE(real, ct.c_size_t, real, ct.c_void_p),
            "v": ct.c_void_p,
        }
        types |= {"i": ct.c_int32, "u": ct.c_uint32, "z": ct.c_size_t}
        for name, codes in _CODES.items():
            function = getattr(lib, PREFIX + name + suffix)
            function.argtypes = [*(types[c] for c in codes), ct.POINTER(ErrorDetail)]
            function.restype = ct.c_int32
    version = getattr(lib, PREFIX + "version")
    version.argtypes, version.restype = [], ct.c_char_p
    return lib


LIB = _load()
__version__ = getattr(LIB, PREFIX + "version")().decode()


def _call(name: str, *arguments: object) -> None:
    """Call a C function; raise the exception of a status that is not 0."""
    detail = ErrorDetail()
    status = getattr(LIB, PREFIX + name)(*arguments, ct.byref(detail))
    if status:
        steps = detail.index if detail.set & DETAIL_INDEX else None
        raise _types.error_of(status, detail.field.decode(), detail.reason.decode(), steps)


def _real(value: object) -> float:
    """Give a float argument; ctypes itself raises no `TypeError` for a wrong type."""
    return ct.c_double(value).value


def _whole(value: object, bits: int, *, signed: bool = False) -> int:
    """Give an integer argument; ctypes itself does not check the range of an integer."""
    number = index(value)
    low, high = (-(1 << bits - 1), 1 << bits - 1) if signed else (0, 1 << bits)
    if not low <= number < high:
        message = f"{number} is not in the range of a {bits}-bit integer"
        raise OverflowError(message)
    return number


def _size(value: object) -> int:
    """Give a `size_t` argument."""
    return _whole(value, 8 * ct.sizeof(ct.c_size_t))


def _edge(value: object) -> int:
    """Give a trailing edge code."""
    return _whole(value, 32, signed=True)


def _flat(values: Iterable, width: int) -> list[float]:
    """Give the values of a flat sequence, or of a sequence of rows of `width` values."""
    if isinstance(values, memoryview):
        values = values.tolist()
    out: list[float] = []
    for item in values:
        try:
            out.append(_real(item))
        except TypeError:
            row = [_real(v) for v in item]
            if len(row) != width:
                message = f"a row has {len(row)} values, expected {width}"
                raise ValueError(message) from None
            out.extend(row)
    return out


def _scalar(name: str, suffix: str, real: type[ct.c_double] | type[ct.c_float]) -> Callable:
    """Make a function that has scalar arguments only."""
    text, result = _SCALAR[name]
    names = text.split()
    kind = inspect.Parameter.POSITIONAL_OR_KEYWORD
    signature = inspect.Signature([inspect.Parameter(n, kind) for n in names])
    codes = _CODES[name]
    convert = {"r": _real, "i": _edge, "u": lambda v: _whole(v, 32), "z": _size}
    count = 1 if result is float else len(result.__annotations__)

    def function(*args: object, **kwargs: object) -> object:
        bound = signature.bind(*args, **kwargs).args
        values = [
            _whole(v, 32, signed=True) if n == "designation" else convert[c](v)
            for n, c, v in zip(names, codes, bound, strict=False)
        ]
        if "z" in codes:  # a work buffer of n * (n + 1) values; none when the core refuses n
            n = values[-1]
            size = n * (n + 1) if n <= MAX_STATIONS else 0
            values += [(real * max(1, size))(), size]
        out = (real * count)()
        _call(name + suffix, *values, out)
        return out[0] if result is float else result(*out)

    function.__signature__ = signature
    return function


def _arrays(suffix: str, real: type[ct.c_double] | type[ct.c_float]) -> dict[str, Callable]:
    """Make the functions that have an array argument or an array result."""

    def solve_dense(a: Iterable, n: int) -> tuple[float, ...]:
        n = _size(n)
        values = _flat(a, n + 1)
        out = (real * max(1, min(n, len(values))))()
        matrix = (real * max(1, len(values)))(*values)
        _call("solve_dense" + suffix, matrix, len(values), n, out)
        return tuple(out)

    def naca4_nodes(m: float, p: float, t: float, te: int, n: int) -> tuple[_types.Point, ...]:
        # The core refuses a count above the limit: one panel more is enough to get its error.
        count = min(_size(n), MAX_PANELS + 1) + 1
        out = (real * (2 * count))()
        _call("naca4_nodes" + suffix, *map(_real, (m, p, t)), _edge(te), out, count)
        return tuple(map(_types.Point, out[::2], out[1::2]))

    def hess_smith(nodes: Iterable, alpha: float) -> _types.Panel:
        values = _flat(nodes, 2)
        if len(values) % 2:
            message = "nodes must hold x, y pairs"
            raise ValueError(message)
        count = len(values) // 2
        panels = max(0, count - 1)
        size = count * (count + 1)
        points = (real * max(1, len(values)))(*values)
        work, cp, out = (real * max(1, size))(), (real * max(1, panels))(), (real * 3)()
        _call(
            "hess_smith" + suffix,
            points,
            count,
            _real(alpha),
            work,
            size,
            cp,
            panels,
            out,
        )
        return _types.Panel(*out, tuple(cp))

    def thwaites_theta(x: Iterable, u: Iterable, nu: float) -> float:
        xs, us = _flat(x, 1), _flat(u, 1)
        out = (real * 1)()
        if len(xs) != len(us):  # the C call has one length: give the error of the core
            raise _types.error_of(257, "x", "x and u need the same length, at least 2", None)
        _call(
            "thwaites_theta" + suffix,
            (real * max(1, len(xs)))(*xs),
            (real * max(1, len(us)))(*us),
            len(xs),
            _real(nu),
            out,
        )
        return out[0]

    return {f.__name__: f for f in (solve_dense, naca4_nodes, hess_smith, thwaites_theta)}


class _CallbackErrors(list[BaseException]):
    """Retain every callback exception until the C call has returned."""

    def __enter__(self) -> Self:
        return self

    def __exit__(self, _kind: object, error: BaseException | None, _trace: object) -> bool:
        if error is not None:
            self.append(error)
        return True


def _wing_signature(call: Callable, names: str) -> Callable:
    """Give an array-based wrapper its public parameter signature."""
    kind = inspect.Parameter.POSITIONAL_OR_KEYWORD
    signature = inspect.Signature([inspect.Parameter(n, kind) for n in names.split()])

    def function(*args: object, **kwargs: object) -> object:
        return call(signature.bind(*args, **kwargs).args)

    function.__signature__ = signature
    return function


def _wings(suffix: str, real: type[ct.c_double] | type[ct.c_float]) -> dict[str, Callable]:
    """Build both precisions of the expanded wing bindings."""

    def vlm_general(values: tuple) -> _types.WingMoment:
        aspect_ratio, taper, sweep, alpha, strips, rows, options = values
        spacing = options.get("spacing", 0)
        dihedral = options.get("dihedral", 0.0)
        camber_slope = options.get("camber_slope", ())
        moment_ref = options.get("moment_ref", (0.0, 0.0))
        n, m = _size(strips), _size(rows)
        slopes, ref = list(camber_slope), list(moment_ref)
        if len(ref) != 2:
            message = "moment_ref must contain two values"
            raise ValueError(message)
        count = n * m if n <= 100 and m <= 8 else 0
        out = (real * 3)()
        work = (real * (count * (count + 1)))()
        _call(
            "vlm_general" + suffix,
            _real(aspect_ratio),
            _real(taper),
            _real(sweep),
            _real(alpha),
            n,
            m,
            _edge(spacing),
            _real(dihedral),
            (real * len(slopes))(*slopes),
            len(slopes),
            (real * 2)(*ref),
            work,
            len(work),
            out,
        )
        return _types.WingMoment(*out)

    def lifting_line_general(values: tuple) -> _types.WingMoment:
        aspect_ratio, taper, alpha, a0 = values
        angles = list(alpha)
        work = (real * (len(angles) * (len(angles) + 1) if len(angles) <= 500 else 0))()
        out = (real * 3)()
        _call(
            "lifting_line_general" + suffix,
            _real(aspect_ratio),
            _real(taper),
            (real * len(angles))(*angles),
            len(angles),
            _real(a0),
            work,
            len(work),
            out,
        )
        return _types.WingMoment(*out)

    def lifting_line_nonlinear(values: tuple) -> _types.WingMoment:
        aspect_ratio, taper, alpha, section, damping, tolerance, max_steps = values
        angles = list(alpha)
        work = (real * (2 * len(angles)))()
        out = (real * 3)()
        errors = _CallbackErrors()
        callback_type = ct.CFUNCTYPE(real, ct.c_size_t, real, ct.c_void_p)

        def curve(station: int, angle: float, _context: object) -> float:
            with errors:
                return float(section(station, angle))
            return float("nan")

        callback = callback_type(curve)
        try:
            _call(
                "lifting_line_nonlinear" + suffix,
                _real(aspect_ratio),
                _real(taper),
                (real * len(angles))(*angles),
                len(angles),
                callback,
                None,
                _real(damping),
                _real(tolerance),
                _whole(max_steps, 32),
                work,
                len(work),
                out,
            )
        except _types.AeroBasicError:
            if errors:
                raise errors[0] from None
            raise
        return _types.WingMoment(*out)

    params = (
        "aspect_ratio taper sweep alpha strips rows options",
        "aspect_ratio taper alpha a0",
        "aspect_ratio taper alpha section damping tolerance max_steps",
    )
    return {
        f.__name__: _wing_signature(f, names)
        for f, names in zip(
            (vlm_general, lifting_line_general, lifting_line_nonlinear), params, strict=True
        )
    }


for _suffix, _type in (("", ct.c_double), ("_f32", ct.c_float)):
    _made = (
        _arrays(_suffix, _type)
        | _wings(_suffix, _type)
        | {n: _scalar(n, _suffix, _type) for n in _SCALAR}
    )
    for _name, _function in _made.items():
        _function.__name__ = _function.__qualname__ = _name + _suffix
        _function.__doc__ = f"Call `{PREFIX}{_name}{_suffix}` of the C library."
        globals()[_name + _suffix] = _function
