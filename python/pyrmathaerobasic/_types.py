# Copyright (c) 2026 Kevin J. Rice
"""Result types, enumerations and exceptions. The pyo3 module and the ctypes layer share them."""

from enum import IntEnum
from typing import NamedTuple

# The functions in the order of the C library. Each one also has a form with the suffix `_f32`.
FUNCTION_NAMES = (
    "solve_dense",
    "naca4_thickness",
    "naca4_camber",
    "naca4_surface",
    "naca4_thickness_max",
    "joukowski_point",
    "joukowski_lift",
    "joukowski_cp",
    "lifting_line",
    "elliptic_wing",
    "naca5_constants",
    "naca5_camber",
    "naca5_surface",
    "naca4_nodes",
    "hess_smith",
    "thin_naca4",
    "thin_naca4_fourier",
    "vlm",
    "thwaites_theta",
    "thwaites_lambda",
    "thwaites_l_cb",
    "thwaites_h_cb",
    "kp_delta_star_ratio",
    "kp_theta_ratio",
    "kp_wall_shear_parameter",
    "head_h1_cb",
    "head_entrainment_f_cb",
    "ludwieg_tillmann_cf",
    "naca5_reflex_constants",
    "naca5_reflex_camber",
    "naca5_reflex_surface",
    "naca6_mean_line",
    "naca6_mean_line_g_h",
    "naca6_thickness",
    "naca6_thickness_max",
    "naca6_leading_edge_radius",
    "naca6_surface",
    "vlm_general",
    "lifting_line_general",
    "lifting_line_nonlinear",
    "standard_atmosphere",
    "geopotential_altitude",
    "geometric_altitude",
    "pressure_altitude",
    "density_altitude",
    "prandtl_glauert",
)
# Keep native replay numbers stable while following the C declaration order for exports.
_C_ORDER = FUNCTION_NAMES[:15] + FUNCTION_NAMES[28:37] + FUNCTION_NAMES[15:28] + FUNCTION_NAMES[37:]
FORMS = tuple(name + suffix for name in _C_ORDER for suffix in ("", "_f32"))

# The public classes of this file.
CLASSES = (
    "AeroBasicError",
    "Atmosphere",
    "Camber",
    "ErrorKind",
    "InvalidInputError",
    "JoukowskiLift",
    "LibraryNotFoundError",
    "LiftingLine",
    "Naca5Constants",
    "NearLimitWarning",
    "Naca5ReflexConstants",
    "Naca6MeanLineGH",
    "Naca6Thickness",
    "NotConvergedError",
    "NotFiniteError",
    "NullPointerError",
    "Panel",
    "PanicError",
    "Point",
    "SingularError",
    "Surface",
    "ThicknessMax",
    "ThinAirfoil",
    "TrailingEdge",
    "UnknownError",
    "WingLift",
    "WingMoment",
)


class TrailingEdge(IntEnum):
    """The trailing edge form of the NACA thickness polynomial."""

    OPEN = 0
    CLOSED = 1


class Atmosphere(NamedTuple):
    """Temperature (K), pressure (Pa), density (kg/m^3) and speed of sound (m/s)."""

    temperature: float
    pressure: float
    density: float
    speed_of_sound: float


class Camber(NamedTuple):
    """A point of a mean line: the ordinate (chord) and the slope (1)."""

    yc: float
    slope: float


class Surface(NamedTuple):
    """The upper point and the lower point of a section (chord)."""

    xu: float
    yu: float
    xl: float
    yl: float


class ThicknessMax(NamedTuple):
    """The chord position and the value of the maximum half thickness (chord)."""

    x: float
    value: float


class Point(NamedTuple):
    """A point of a section."""

    x: float
    y: float


class JoukowskiLift(NamedTuple):
    """The lift coefficient, the chord (map length) and the circulation of a Joukowski airfoil."""

    cl: float
    chord: float
    gamma: float


class LiftingLine(NamedTuple):
    """The wing lift coefficient, the induced drag coefficient and the span efficiency."""

    cl: float
    cdi: float
    e: float


