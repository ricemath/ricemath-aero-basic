"""Generate NACA 6-series mean-line references with mpmath at 60 digits.

The equation is that of NASA TM 4741 ("6-series", read directly). The slope is taken by
mpmath numerical differentiation, not by the closed form used in the crate. The ordinates
are checked to vanish at both ends. No Rust code is used. Run with Python's -I flag.
"""

from __future__ import annotations

import hashlib
import pathlib
import platform

import mpmath as mp

ROOT = pathlib.Path(__file__).resolve().parents[2]
VERSION = "1"


def gh(a: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
    """Return g and h of the mean-line equation."""
    g = -(a**2 * (mp.log(a) / 2 - mp.mpf(1) / 4) + mp.mpf(1) / 4) / (1 - a) if a else (
        -mp.mpf(1) / 4 / (1 - a))
    h = ((1 - a) ** 2 * mp.log(1 - a) / 2 - (1 - a) ** 2 / 4) / (1 - a) + g
    return g, h


def line(a: mp.mpf, cl: mp.mpf, x: mp.mpf) -> mp.mpf:
    """Return the ordinate; terms of the form t**2 ln t at t = 0 are zero."""
    def t2ln(t: mp.mpf) -> mp.mpf:
        return t**2 * mp.log(abs(t)) if t else mp.mpf(0)

    g, h = gh(a)
    xlx = x * mp.log(x) if x else mp.mpf(0)
    inner = (t2ln(a - x) / 2 - t2ln(1 - x) / 2 + (1 - x) ** 2 / 4 - (a - x) ** 2 / 4) / (1 - a)
    return cl / (2 * mp.pi * (a + 1)) * (inner - xlx + g - h * x)


def render() -> str:
    """Return deterministic TSV references."""
    out = [(f"# generator: tools/oracle/gen_naca6.py {VERSION}; Python {platform.python_version()}; "
            f"mpmath {mp.__version__}; 2026-12-22; 60 digits"),
           "# bound: k * type_epsilon * max(0.01, abs(o))",
           "function\tcase\targs\tindex\to\tk"]
    with mp.workdps(60):
        for a_s in ("0", "0.5", "0.8", "0.95"):
            a = mp.mpf(a_s)
            g, h = gh(a)
            out.append(f"naca6_mean_line_g_h\t{a_s}\t{a_s}\t0\t{mp.nstr(g, 50)}\t256")
            out.append(f"naca6_mean_line_g_h\t{a_s}\t{a_s}\t1\t{mp.nstr(h, 50)}\t256")
            for cl_s in ("0.4", "1.0"):
                cl = mp.mpf(cl_s)
                if abs(line(a, cl, mp.mpf(0))) > mp.mpf("1e-50") or abs(
                        line(a, cl, mp.mpf(1))) > mp.mpf("1e-50"):
                    msg = "end ordinate is not zero"
                    raise ValueError(msg)
                for x_s in ("0", "0.01", "0.1", "0.25", "0.5", "0.7", "0.8", "0.9", "0.99", "1"):
                    x = mp.mpf(x_s)
                    y = line(a, cl, x)
                    args = f"{a_s},{cl_s},{x_s}"
                    out.append(f"naca6_mean_line\t{a_s}\t{args}\t0\t{mp.nstr(y, 50)}\t512")
                    if x_s != "0":
                        dy = mp.diff(lambda t, a=a, c=cl: line(a, c, t), x,
                                     direction=-1 if x_s == "1" else 0)
                        out.append(f"naca6_mean_line\t{a_s}\t{args}\t1\t{mp.nstr(dy, 50)}\t8192")
    return "\n".join(out) + "\n"


def main() -> None:
    """Write data and its generator/data hashes."""
    data = ROOT / "tests/data/naca6.tsv"
    data.write_text(render(), encoding="utf-8")
    paths = [data, pathlib.Path(__file__).resolve()]
    manifest = [hashlib.sha256(p.read_bytes()).hexdigest() + "  " + str(p.relative_to(ROOT))
                for p in paths]
    (data.parent / "naca6.sha256").write_text("\n".join(manifest) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
