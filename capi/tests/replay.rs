//! Replays the fixture rows through the exported C functions and compares them with the Rust core.
#![cfg(test)]

use ricemath_aero_basic as aero;
use ricemath_aero_basic::{Error, Float, TrailingEdge};
use ricemath_aero_basic_capi as c;
use std::collections::BTreeMap;
use std::io::Write;

type Detail = c::RmAerobasicErrorDetail;

const F64_ROWS: &str = include_str!("../../tests/fixtures/cases.tsv");
const F32_ROWS: &str = include_str!("../../tests/fixtures/cases_f32.tsv");
const BUFFER: usize = 512;
const SENTINEL: f64 = 1234.5;

macro_rules! pick64 {
    ($a:ident, $b:ident) => {
        c::$a
    };
}
macro_rules! pick32 {
    ($a:ident, $b:ident) => {
        c::$b
    };
}

struct Row {
    function: String,
    method: String,
    label: String,
    args: Vec<f64>,
}

struct Input<T> {
    a: Vec<T>,
    n: usize,
    te: i32,
}

impl<T: Float> Input<T> {
    fn r(&self, k: usize) -> T {
        self.a
            .get(k)
            .copied()
            .unwrap_or_else(|| T::from_f64(f64::NAN))
    }
    fn edge(&self) -> TrailingEdge {
        if self.te == 0 {
            TrailingEdge::Open
        } else {
            TrailingEdge::Closed
        }
    }
    fn zeros(len: usize) -> Vec<T> {
        vec![T::ZERO; len]
    }
}

struct Entry<T> {
    name: &'static str,
    /// Core error name to the position of that parameter in the C signature.
    codes: &'static [(&'static str, i32)],
    core: fn(&Input<T>) -> Result<Vec<T>, Error>,
    call: fn(&Input<T>, *mut T, *mut Detail) -> i32,
}

