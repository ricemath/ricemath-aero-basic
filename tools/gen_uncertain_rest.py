"""Generate measured wrappers and fixed-seed Monte Carlo tests.

Usage: python3 -I tools/gen_uncertain_rest.py [--check]
Input: tools/uncertain_rest.tsv (function, arguments, standard deviations).
"""

import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
HEAD = "// Written by tools/gen_uncertain_rest.py from tools/uncertain_rest.tsv. Do not edit.\n"


def grouped(number: str) -> str:
    """Group long integer and fractional parts without changing their value."""
    match = re.fullmatch(r"(-?)(\d+)(?:\.(\d+))?([eE][+-]?\d+)?", number)
    if match is None:
        return number
    sign, integer, fraction, exponent = match.groups()
    if len(integer) >= 5:
        integer = f"{int(integer):_}"
    if fraction is not None and len(fraction) >= 5:
        fraction = "_".join(fraction[i : i + 3] for i in range(0, len(fraction), 3))
    return (
        sign
        + integer
        + ("." + fraction if fraction is not None else "")
        + (exponent or "")
    )


def signature(module: str, name: str) -> tuple[list[tuple[str, str]], int]:
    """Read a generic scalar or fixed-array function signature."""
    text = (ROOT / f"src/{module}.rs").read_text()
    match = re.search(
        r"\npub fn " + name + r"<T: Float>\(([^)]*)\) -> Result<(.+?), Error>", text
    )
    if not match:
        msg = f"{module}::{name}: unsupported signature"
        raise SystemExit(msg)
    params = [
        (a.strip(), b.strip())
        for a, b in (p.split(":", 1) for p in match[1].split(",") if p.strip())
    ]
    count = re.fullmatch(r"\[T; (\d+)\]", match[2])
    if match[2] != "T" and count is None:
        msg = f"{module}::{name}: unsupported output"
        raise SystemExit(msg)
    return params, int(count[1]) if count else 0


