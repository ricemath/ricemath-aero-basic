"""Generate the public function inventory and seam calculations at 50 decimal digits.

Run after gen_plain_api.py: python3 tools/oracle/gen_uncertainty_scope.py
Only local Rust formulas are used; no source text or aerodynamic package is imported.
"""

from collections.abc import Callable
from pathlib import Path

import mpmath as mp

ROOT = Path(__file__).resolve().parents[2]
mp.mp.dps = 50

Scalar = Callable[[mp.mpf], mp.mpf]
Branch = Callable[[mp.mpf], tuple[mp.mpf, mp.mpf]]


def inventory() -> str:
    """Classify all pinned public Rust functions, including trait methods and helpers."""
    limits = {
        "naca4_thickness": (
            "t in (0,1], x in [0,1], te exact",
            "E: x=0 square-root endpoint; te selects a polynomial",
        ),
        "naca4_camber": ("m in [0,0.5], p in [0,1), p>0 if m>0; x in [0,1]", "C4: x=p; B: m=0"),
        "naca4_surface": (
            "camber limits; t in (0,1], te exact",
            "S4: x=p; E: x=0; B: m=0; te exact",
        ),
        "naca4_thickness_max": (
            "t in (0,1], te exact",
            "No interior seam; te selects a polynomial; bisection rounds the root",
        ),
        "thin_naca4": ("camber m,p limits; alpha finite", "T: break angle=1; B: m=0"),
        "thin_naca4_fourier": (
            "camber m,p limits; exact n in 1..=100000",
            "B: m=0; n=1 versus n>=2 is exact mode selection",
        ),
        "naca5_constants": (
            "design_cl in (0,2], p in [0.05,0.4]",
            "No interior seam; bisection rounds m",
        ),
        "naca5_camber": ("constants limits; x in [0,1]", "C5: x=m(p)"),
        "naca5_surface": (
            "constants limits; t in (0,1], x in [0,1], te exact",
            "S5: x=m(p); E: x=0; te exact",
        ),
        "naca5_reflex_camber": (
            "exact designation 221/231/241/251; design_cl in (0,2], x in [0,1]",
            "R: x=m(designation); designation selects an exact table row",
        ),
        "naca5_reflex_surface": (
            "reflex camber limits; t in (0,1], te exact",
            "RS: x=m(designation); E: x=0; exact designation and te",
        ),
        "naca6_mean_line_g_h": ("a in [0,1)", "E6: a=0 uses logarithm limit; a=1 excluded"),
        "naca6_mean_line": (
            "a in [0,1), design_cl in (0,2], x in (0,1]",
            "N6: x=a; E6: a=0 and x=1 logarithm limits; x=0 excluded",
        ),
        "joukowski_point": (
            "mux,muy in [0,0.5], theta finite radians",
            "No formula switch; map poles excluded by finite result check",
        ),
        "joukowski_lift": (
            "mux,muy in [0,0.5], alpha finite radians",
            "No interior model seam; chord extremum found by bisection",
        ),
        "joukowski_cp": (
            "mux,muy in [0,0.5], alpha,theta finite radians",
            "J: zero map derivative at trailing edge; no limiting value substituted",
        ),
        "elliptic_wing": ("aspect_ratio>0, a0>0, alpha finite radians", "No interior seam"),
        "thwaites_lambda": ("theta>=0, nu>0, dudx finite", "No interior seam"),
        "thwaites_l_cb": ("lambda in [-0.09,0.1]", "L: lambda=0"),
        "thwaites_h_cb": ("lambda in [-0.09,0.1]", "No interior seam; one polynomial"),
        "kp_delta_star_ratio": ("lambda in [-12,12]", "No interior seam"),
        "kp_theta_ratio": ("lambda in [-12,12]", "No interior seam"),
        "kp_wall_shear_parameter": (
            "lambda in [-12,12]",
            "No interior seam; zero at -12 is an endpoint, no clamp",
        ),
        "head_h1_cb": ("h>1.1", "H: h=1.6"),
        "head_entrainment_f_cb": ("h1>3", "No interior seam; singular boundary h1=3"),
        "ludwieg_tillmann_cf": (
            "h>1, re_theta>0; fit intended for h=1.2..2.8, re_theta=250..10000",
            "No interior seam; power evaluated through f64",
        ),
    }
    out = []
    for line in (ROOT / "tests/data/plain_api.txt").read_text().splitlines():
        if not line.startswith("rust|"):
            continue
        key = line.split("=", 1)[0].removeprefix("rust|")
        module, name = key.split("::", 1)
        if name in limits:
            bound, seams = limits[name]
            status = "In scope"
        else:
            bound, seams = "See the linked source contract", "Not applicable"
            if module == "Float":
                status = "Out: numeric trait helper"
            elif name == "naca5_reflex_constants":
                status = "Out: integer designation only; exact table selection"
            elif name == "VlmOptions::plain":
                status = "Out: options helper, no real input"
            elif name in {"batch_kernel", "force_scalar_kernel"}:
                status = "Out: implementation selection helper"
            else:
                status = "Out: arrays, caller work buffers or callbacks"
        path = "float" if module == "Float" else module
        out.append(f"| `{key}` | {status} | {bound} | {seams}; [source](../src/{path}.rs) |")
    return "\n".join(out)


