# Copyright (c) 2026 Kevin J. Rice
"""The public API: both layers have the same names, signatures, results and exceptions."""

import array
import ast
import copy
import inspect
import math
import os
import subprocess
import sys
from pathlib import Path

import pyrmathaerobasic as aero
import pytest
from pyrmathaerobasic import _types, _uncertain
from support import LAYERS, ROOT, layer

SYSTEM = [[2.0, 1.0, 3.0], [1.0, 3.0, 5.0]]
FLAT = [value for row in SYSTEM for value in row]


def run(code: str, **variables: str) -> subprocess.CompletedProcess[str]:
    """Run code in a new interpreter."""
    return subprocess.run(
        [sys.executable, "-"],
        input=code,
        env=os.environ | variables,
        capture_output=True,
        text=True,
        check=False,
    )


def test_public_names() -> None:
    """The package exports each class and both forms of each function, and nothing is missing."""
    exported = vars(aero)["__all__"]
    assert exported == [*_types.CLASSES, *_types.FORMS]
    assert all(hasattr(aero, name) for name in exported)
    assert aero.BACKEND == "pyo3"


_LATER = (
    "cas_from_mach cas_from_mach_at_altitude cas_from_tas cas_from_tas_at_altitude "
    "compressibility_ratio dynamic_pressure dynamic_pressure_at_altitude "
    "dynamic_pressure_from_tas dynamic_pressure_gamma eas_from_cas eas_from_cas_at_altitude "
    "eas_from_mach eas_from_tas feet_to_m impact_pressure impact_pressure_at_altitude "
    "impact_pressure_gamma kinematic_viscosity knots_to_ms mach_from_cas "
    "mach_from_cas_at_altitude mach_from_impact_pressure mach_from_impact_pressure_gamma "
    "mach_from_tas reynolds_number reynolds_per_length static_temperature sutherland_viscosity "
    "tas_from_cas tas_from_cas_at_altitude tas_from_eas tas_from_mach tas_from_mach_at_altitude "
    "total_temperature "
)


def test_every_c_function_has_a_python_function() -> None:
    """The names equal the exports of the C header, in the same order."""
    header = (ROOT / "capi/include/ricemath_aerobasic.h").read_text(encoding="utf-8")
    prefix = "int32_t rm_aerobasic_"
    names = [line[len(prefix) :].split("(")[0] for line in header.splitlines() if prefix in line]
    # Not in Python yet: a dependent task adds the airspeed and viscosity functions.
    later = {f"{n}{t}" for n in _LATER.split() for t in ("", "_f32")}
    # The forms of this language come with its own task.
    names = [
        n
        for n in names
        if n not in later
        and not any(n.endswith(s) and n.removesuffix(s) in names for s in ("_ratio", "_i64"))
    ]
    assert [n for n in names if n in _types.FORMS] == list(_types.FORMS)
    assert set(names) - set(_types.FORMS) == {"error_kind"}


def test_layers_and_stub_have_equal_signatures() -> None:
    """The parameters of the pyo3 module, the ctypes layer and the stub file are the same."""
    stub = ast.parse((Path(_types.__file__).parent / "__init__.pyi").read_text(encoding="utf-8"))
    stubs = {
        n.name: [a.arg for a in n.args.args] for n in stub.body if isinstance(n, ast.FunctionDef)
    }
    assert set(stubs) == set(_types.FORMS)
    for name in _types.FORMS:
        for module in map(layer, LAYERS):
            function = getattr(module, name)
            assert list(inspect.signature(function).parameters) == stubs[name], (
                module,
                name,
            )
            if module.__name__.endswith("._ctypes") and hasattr(function, "__signature__"):
                assert isinstance(function.__signature__, inspect.Signature)
            assert function.__doc__, (module, name)


