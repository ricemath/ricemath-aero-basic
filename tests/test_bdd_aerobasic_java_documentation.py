# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/aerobasic_java_documentation.feature (offline)."""

import os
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
        files = [
            str(f) for f in sorted(JAVA.glob("*.java")) if f.name != "package-info.java"
        ]
        # The command lines are fixed text; the paths travel in the environment.
        env = {
            **os.environ,
            "OUT": str(out),
            "FILES": "\n".join([*files, str(src)]),
            "LIB": str(lib),
        }
        subprocess.run(
            [
                "/bin/sh",
                "-c",
                'printf "%s\\n" "$FILES" | xargs -d "\\n" javac --release 22 -d "$OUT"',
            ],
            check=True, env=env,
        )
        run = subprocess.run(
            [
                "/bin/sh",
                "-c",
                (
                    "exec java --enable-native-access=ALL-UNNAMED"
                    ' -Dricemath.aero-basic.lib="$LIB" -cp "$OUT" com.ricemath.aerobasic.DocCheck'
                ),
            ],
            check=True, capture_output=True, text=True, timeout=50, env=env,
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
    env = {**os.environ, "SCRIPT": str(ROOT / "tools/check_pages.py")}
    subprocess.run(
        ["/bin/sh", "-c", 'exec python3 -I "$SCRIPT"'], check=True, timeout=50, env=env,
    )


def test_no_build_machine_named() -> None:
    """Scenario: Verify combined change limits."""
    for f in (*JAVA.glob("*.java"), ROOT / "java/README.md"):
        assert not re.search(r"/home/|\.local\b|build box", f.read_text()), f.name