/// The one table: the core path and the C names of each function appear once.
macro_rules! table {
    ($t:ty, $pick:ident) => {{
        let table: Vec<Entry<$t>> = vec![
            Entry { name: "naca4_thickness", codes: &[("t", 0), ("x", 1), ("te", 2)],
                core: |i| Ok(vec![aero::naca4_thickness(i.r(0), i.r(1), i.edge())?]),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_naca4_thickness, rm_aerobasic_naca4_thickness_f32)(i.r(0), i.r(1), i.te, o, d) } },
            Entry { name: "naca4_camber", codes: &[("m", 0), ("p", 1), ("x", 2)],
                core: |i| Ok(aero::naca4_camber(i.r(0), i.r(1), i.r(2))?.to_vec()),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_naca4_camber, rm_aerobasic_naca4_camber_f32)(i.r(0), i.r(1), i.r(2), o, d) } },
            Entry { name: "naca4_surface", codes: &[("m", 0), ("p", 1), ("t", 2), ("x", 3), ("te", 4)],
                core: |i| Ok(aero::naca4_surface(i.r(0), i.r(1), i.r(2), i.r(3), i.edge())?.to_vec()),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_naca4_surface, rm_aerobasic_naca4_surface_f32)(i.r(0), i.r(1), i.r(2), i.r(3), i.te, o, d) } },
            Entry { name: "naca4_thickness_max", codes: &[("t", 0), ("te", 1)],
                core: |i| Ok(aero::naca4_thickness_max(i.r(0), i.edge())?.to_vec()),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_naca4_thickness_max, rm_aerobasic_naca4_thickness_max_f32)(i.r(0), i.te, o, d) } },
            Entry { name: "joukowski_point", codes: &[("mux", 0), ("muy", 1), ("theta", 2)],
                core: |i| Ok(aero::joukowski_point(i.r(0), i.r(1), i.r(2))?.to_vec()),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_joukowski_point, rm_aerobasic_joukowski_point_f32)(i.r(0), i.r(1), i.r(2), o, d) } },
            Entry { name: "joukowski_lift", codes: &[("mux", 0), ("muy", 1), ("alpha", 2)],
                core: |i| Ok(aero::joukowski_lift(i.r(0), i.r(1), i.r(2))?.to_vec()),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_joukowski_lift, rm_aerobasic_joukowski_lift_f32)(i.r(0), i.r(1), i.r(2), o, d) } },
            Entry { name: "joukowski_cp", codes: &[("mux", 0), ("muy", 1), ("alpha", 2), ("theta", 3)],
                core: |i| Ok(vec![aero::joukowski_cp(i.r(0), i.r(1), i.r(2), i.r(3))?]),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_joukowski_cp, rm_aerobasic_joukowski_cp_f32)(i.r(0), i.r(1), i.r(2), i.r(3), o, d) } },
            Entry { name: "elliptic_wing", codes: &[("aspect_ratio", 0), ("a0", 1), ("alpha", 2)],
                core: |i| Ok(aero::elliptic_wing(i.r(0), i.r(1), i.r(2))?.to_vec()),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_elliptic_wing, rm_aerobasic_elliptic_wing_f32)(i.r(0), i.r(1), i.r(2), o, d) } },
            Entry { name: "lifting_line", codes: &[("aspect_ratio", 0), ("taper", 1), ("alpha_root", 2), ("washout", 3), ("a0", 4), ("n", 5), ("work", 6)],
                core: |i| { let mut w = Input::<$t>::zeros((i.n * (i.n + 1)).max(1)); Ok(aero::lifting_line(i.r(0), i.r(1), i.r(2), i.r(3), i.r(4), i.n, &mut w)?.to_vec()) },
                call: |i, o, d| { let mut w = Input::<$t>::zeros((i.n * (i.n + 1)).max(1));
                    // SAFETY: `w` has `work_len` entries; `o` and `d` are valid and disjoint.
                    unsafe { $pick!(rm_aerobasic_lifting_line, rm_aerobasic_lifting_line_f32)(i.r(0), i.r(1), i.r(2), i.r(3), i.r(4), i.n, w.as_mut_ptr(), w.len(), o, d) } } },
            Entry { name: "naca5_constants", codes: &[("design_cl", 0), ("p", 1)],
                core: |i| Ok(aero::naca5_constants(i.r(0), i.r(1))?.to_vec()),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_naca5_constants, rm_aerobasic_naca5_constants_f32)(i.r(0), i.r(1), o, d) } },
            Entry { name: "naca5_camber", codes: &[("design_cl", 0), ("p", 1), ("x", 2)],
                core: |i| Ok(aero::naca5_camber(i.r(0), i.r(1), i.r(2))?.to_vec()),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_naca5_camber, rm_aerobasic_naca5_camber_f32)(i.r(0), i.r(1), i.r(2), o, d) } },
            Entry { name: "naca5_surface", codes: &[("design_cl", 0), ("p", 1), ("t", 2), ("x", 3), ("te", 4)],
                core: |i| Ok(aero::naca5_surface(i.r(0), i.r(1), i.r(2), i.r(3), i.edge())?.to_vec()),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_naca5_surface, rm_aerobasic_naca5_surface_f32)(i.r(0), i.r(1), i.r(2), i.r(3), i.te, o, d) } },
            Entry { name: "naca4_nodes", codes: &[("m", 0), ("p", 1), ("t", 2), ("te", 3), ("out", 4)],
                core: |i| { let mut out = vec![[<$t as Float>::ZERO; 2]; i.n + 1]; aero::naca4_nodes(i.r(0), i.r(1), i.r(2), i.edge(), &mut out)?; Ok(out.into_iter().flatten().collect()) },
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_naca4_nodes, rm_aerobasic_naca4_nodes_f32)(i.r(0), i.r(1), i.r(2), i.te, o, i.n + 1, d) } },
            Entry { name: "thin_naca4", codes: &[("m", 0), ("p", 1), ("alpha", 2)],
                core: |i| Ok(aero::thin_naca4(i.r(0), i.r(1), i.r(2))?.to_vec()),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_thin_naca4, rm_aerobasic_thin_naca4_f32)(i.r(0), i.r(1), i.r(2), o, d) } },
            Entry { name: "thin_naca4_fourier", codes: &[("m", 0), ("p", 1), ("n", 2)],
                core: |i| Ok(vec![aero::thin_naca4_fourier(i.r(0), i.r(1), u32::try_from(i.n).unwrap())?]),
                // SAFETY: `o` holds the buffer and `d` a detail; both are valid and disjoint.
                call: |i, o, d| unsafe { $pick!(rm_aerobasic_thin_naca4_fourier, rm_aerobasic_thin_naca4_fourier_f32)(i.r(0), i.r(1), u32::try_from(i.n).unwrap(), o, d) } },
            Entry { name: "vlm", codes: &[("aspect_ratio", 0), ("taper", 1), ("sweep", 2), ("alpha", 3), ("n", 4), ("work", 5)],
                core: |i| { let mut w = Input::<$t>::zeros(i.n * (i.n + 1)); Ok(aero::vlm(i.r(0), i.r(1), i.r(2), i.r(3), i.n, &mut w)?.to_vec()) },
                call: |i, o, d| { let mut w = Input::<$t>::zeros(i.n * (i.n + 1));
                    // SAFETY: `w` has `work_len` entries; `o` and `d` are valid and disjoint.
                    unsafe { $pick!(rm_aerobasic_vlm, rm_aerobasic_vlm_f32)(i.r(0), i.r(1), i.r(2), i.r(3), i.n, w.as_mut_ptr(), w.len(), o, d) } } },
            Entry { name: "solve_dense", codes: &[("a", 0), ("n", 2)],
                core: |i| { let n = solve_n(i.a.len()); let mut a = i.a.clone(); aero::solve_dense(&mut a, n)?; Ok(a.chunks_exact(n + 1).filter_map(|r| r.last().copied()).collect()) },
                call: |i, o, d| { let n = solve_n(i.a.len()); let mut a = i.a.clone();
                    // SAFETY: `a` has `a_len` entries; `o` and `d` are valid and disjoint.
                    unsafe { $pick!(rm_aerobasic_solve_dense, rm_aerobasic_solve_dense_f32)(a.as_mut_ptr(), a.len(), n, o, d) } } },
            Entry { name: "hess_smith", codes: &[("nodes", 0), ("alpha", 2)],
                core: |i| { let (count, n) = panel_size(i.a.len()); let nodes: Vec<[$t; 2]> = (0..count).map(|k| [i.r(1 + 2 * k), i.r(2 + 2 * k)]).collect();
                    let mut w = Input::<$t>::zeros((n + 1) * (n + 2)); let mut cp = Input::<$t>::zeros(n);
                    let mut v = aero::hess_smith(&nodes, i.r(0), &mut w, &mut cp)?.to_vec(); v.extend(cp); Ok(v) },
                call: |i, o, d| { let (count, n) = panel_size(i.a.len()); let nodes: Vec<$t> = i.a.iter().skip(1).copied().collect();
                    let mut w = Input::<$t>::zeros((n + 1) * (n + 2));
                    // SAFETY: the slices have their stated lengths; `cp` is the disjoint tail of the buffer after 3 results.
                    unsafe { $pick!(rm_aerobasic_hess_smith, rm_aerobasic_hess_smith_f32)(nodes.as_ptr(), count, i.r(0), w.as_mut_ptr(), w.len(), o.wrapping_add(3), n, o, d) } } },
        ];
        table
    }};
}