@pytest.mark.parametrize("name", LAYERS)
def test_results_are_named(name: str) -> None:
    """Results with more than one value are named tuples; one value is a float."""
    module = layer(name)
    edge = aero.TrailingEdge.CLOSED
    nodes = module.naca4_nodes(0.02, 0.4, 0.12, edge, 24)
    assert isinstance(module.naca4_thickness(0.12, 0.3, edge), float)
    assert isinstance(nodes[0], aero.Point)
    assert len(nodes) == 25
    panel = module.hess_smith(nodes, 0.0698)
    assert isinstance(panel, aero.Panel)
    assert len(panel.cp) == 24
    assert 0.5 < panel.cl_circulation < 1.2
    assert isinstance(module.vlm(aspect_ratio=8, taper=1, sweep=0, alpha=0.1, n=4), aero.WingLift)
    for call, kind in (
        (module.naca4_camber(0.02, 0.4, 0.3), aero.Camber),
        (module.naca4_surface(0.02, 0.4, 0.12, 0.3, edge), aero.Surface),
        (module.naca4_thickness_max(0.12, edge), aero.ThicknessMax),
        (module.joukowski_point(0.1, 0.1, 0.0), aero.Point),
        (module.joukowski_lift(0.1, 0.1, 0.0), aero.JoukowskiLift),
        (module.lifting_line(8, 0.5, 0.05, 0, 6.2, 4), aero.LiftingLine),
        (module.naca5_constants(0.3, 0.15), aero.Naca5Constants),
        (module.thin_naca4(0.02, 0.4, 0.05), aero.ThinAirfoil),
    ):
        assert isinstance(call, kind)


@pytest.mark.parametrize("name", LAYERS)
def test_arrays_come_as_rows_flat_lists_or_buffers(name: str) -> None:
    """Each form of a matrix gives the same solution, and the input stays as it was."""
    module = layer(name)
    want = module.solve_dense(SYSTEM, 2)
    assert [round(value, 12) for value in want] == [0.8, 1.4]
    assert SYSTEM == [[2.0, 1.0, 3.0], [1.0, 3.0, 5.0]]
    buffer = array.array("d", FLAT)
    table = memoryview(buffer).cast("B").cast("d", (2, 3))
    for matrix in (
        FLAT,
        tuple(FLAT),
        buffer,
        memoryview(buffer),
        table,
        array.array("f", FLAT),
    ):
        assert module.solve_dense(matrix, 2) == want
    assert list(buffer) == FLAT
    single = module.solve_dense_f32(SYSTEM, 2)
    assert module.solve_dense_f32(array.array("f", FLAT), 2) == single
    nodes = module.naca4_nodes(0.0, 0.0, 0.12, 1, 8)
    flat = [value for point in nodes for value in point]
    assert module.hess_smith(flat, 0.1) == module.hess_smith(nodes, 0.1)


# Function, arguments, exception and C argument position (None: no argument is at fault).
FAILURES = [
    ("naca4_thickness", (0.0, 0.3, 0), aero.InvalidInputError, 0),
    ("naca4_thickness", (0.12, 0.3, 2), aero.InvalidInputError, 2),
    ("naca4_surface", (0.02, 0.4, 0.12, math.nan, 0), aero.InvalidInputError, 3),
    ("solve_dense", (FLAT, 3), aero.InvalidInputError, 0),
    ("solve_dense", ([], 0), aero.InvalidInputError, 2),
    ("solve_dense", ([1.0, 1.0, 1.0, 1.0, 1.0, 1.0], 2), aero.SingularError, None),
    ("hess_smith", ([], 0.1), aero.InvalidInputError, 0),
    ("hess_smith", ([(1.0, 0.0)], 0.1), aero.InvalidInputError, 0),
    ("naca4_nodes", (0.02, 0.4, 0.12, 0, 7), aero.InvalidInputError, 4),
    ("naca4_nodes", (0.02, 0.4, 0.12, 0, 1 << 60), aero.InvalidInputError, 4),
    ("lifting_line", (8, 0.5, 0.1, 0, 6.2, 501), aero.InvalidInputError, 5),
    ("lifting_line", (8, 0.5, 0.0, 0, 6.2, 4), aero.NotFiniteError, None),
    ("thin_naca4_fourier", (0.02, 0.4, 0), aero.InvalidInputError, 2),
    ("vlm", (8, 0.5, 0.1, 0, 1 << 60), aero.InvalidInputError, 4),
]


