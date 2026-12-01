//! The fixture reader and the replay helper, shared by every test file (`mod common;`).
//!
//! [`replay`] runs one function over all its rows of `tests/fixtures/cases.tsv` (f64) or
//! `cases_f32.tsv` (f32), whatever their method (the closure reads `Case::trailing_edge` and
//! `Case::count` from the method column). The checks of the routes O and X are written in
//! the header of each fixture file and in the doc of [`replay`]. The helper collects every
//! failed check and panics at the end with the text `failed rows` and the list.
//! `tests/replay_guard.rs` proves that the helper rejects wrong results.
//!
//! Every test file calls [`replay`], and [`replay`] uses every item of this module (it checks
//! the syntax of each row with the accessors of [`Case`]), so no item here is unused in a test
//! file.
#![cfg(test)]

use std::fs;
use std::path::PathBuf;

use ricemath_aero_basic::{Error, Float, TrailingEdge};

/// The functions of the plan: both fixture files hold rows of each.
pub(crate) const PLAN: [&str; 18] = [
    "naca4_thickness",
    "naca4_camber",
    "naca4_surface",
    "naca4_thickness_max",
    "solve_dense",
    "thin_naca4",
    "thin_naca4_fourier",
    "naca5_constants",
    "naca5_camber",
    "naca5_surface",
    "joukowski_point",
    "joukowski_lift",
    "joukowski_cp",
    "hess_smith",
    "naca4_nodes",
    "lifting_line",
    "elliptic_wing",
    "vlm",
];

/// A number field (`nan`, `inf`, `-inf`, shortest round-trip text); `-` gives NaN.
fn num(field: &str) -> f64 {
    if field == "-" {
        return f64::NAN;
    }
    field
        .parse()
        .unwrap_or_else(|e| panic!("bad number {field:?}: {e}"))
}

/// One row of a fixture file.
#[derive(Clone, Debug)]
pub(crate) struct Case {
    /// Column `function`.
    pub(crate) function: String,
    /// Column `method` (`-` for none).
    pub(crate) method: String,
    /// Column `case`: the name of the case.
    pub(crate) label: String,
    args: Vec<f64>,
    /// Column `index`: the component of the result that the row checks.
    pub(crate) index: usize,
    /// Column `error`: `-` or the error that the row must give.
    pub(crate) error: String,
    /// Column `o`: the oracle value (NaN for an error row).
    pub(crate) o: f64,
    scale: f64,
    k: f64,
    x: Option<f64>,
}

impl Case {
    /// The argument `i` of column `args` in the type (NaN when missing).
    pub(crate) fn arg<T: Float>(&self, i: usize) -> T {
        T::from_f64(self.args.get(i).copied().unwrap_or(f64::NAN))
    }

    /// The number of arguments of the row.
    pub(crate) fn arg_count(&self) -> usize {
        self.args.len()
    }

    /// The count after the `:` of the method (`n:12` and `open:24` give 12 and 24).
    pub(crate) fn count(&self) -> Option<usize> {
        self.method.split_once(':')?.1.parse().ok()
    }

    /// The trailing edge that the method names (`open...` or `closed...`).
    pub(crate) fn trailing_edge(&self) -> Option<TrailingEdge> {
        if self.method.starts_with("open") {
            Some(TrailingEdge::Open)
        } else if self.method.starts_with("closed") {
            Some(TrailingEdge::Closed)
        } else {
            None
        }
    }
}

/// What a replay did. A test compares the counts with the numbers of the fixture.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub(crate) struct Report {
    /// The rows of the function.
    pub(crate) rows: usize,
    /// The rows that must give an error.
    pub(crate) error_rows: usize,
    /// The rows with a route X value.
    pub(crate) x_rows: usize,
    /// The largest route O error, in units of `eps * scale` of its row (the bound is `k`).
    pub(crate) worst: f64,
}

/// Reads `tests/fixtures/cases.tsv` (f64) or `cases_f32.tsv` (f32), with the file checks.
fn read<T: Float>() -> (String, Vec<Case>) {
    let name = if T::MANTISSA_DIGITS == 53 {
        "cases.tsv"
    } else {
        "cases_f32.tsv"
    };
    let path: PathBuf = [env!("CARGO_MANIFEST_DIR"), "tests", "fixtures", name]
        .iter()
        .collect();
    let text = fs::read_to_string(&path).unwrap_or_else(|e| panic!("{}: {e}", path.display()));
    let mut lines = text.lines().filter(|l| !l.starts_with('#'));
    let columns: Vec<&str> = lines.next().expect("no column line").split('\t').collect();
    let want = [
        "function", "method", "case", "args", "index", "error", "o", "scale", "k", "x",
    ];
    assert_eq!(columns, want, "{name}: columns");
    let cases: Vec<Case> = lines
        .map(|l| {
            let f: Vec<&str> = l.split('\t').collect();
            assert_eq!(f.len(), want.len(), "{name}: bad row {l:?}");
            Case {
                function: f[0].to_string(),
                method: f[1].to_string(),
                label: f[2].to_string(),
                args: if f[3].is_empty() {
                    Vec::new()
                } else {
                    f[3].split(',').map(num).collect()
                },
                index: f[4].parse().expect("index"),
                error: f[5].to_string(),
                o: num(f[6]),
                scale: num(f[7]),
                k: num(f[8]),
                x: (f[9] != "-").then(|| num(f[9])),
            }
        })
        .collect();
    check_file(name, &cases);
    (name.to_string(), cases)
}