class WingLift(NamedTuple):
    """The wing lift coefficient and the induced drag coefficient."""

    cl: float
    cdi: float


class WingMoment(NamedTuple):
    """Dimensionless lift, induced drag and pitching (VLM) or rolling moment."""

    cl: float
    cdi: float
    moment: float


class Naca5Constants(NamedTuple):
    """The constants of a standard NACA 5-digit mean line."""

    m: float
    k1: float


class ThinAirfoil(NamedTuple):
    """The zero-lift angle (rad), the lift and the moments about leading edge and quarter chord."""

    alpha_l0: float
    cl: float
    cm_le: float
    cm_c4: float


class Panel(NamedTuple):
    """The results of the Hess-Smith method: two lift values, the moment and `cp` per panel."""

    cl_circulation: float
    cl_pressure: float
    cm_origin: float
    cp: tuple[float, ...]


class ErrorKind(IntEnum):
    """The kind of a failure: the low byte of its status."""

    OK = 0
    INVALID_INPUT = 1
    NOT_FINITE = 2
    NOT_CONVERGED = 3
    SINGULAR = 4
    NULL_POINTER = 5
    PANIC = 6
    UNKNOWN_ERROR = 7


class AeroBasicError(Exception):
    """A failed calculation. Each kind of failure has its own subclass."""

    def __init__(
        self, status: int, name: str = "", reason: str = "", steps: int | None = None
    ) -> None:
        """Keep the C status, the argument name, the reason and the step count of the failure."""
        self.status = status
        self.kind: ErrorKind = ErrorKind(status & 255)
        self.position: int | None = (status >> 8) - 1 if status >> 8 else None
        self.name = name
        self.reason = reason
        self.steps = steps
        where = f" {name}" if name else ""
        super().__init__(f"{self.kind.name.lower()}{where}: {reason}")

    def __reduce__(self) -> tuple[type, tuple[int, str, str, int | None]]:
        """Give the constructor arguments, so that the exception can be pickled."""
        return type(self), (self.status, self.name, self.reason, self.steps)


class InvalidInputError(AeroBasicError, ValueError):
    """An argument is NaN, infinite, outside its range or of a wrong length."""


class NotFiniteError(AeroBasicError, ArithmeticError):
    """The arguments are valid, but a result is not finite."""


class NotConvergedError(AeroBasicError, ArithmeticError):
    """A root search did not end in its number of steps (`steps`)."""


class SingularError(AeroBasicError, ArithmeticError):
    """A linear system has no unique solution."""


class NullPointerError(AeroBasicError):
    """The C library received a null pointer."""


class PanicError(AeroBasicError):
    """The C library had an internal error."""


class UnknownError(AeroBasicError):
    """The C library gave an error that this package does not know."""


class NearLimitWarning(UserWarning):
    """The two-standard-deviation interval of an input leaves its range, or C reports a corner."""


class LibraryNotFoundError(OSError):
    """The C library of the ctypes layer is not at any of its locations."""


_ERRORS: dict[int, type[AeroBasicError]] = {
    ErrorKind.INVALID_INPUT: InvalidInputError,
    ErrorKind.NOT_FINITE: NotFiniteError,
    ErrorKind.NOT_CONVERGED: NotConvergedError,
    ErrorKind.SINGULAR: SingularError,
    ErrorKind.NULL_POINTER: NullPointerError,
    ErrorKind.PANIC: PanicError,
}


def error_of(status: int, name: str, reason: str, steps: int | None) -> AeroBasicError:
    """Give the exception of a C status that is not 0."""
    return _ERRORS.get(status & 255, UnknownError)(status, name, reason, steps)


class Naca5ReflexConstants(NamedTuple):
    """The dimensionless m, k1 and k2/k1 of a reflexed mean line."""

    m: float
    k1: float
    k2k1: float


class Naca6MeanLineGH(NamedTuple):
    """The dimensionless g and h of a NACA 6-series mean line."""

    g: float
    h: float


class Naca6Thickness(NamedTuple):
    """The half thickness and slope of a NACA 6-series section (chord units)."""

    y: float
    slope: float