@pytest.mark.parametrize("layer_name", LAYERS)
@pytest.mark.parametrize("suffix", ["", "_f32"])
@pytest.mark.parametrize("failure", FAILURES)
def test_core_errors(layer_name: str, suffix: str, failure: tuple) -> None:
    """A core error raises the class of its kind, with the argument at fault."""
    name, args, kind, position = failure
    with pytest.raises(aero.AeroBasicError) as caught:
        getattr(layer(layer_name), name + suffix)(*args)
    error = caught.value
    assert type(error) is kind
    assert error.position == position
    assert error.reason in str(error)
    twin = copy.copy(error)  # through __reduce__, as pickle does it
    assert (type(twin), twin.args, vars(twin)) == (kind, error.args, vars(error))


# Arguments that do not reach the core: the same Python exception in both layers.
REFUSED = [
    ("naca4_thickness", ("0.1", 0.3, 0), TypeError),
    ("naca4_thickness", (0.1, 0.3, 0.0), TypeError),
    ("naca4_thickness", (0.1, 0.3), TypeError),
    ("naca4_thickness", (0.1, 0.3, 1 << 40), OverflowError),
    ("solve_dense", (FLAT, -1), OverflowError),
    ("solve_dense", (FLAT, 2.0), TypeError),
    ("solve_dense", ([[1.0, 2.0], [3.0, 4.0, 5.0, 6.0]], 2), ValueError),
    ("solve_dense", ("ab", 1), TypeError),
    ("hess_smith", ([1.0, 0.0, 1.0], 0.1), ValueError),
    ("hess_smith", ([(1.0, 0.0, 0.0)] * 4, 0.1), ValueError),
    ("thin_naca4_fourier", (0.02, 0.4, 1 << 32), OverflowError),
    ("vlm", (8, 0.5, 0.1, 0, -2), OverflowError),
]


@pytest.mark.parametrize("layer_name", LAYERS)
@pytest.mark.parametrize(("name", "args", "kind"), REFUSED)
def test_wrong_python_arguments(layer_name: str, name: str, args: tuple, kind: type) -> None:
    """A wrong type, count or integer range raises the usual Python exception."""
    with pytest.raises(kind) as caught:
        getattr(layer(layer_name), name)(*args)
    assert not isinstance(caught.value, aero.AeroBasicError)


def test_error_kinds_have_the_numbers_of_the_c_library() -> None:
    """Each kind has the number of the C header, and each kind above 0 its own class."""
    header = (ROOT / "capi/include/ricemath_aerobasic.h").read_text(encoding="utf-8")
    for kind in aero.ErrorKind:
        assert f"#define RM_AEROBASIC_{kind.name} {kind.value}\n" in header
    classes = [type(_types.error_of(kind, "", "", None)) for kind in aero.ErrorKind if kind]
    assert len(set(classes)) == len(aero.ErrorKind) - 1
    assert _types.error_of(3, "", "x", 9).steps == 9


def test_backend_selection() -> None:
    """The variable selects the ctypes layer, which needs a library file."""
    code = "import pyrmathaerobasic as a; print(a.BACKEND, a.vlm.__module__, a.__version__)"
    child = run(code, RICEMATH_AERO_BASIC_BACKEND="ctypes")
    version = aero.__version__
    assert child.stdout == f"ctypes pyrmathaerobasic._ctypes {version}\n", child.stderr
    child = run(
        code,
        RICEMATH_AERO_BASIC_BACKEND="ctypes",
        RICEMATH_AERO_BASIC_LIB="/no/library",
    )
    assert child.returncode == 1
    assert "LibraryNotFoundError: RICEMATH_AERO_BASIC_LIB='/no/library'" in child.stderr


