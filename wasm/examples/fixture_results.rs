//! Native results of every fixture row through `call`, for the replays of the WebAssembly module.
//!
//! Stdout: one line per row of `tests/fixtures/cases.tsv` and `cases_f32.tsv`, tab separated:
//! `R`, the type (`f64` or `f32`), the function number, the case, the arguments and the results
//! (each value as the 16 hex digits of `f64::to_bits`, comma separated, `-` for none), the
//! status and the detail field (`-` for none). The last line is `END <count>`. A row without an
//! error must give `Ok`, a row with an error the error of its column; any other result, and a
//! bad call, is a failure (stderr, exit 1). The Python and Perl replays read this output too.
use core::fmt::Write as _;
use ricemath_aero_basic::Float;
use ricemath_aero_basic_capi::rm_aerobasic_error_kind;
use ricemath_aero_basic_wasm::{FUNCTION_NAMES, Fault, call};
use std::io::Write as _;
use std::process::ExitCode;

const CASES: &str = include_str!("../../tests/fixtures/cases.tsv");
const CASES_F32: &str = include_str!("../../tests/fixtures/cases_f32.tsv");

/// The module arguments of a row: the row arguments, then the trailing edge (0 open, 1 closed)
/// and the count of the method column, in the order of the module signature.
fn module_args(function: &str, method: &str, args: &[f64]) -> Result<Vec<f64>, String> {
    let (te, n) = method.split_once(':').unwrap_or((method, ""));
    let edge = match te {
        "open" => Some(0.0),
        "closed" => Some(1.0),
        _ => None,
    };
    let count = || {
        n.parse::<u32>()
            .map(f64::from)
            .map_err(|_| format!("{function}: method {method:?} has no count"))
    };
    let mut all = args.to_vec();
    match function {
        "naca4_thickness" | "naca4_surface" | "naca4_thickness_max" | "naca5_surface" => {
            all.push(edge.ok_or_else(|| format!("{function}: method {method:?}"))?);
        }
        "naca4_nodes" => {
            all.push(edge.ok_or_else(|| format!("{function}: method {method:?}"))?);
            all.push(count()?);
        }
        "lifting_line" | "thin_naca4_fourier" | "vlm" => all.push(count()?),
        _ => {}
    }
    Ok(all)
}

/// The kind code of a column `error` value (`InvalidInput:<name>`, `NotFinite`, `Singular`).
fn kind_of(error: &str) -> (i32, &str) {
    let (kind, name) = error.split_once(':').unwrap_or((error, ""));
    let code = match kind {
        "InvalidInput" => 1,
        "NotFinite" => 2,
        "NotConverged" => 3,
        "Singular" => 4,
        _ => -1,
    };
    (code, name)
}

fn hex(values: &[f64]) -> String {
    if values.is_empty() {
        return "-".to_string();
    }
    let parts: Vec<String> = values
        .iter()
        .map(|v| format!("{:016x}", v.to_bits()))
        .collect();
    parts.join(",")
}

/// Appends the `R` lines of one fixture file to `out`; gives the row count.
fn rows<T: Float>(ty: &str, text: &str, out: &mut String) -> Result<usize, String> {
    let mut lines = text.lines().filter(|l| !l.starts_with('#'));
    lines.next().ok_or("no column line")?;
    let mut count = 0;
    let mut results = Vec::new();
    for line in lines {
        let f: Vec<&str> = line.split('\t').collect();
        let [function, method, case, args, _, error, ..] = f.as_slice() else {
            return Err(format!("{ty}: bad row {line:?}"));
        };
        let number = FUNCTION_NAMES
            .iter()
            .position(|n| n.to_bytes() == function.as_bytes())
            .and_then(|i| u32::try_from(i).ok())
            .ok_or_else(|| format!("{ty}: unknown function {function}"))?;
        let parsed: Vec<f64> = if args.is_empty() {
            Vec::new()
        } else {
            args.split(',')
                .map(|a| a.parse::<f64>().map_err(|e| format!("{ty} {case}: {e}")))
                .collect::<Result<_, _>>()?
        };
        let all = module_args(function, method, &parsed)?;
        let (status, field) = match call::<T>(number, &all, &mut results) {
            Ok(()) if *error == "-" => (0, "-".to_string()),
            Ok(()) => return Err(format!("{ty} {function} {case}: Ok, the row wants {error}")),
            Err(Fault::BadCall(reason)) => {
                return Err(format!("{ty} {function} {case}: bad call: {reason}"));
            }
            Err(Fault::Core(fault)) => {
                let d = fault.detail();
                let bytes: Vec<u8> = d.field.iter().map(|c| c.to_ne_bytes()[0]).collect();
                let name = bytes.split(|b| *b == 0).next().unwrap_or(&[]);
                let name = String::from_utf8_lossy(name).into_owned();
                let (want_kind, want_name) = kind_of(error);
                if rm_aerobasic_error_kind(d.code) != want_kind || name != want_name {
                    return Err(format!(
                        "{ty} {function} {case}: error {} {name:?}, the row wants {error}",
                        d.code
                    ));
                }
                (
                    d.code,
                    if name.is_empty() {
                        "-".to_string()
                    } else {
                        name
                    },
                )
            }
        };
        let row = (hex(&all), hex(&results));
        writeln!(
            out,
            "R\t{ty}\t{number}\t{case}\t{}\t{}\t{status}\t{field}",
            row.0, row.1
        )
        .map_err(|e| e.to_string())?;
        count += 1;
    }
    Ok(count)
}