def number(value: mp.mpf) -> str:
    """Print 18 significant digits from a calculation at 50 decimal digits."""
    return mp.nstr(value, 18)


def seam(label: str, left: Scalar, right: Scalar, point: mp.mpf, sigma: str = "0.01") -> str:
    """Compute analytic branch limits and derivatives with arbitrary precision."""
    step = right(point) - left(point)
    classification = "corner" if abs(step) <= mp.mpf(sigma) / 100 else "jump"
    return (
        f"| {label} | {number(step)} | {number(mp.diff(left, point))} | "
        f"{number(mp.diff(right, point))} | {classification} |"
    )


def surface(yc: mp.mpf, slope: mp.mpf, x: mp.mpf, t: mp.mpf, sign: int) -> tuple[mp.mpf, mp.mpf]:
    """Apply the source's normal-thickness surface formula at high precision."""
    yt = (
        5
        * t
        * (
            mp.mpf("0.2969") * mp.sqrt(x)
            + x
            * (
                mp.mpf("-0.1260")
                + x * (mp.mpf("-0.3516") + x * (mp.mpf("0.2843") - mp.mpf("0.1015") * x))
            )
        )
    )
    norm = mp.sqrt(1 + slope * slope)
    return x - sign * yt * slope / norm, yc + sign * yt / norm


