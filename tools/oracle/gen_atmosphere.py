"""Write tests/fixtures/atmosphere.tsv and its two MANIFEST lines.

Independent reference values (mpmath, 50 digits) for the module `atmosphere`: the 1976 standard
atmosphere, the altitude maps and the Prandtl-Glauert rule. This file does not import, call or
copy the Rust crate. The base pressures are computed here layer by layer, none is typed.
The constants are those of the 1976 standard (R = 8.31432, not the CODATA value).

Run from the repository root:
    python -I tools/oracle/gen_atmosphere.py [--out PATH] [--no-manifest]
"""

from __future__ import annotations

import argparse
import hashlib
import pathlib
import sys
from typing import TYPE_CHECKING, Any

import mpmath as mp

if TYPE_CHECKING:
    from collections.abc import Callable

Num = Any

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
FIXTURE = "tests/fixtures/atmosphere.tsv"
GENERATOR = "tools/oracle/gen_atmosphere.py"
VERSION = "1.0"
HEADER_PREFIX = "# generator: tools/oracle/gen_fixtures.py "

G0, MM, R, GAMMA = mp.mpf("9.80665"), mp.mpf("0.0289644"), mp.mpf("8.31432"), mp.mpf("1.4")
LAYERS = [
    ("0", "-0.0065"),
    ("11000", "0"),
    ("20000", "0.001"),
    ("32000", "0.0028"),
    ("47000", "0"),
    ("51000", "-0.0028"),
    ("71000", "-0.002"),
]
TOP = mp.mpf("84852")
R0 = "6356766"


def step(t: Num, p: Num, lb: Num, dh: Num) -> tuple[Num, Num]:
    """Return (T, P) after dh metres in a layer of gradient lb."""
    t1 = t + lb * dh
    if lb == 0:
        return t1, p * mp.exp(-G0 * MM * dh / (R * t))
    return t1, p * (t / t1) ** (G0 * MM / (R * lb))


def bases() -> list[tuple[Num, Num, Num, Num]]:
    """Return the list of (H_b, L_b, T_b, P_b) of the 7 layers."""
    out, t, p = [], mp.mpf("288.15"), mp.mpf("101325")
    for i, (hs, ls) in enumerate(LAYERS):
        h, lb = mp.mpf(hs), mp.mpf(ls)
        out.append((h, lb, t, p))
        top = mp.mpf(LAYERS[i + 1][0]) if i + 1 < len(LAYERS) else TOP
        t, p = step(t, p, lb, top - h)
    return out


def atmosphere(h: Num) -> tuple[Num, Num, Num, Num]:
    """Return (T, P, rho, a) at geopotential altitude h."""
    layer = [b for b in bases() if b[0] <= h][-1] if h >= 0 else bases()[0]
    t, p = step(layer[2], layer[3], layer[1], h - layer[0])
    return t, p, p * MM / (R * t), mp.sqrt(GAMMA * R * t / MM)


def bisect(fn: Callable[[Num], Num], target: Num, lo: Num, hi: Num) -> Num:
    """Find h in [lo, hi] with fn(h) = target, fn falling; by bisection at 50 digits."""
    lo, hi = mp.mpf(lo), mp.mpf(hi)
    for _ in range(220):
        mid = (lo + hi) / 2
        if fn(mid) > target:
            lo = mid
        else:
            hi = mid
    return (lo + hi) / 2


def rows() -> list[tuple[str, str, list[str], Num]]:
    """Return (function, case, args, value); inputs are decimal strings read exactly by mpmath."""
    alts = [
        "-5000",
        "0",
        "5000",
        "11000",
        "15000",
        "20000",
        "25000",
        "32000",
        "40000",
        "47000",
        "49000",
        "51000",
        "60000",
        "71000",
        "80000",
        "84852",
    ]
    out = []
    for h in alts:
        vals = atmosphere(mp.mpf(h))
        out += [
            ("standard_atmosphere", n, [h], v)
            for n, v in zip(("T", "P", "rho", "a"), vals, strict=True)
        ]
    for z in ("-100000", "0", "1000", "10000", "80000"):
        r0 = mp.mpf(R0)
        out.append(("geopotential_altitude", "-", [z, R0], r0 * mp.mpf(z) / (r0 + mp.mpf(z))))
    for h in ("-100000", "0", "1000", "9984", "80000"):
        r0 = mp.mpf(R0)
        out.append(("geometric_altitude", "-", [h, R0], r0 * mp.mpf(h) / (r0 - mp.mpf(h))))
    for h in alts:
        for fn, idx in (("pressure_altitude", 1), ("density_altitude", 2)):
            with mp.workdps(50):
                s = mp.nstr(atmosphere(mp.mpf(h) + mp.mpf("0.5") * (h != "84852"))[idx], 30)
            tgt = mp.mpf(s)
            out.append((fn, "-", [s], bisect(lambda x, k=idx: atmosphere(x)[k], tgt, -5000, TOP)))
    for v, m in (("-0.6", "0.6"), ("0.1097", "0"), ("2.0", "0.5"), ("-1.2", "0.99")):
        out.append(("prandtl_glauert", "-", [v, m], mp.mpf(v) / mp.sqrt(1 - mp.mpf(m) ** 2)))
    return out


def fixture_text() -> str:
    """Return the fixture text (deterministic: no date, no clock)."""
    head = f"{HEADER_PREFIX}is not the writer; written by {GENERATOR} {VERSION}"
    head += f"; mpmath {mp.__version__}; 50 digits"
    cols = "function\tcase\targs\tvalue"
    with mp.workdps(50):
        body = ["\t".join((f, c, ",".join(a), str(mp.nstr(v, 40)))) for f, c, a, v in rows()]
    note = "# file: independent atmosphere reference values; inputs are exact decimals"
    return "\n".join([head, note, cols, *body]) + "\n"


def sha(path: pathlib.Path) -> str:
    """Return the sha256 hex digest of a file."""
    return hashlib.sha256(path.read_bytes()).hexdigest()


def update_manifest(
    fixture: pathlib.Path, name: str = FIXTURE, generator: str = GENERATOR
) -> None:
    """Replace or append only the two lines of one fixture and its generator; every other line stays as it is."""
    manifest = ROOT / "tests/fixtures/MANIFEST"
    body = [t for t in fixture.read_text(encoding="utf-8").splitlines() if not t.startswith("#")]
    mine = {
        name: sha(fixture) + "  " + str(len(body) - 1) + "  " + name,
        generator: sha(ROOT / generator) + "  0  " + generator,
    }
    kept = [
        line
        for line in manifest.read_text(encoding="utf-8").splitlines()
        if line.split(None, 2)[-1] not in mine
    ]
    kept += mine.values()
    manifest.write_text("\n".join(kept) + "\n", encoding="utf-8")


def main(
    name: str = FIXTURE,
    generator: str = GENERATOR,
    text: Callable[[], str] | None = None,
    label: str = "atmosphere",
) -> None:
    """Write the fixture, and update the MANIFEST lines unless --no-manifest is given."""
    ap = argparse.ArgumentParser(description=label + " oracle fixture writer")
    ap.add_argument("--out", default=str(ROOT / name))
    ap.add_argument("--no-manifest", action="store_true")
    opts = ap.parse_args()
    target = pathlib.Path(opts.out)
    target.write_text((text or fixture_text)(), encoding="utf-8")
    if opts.no_manifest is False:
        update_manifest(target, name, generator)
    sys.stderr.write(label + ": wrote " + str(target) + "\n")


if __name__ == "__main__":
    main()