@pytest.mark.parametrize("name", LAYERS)
def test_naca_family_references(name: str) -> None:
    """Replay NACA family rows in place for both precisions and reject invalid inputs."""
    module = layer(name)
    count = 0
    for file in ("naca5_reflexed", "naca6"):
        for line in (ROOT / f"tests/data/{file}.tsv").read_text().splitlines():
            if line.startswith(("#", "function")):
                continue
            f = line.split("\t")
            args = [float(v) for v in f[2].split(",")]
            if f[0].startswith("naca5_reflex"):
                args[0] = int(args[0])
            for suffix, eps in (("", 2**-52), ("_f32", 2**-23)):
                values = getattr(module, f[0] + suffix)(*args)
                if f[0] == "naca5_reflex_constants":
                    assert isinstance(values, aero.Naca5ReflexConstants)
                    values = (values.m, values.k1, values.k2k1)
                elif f[0] == "naca6_mean_line_g_h":
                    assert isinstance(values, aero.Naca6MeanLineGH)
                    values = (values.g, values.h)
                want = float(f[4])
                assert abs(values[int(f[3])] - want) <= float(f[5]) * eps * max(0.01, abs(want))
                count += 1
    assert count > 600
    for suffix in ("", "_f32"):
        for function, args in (
            ("naca5_reflex_constants", (210,)),
            ("naca5_reflex_camber", (221, 0, 0.5)),
            ("naca5_reflex_surface", (221, 0.3, 0, 0.5, 0)),
            ("naca6_mean_line", (0.5, 0.3, 0)),
            ("naca6_mean_line_g_h", (1,)),
        ):
            with pytest.raises(aero.InvalidInputError):
                getattr(module, function + suffix)(*args)


def test_uncertain_airspeed_functions() -> None:
    """The four uncertain airspeed functions propagate via the C library and reject bad inputs."""

    class U:
        def __init__(self, nominal: float, std_dev: float) -> None:
            self.nominal = nominal
            self.std_dev = std_dev

        def __sub__(self, other: float) -> "U":
            return U(self.nominal - other, self.std_dev)

        def __rmul__(self, other: float) -> "U":
            return U(other * self.nominal, abs(other) * self.std_dev)

        def __radd__(self, other: float) -> "U":
            return U(other + self.nominal, self.std_dev)

        def __add__(self, other: "U") -> "U":
            return U(self.nominal + other.nominal, math.hypot(self.std_dev, other.std_dev))

    def plain_reject(*_args: object, **_kwargs: object) -> object:
        raise TypeError

    m1 = _uncertain.wrap("mach_from_impact_pressure", plain_reject)(
        U(13861.45, 30.0), U(26436.0, 40.0)
    )
    assert abs(m1.nominal - 0.8) < 1e-6
    assert m1.std_dev > 0.0
    m2 = _uncertain.wrap("cas_from_mach", plain_reject)(U(0.8, 0.01), U(26436.0, 50.0))
    assert abs(m2.nominal - 146.9843256) < 1e-3
    assert m2.std_dev > 0.0
    m3 = _uncertain.wrap("tas_from_cas", plain_reject)(
        U(150.0, 1.0), U(26436.0, 100.0), U(223.15, 1.0)
    )
    assert m3.nominal > 150.0
    assert m3.std_dev > 0.0
    m4 = _uncertain.wrap("total_temperature", plain_reject)(
        U(223.15, 0.5), U(0.8, 0.01), U(0.9, 0.02)
    )
    assert abs(m4.nominal - 248.85688) < 1e-4
    assert m4.std_dev > 0.0
    with pytest.raises(aero.InvalidInputError):
        _uncertain.wrap("mach_from_impact_pressure", plain_reject)(U(-1.0, 1.0), U(26436.0, 1.0))
    with pytest.raises(aero.NotFiniteError):
        _uncertain.wrap("mach_from_impact_pressure", plain_reject)(U(0.0, 1.0), U(26436.0, 1.0))
