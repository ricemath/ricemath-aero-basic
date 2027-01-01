//! Plain API compatibility pins. Regenerate deliberately with:
//! `python3 -I tools/oracle/gen_plain_api.py`.
//! The emitter only prints; the generator owns `tests/data/plain_api.txt`.

mod common;
mod number_forms_support;

use common::Case;
use ricemath_aero_basic::{Error, Float, TrailingEdge};
use std::collections::BTreeMap;
use std::path::Path;

type Pins = BTreeMap<String, String>;

fn compact(text: &str) -> String {
    text.split_whitespace().collect()
}

fn rust_signatures(module: &str, text: &str, pins: &mut Pins) {
    let mut lines = text.lines();
    while let Some(line) = lines.next() {
        let Some(rest) = line
            .strip_prefix("pub fn ")
            .or_else(|| line.trim().strip_prefix("pub const fn "))
        else {
            continue;
        };
        let name = rest.split(['<', '(']).next().unwrap_or_default();
        let mut signature = line.to_string();
        let name = if name == "plain" {
            "VlmOptions::plain"
        } else {
            name
        };
        while !signature.contains('{') {
            signature.push_str(lines.next().expect("function body"));
        }
        let signature = signature.split('{').next().unwrap_or_default();
        let key = format!("rust|{module}::{name}");
        let value = compact(signature);
        let entry = pins.entry(key).or_default();
        if !entry.contains(&value) {
            entry.push_str(&value);
            entry.push(';');
        }
    }
}

fn signatures(root: &Path) -> std::io::Result<Pins> {
    let mut pins = Pins::new();
    // Generated forms extend the API without changing its plain compatibility pins.
    let generated = number_forms_support::generated_names();
    for entry in std::fs::read_dir(root.join("src"))? {
        let path = entry?.path();
        let module = path
            .file_stem()
            .and_then(|s| s.to_str())
            .unwrap_or_default();
        if path.extension().is_some_and(|s| s == "rs")
            && !["error", "solve", "simd"].contains(&module)
        {
            rust_signatures(module, &std::fs::read_to_string(&path)?, &mut pins);
        }
    }
    let float = std::fs::read_to_string(root.join("src/float.rs"))?;
    for line in float
        .split("pub trait Float:")
        .nth(1)
        .expect("Float trait")
        .split("\n}")
        .next()
        .expect("trait end")
        .lines()
    {
        if let Some(rest) = line.trim().strip_prefix("fn ") {
            let name = rest.split('(').next().unwrap_or_default();
            pins.insert(format!("rust|Float::{name}"), compact(line));
        }
    }
    rust_signatures(
        "batch",
        &std::fs::read_to_string(root.join("src/simd/x86_64.rs"))?,
        &mut pins,
    );
    let root_source = std::fs::read_to_string(root.join("src/lib.rs"))?;
    let mut lines = root_source.lines();
    while let Some(line) = lines.next() {
        if line.starts_with("pub use ") || line.starts_with("pub mod ") {
            let mut declaration = line.to_string();
            while !declaration.contains(';') {
                declaration.push_str(lines.next().expect("export terminator"));
            }
            let declaration = compact(&declaration);
            if let Some(body) = declaration.strip_prefix("pubuse") {
                let body = body.trim_end_matches(';');
                if let Some((prefix, names)) = body.split_once('{') {
                    for name in names
                        .trim_end_matches('}')
                        .split(',')
                        .filter(|s| !s.is_empty() && !generated.contains(*s))
                    {
                        pins.insert(format!("export|{prefix}{name}"), String::new());
                    }
                } else {
                    pins.insert(format!("export|{body}"), String::new());
                }
            } else {
                pins.insert(format!("module|{declaration}"), String::new());
            }
        }
    }
    let header = std::fs::read_to_string(root.join("capi/include/ricemath_aerobasic.h"))?;
    for line in header
        .lines()
        .filter(|s| s.contains("rm_aerobasic_") && s.ends_with(';'))
    {
        let before = line.split('(').next().unwrap_or_default();
        let name = before.split_whitespace().last().unwrap_or_default();
        if ["_ratio", "_i64"].iter().any(|suffix| {
            name.strip_suffix(suffix)
                .is_some_and(|base| header.contains(&format!(" {base}(")))
        }) {
            continue;
        }
        pins.insert(format!("c|{name}"), compact(line));
    }
    Ok(pins)
}

