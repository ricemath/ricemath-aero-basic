"""Write tests/fixtures/airspeed.tsv and its two MANIFEST lines.

Independent reference values (mpmath, 50 digits) for the modules `airspeed` and `viscosity`:
impact pressure, the inverse by an own bisection, calibrated, true and equivalent airspeed,
dynamic pressure, total temperature, Sutherland viscosity and the Reynolds numbers. This file
does not import, call or copy the Rust crate. 80 cases: Mach 0 to 5, pressures falling from
101325 Pa to about 1200 Pa (plain numbers, the altitude range 0 to 30 km), temperatures from
288.15 K down to 216.65 K (plain numbers). The constants are those of the 1976 standard as in
gen_atmosphere.py (R = 8.31432 J/(mol K), M = 0.0289644 kg/mol, g = 1.4, P0, T0).

Run from the repository root:
    python -I tools/oracle/gen_airspeed.py [--out PATH] [--no-manifest]
"""

from __future__ import annotations

import argparse
import hashlib
import pathlib
import sys
from typing import Any

import mpmath as mp

Num = Any

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
FIXTURE = "tests/fixtures/airspeed.tsv"
GENERATOR = "tools/oracle/gen_airspeed.py"
VERSION = "1.0"
HEADER_PREFIX = "# generator: tools/oracle/gen_fixtures.py "

mp.mp.dps = 50
G = mp.mpf("1.4")
RGAS = mp.mpf("8.31432") / mp.mpf("0.0289644")
P0 = mp.mpf("101325")
T0 = mp.mpf("288.15")
A0 = mp.sqrt(G * RGAS * T0)
RHO0 = P0 / (RGAS * T0)
N_CASES = 80


def qc_ratio(m: Num) -> Num:
    """Return qc/P: isentropic for m <= 1, Rayleigh pitot above."""
    if m <= 1:
        return (1 + (G - 1) / 2 * m * m) ** (G / (G - 1)) - 1
    m2 = m * m
    a = (G + 1) ** 2 * m2 / (4 * G * m2 - 2 * (G - 1))
    return a ** (G / (G - 1)) * (1 - G + 2 * G * m2) / (G + 1) - 1


def mach_of(x: Num) -> Num:
    """Return M with qc/P = x by an own bisection on [0, 10] (qc_ratio rises)."""
    if x == 0:
        return mp.mpf(0)
    lo, hi = mp.mpf(0), mp.mpf(10)
    for _ in range(200):
        mid = (lo + hi) / 2
        if qc_ratio(mid) < x:
            lo = mid
        else:
            hi = mid
    return (lo + hi) / 2


def sound(t: Num) -> Num:
    """Return sqrt(g R T)."""
    return mp.sqrt(G * RGAS * t)


def dec(v: Num, digits: int = 30) -> str:
    """Return v as a decimal string; the Rust test reads this string as the exact input."""
    return mp.nstr(v, digits)


def cases() -> list[tuple[str, str, str]]:
    """Return (mach, pressure, temperature) as decimal strings, 80 cases."""
    out = []
    for k in range(N_CASES):
        mach = mp.mpf(5 * k) / (N_CASES - 1)
        press = P0 * (mp.mpf("0.0118") ** (mp.mpf(k) / (N_CASES - 1)))
        temp = T0 - mp.mpf("71.5") * k / (N_CASES - 1)
        out.append((mp.nstr(mach, 8), mp.nstr(press, 8), mp.nstr(temp, 8)))
    return out


