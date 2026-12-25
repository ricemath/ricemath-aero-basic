//! Replays `tests/fixtures/airspeed.tsv` through the C exports of the airspeed and viscosity
//! functions (relative 1e-12, the bound of `tests/airspeed.rs`), checks every export against the
//! Rust core in `f64` and `f32`, and checks one invalid input per function with its error detail.

use ricemath_aero_basic::airspeed as a;
use ricemath_aero_basic::viscosity as v;
use ricemath_aero_basic_capi as c;

type D = c::RmAerobasicErrorDetail;

macro_rules! caller {
    ($name:ident, $t:ty, ($($p:ident),*)) => {
        fn $name(f: unsafe extern "C" fn($($t,)* *mut $t, *mut D) -> i32, args: &[f64]) -> (i32, f64, D) {
            let mut it = args.iter().copied();
            $(let $p = it.next().unwrap() as $t;)*
            let mut out: $t = 0.0;
            let mut d = D::default();
            // SAFETY: `out` and `d` are live locals; the export writes only through them.
            let code = unsafe { f($($p,)* &raw mut out, &raw mut d) };
            (code, f64::from(out), d)
        }
    };
}
caller!(f1, f64, (a1));
caller!(f2, f64, (a1, a2));
caller!(f3, f64, (a1, a2, a3));
caller!(f4, f64, (a1, a2, a3, a4));
caller!(g1, f32, (a1));
caller!(g2, f32, (a1, a2));
caller!(g3, f32, (a1, a2, a3));
caller!(g4, f32, (a1, a2, a3, a4));

fn close(got: f64, want: f64, rel: f64) -> bool {
    (got - want).abs() <= rel * want.abs() + 1e-300
}

/// One row per export: name, argument count, sample arguments, core result.
macro_rules! table {
    ($($n:ident: $m:ident, $k:tt, $f:ident, $g:ident, [$($x:expr),*];)*) => {
        fn core(name: &str, x: &[f64]) -> Option<Result<f64, ricemath_aero_basic::Error>> {
            match name {
                $(stringify!($n) => Some(table!(@call $m $n x $k)),)*
                _ => None,
            }
        }
        fn export(name: &str, x: &[f64]) -> Option<(i32, f64, D)> {
            match name {
                $(stringify!($n) => Some($f(c::$f_name(stringify!($n)), x)),)*
                _ => None,
            }
        }
    };
}