/// The file checks: every function of the plan has rows; value rows have a bound (`k` at
/// least 16, `scale` greater than 0, a finite `o`); error rows have none; the accessors of
/// [`Case`] parse every row (a method with a `:` has a count).
fn check_file(name: &str, cases: &[Case]) {
    for function in PLAN {
        assert!(
            cases.iter().any(|c| c.function == function),
            "{name}: no rows of {function}"
        );
    }
    for c in cases {
        if c.error == "-" {
            assert!(
                c.k >= 16.0 && c.scale > 0.0 && c.o.is_finite(),
                "{name}: {c:?}"
            );
        } else {
            assert!(
                c.o.is_nan() && c.k.is_nan() && c.x.is_none(),
                "{name}: {c:?}"
            );
        }
        assert!(c.arg_count() >= 1, "{name}: no arguments {c:?}");
        assert!(
            c.count().is_some() || !c.method.contains(':'),
            "{name}: bad method {c:?}"
        );
        let _ = (c.arg::<f64>(0), c.trailing_edge(), &c.label);
    }
}

/// True when `got` is the error that the column `error` names (`InvalidInput:<name>`,
/// `NotFinite`, `NotConverged`, `Singular`).
fn error_matches(want: &str, got: &Error) -> bool {
    match want.strip_prefix("InvalidInput:") {
        Some(w) => matches!(got, Error::InvalidInput { name, .. } if *name == w),
        None => matches!(
            (want, got),
            ("NotFinite", Error::NotFinite)
                | ("NotConverged", Error::NotConverged { .. })
                | ("Singular", Error::Singular)
        ),
    }
}

/// Replays every row of `function` (all its methods) through `f(case)`, which gives the
/// whole result vector of the row (the row checks `values[index]`).
///
/// - Column `error` not `-`: `f` must return that error.
/// - Route O: `|y - o| <= k * eps * scale`, `eps` the `EPSILON` of `T`.
/// - Route X, where the row has an `x`: `|y - x| <= k * eps * scale + |x - o|`.
pub(crate) fn replay<T, F>(function: &str, mut f: F) -> Report
where
    T: Float,
    F: FnMut(&Case) -> Result<Vec<T>, Error>,
{
    let (name, cases) = read::<T>();
    let mut report = Report::default();
    let mut failures = Vec::new();
    let eps = T::EPSILON.to_f64();
    for c in cases.iter().filter(|c| c.function == function) {
        report.rows += 1;
        let at = format!(
            "{name} {function} {} {} index={}",
            c.method, c.label, c.index
        );
        let got = f(c);
        if c.error != "-" {
            report.error_rows += 1;
            if !got.as_ref().is_err_and(|e| error_matches(&c.error, e)) {
                failures.push(format!("{at}: expected {}, got {got:?}", c.error));
            }
            continue;
        }
        let values = match got {
            Ok(v) => v,
            Err(e) => {
                failures.push(format!("{at}: expected {:e}, got the error {e:?}", c.o));
                continue;
            }
        };
        let Some(y) = values.get(c.index).map(|v| v.to_f64()) else {
            failures.push(format!("{at}: no value {}", c.index));
            continue;
        };
        let bound = c.k * eps * c.scale;
        report.worst = report.worst.max((y - c.o).abs() / (eps * c.scale));
        if (y - c.o).abs() > bound || y.is_nan() {
            failures.push(format!(
                "{at}: route O: got {y:e}, oracle {:e}, error {:e}, bound {bound:e}",
                c.o,
                (y - c.o).abs()
            ));
        }
        if let Some(x) = c.x {
            report.x_rows += 1;
            if (y - x).abs() > bound + (x - c.o).abs() {
                failures.push(format!("{at}: route X: got {y:e}, x {x:e}"));
            }
        }
    }
    assert!(report.rows > 0, "{name}: no rows of {function}");
    assert!(
        failures.is_empty(),
        "{name}: {} failed rows:\n{}",
        failures.len(),
        failures.join("\n")
    );
    eprintln!(
        "{name} {function}: rows {} error rows {} x rows {} worst {:.3}",
        report.rows, report.error_rows, report.x_rows, report.worst
    );
    report
}