/// Valid inputs for functions 18 to 27; the results are native, so no expected value is typed.
#[rustfmt::skip]
const X38_INPUTS: [(u32, &[f64]); 10] = [
    (18, &[1.5e-5, 0.0, 0.5, 1.0, 1.0, 1.1, 1.2]), (19, &[0.001, 1.5e-5, 10.0]), (20, &[0.05]), (21, &[-0.05]),
    (22, &[3.0]), (23, &[3.0]), (24, &[-3.0]), (25, &[1.4]), (26, &[4.0]), (27, &[1.4, 1000.0]),

];

/// Appends one `R` line per x38 input to `out`; gives the row count.
fn x38_rows<T: Float>(ty: &str, out: &mut String) -> Result<usize, String> {
    let mut results = Vec::new();
    let extra: &[(u32, &[f64])] = if std::env::args().any(|a| a == "--expanded") {
        &[
            (28, &[8.0, 0.4, 6.0, 0.06, 0.1, 0.12]),
            (29, &[6.0, 1.0, 0.0, 0.1, 10.0, 1.0, 0.0, 0.0, 0.0, 0.0]),
            (30, &[221.0]),
            (31, &[221.0, 0.3, 0.5]),
            (32, &[221.0, 0.3, 0.12, 0.5, 0.0]),
            (33, &[0.5, 0.3, 0.5]),
            (34, &[0.5]),
            (35, &[5000.0]),
            (36, &[10000.0, 6_356_766.0]),
            (37, &[9984.0, 6_356_766.0]),
            (38, &[50000.0]),
            (39, &[0.5]),
            (40, &[-0.6, 0.6]),
            (41, &[0.8, 26436.0, 1.4]),
            (42, &[0.8, 26436.0]),
            (43, &[13_861.452_492_692_433, 26436.0, 1.4]),
            (44, &[13_861.452_492_692_433, 26436.0]),
            (45, &[0.8, 26436.0]),
            (46, &[146.98, 26436.0]),
            (47, &[0.8, 288.15]),
            (48, &[272.2, 288.15]),
            (49, &[200.0, 26436.0, 223.15]),
            (50, &[150.0, 26436.0, 223.15]),
            (51, &[0.8, 26436.0]),
            (52, &[200.0, 0.4135]),
            (53, &[130.0, 0.4135]),
            (54, &[150.0, 26436.0]),
            (55, &[0.8, 26436.0, 1.4]),
            (56, &[0.8, 26436.0]),
            (57, &[200.0, 0.4135]),
            (58, &[0.8]),
            (59, &[223.15, 0.8, 1.0]),
            (60, &[255.2, 0.8, 1.0]),
            (61, &[100.0]),
            (62, &[10000.0]),
            (63, &[0.8, 10000.0]),
            (64, &[0.8, 10000.0]),
            (65, &[150.0, 10000.0]),
            (66, &[0.8, 10000.0]),
            (67, &[150.0, 10000.0]),
            (68, &[200.0, 10000.0]),
            (69, &[150.0, 10000.0]),
            (70, &[0.8, 10000.0]),
            (71, &[300.0, 1.716e-05, 273.15, 110.4]),
            (72, &[1.8e-05, 1.2]),
            (73, &[1.2, 50.0, 1.5, 1.8e-05]),
            (74, &[0.8, 26436.0, 223.15, 1.45e-05]),
            (75, &[64.0, 0.12, 0.4]),
            (76, &[64.0]),
            (77, &[63.0, 0.09]),
            (78, &[64.0, 0.12, 1.0, 0.4, 0.3]),
        ]
    } else {
        &[]
    };
    let families: &[(u32, &[f64])] = if std::env::args().any(|a| a == "--families") {
        &[
            (30, &[221.0]),
            (31, &[221.0, 0.3, 0.5]),
            (32, &[221.0, 0.3, 0.12, 0.5, 0.0]),
            (33, &[0.5, 0.3, 0.5]),
            (34, &[0.5]),
        ]
    } else {
        &[]
    };
    for &(number, args) in X38_INPUTS.iter().chain(extra).chain(families) {
        call::<T>(number, args, &mut results)
            .map_err(|_| format!("{ty}: x38 function {number} failed"))?;
        let line = format!(
            "R\t{ty}\t{number}\tx38_input\t{}\t{}\t0\t-\n",
            hex(args),
            hex(&results)
        );
        out.push_str(&line);
    }
    Ok(X38_INPUTS.len() + extra.len() + families.len())
}

fn main() -> ExitCode {
    let mut out = String::new();
    let counted = rows::<f64>("f64", CASES, &mut out)
        .and_then(|a| rows::<f32>("f32", CASES_F32, &mut out).map(|b| a + b))
        .and_then(|a| x38_rows::<f64>("f64", &mut out).map(|b| a + b))
        .and_then(|a| x38_rows::<f32>("f32", &mut out).map(|b| a + b));
    match counted {
        Ok(count) => {
            if writeln!(std::io::stdout().lock(), "{out}END {count}").is_err() {
                return ExitCode::FAILURE;
            }
            ExitCode::SUCCESS
        }
        Err(e) => {
            // Nothing more can be reported when stderr fails.
            let _ = writeln!(std::io::stderr().lock(), "fixture_results: {e}");
            ExitCode::FAILURE
        }
    }
}
