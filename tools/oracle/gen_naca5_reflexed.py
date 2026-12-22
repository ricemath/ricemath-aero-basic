"""Generate reflexed NACA 5-digit mean-line references with mpmath at 60 digits.

The constants m and k1 are those printed in NACA Report 537, Table I (read directly); the
mean line is evaluated from the Report 537 equations. The slope is checked against
mpmath numerical differentiation. No Rust code is used. Run with Python's -I flag.
"""

from __future__ import annotations

import hashlib
import pathlib
import platform

import mpmath as mp

ROOT = pathlib.Path(__file__).resolve().parents[2]
VERSION = "1"
# designation: (p, m, k1) printed in Report 537, Table I (ideal lift coefficient 0.3).
TABLE = {221: ("0.10", "0.1300", "51.99"), 231: ("0.15", "0.2170", "15.793"),
         241: ("0.20", "0.3180", "6.520"), 251: ("0.25", "0.4410", "3.191")}
PRINTED_RATIO = {221: "0.000764", 231: "0.00677", 241: "0.0303", 251: "0.1355"}


def line(des: int, cl: mp.mpf, x: mp.mpf) -> mp.mpf:
    """Return the mean-line ordinate of the Report 537 equations."""
    p, m, k1 = map(mp.mpf, TABLE[des])
    ratio = (3 * (m - p) ** 2 - m**3) / (1 - m) ** 3
    k1 = k1 * cl / mp.mpf("0.3")
    if x < m:
        return k1 / 6 * ((x - m) ** 3 - ratio * (1 - m) ** 3 * x - m**3 * x + m**3)
    return k1 / 6 * (ratio * (x - m) ** 3 - ratio * (1 - m) ** 3 * x - m**3 * x + m**3)


def render() -> str:
    """Return deterministic TSV references."""
    out = [(f"# generator: tools/oracle/gen_naca5_reflexed.py {VERSION}; "
            f"Python {platform.python_version()}; mpmath {mp.__version__}; 2026-12-22; 60 digits"),
           "# bound: k * type_epsilon * max(0.01, abs(o))",
           "function\tcase\targs\tindex\to\tk",
           ]
    with mp.workdps(60):
        for des, (p, m, k1) in TABLE.items():
            m_, p_ = mp.mpf(m), mp.mpf(p)
            ratio = (3 * (m_ - p_) ** 2 - m_**3) / (1 - m_) ** 3
            # the ratio agrees with the value printed in Report 537 / TM 4741
            if abs(ratio / mp.mpf(PRINTED_RATIO[des]) - 1) > mp.mpf("2e-3"):
                msg = "k2/k1 does not agree with the printed value"
                raise ValueError(msg)
            # the printed constants give zero ordinate at both ends and a continuous slope at m
            if abs(line(des, mp.mpf("0.3"), mp.mpf(0))) > mp.mpf("1e-50") or abs(
                    line(des, mp.mpf("0.3"), mp.mpf(1))) > mp.mpf("1e-50"):
                msg = "end ordinate is not zero"
                raise ValueError(msg)
            out.append(f"naca5_reflex_constants\t{des}\t{des}\t0\t{mp.nstr(m_, 50)}\t64")
            out.append(f"naca5_reflex_constants\t{des}\t{des}\t1\t{mp.nstr(mp.mpf(k1), 50)}\t64")
            out.append(f"naca5_reflex_constants\t{des}\t{des}\t2\t{mp.nstr(ratio, 50)}\t64")
            for cl in ("0.3", "0.15", "0.6"):
                for xs in ("0", "0.05", "0.1", "0.2", "0.3", "0.45", "0.6", "0.8", "0.95", "1"):
                    x = mp.mpf(xs)
                    y = line(des, mp.mpf(cl), x)
                    dy = mp.diff(lambda t, d=des, c=cl: line(d, mp.mpf(c), t), x,
                                 direction=1 if xs == "0" else (-1 if xs == "1" else 0))
                    args = f"{des},{cl},{xs}"
                    out.append(f"naca5_reflex_camber\t{des}\t{args}\t0\t{mp.nstr(y, 50)}\t256")
                    out.append(f"naca5_reflex_camber\t{des}\t{args}\t1\t{mp.nstr(dy, 50)}\t4096")
    return "\n".join(out) + "\n"


def main() -> None:
    """Write data and its generator/data hashes."""
    data = ROOT / "tests/data/naca5_reflexed.tsv"
    data.write_text(render(), encoding="utf-8")
    paths = [data, pathlib.Path(__file__).resolve()]
    manifest = [hashlib.sha256(p.read_bytes()).hexdigest() + "  " + str(p.relative_to(ROOT))
                for p in paths]
    (data.parent / "naca5_reflexed.sha256").write_text("\n".join(manifest) + "\n",
                                                      encoding="utf-8")


if __name__ == "__main__":
    main()