def render(
    module: str, name: str, values: list[str], sds: list[str]
) -> tuple[str, str]:
    """Render a wrapper and its Monte Carlo test."""
    params, count = signature(module, name)
    if not len(params) == len(values) == len(sds):
        msg = f"{name}: argument counts differ"
        raise SystemExit(msg)
    real = [p for p, ty in params if ty == "T"]
    args = ", ".join(
        f"{p}: Measured<T>" if ty == "T" else f"{p}: {ty}" for p, ty in params
    )
    plain = ", ".join(f"{p}.value()" if ty == "T" else p for p, ty in params)
    varied = ", ".join(f"*{p}" if ty == "T" else p for p, ty in params)
    path = f"crate::{module}::{name}"
    call = f"{path}::<f64>({varied}).ok()" + ("" if count else ".map(|r| [r])")
    output = f"[Uncertain<T>; {count}]" if count else "Uncertain<T>"
    example = ", ".join(
        f"m({v}, {sd})" if sd != "-" else v for v, sd in zip(values, sds, strict=True)
    )
    first = "r[0]" if count else "r"
    if count:
        end = f"""    let mut out = [Uncertain {{
        value: T::ZERO, std_dev: T::ZERO, warning
    }}; {count}];
    for ((o, value), sd) in out.iter_mut().zip(plain_result).zip(spread) {{
        o.value = value;
        o.std_dev = T::from_f64(sd);
    }}
    Ok(out)
"""
    else:
        end = """    let [sd] = spread;
    Ok(Uncertain { value: plain_result, std_dev: T::from_f64(sd), warning })
"""
    gradients = {
        "knots_to_ms": "[1852.0 / 3600.0]",
        "feet_to_m": "[3048.0 / 10000.0]",
        "dynamic_pressure_from_tas": "[b * a, a * a / 2.0]",
        "dynamic_pressure_gamma": "[c * b * a, c * a * a / 2.0, b * a * a / 2.0]",
        "dynamic_pressure": "[(7.0 / 5.0) * b * a, (7.0 / 10.0) * a * a]",
        "kinematic_viscosity": "[1.0 / b, -a / (b * b)]",
        "reynolds_number": "[b * c / d, a * c / d, a * b / d, -a * b * c / (d * d)]",
        "geopotential_altitude": "[b * b / ((b + a) * (b + a)), a * a / ((b + a) * (b + a))]",
        "geometric_altitude": "[b * b / ((b - a) * (b - a)), -a * a / ((b - a) * (b - a))]",
    }
    gradients.update(
        {
            "tas_from_mach": (
                "[crate::airspeed::tas_from_mach(1.0_f64, b)?,"
                " crate::airspeed::tas_from_mach(a, b)? / (2.0 * b)]"
            ),
            "mach_from_tas": (
                "[crate::airspeed::mach_from_tas(1.0_f64, b)?,"
                " -crate::airspeed::mach_from_tas(a, b)? / (2.0 * b)]"
            ),
            "eas_from_mach": (
                "[crate::airspeed::eas_from_mach(1.0_f64, b)?,"
                " crate::airspeed::eas_from_mach(a, b)? / (2.0 * b)]"
            ),
            "eas_from_tas": (
                "[crate::airspeed::eas_from_tas(1.0_f64, b)?,"
                " crate::airspeed::eas_from_tas(a, b)? / (2.0 * b)]"
            ),
            "tas_from_eas": (
                "[crate::airspeed::tas_from_eas(1.0_f64, b)?,"
                " -crate::airspeed::tas_from_eas(a, b)? / (2.0 * b)]"
            ),
            "prandtl_glauert": (
                "[crate::atmosphere::prandtl_glauert(1.0_f64, b)?,"
                " crate::atmosphere::prandtl_glauert(a, b)? * b / (1.0 - b * b)]"
            ),
            "static_temperature": (
                "[1.0 / (1.0 + c * b * b / 5.0),"
                " -a * 2.0 * c * b / (5.0 * ((1.0 + c * b * b / 5.0) * (1.0 + c * b * b / 5.0))),"
                " -a * b * b / (5.0 * ((1.0 + c * b * b / 5.0) * (1.0 + c * b * b / 5.0)))]"
            ),
            "sutherland_viscosity": (
                "[crate::viscosity::sutherland_viscosity(a, b, c, d)?"
                " * (1.5 / a - 1.0 / (a + d)),"
                " crate::viscosity::sutherland_viscosity(a, b, c, d)? / b,"
                " crate::viscosity::sutherland_viscosity(a, b, c, d)?"
                " * (1.0 / (c + d) - 1.5 / c),"
                " crate::viscosity::sutherland_viscosity(a, b, c, d)?"
                " * (1.0 / (c + d) - 1.0 / (a + d))]"
            ),
            "reynolds_per_length": (
                "[crate::viscosity::reynolds_per_length(1.0_f64, b, c, d)?,"
                " crate::viscosity::reynolds_per_length(a, b, c, d)? / b,"
                " -crate::viscosity::reynolds_per_length(a, b, c, d)? / (2.0 * c),"
                " -crate::viscosity::reynolds_per_length(a, b, c, d)? / d]"
            ),
        }
    )
    analytic = ""
    binding = "spread"
    if name in gradients:
        binding = "numeric_spread"
        variables = ", ".join("abcd"[: len(real)])
        analytic = f"""
    let _ = numeric_spread;
    let [{variables}] = [{", ".join(p + ".value().to_f64()" for p in real)}];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &{gradients[name]},
        &[{", ".join(chr(34) + p + chr(34) for p in real)}],
        &[{variables}],
        &[{", ".join(p + ".std_dev().to_f64()" for p in real)}],
    )?];
"""
    names = ", ".join(f'"{p}"' for p in real)
    src = f"""
/// [`{name}`]({path}) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::{name}_u({example}).unwrap();
/// assert!({first}.std_dev >= 0.0);
/// ```
pub fn {name}_u<T: Float>({args}) -> Result<{output}, UncertainError> {{
    let plain_result = {path}({plain})?;
    let ({binding}, warning) = std_devs(
        |[{", ".join(real)}]: &[f64; {len(real)}]| {call},
        &[{names}],
        &[{", ".join(p + ".value().to_f64()" for p in real)}],
        &[{", ".join(p + ".std_dev().to_f64()" for p in real)}],
    )?;
{analytic}{end}}}
"""
    ids = {p: f"a{i}" for i, (p, ty) in enumerate(params) if ty == "T"}
    plain_test = ", ".join(
        "*" + ids[p] if ty == "T" else v
        for (p, ty), v in zip(params, values, strict=True)
    )
    test_call = f"ricemath_aero_basic::{module}::{name}({plain_test}).unwrap()"
    measured = example
    got = "r.map(|r| (r.value, r.std_dev))" if count else "[(r.value, r.std_dev)]"
    xs = [v for (_, ty), v in zip(params, values, strict=True) if ty == "T"]
    us = [v for (_, ty), v in zip(params, sds, strict=True) if ty == "T"]
    test = f"""
#[test]
fn {name}_u_agrees_with_monte_carlo() {{
    let r = ricemath_aero_basic::uncertain_rest::{name}_u({measured}).unwrap();
    let f = |[{", ".join(ids.values())}]: &[f64; {len(real)}]|
        {test_call if count else "[" + test_call + "]"};
    check("{name}", [{", ".join(xs)}], [{", ".join(us)}], f, {got});
}}
"""
    exact_args = ", ".join(
        f"Measured::new({v}, 0.0).unwrap()" if ty == "T" else v
        for (_, ty), v in zip(params, values, strict=True)
    )
    plain_args = ", ".join(values)
    nominal = f"ricemath_aero_basic::{module}::{name}::<f32>({plain_args}).unwrap()"
    exact = (
        f"ricemath_aero_basic::uncertain_rest::{name}_u::<f32>({exact_args}).unwrap()"
    )
    loop = (
        "for (got, value) in exact.into_iter().zip(nominal) {"
        if count
        else "let (got, value) = (exact, nominal);"
    )
    close_loop = "}" if count else ""
    test += f"""
#[test]
fn {name}_u_f32_preserves_bits_and_exact_inputs_have_zero_spread() {{
    let exact =
        {exact};
    let nominal =
        {nominal};
    {loop}
        assert_eq!(got.value.to_bits(), value.to_bits());
        assert_eq!(got.std_dev, 0.0);
        assert_eq!(got.warning, None);
    {close_loop}
}}
"""
    return src, test


