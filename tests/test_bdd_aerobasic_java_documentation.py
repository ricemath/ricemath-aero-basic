# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/aerobasic_java_documentation.feature (offline)."""

import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
JAVA = ROOT / "java/src/main/java/com/ricemath/aerobasic"
README = (ROOT / "java/README.md").read_text()


def _camel(name: str) -> str:
    head, *rest = name.split("_")
    return head + "".join(p.title() for p in rest)


def test_plain_calls_come_first() -> None:
    """Scenario: Plain calls come first."""
    first = README.index("```java")
    later = README.index("## Uncertainty")
    assert first < later
    assert "uncertain" not in README[:later].lower()
    section = README[later:]
    assert "AeroBasic.naca4Thickness(0.12, 0.5, 0)" in section
    assert "new Measured(" in section
    assert "Plain calls do not change" in section


def test_documented_calls_run() -> None:
    """Scenario: Run documented calls."""
    lib = ROOT / "target/release/libricemath_aero_basic_capi.so"
    assert lib.exists(), "build capi first"
    code = (
        "package com.ricemath.aerobasic;\n"
        "public final class DocCheck {\n"
        "  public static void main(String[] a) {\n"
        "    double plain = AeroBasic.naca4Thickness(0.12, 0.5, 0);\n"
        "    var r = AeroBasic.naca4Thickness(\n"
        "      new Measured(0.12, 0.01), new Measured(0.5, 0.0), 0);\n"
        "    var p = AeroBasic.naca4ThicknessPropagate(\n"
        "      new double[] {0.12, 0.5}, new double[] {0.01, 0.0}, null, 0);\n"
        "    boolean ok = Double.doubleToLongBits(plain)\n"
        "      == Double.doubleToLongBits(r.output(0).value())\n"
        "      && r.output(0).stdDev() > 0.0 && r.output(0).stdDev() == p.output(0).stdDev();\n"
        '    System.out.println(ok ? "OK" : "BAD");\n'
        "  }\n}\n"
    )
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "classes"
        out.mkdir()
        src = Path(tmp) / "src" / "DocCheck.java"
        src.parent.mkdir()
        src.write_text(code)
        files = [str(f) for f in sorted(JAVA.glob("*.java")) if f.name != "package-info.java"]
        # Literal command lines: the paths travel in @argfiles read from the working folder.
        (Path(tmp) / "javac.args").write_text(
            "\n".join(["--release", "22", "-d", "classes", *files, str(src)]) + "\n"
        )
        (Path(tmp) / "java.args").write_text(
            "\n".join(
                [
                    "--enable-native-access=ALL-UNNAMED",
                    f"-Dricemath.aero-basic.lib={lib}",
                    "-cp",
                    "classes",
                    "com.ricemath.aerobasic.DocCheck",
                ]
            )
            + "\n"
        )
        subprocess.run(
            ["/usr/bin/env", "javac", "@javac.args"], cwd=tmp, check=True, timeout=50
        )
        run = subprocess.run(
            ["/usr/bin/env", "java", "@java.args"],
            cwd=tmp, check=True, capture_output=True, text=True, timeout=50,
        )
    assert run.stdout.strip() == "OK"


def test_scope_coverage() -> None:
    """Scenario: Verify Java scope coverage."""
    scope = (ROOT / "docs/uncertainty-scope.md").read_text()
    names = [
        m.group(1).split("::")[-1]
        for m in re.finditer(r"^\| `([^`]+)` \| In scope", scope, re.MULTILINE)
    ]
    assert len(names) >= 26
    src = (JAVA / "AeroBasic.java").read_text()
    for name in names:
        c = _camel(name)
        assert re.search(r"public static UncertainResult " + c + r"\(", src), name
        assert re.search(r"public static UncertainResult " + c + r"Propagate\(", src), name
        plain = r"public static (?!UncertainResult)\w+(?:<[^>]*>)? " + c + r"\("
        assert len(re.findall(plain, src)) >= 2, name


def test_pages_check() -> None:
    """Scenario: Validate generated sources and pages."""
    subprocess.run(
        ["/usr/bin/env", "python3", "-I", "tools/check_pages.py"], cwd=ROOT, check=True, timeout=50
    )


def test_no_build_machine_named() -> None:
    """Scenario: Verify combined change limits."""
    for f in (*JAVA.glob("*.java"), ROOT / "java/README.md"):
        assert not re.search(r"/home/|\.local\b|build box", f.read_text()), f.name