fn samples<T: Float>() -> Result<Vec<(String, Vec<T>)>, Error> {
    use ricemath_aero_basic::naca5_reflexed::{
        naca5_reflex_camber, naca5_reflex_constants, naca5_reflex_surface,
    };
    use ricemath_aero_basic::naca6::{naca6_mean_line, naca6_mean_line_g_h};
    use ricemath_aero_basic::{
        elliptic_wing, joukowski_cp, joukowski_lift, joukowski_point, naca4_camber, naca4_surface,
        naca4_thickness, naca4_thickness_max, naca5_camber, naca5_constants, naca5_surface,
        thin_naca4, thin_naca4_fourier,
    };

    let mut rows = Vec::new();
    for (index, x) in [0.2, 0.5, 0.8].into_iter().enumerate() {
        let v = T::from_f64;
        let (m, p, t, x) = (v(0.02), v(0.4), v(0.12), v(x));
        let alpha = x / v(10.0);
        macro_rules! row {
            ($name:ident, $result:expr) => {
                rows.push((
                    format!("{}|{index}", stringify!($name)),
                    Vec::from($result?),
                ));
            };
        }
        row!(
            naca4_thickness,
            naca4_thickness(t, x, TrailingEdge::Open).map(|r| [r])
        );
        row!(naca4_camber, naca4_camber(m, p, x));
        row!(
            naca4_surface,
            naca4_surface(m, p, t, x, TrailingEdge::Closed)
        );
        row!(
            naca4_thickness_max,
            naca4_thickness_max(x, TrailingEdge::Open)
        );
        row!(thin_naca4, thin_naca4(m, x, alpha));
        row!(thin_naca4_fourier, thin_naca4_fourier(m, x, 3).map(|r| [r]));
        row!(naca5_constants, naca5_constants(x, v(0.15)));
        row!(naca5_camber, naca5_camber(v(0.3), v(0.15), x));
        row!(
            naca5_surface,
            naca5_surface(v(0.3), v(0.15), t, x, TrailingEdge::Open)
        );
        row!(
            naca5_reflex_constants,
            naca5_reflex_constants::<T>([221, 231, 251][index])
        );
        row!(naca5_reflex_camber, naca5_reflex_camber(231, v(0.3), x));
        row!(
            naca5_reflex_surface,
            naca5_reflex_surface(231, v(0.3), t, x, TrailingEdge::Closed)
        );
        row!(naca6_mean_line_g_h, naca6_mean_line_g_h(x));
        row!(naca6_mean_line, naca6_mean_line(v(0.8), v(0.4), x));
        row!(joukowski_point, joukowski_point(v(0.1), v(0.05), x));
        row!(joukowski_lift, joukowski_lift(v(0.1), v(0.05), alpha));
        row!(
            joukowski_cp,
            joukowski_cp(v(0.1), v(0.05), alpha, x).map(|r| [r])
        );
        row!(elliptic_wing, elliptic_wing(v(8.0), v(6.0), alpha));
        rows.extend(boundary_samples(index, x)?);
    }
    Ok(rows)
}

fn boundary_samples<T: Float>(index: usize, x: T) -> Result<Vec<(String, Vec<T>)>, Error> {
    use ricemath_aero_basic::thwaites::{
        head_entrainment_f_cb, head_h1_cb, kp_delta_star_ratio, kp_theta_ratio,
        kp_wall_shear_parameter, ludwieg_tillmann_cf, thwaites_h_cb, thwaites_l_cb,
        thwaites_lambda,
    };
    let v = T::from_f64;
    let mut rows = Vec::new();
    macro_rules! row {
        ($name:ident, $result:expr) => {
            rows.push((
                format!("{}|{index}", stringify!($name)),
                Vec::from($result?),
            ));
        };
    }
    let lambda = (x - v(0.5)) / v(5.0);
    row!(
        thwaites_lambda,
        thwaites_lambda(x / v(1000.0), v(0.00001), x).map(|r| [r])
    );
    row!(thwaites_l_cb, thwaites_l_cb(lambda).map(|r| [r]));
    row!(thwaites_h_cb, thwaites_h_cb(lambda).map(|r| [r]));
    row!(kp_delta_star_ratio, kp_delta_star_ratio(x).map(|r| [r]));
    row!(kp_theta_ratio, kp_theta_ratio(x).map(|r| [r]));
    row!(
        kp_wall_shear_parameter,
        kp_wall_shear_parameter(x).map(|r| [r])
    );
    row!(head_h1_cb, head_h1_cb(v(1.2) + x).map(|r| [r]));
    row!(
        head_entrainment_f_cb,
        head_entrainment_f_cb(v(3.5) + x).map(|r| [r])
    );
    row!(
        ludwieg_tillmann_cf,
        ludwieg_tillmann_cf(v(1.2) + x, v(1000.0)).map(|r| [r])
    );
    Ok(rows)
}

fn snapshot() -> Result<Pins, Box<dyn core::error::Error>> {
    let mut pins = signatures(Path::new(env!("CARGO_MANIFEST_DIR")))?;
    for (key, values) in samples::<f64>()? {
        pins.insert(
            format!("f64|{key}"),
            values
                .iter()
                .map(|v| format!("{:016x}", v.to_bits()))
                .collect::<Vec<_>>()
                .join(","),
        );
    }
    for (key, values) in samples::<f32>()? {
        pins.insert(
            format!("f32|{key}"),
            values
                .iter()
                .map(|v| format!("{:08x}", v.to_bits()))
                .collect::<Vec<_>>()
                .join(","),
        );
    }
    Ok(pins)
}