fn solve_n(len: usize) -> usize {
    (1..=len).find(|n| n * (n + 1) == len).unwrap_or(0)
}

fn panel_size(len: usize) -> (usize, usize) {
    let count = len.saturating_sub(1) / 2;
    (count, count.saturating_sub(1))
}

fn table_f64() -> Vec<Entry<f64>> {
    table!(f64, pick64)
}

fn table_f32() -> Vec<Entry<f32>> {
    table!(f32, pick32)
}

/// Reads every fixture row, including each result index.
fn read(text: &str) -> Vec<Row> {
    let mut rows: Vec<Row> = Vec::new();
    for line in text.lines().filter(|l| !l.starts_with('#')).skip(1) {
        let f: Vec<&str> = line.split('\t').collect();
        let (Some(function), Some(method), Some(label), Some(args)) =
            (f.first(), f.get(1), f.get(2), f.get(3))
        else {
            panic!("bad fixture row: {line}");
        };
        rows.push(Row {
            function: (*function).to_string(),
            method: (*method).to_string(),
            label: (*label).to_string(),
            args: args
                .split(',')
                .map(|s| {
                    s.parse()
                        .unwrap_or_else(|e| panic!("bad argument {s:?}: {e}"))
                })
                .collect(),
        });
    }
    rows
}

fn input<T: Float>(row: &Row) -> Input<T> {
    Input {
        a: row.args.iter().map(|v| T::from_f64(*v)).collect(),
        n: row
            .method
            .split_once(':')
            .and_then(|(_, n)| n.parse().ok())
            .unwrap_or(0),
        te: i32::from(row.method.starts_with("closed")),
    }
}

#[derive(PartialEq, Debug)]
struct CRun {
    code: i32,
    field: String,
    bits: Vec<u64>,
}

fn c_run<T: Float>(e: &Entry<T>, inp: &Input<T>) -> CRun {
    let mut buf = vec![T::from_f64(SENTINEL); BUFFER];
    let mut d = Detail::default();
    let code = (e.call)(inp, buf.as_mut_ptr(), &raw mut d);
    let field: Vec<u8> = d
        .field
        .iter()
        .map(|b| b.to_ne_bytes()[0])
        .take_while(|b| *b != 0)
        .collect();
    CRun {
        code,
        field: String::from_utf8_lossy(&field).into_owned(),
        bits: buf.iter().map(|v| v.to_f64().to_bits()).collect(),
    }
}

fn expected_code(err: &Error, codes: &[(&str, i32)]) -> Option<i32> {
    match err {
        Error::InvalidInput { name, .. } => codes
            .iter()
            .find(|(n, _)| n == name)
            .map(|(_, p)| (p + 1) * 256 + 1),
        Error::NotFinite => Some(2),
        Error::NotConverged { .. } => Some(3),
        Error::Singular => Some(4),
        _ => None,
    }
}

