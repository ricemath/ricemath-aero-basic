"""Write tests/fixtures/x38_boundary_layer.tsv and its two MANIFEST lines.

Independent reference values (mpmath, 50 digits) for the x38 boundary-layer correlations
head_h1_cb, head_entrainment_f_cb, ludwieg_tillmann_cf and thwaites_l_cb. This file does not
import, call or copy the Rust crate. The formulas are the published fits named in PROVENANCE.md
(entry "x38 boundary-layer oracle", proposed for owner approval).

Run from the repository root:
    python -I tools/oracle/x38_boundary_layer.py [--out PATH] [--no-manifest]
"""

from __future__ import annotations

import argparse
import hashlib
import pathlib
import sys
from typing import Any

import mpmath as mp

Num = Any
VERSION = "1.1"
ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
FIXTURE = "tests/fixtures/x38_boundary_layer.tsv"
GENERATOR = "tools/oracle/x38_boundary_layer.py"
# check_fixtures.py requires this prefix on every fixture file.
HEADER_PREFIX = "# generator: tools/oracle/gen_fixtures.py "


def thwaites_l(lam: Num) -> Num:
    """Cebeci and Bradshaw (1977) fit of Thwaites' l(lambda), lambda in [-0.09, 0.1]."""
    if lam >= 0:
        extra = mp.mpf("0.018") * lam / (lam + mp.mpf("0.107"))
        return mp.mpf("0.22") + mp.mpf("1.402") * lam + extra
    return mp.mpf("0.22") + mp.mpf("1.57") * lam - mp.mpf("1.8") * lam * lam


def head_h1(h: Num) -> Num:
    """Cebeci and Bradshaw (1977) fit of Head's H1(H), H > 1.1."""
    if h <= mp.mpf("1.6"):
        return mp.mpf("3.3") + mp.mpf("0.8234") * (h - mp.mpf("1.1")) ** mp.mpf("-1.287")
    return mp.mpf("3.3") + mp.mpf("1.5501") * (h - mp.mpf("0.6778")) ** mp.mpf("-3.064")


def head_f(h1: Num) -> Num:
    """Head (1958) entrainment function F(H1), H1 > 3."""
    return mp.mpf("0.0306") * (h1 - 3) ** mp.mpf("-0.6169")


def lt_cf(h: Num, re_theta: Num) -> Num:
    """Ludwieg and Tillmann (1949) skin friction, H > 1, Re_theta > 0."""
    return mp.mpf("0.246") * mp.mpf(10) ** (mp.mpf("-0.678") * h) * re_theta ** mp.mpf("-0.268")


def rows() -> list[tuple[str, str, list[str], Num]]:
    """Return (function, case, args, value); inputs are decimal strings read exactly by mpmath."""
    single = (
        ("thwaites_l_cb", thwaites_l, (("edge_min", "-0.09"), ("interior_neg", "-0.04"),
                                       ("zero", "0"), ("interior_pos", "0.05"),
                                       ("edge_max", "0.1"))),
        ("head_h1_cb", head_h1, (("edge_min", "1.101"), ("low", "1.2"), ("branch", "1.6"),
                                 ("interior", "2.0"), ("edge_max", "3.0"))),
        ("head_entrainment_f_cb", head_f, (("edge_min", "3.01"), ("interior", "4.0"),
                                           ("mid", "5.5"), ("edge_max", "8.0"))),
    )
    out = [(name, case, [a], fn(mp.mpf(a))) for name, fn, cases in single for case, a in cases]
    pairs = (("edge_h_min_re_min", "1.2", "250"), ("edge_h_max_re_min", "2.8", "250"),
             ("edge_h_min_re_max", "1.2", "10000"), ("edge_h_max_re_max", "2.8", "10000"),
             ("interior", "1.4", "1000"))
    out += [("ludwieg_tillmann_cf", c, [h, r], lt_cf(mp.mpf(h), mp.mpf(r))) for c, h, r in pairs]
    return out


def render() -> str:
    """Return the fixture text (deterministic: no date, no clock)."""
    head = HEADER_PREFIX + "is not the writer; written by " + GENERATOR + " " + VERSION
    head += "; mpmath " + mp.__version__ + "; 50 digits"
    lines = [head,
             "# file: independent x38 boundary-layer reference values; inputs are exact decimals",
             "function\tcase\targs\tvalue"]
    with mp.workdps(50):
        for fn, case, args, v in rows():
            lines.append("\t".join([fn, case, ",".join(args), str(mp.nstr(v, 40))]))
    return "\n".join(lines) + "\n"


def sha(path: pathlib.Path) -> str:
    """Return the sha256 hex digest of a file."""
    return hashlib.sha256(path.read_bytes()).hexdigest()


def update_manifest(fixture: pathlib.Path) -> None:
    """Replace or append only the two x38 lines; every other line stays as it is."""
    manifest = ROOT / "tests/fixtures/MANIFEST"
    body = [t for t in fixture.read_text(encoding="utf-8").splitlines() if not t.startswith("#")]
    mine = {FIXTURE: sha(fixture) + "  " + str(len(body) - 1) + "  " + FIXTURE,
            GENERATOR: sha(ROOT / GENERATOR) + "  0  " + GENERATOR}
    kept = []
    for line in manifest.read_text(encoding="utf-8").splitlines():
        if line.split(None, 2)[-1] in mine:
            continue
        kept.append(line)
    kept += mine.values()
    manifest.write_text("\n".join(kept) + "\n", encoding="utf-8")


def main() -> None:
    """Write the fixture file and update the two MANIFEST lines."""
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(ROOT / FIXTURE))
    ap.add_argument("--no-manifest", action="store_true")
    a = ap.parse_args()
    out = pathlib.Path(a.out)
    out.write_text(render(), encoding="utf-8")
    if not a.no_manifest:
        update_manifest(out)
    print("x38_boundary_layer: wrote", out, file=sys.stderr)


if __name__ == "__main__":
    main()