fn compare(expected: &Pins, actual: &Pins) -> Result<(), String> {
    for (key, value) in expected {
        if actual.get(key) != Some(value) {
            return Err(format!(
                "plain API changed or missing: {key}: expected {value}, found {:?}",
                actual.get(key)
            ));
        }
    }
    Ok(())
}

#[test]
fn plain_signatures_and_result_bits_are_unchanged() -> Result<(), Box<dyn core::error::Error>> {
    let data = std::fs::read_to_string(
        Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/data/plain_api.txt"),
    )?;
    let expected: Pins = data
        .lines()
        .filter(|s| !s.starts_with('#'))
        .map(|s| {
            let (key, value) = s.split_once('=').expect("pin separator");
            (key.to_string(), value.to_string())
        })
        .collect();
    assert!(!expected.is_empty(), "baseline must not be empty");
    compare(&expected, &snapshot()?)?;
    Ok(())
}

#[test]
fn changed_and_missing_pins_name_the_function_but_additions_are_allowed() {
    for key in [
        "rust|naca4::naca4_thickness",
        "c|rm_aerobasic_naca4_thickness",
        "f32|naca4_thickness|0",
        "f64|naca4_thickness|0",
    ] {
        let expected = Pins::from([(key.to_string(), "original".to_string())]);
        let mut changed = Pins::from([(key.to_string(), "changed".to_string())]);
        assert!(
            compare(&expected, &changed)
                .unwrap_err()
                .contains("naca4_thickness")
        );
        changed.clear();
        assert!(
            compare(&expected, &changed)
                .unwrap_err()
                .contains("naca4_thickness")
        );
        let mut extended = expected.clone();
        extended.insert("new_function".to_string(), "allowed".to_string());
        assert!(compare(&expected, &extended).is_ok());
    }
}

#[test]
fn one_bit_changes_in_native_results_are_detected() -> Result<(), Box<dyn core::error::Error>> {
    let expected = snapshot()?;
    for precision in ["f32", "f64"] {
        let key = format!("{precision}|naca4_thickness|0");
        let mut changed = expected.clone();
        let bits = u64::from_str_radix(&expected[&key], 16)?;
        changed.insert(
            key,
            format!(
                "{:0width$x}",
                bits ^ 1,
                width = if precision == "f32" { 8 } else { 16 }
            ),
        );
        assert!(
            compare(&expected, &changed)
                .unwrap_err()
                .contains("naca4_thickness")
        );
    }
    Ok(())
}

#[test]
fn source_signature_reader_tracks_changes_and_new_functions() {
    let mut expected = Pins::new();
    rust_signatures(
        "example",
        "pub fn original<T: Float>(x: T) -> T { x }",
        &mut expected,
    );
    let mut changed = Pins::new();
    rust_signatures(
        "example",
        "pub fn original<T: Float>(x: T) -> [T; 1] { [x] }",
        &mut changed,
    );
    assert!(
        compare(&expected, &changed)
            .unwrap_err()
            .contains("original")
    );
    assert!(
        compare(&expected, &Pins::new())
            .unwrap_err()
            .contains("original")
    );
    let mut extended = expected.clone();
    rust_signatures(
        "example",
        "pub fn added(x: f64) -> f64 { x }",
        &mut extended,
    );
    assert!(compare(&expected, &extended).is_ok());
}

#[test]
fn uncertainty_table_covers_every_public_function() -> Result<(), Box<dyn core::error::Error>> {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let doc = std::fs::read_to_string(root.join("docs/uncertainty-scope.md"))?;
    for key in signatures(root)?.keys().filter(|s| s.starts_with("rust|")) {
        let name = key.trim_start_matches("rust|");
        let row = doc
            .lines()
            .find(|line| line.starts_with(&format!("| `{name}` |")))
            .unwrap_or_else(|| panic!("uncertainty table missing {name}"));
        assert!(
            row.contains("| In scope |") || row.contains("| Out: "),
            "scope or reason missing: {name}"
        );
    }
    Ok(())
}

#[test]
#[ignore = "explicit baseline generator; prints data without writing files"]
fn emit_plain_api() -> Result<(), Box<dyn core::error::Error>> {
    use std::io::Write;
    for (key, value) in snapshot()? {
        writeln!(std::io::stdout(), "PIN:{key}={value}")?;
    }
    Ok(())
}

fn thickness<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    ricemath_aero_basic::naca4_thickness(
        c.arg(0),
        c.arg(1),
        c.trailing_edge().expect("thickness trailing edge"),
    )
    .map(|v| vec![v])
}

#[test]
fn pinned_thickness_also_replays_independent_references() {
    common::replay("naca4_thickness", thickness::<f64>);
    common::replay("naca4_thickness", thickness::<f32>);
}

#[test]
fn libm_version_is_exact() {
    let manifest =
        std::fs::read_to_string(Path::new(env!("CARGO_MANIFEST_DIR")).join("Cargo.toml"))
            .unwrap_or_default();
    let line = manifest
        .lines()
        .find(|l| l.starts_with("libm = "))
        .unwrap_or_default();
    assert!(
        line.contains("\"=0.2.16\""),
        "libm must be pinned to =0.2.16: {line}"
    );
}