fn compare<T: Float>(e: &Entry<T>, row: &Row, diffs: &mut Vec<String>) {
    let at = format!("{} {} {}", e.name, row.method, row.label);
    let inp = input::<T>(row);
    let run = c_run(e, &inp);
    let sentinel = SENTINEL.to_bits();
    match (e.core)(&inp) {
        Ok(v) => {
            let want: Vec<u64> = v.iter().map(|x| x.to_f64().to_bits()).collect();
            let head = run.bits.get(..want.len());
            if run.code != 0
                || head != Some(&want[..])
                || run.bits.iter().skip(want.len()).any(|b| *b != sentinel)
            {
                diffs.push(format!("{at}: code {} (want 0) or bits differ", run.code));
            }
        }
        Err(err) => {
            let name = match &err {
                Error::InvalidInput { name, .. } => (*name).to_string(),
                _ => String::new(),
            };
            match expected_code(&err, e.codes) {
                None => diffs.push(format!("{at}: core error {err:?} is not in the code table")),
                Some(code) => {
                    if run.code != code
                        || run.field != name
                        || run.bits.iter().any(|b| *b != sentinel)
                    {
                        diffs.push(format!(
                            "{at}: code {} field {:?}, want {code} {name:?}",
                            run.code, run.field
                        ));
                    }
                }
            }
        }
    }
}

fn report(line: &str) {
    let mut out = std::io::stdout();
    out.write_all(line.as_bytes()).ok();
    out.write_all(b"\n").ok();
}

fn check(diffs: &[String]) {
    let lines: Vec<&str> = diffs.iter().take(20).map(String::as_str).collect();
    assert!(
        diffs.is_empty(),
        "{} differences:\n{}",
        diffs.len(),
        lines.join("\n")
    );
}

fn replay<T: Float>(text: &str, table: &[Entry<T>], file: &str) {
    let rows = read(text);
    let mut diffs = Vec::new();
    let mut skipped: BTreeMap<String, usize> = BTreeMap::new();
    let mut used = 0;
    for row in &rows {
        match table.iter().find(|e| e.name == row.function) {
            Some(e) => {
                used += 1;
                compare(e, row, &mut diffs);
            }
            None => *skipped.entry(row.function.clone()).or_default() += 1,
        }
    }
    report(&format!(
        "{file}: {} rows, {used} replayed, skipped {skipped:?}",
        rows.len()
    ));
    assert!(used > 0, "{file}: no row replayed");
    check(&diffs);
}

#[test]
fn replay_f64_rows() {
    replay(F64_ROWS, &table_f64(), "cases.tsv");
}

#[test]
fn replay_f32_rows() {
    replay(F32_ROWS, &table_f32(), "cases_f32.tsv");
}

#[test]
fn threads_match_the_serial_run() {
    let table = table_f64();
    let names = [
        "naca4_surface",
        "joukowski_cp",
        "lifting_line",
        "thin_naca4",
    ];
    let rows = read(F64_ROWS);
    let calls: Vec<(&Entry<f64>, Input<f64>)> = rows
        .iter()
        .filter(|r| names.contains(&r.function.as_str()))
        .filter_map(|r| {
            table
                .iter()
                .find(|e| e.name == r.function)
                .map(|e| (e, input::<f64>(r)))
        })
        .collect();
    assert!(calls.len() > 100, "too few calls: {}", calls.len());
    let serial: Vec<CRun> = calls.iter().map(|(e, i)| c_run(e, i)).collect();
    let mut diffs: Vec<String> = Vec::new();
    std::thread::scope(|s| {
        let handles: Vec<_> = (0..4)
            .map(|t| {
                let (calls, serial) = (&calls, &serial);
                s.spawn(move || {
                    let mut local = Vec::new();
                    for pass in 0..3 {
                        let start = (t * 3 + pass) * calls.len() / 12;
                        for k in 0..calls.len() {
                            let at = (start + k) % calls.len();
                            if let (Some((e, i)), Some(want)) = (calls.get(at), serial.get(at)) {
                                if c_run(e, i) != *want {
                                    local.push(format!(
                                        "thread {t} pass {pass}: {} call {at} differs",
                                        e.name
                                    ));
                                }
                            }
                        }
                    }
                    local
                })
            })
            .collect();
        for h in handles {
            diffs.extend(
                h.join()
                    .unwrap_or_else(|_| vec!["a thread panicked".to_string()]),
            );
        }
    });
    report(&format!(
        "threads: {} calls, 4 threads, 3 passes",
        calls.len()
    ));
    check(&diffs);
}