def rows() -> list[tuple[str, list[str], Num]]:
    """Return (function, args, value); the inputs are decimal strings read exactly."""
    out: list[tuple[str, list[str], Num]] = []
    for ms, ps, ts in cases():
        m, p, t = mp.mpf(ms), mp.mpf(ps), mp.mpf(ts)
        qc = p * qc_ratio(m)
        q = G / 2 * p * m * m
        cas = A0 * mach_of(qc / P0)
        tas = m * sound(t)
        eas = A0 * m * mp.sqrt(p / P0)
        rho = p / (RGAS * t)
        qcs, cass, tass = dec(qc), dec(cas), dec(tas)
        out += [
            ("impact_pressure", [ms, ps], qc),
            ("mach_from_impact_pressure", [qcs, ps], mach_of(mp.mpf(qcs) / p)),
            ("cas_from_mach", [ms, ps], cas),
            (
                "mach_from_cas",
                [cass, ps],
                mach_of(qc_ratio(mp.mpf(cass) / A0) * P0 / p),
            ),
            ("tas_from_mach", [ms, ts], tas),
            ("mach_from_tas", [tass, ts], mp.mpf(tass) / sound(t)),
            (
                "cas_from_tas",
                [tass, ps, ts],
                A0 * mach_of(qc_ratio(mp.mpf(tass) / sound(t)) * p / P0),
            ),
            (
                "tas_from_cas",
                [cass, ps, ts],
                sound(t) * mach_of(qc_ratio(mp.mpf(cass) / A0) * P0 / p),
            ),
            ("eas_from_mach", [ms, ps], eas),
            (
                "eas_from_tas",
                [tass, dec(rho)],
                mp.mpf(tass) * mp.sqrt(mp.mpf(dec(rho)) / RHO0),
            ),
            (
                "eas_from_cas",
                [cass, ps],
                A0 * mach_of(qc_ratio(mp.mpf(cass) / A0) * P0 / p) * mp.sqrt(p / P0),
            ),
            ("dynamic_pressure", [ms, ps], q),
            (
                "dynamic_pressure_from_tas",
                [tass, dec(rho)],
                mp.mpf(dec(rho)) * mp.mpf(tass) ** 2 / 2,
            ),
            (
                "total_temperature",
                [ts, ms, "0.85"],
                t * (1 + mp.mpf("0.85") * (G - 1) / 2 * m * m),
            ),
            (
                "sutherland_viscosity",
                [ts, "1.716e-5", "273.15", "110.4"],
                mp.mpf("1.716e-5")
                * (t / mp.mpf("273.15")) ** mp.mpf("1.5")
                * (mp.mpf("273.15") + mp.mpf("110.4"))
                / (t + mp.mpf("110.4")),
            ),
            (
                "reynolds_per_length",
                [ms, ps, ts, "1.8e-5"],
                rho * tas / mp.mpf("1.8e-5"),
            ),
        ]
        if m > 0:
            out.append(("compressibility_ratio", [ms], qc_ratio(m) / (G / 2 * m * m)))
    return out


def fixture_text() -> str:
    """Return the fixture text (deterministic: no date, no clock)."""
    head = f"{HEADER_PREFIX}is not the writer; written by {GENERATOR} {VERSION}"
    head += f"; mpmath {mp.__version__}; 50 digits"
    cols = "function\tcase\targs\tvalue"
    body = ["\t".join((f, "-", ",".join(a), mp.nstr(v, 40))) for f, a, v in rows()]
    note = "# file: independent airspeed and viscosity reference values; inputs are exact decimals"
    return "\n".join([head, note, cols, *body]) + "\n"


def sha(path: pathlib.Path) -> str:
    """Return the sha256 hex digest of a file."""
    return hashlib.sha256(path.read_bytes()).hexdigest()


def update_manifest(fixture: pathlib.Path) -> None:
    """Replace or append only the two airspeed lines; every other line stays as it is."""
    manifest = ROOT / "tests/fixtures/MANIFEST"
    body = [
        t
        for t in fixture.read_text(encoding="utf-8").splitlines()
        if not t.startswith("#")
    ]
    mine = {
        FIXTURE: sha(fixture) + "  " + str(len(body) - 1) + "  " + FIXTURE,
        GENERATOR: sha(ROOT / GENERATOR) + "  0  " + GENERATOR,
    }
    kept = [
        line
        for line in manifest.read_text(encoding="utf-8").splitlines()
        if line.split(None, 2)[-1] not in mine
    ]
    kept += mine.values()
    manifest.write_text("\n".join(kept) + "\n", encoding="utf-8")


def main() -> None:
    """Write the fixture, and update the MANIFEST lines unless --no-manifest is given."""
    ap = argparse.ArgumentParser(description="airspeed oracle fixture writer")
    ap.add_argument("--out", default=str(ROOT / FIXTURE))
    ap.add_argument("--no-manifest", action="store_true")
    opts = ap.parse_args()
    target = pathlib.Path(opts.out)
    target.write_text(fixture_text(), encoding="utf-8")
    if opts.no_manifest is False:
        update_manifest(target)
    sys.stderr.write("airspeed: wrote " + str(target) + "\n")


if __name__ == "__main__":
    main()