TEST_HEAD = """//! Fixed-seed Monte Carlo and bit-preservation checks of generated measured forms.
use ricemath_aero_basic::uncertain::Measured;
#[path = "uncertain_rest/existing.rs"]
mod existing;
struct Random(u64);
impl Random {
    fn unit(&mut self) -> f64 {
        self.0 = self.0.wrapping_add(0x9E37_79B9_7F4A_7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
        f64::from(u32::try_from((z ^ (z >> 31)) >> 32).unwrap()) / 4_294_967_296.0
    }
    fn normal(&mut self) -> f64 {
        let (a, b) = (1.0 - self.unit(), self.unit());
        libm::sqrt(-2.0 * libm::log(a)) * libm::cos(core::f64::consts::TAU * b)
    }
}
/// Compare 4000 samples; five percent exceeds four sampling errors.
fn check<const N: usize, const M: usize>(
    name: &str, x: [f64; N], u: [f64; N],
    f: impl Fn(&[f64; N]) -> [f64; M], got: [(f64, f64); M],
) {
    let mut random = Random(20_261_226);
    let centre = f(&x);
    let (mut sum, mut square) = ([0.0; M], [0.0; M]);
    let n = 4000.0;
    for _ in 0..4000 {
        let mut y = x;
        for (a, s) in y.iter_mut().zip(&u) { *a += s * random.normal(); }
        for (j, v) in f(&y).iter().enumerate() {
            let d = v - centre[j];
            sum[j] += d;
            square[j] += d * d;
        }
    }
    for j in 0..M {
        let spread = libm::sqrt((square[j] - sum[j] * sum[j] / n) / (n - 1.0));
        assert_eq!(got[j].0.to_bits(), centre[j].to_bits(), "{name}: value {j}");
        assert!(
            (got[j].1 - spread).abs() <= 0.05 * spread + 1e-300,
            "{name}: result {j}: {} and {spread}", got[j].1,
        );
    }
}
fn m(v: f64, s: f64) -> Measured<f64> { Measured::new(v, s).unwrap() }
"""


def main() -> int:
    """Write files or fail when generated text is stale."""
    src, tests = [], []
    for line in (ROOT / "tools/uncertain_rest.tsv").read_text().splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        name, values, sds = line.replace("{crate}", "ricemath_aero_basic").split("\t")
        values, sds = (
            [grouped(p.strip()) for p in part.split(";")] for part in (values, sds)
        )
        module, function = name.rsplit("::", 1)
        body, test = render(module, function, values, sds)
        src.append(body)
        tests.append(test)
    for module, x in (
        ("lifting_line", [8.0, 0.4, 0.1, 0.01, 6.0]),
        ("vlm", [8.0, 0.4, 0.2, 0.1]),
    ):
        count = len(x)
        values = ", ".join(str(v) for v in x)
        sds = ", ".join(str(v * 0.001) for v in x)
        inputs = ", ".join(f"m({v}, {v * 0.001})" for v in x)
        args = ", ".join(f"*a{i}" for i in range(count))
        pattern = ", ".join(f"a{i}" for i in range(count))
        tests.append(f"""
#[test]
fn {module}_u_agrees_with_monte_carlo() {{
    let r = ricemath_aero_basic::{module}::{module}_u(
        {inputs}, 4, &mut [0.0; 20], &mut [0.0; 20],
    ).unwrap();
    let f = |[{pattern}]: &[f64; {count}]|
        ricemath_aero_basic::{module}::{module}({args}, 4, &mut [0.0; 20]).unwrap();
    check("{module}", [{values}], [{sds}], f, r.map(|r| (r.value, r.std_dev)));
}}
""")
    files = {
        ROOT / "src/generated/uncertain_rest.rs": HEAD
        + "//! Generated forms for independent measured inputs.\n"
        "use crate::Float;\nuse crate::numeric_slope::std_devs;\n"
        "use crate::uncertain::UncertainError;\n"
        "use crate::naca6_thickness::Naca6Family;\n"
        "use num_core::measured::{Measured, Uncertain};\n" + "".join(src),
        ROOT / "tests/uncertain_rest.rs": HEAD + TEST_HEAD + "".join(tests),
    }
    stale = []
    for path, body in files.items():
        final = subprocess.run(
            ["/usr/bin/env", "rustfmt", "--edition", "2024", "--emit", "stdout"],
            input=body,
            capture_output=True,
            text=True,
            check=True,
        ).stdout
        if path.exists() and path.read_text() == final:
            continue
        stale.append(str(path.relative_to(ROOT)))
        if "--check" not in sys.argv:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(final)
    print(
        f"{len(src)} forms; "
        + (", ".join(stale) or "no file")
        + (" stale" if "--check" in sys.argv else " written")
    )
    return int(bool(stale) and "--check" in sys.argv)


if __name__ == "__main__":
    raise SystemExit(main())