def geometry_seams() -> list[str]:
    """Compute camber and surface junction steps and both x derivatives."""
    m, p, t, cl = map(mp.mpf, ["0.02", "0.4", "0.12", "0.3"])

    def c4l(x: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
        return (m * x * (2 * p - x) / (p * p), 2 * m * (p - x) / (p * p))

    def c4r(x: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
        return (m * (1 - x) * (1 + x - 2 * p) / (1 - p) ** 2, 2 * m * (p - x) / (1 - p) ** 2)

    junction = mp.findroot(lambda z: z * (1 - mp.sqrt(z / 3)) - mp.mpf("0.15"), mp.mpf("0.2"))

    def unit_slope(theta: mp.mpf) -> mp.mpf:
        x = (1 - mp.cos(theta)) / 2
        return (
            (3 * x * x - 6 * junction * x + junction * junction * (3 - junction)) / 6
            if x < junction
            else -(junction**3) / 6
        )

    angle = mp.acos(1 - 2 * junction)
    k = cl / (2 * mp.quad(lambda th: unit_slope(th) * mp.cos(th), [0, angle, mp.pi]))

    def c5l(x: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
        return (
            k / 6 * (x**3 - 3 * junction * x * x + junction * junction * (3 - junction) * x),
            k / 6 * (3 * x * x - 6 * junction * x + junction * junction * (3 - junction)),
        )

    def c5r(x: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
        return (k * junction**3 / 6 * (1 - x), -k * junction**3 / 6)

    rows = []
    for label, left, right, point in [("C4", c4l, c4r, p), ("C5", c5l, c5r, junction)]:
        rows.extend(branch_rows(label, left, right, point, t))
    for designation, pos, junction_text, k_text in [
        (221, "0.1", "0.13", "51.99"),
        (231, "0.15", "0.217", "15.793"),
        (241, "0.2", "0.318", "6.520"),
        (251, "0.25", "0.441", "3.191"),
    ]:
        rows.extend(reflex_rows(designation, pos, junction_text, k_text, t))
    return rows


def branch_rows(label: str, left: Branch, right: Branch, point: mp.mpf, t: mp.mpf) -> list[str]:
    """Compare each numeric component at a camber or surface junction."""
    rows = []
    for i, component in enumerate(["height", "slope"]):
        rows.append(
            seam(
                f"{label} {component}", lambda x, i=i: left(x)[i], lambda x, i=i: right(x)[i], point
            )
        )
    for sign, side in [(1, "upper"), (-1, "lower")]:
        for i, axis in enumerate(["x", "y"]):
            rows.append(
                seam(
                    f"{label.replace('C', 'S').replace('R', 'RS')} {side} {axis}",
                    lambda x, i=i, sign=sign: surface(*left(x), x, t, sign)[i],
                    lambda x, i=i, sign=sign: surface(*right(x), x, t, sign)[i],
                    point,
                )
            )
    return rows


def reflex_rows(
    designation: int, pos_text: str, junction_text: str, k_text: str, t: mp.mpf
) -> list[str]:
    """Build reflexed branch formulas at one exact table designation."""
    pos, junction, k = map(mp.mpf, [pos_text, junction_text, k_text])
    ratio = (3 * (junction - pos) ** 2 - junction**3) / (1 - junction) ** 3
    common = ratio * (1 - junction) ** 3 + junction**3

    def left(x: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
        return (
            k / 6 * ((x - junction) ** 3 - common * x + junction**3),
            k / 6 * (3 * (x - junction) ** 2 - common),
        )

    def right(x: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
        return (
            k / 6 * (ratio * (x - junction) ** 3 - common * x + junction**3),
            k / 6 * (3 * ratio * (x - junction) ** 2 - common),
        )

    return branch_rows(f"R {designation}", left, right, junction, t)


def remaining_seams() -> list[str]:
    """Calculate finite logarithm limits and one-sided endpoint slopes."""

    def gh(a: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
        term = a * a * (mp.log(a) / 2 - mp.mpf("0.25")) if a else mp.mpf(0)
        g = -(term + mp.mpf("0.25")) / (1 - a)
        return g, (1 - a) * (mp.log(1 - a) / 2 - mp.mpf("0.25")) + g

    a, cl = mp.mpf("0.8"), mp.mpf("0.4")
    h = gh(a)[1]
    slope = cl / (2 * mp.pi * (a + 1)) * (mp.log(1 - a) - mp.log(a) - 1 - h)
    rows = [
        f"| N6 height, x=a=0.8, design_cl=0.4 | 0 | {number(slope)} | {number(slope)} | corner |",
        "| N6 slope, same point | 0 | -infinity | -infinity | corner |",
    ]
    for i, name in enumerate(["g", "h"]):
        derivative = mp.diff(lambda z, i=i: gh(z)[i], mp.mpf(0), direction=1)
        rows.append(
            f"| E6 {name}, a=0 | 0 (right limit) | outside domain | "
            f"{number(derivative)} | one-sided |"
        )
    return rows


def main() -> None:
    """Write an inventory with reproducible seam evidence and explicit limitations."""
    rows = geometry_seams() + remaining_seams()
    rows += [
        seam(
            "L lambda=0",
            lambda z: mp.mpf("0.22") + mp.mpf("1.57") * z - mp.mpf("1.8") * z * z,
            lambda z: (
                mp.mpf("0.22") + mp.mpf("1.402") * z + mp.mpf("0.018") * z / (z + mp.mpf("0.107"))
            ),
            mp.mpf(0),
        ),
        seam(
            "H h=1.6",
            lambda z: mp.mpf("3.3") + mp.mpf("0.8234") * (z - mp.mpf("1.1")) ** mp.mpf("-1.287"),
            lambda z: mp.mpf("3.3") + mp.mpf("1.5501") * (z - mp.mpf("0.6778")) ** mp.mpf("-3.064"),
            mp.mpf("1.6"),
        ),
    ]

    def direct(z: mp.mpf) -> mp.mpf:
        return (mp.sin(z) * (2 + mp.cos(z)) - z * (1 + 2 * mp.cos(z))) / 4

    def series(z: mp.mpf) -> mp.mpf:
        return sum(
            (-1) ** k
            * ((2 + 4**k) / mp.factorial(2 * k + 1) - 2 / mp.factorial(2 * k))
            * z ** (2 * k + 1)
            / 4
            for k in range(2, 16)
        )

    rows.append(seam("T fore-gap at theta=1", series, direct, mp.mpf(1)))
    text = (
        """# Uncertainty scope of the plain Rust API

Generated by `python3 tools/oracle/gen_uncertainty_scope.py` after
`python3 -I tools/oracle/gen_plain_api.py`. No library source changes are part of this inventory.
The compatibility data characterizes native plain calls; it is not an accuracy oracle.

A real scalar input and a scalar or fixed small numeric record is in scope. Exact choices
(trailing edge, designation, Fourier order) stay exact. Slice, callback, batch and helper APIs
are outside this first uncertainty layer. All real inputs must be finite. Bounds below are
accepted mathematical domains, not guarantees against intermediate overflow or singular results.
Names include their defining module; crate-root re-exports denote the same functions.

| Public function | Decision | Input limits | Seams and source |
|---|---|---|---|
"""
        + inventory()
        + """

## Junction calculations

mpmath VERSION at 50 decimal digits, with exact decimal constants from the local source formulas;
18 significant digits are shown. Residual steps below 1e-45 reflect 50-digit rounding
of continuous formulas. These are branch limits, not finite-difference samples of
the Rust implementation. A step is right limit minus left limit. Slopes differentiate with
respect to the crossing input with the other inputs held fixed. For camber/surface examples,
m=0.02, p=0.4, t=0.12, design_cl=0.3, open trailing edge; standard 5-digit p=0.15.
Reflex rows cover every exact designation. Surface coordinates are differentiated separately.

For classification, use a typical **output** std_dev of 0.01 in the output's own units
(chord units for positions, dimensionless for slopes and shape factors). A step of at most
0.0001 (1% of that std_dev) is a corner; a larger step is a jump. A caller must repeat this
comparison for its actual output std_dev. Smooth junctions are included in the corner class
under this step-based rule even when their slopes agree. A change of exact selector is not
an uncertainty seam: no fractional designation, mode or trailing-edge value is accepted.

| Seam / component | Value step | Left slope | Right slope | Result for std_dev=0.01 |
|---|---|---|---|---|
"""
        + "\n".join(rows)
        + """

## Endpoints, singularities and remaining formula switches

- **B, m=0:** only the right side is in the domain. At fixed p>0 the zero-camber
  branch is the exact continuous limit of the nonzero branch: step 0, left slope
  unavailable, right slope is the camber-linear coefficient (or its surface derivative).
  At p=0 only m=0 is accepted; a two-sided real neighborhood does not exist.
- **E, x=0:** height step 0 from the right; thickness derivative is +infinity
  for every t>0, so surface derivatives may also be infinite. Left slopes are outside
  the domain. These endpoints need one-sided uncertainty support, not jump treatment.
- **E6:** a=0 uses the limit a^2 ln(a)=0, step 0. For g,h the right derivatives
  are -1/4 and -1/2, respectively; left derivatives are outside the domain. At x=1
  the value and slope have finite left limits; the derivative of the returned slope
  diverges logarithmically. There is no right-domain slope. At a=1 and x=0 the
  mean-line API rejects the input; no numerical value step is defined.
- **N6, x=a**, 0<a<1: t ln|t| and t^2 ln|t| use their exact zero limits.
  Both returned values have step 0. The height has equal finite left/right derivatives
  (the returned slope); its derivative is continuous. The derivative of the returned
  slope tends to -infinity on both sides for design_cl>0. Corner by the step rule,
  but a finite linear uncertainty estimate for the slope is invalid at this seam.
- **T:** the tabulated series/direct switch is the internal fore-gap. Its contribution
  to alpha_l0 is multiplied by (2m/p^2)/pi, p=(1-cos(1))/2. The cl step is -2pi
  times the alpha_l0 step; cm_le and cm_c4 do not use this switch. Scaling does not
  change its corner classification at the stated typical std_dev.
- **J:** at theta=-beta modulo 2pi the map derivative vanishes. The plain pressure
  formula has 0/0, with no branch supplying a finite value. A floating-point call
  may return NotFinite or a cancellation-sensitive finite number. No finite step or
  pair of slopes can be assigned to the plain API there. For mux=muy=0 the leading
  edge theta=pi is also singular. Keep uncertainty support away from these poles.
- Bisection endpoint and midpoint choices, hypot scaling and f32/f64 rounding do
  not introduce a new aerodynamic regime. Root outputs have floating-point quantization;
  this table describes their underlying real formulas, not every last-bit rounding step.
  No in-scope function clamps a valid real input to a different regime.

The calculated seams are a scope inventory, not an implemented uncertainty propagation
policy or an accuracy promise. See the linked source for error order and output component names.
"""
    )
    (ROOT / "docs/uncertainty-scope.md").write_text(
        text.replace("VERSION", mp.__version__), encoding="utf-8"
    )


if __name__ == "__main__":
    main()
