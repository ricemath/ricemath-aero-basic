"""Convert the printed NACA 6-series coordinates into a reference table with the usual columns.

Source: tests/fixtures/naca6_printed.csv (report 824, read from page images). Shares no code with
the crate. Each row is one printed ordinate: args = family,thickness_percent,x_percent; o = ordinate
as a fraction of the chord; k is the bound in units of 1e-5 chord. Run with Python's -I flag.
"""

from __future__ import annotations

import csv
import hashlib
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]


def render() -> str:
    """Return the deterministic TSV text."""
    out = ["# generator: tools/oracle/gen_naca6_thickness.py 1; source tests/fixtures/naca6_printed.csv",
           "# bound: printed-value tolerance, o is a fraction of the chord",
           "function\tmethod\targs\tindex\to\tk"]
    with (ROOT / "tests/fixtures/naca6_printed.csv").open(encoding="utf-8", newline="") as fh:
        for row in csv.DictReader(fh):
            if row["kind"] != "y":
                continue
            args = f"{row['family']},{row['thickness_percent']},{row['x_percent_chord']}"
            value = float(row["value_percent_chord"]) / 100.0
            out.append(f"naca6_thickness\t-\t{args}\t0\t{value!r}\t12")
    return "\n".join(out) + "\n"


def main() -> None:
    """Write data and the hashes of data and generator."""
    data = ROOT / "tests/data/naca6_thickness.tsv"
    data.write_text(render(), encoding="utf-8")
    paths = [data, pathlib.Path(__file__).resolve()]
    lines = [hashlib.sha256(p.read_bytes()).hexdigest() + "  " + str(p.relative_to(ROOT)) for p in paths]
    (data.parent / "naca6_thickness.sha256").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
