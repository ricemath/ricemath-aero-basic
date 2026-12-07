//! WebAssembly module of `ricemath-aero-basic`: a plain C ABI with one numbered call export for
//! `f64` and one for `f32`, and no import. The host writes an argument list of `f64` values,
//! calls a function by number and reads the result list of `f64` values. Errors use the codes
//! and the detail struct of the C library `ricemath-aero-basic-capi`; status 100 is a bad call.
//! See `docs/wasm.md`.
use core::cell::RefCell;
use core::ffi::{CStr, c_char};
use ricemath_aero_basic as aero;
use ricemath_aero_basic::{Error, Float, TrailingEdge};
use ricemath_aero_basic_capi::{self as capi, RmAerobasicErrorDetail};

/// Status of a bad call: a wrong argument count, an unknown number or a list that is too long.
pub const RM_AEROBASIC_WASM_BAD_CALL: i32 = 100;
/// The largest count of values in an argument, result or work list.
pub const MAX_VALUES: usize = 16_777_216;

/// Function names; the index is the function number (the order of the C export lines).
#[rustfmt::skip]
pub const FUNCTION_NAMES: [&CStr; 18] = [
    c"solve_dense", c"naca4_thickness", c"naca4_camber", c"naca4_surface", c"naca4_thickness_max",
    c"joukowski_point", c"joukowski_lift", c"joukowski_cp", c"lifting_line", c"elliptic_wing",
    c"naca5_constants", c"naca5_camber", c"naca5_surface", c"naca4_nodes", c"hess_smith",
    c"thin_naca4", c"thin_naca4_fourier", c"vlm",
];

/// C parameter names per function number; a core error gets the C code of its parameter.
#[rustfmt::skip]
const PARAMS: [&[&str]; 18] = [
    &["a", "a_len", "n", "out"], &["t", "x", "te", "out"], &["m", "p", "x", "out"],
    &["m", "p", "t", "x", "te", "out"], &["t", "te", "out"], &["mux", "muy", "theta", "out"],
    &["mux", "muy", "alpha", "out"], &["mux", "muy", "alpha", "theta", "out"],
    &["aspect_ratio", "taper", "alpha_root", "washout", "a0", "n", "work", "work_len", "out"],
    &["aspect_ratio", "a0", "alpha", "out"], &["design_cl", "p", "out"],
    &["design_cl", "p", "x", "out"], &["design_cl", "p", "t", "x", "te", "out"],
    &["m", "p", "t", "te", "out", "out_len"],
    &["nodes", "nodes_len", "alpha", "work", "work_len", "cp", "cp_len", "out"],
    &["m", "p", "alpha", "out"], &["m", "p", "n", "out"],
    &["aspect_ratio", "taper", "sweep", "alpha", "n", "work", "work_len", "out"],
];

/// Failure of [`call`].
#[derive(Debug)]
pub enum Fault {
    /// The call itself is wrong (status 100), with a static explanation.
    BadCall(&'static str),
    /// The core function returned an error; the C library form of it.
    Core(capi::Fault),
}

#[rustfmt::skip]
enum Inner { Bad(&'static str), Core(Error) }
#[rustfmt::skip]
impl From<Error> for Inner { fn from(e: Error) -> Self { Inner::Core(e) } }

/// Decodes a whole, non-negative `f64` (at most 2^52) without a lossy cast.
fn whole(v: f64) -> Option<usize> {
    let bits = v.to_bits();
    if bits << 1 == 0 {
        return Some(0);
    }
    let exp = (bits >> 52) & 0x7ff;
    if bits >> 63 != 0 || !(1023..=1075).contains(&exp) {
        return None;
    }
    let shift = 1075 - exp;
    let mant = (bits & ((1 << 52) - 1)) | (1 << 52);
    if mant & ((1 << shift) - 1) != 0 {
        return None;
    }
    usize::try_from(mant >> shift).ok()
}
fn count(v: f64) -> Result<usize, Inner> {
    let bad = Inner::Bad("a count must be a whole number from 0 to 16777216");
    whole(v).filter(|n| *n <= MAX_VALUES).ok_or(bad)
}
fn sized(len: Option<usize>) -> Result<usize, Inner> {
    let bad = Inner::Bad("a list is above 16777216 values");
    len.filter(|n| *n <= MAX_VALUES).ok_or(bad)
}
fn work_of<T: Float>(n: usize) -> Result<Vec<T>, Inner> {
    let len = sized(n.checked_add(1).and_then(|w| w.checked_mul(n)))?.max(1);
    Ok(vec![T::ZERO; len])
}
#[rustfmt::skip]
fn edge(v: f64) -> Result<TrailingEdge, Error> {
    match whole(v) {
        Some(0) => Ok(TrailingEdge::Open),
        Some(1) => Ok(TrailingEdge::Closed),
        _ => Err(Error::InvalidInput { name: "te", reason: "must be 0 (open) or 1 (closed)" }),
    }
}
fn fixed<const N: usize>(args: &[f64]) -> Result<[f64; N], Inner> {
    <[f64; N]>::try_from(args).map_err(|_| Inner::Bad("wrong argument count"))
}
#[rustfmt::skip]
fn g<T: Float>(v: f64) -> T { T::from_f64(v) }
fn put<T: Float, const N: usize>(out: &mut Vec<f64>, values: [T; N]) {
    out.extend(values.iter().map(|v| v.to_f64()));
}

/// Calls function number `function` with the argument list `args` in the float type `T` and
/// writes the result list to `out`. It has no formula of its own: it calls the core function
/// with the argument order of its test closure; integer and code arguments are whole numbers.
///
/// # Errors
/// [`Fault::BadCall`] for a wrong count, an unknown number or a list above 16777216 values;
/// [`Fault::Core`] with the C library code and detail for an error of the core function.
pub fn call<T: Float>(function: u32, args: &[f64], out: &mut Vec<f64>) -> Result<(), Fault> {
    out.clear();
    let f = usize::try_from(function).unwrap_or(usize::MAX);
    let result = sized(Some(args.len())).and_then(|_| body::<T>(f, args, out));
    result.map_err(|e| {
        out.clear();
        match e {
            Inner::Bad(reason) => Fault::BadCall(reason),
            Inner::Core(e) => Fault::Core(fault_of(f, &e)),
        }
    })
}
/// The C library form of the core error `e` of function number `f`.
fn fault_of(f: usize, e: &Error) -> capi::Fault {
    let names = PARAMS.get(f).copied().unwrap_or(&[]);
    let p: Vec<&[&str]> = names.iter().map(core::slice::from_ref).collect();
    capi::fault_of(e, &p)
}

/// One call of a function whose arguments are all scalars: `[names] => core expression`.
macro_rules! scalar {
    ($args:ident, $out:ident, [$($a:ident),*] => $e:expr) => {{
        let [$($a),*] = fixed($args)?;
        put($out, $e);
    }};
}
#[rustfmt::skip]
fn body<T: Float>(f: usize, args: &[f64], out: &mut Vec<f64>) -> Result<(), Inner> {
    match f {
        0 => solve::<T>(args, out)?,
        1 => scalar!(args, out, [t, x, te] => [aero::naca4_thickness::<T>(g(t), g(x), edge(te)?)?]),
        2 => scalar!(args, out, [m, p, x] => aero::naca4_camber::<T>(g(m), g(p), g(x))?),
        3 => scalar!(args, out, [m, p, t, x, te] => aero::naca4_surface::<T>(g(m), g(p), g(t), g(x), edge(te)?)?),
        4 => scalar!(args, out, [t, te] => aero::naca4_thickness_max::<T>(g(t), edge(te)?)?),
        5 => scalar!(args, out, [mux, muy, theta] => aero::joukowski_point::<T>(g(mux), g(muy), g(theta))?),
        6 => scalar!(args, out, [mux, muy, alpha] => aero::joukowski_lift::<T>(g(mux), g(muy), g(alpha))?),
        7 => scalar!(args, out, [mux, muy, alpha, theta] => [aero::joukowski_cp::<T>(g(mux), g(muy), g(alpha), g(theta))?]),
        8 => {
            let [ar, taper, root, washout, a0, n] = fixed(args)?;
            let n = count(n)?;
            put(out, aero::lifting_line::<T>(g(ar), g(taper), g(root), g(washout), g(a0), n, &mut work_of(n)?)?);
        }
        9 => scalar!(args, out, [ar, a0, alpha] => aero::elliptic_wing::<T>(g(ar), g(a0), g(alpha))?),
        10 => scalar!(args, out, [cl, p] => aero::naca5_constants::<T>(g(cl), g(p))?),
        11 => scalar!(args, out, [cl, p, x] => aero::naca5_camber::<T>(g(cl), g(p), g(x))?),
        12 => scalar!(args, out, [cl, p, t, x, te] => aero::naca5_surface::<T>(g(cl), g(p), g(t), g(x), edge(te)?)?),
        13 => {
            let [m, p, t, te, n] = fixed(args)?;
            let nodes = count(n)?.checked_add(1);
            sized(nodes.and_then(|k| k.checked_mul(2)))?;
            let mut o = vec![[T::ZERO; 2]; nodes.unwrap_or(1)];
            aero::naca4_nodes::<T>(g(m), g(p), g(t), edge(te)?, &mut o)?;
            out.extend(o.iter().flatten().map(|v| v.to_f64()));
        }
        14 => panel::<T>(args, out)?,
        15 => scalar!(args, out, [m, p, alpha] => aero::thin_naca4::<T>(g(m), g(p), g(alpha))?),
        16 => {
            let [m, p, n] = fixed(args)?;
            let n = u32::try_from(count(n)?).map_err(|_| Inner::Bad("count too large"))?;
            put(out, [aero::thin_naca4_fourier::<T>(g(m), g(p), n)?]);
        }
        17 => {
            let [ar, taper, sweep, alpha, n] = fixed(args)?;
            let n = count(n)?;
            put(out, aero::vlm::<T>(g(ar), g(taper), g(sweep), g(alpha), n, &mut work_of(n)?)?);
        }
        _ => return Err(Inner::Bad("unknown function number")),
    }
    Ok(())
}
/// `solve_dense`: the list is the matrix of `n` rows of `n + 1` values; the result the solution.
fn solve<T: Float>(args: &[f64], out: &mut Vec<f64>) -> Result<(), Inner> {
    let len = args.len();
    let n = (1..=len).take_while(|n| n * n <= len).find(|n| n * (n + 1) == len);
    let n = n.unwrap_or(0);
    let mut a: Vec<T> = args.iter().map(|v| g(*v)).collect();
    aero::solve_dense(&mut a, n)?;
    out.extend(a.chunks_exact(n + 1).filter_map(|r| r.last()).map(|v| v.to_f64()));
    Ok(())
}
/// `hess_smith`: `alpha`, then the nodes as x, y pairs; the result the 3 values, then `cp`.
fn panel<T: Float>(args: &[f64], out: &mut Vec<f64>) -> Result<(), Inner> {
    let bad = || Inner::Bad("wrong argument count");
    let (alpha, rest) = args.split_first().filter(|(_, r)| r.len() % 2 == 0).ok_or_else(bad)?;
    let nodes: Vec<[T; 2]> = rest.chunks_exact(2).map(|c| [g(c[0]), g(c[1])]).collect();
    let n = nodes.len().saturating_sub(1);
    let mut cp = vec![T::ZERO; n];
    put(out, aero::hess_smith(&nodes, g(*alpha), &mut work_of(n + 1)?, &mut cp)?);
    out.extend(cp.iter().map(|v| v.to_f64()));
    Ok(())
}

#[derive(Default)]
#[rustfmt::skip]
struct State { args: Vec<f64>, out: Vec<f64>, detail: Box<RmAerobasicErrorDetail> }
std::thread_local! { static STATE: RefCell<State> = RefCell::default(); }
#[rustfmt::skip]
fn addr<T: ?Sized>(p: *const T) -> u32 { u32::try_from(p.cast::<u8>().addr()).unwrap_or(0) }
/// Runs function `function` on the stored argument list in the type `T`, stores the result
/// list and the detail struct, and gives the status: 0, the C code of a core error, or 100.
fn run<T: Float>(function: u32) -> i32 {
    STATE.with_borrow_mut(|s| {
        let State { args, out, detail } = s;
        **detail = match call::<T>(function, args, out) {
            Ok(()) => RmAerobasicErrorDetail::default(),
            Err(Fault::Core(f)) => f.detail(),
            Err(Fault::BadCall(reason)) => {
                let code = RM_AEROBASIC_WASM_BAD_CALL;
                let mut d = RmAerobasicErrorDetail { code, ..Default::default() };
                let room = d.reason.len() - 1;
                for (dest, byte) in d.reason.iter_mut().zip(reason.bytes().take(room)) {
                    *dest = c_char::from_ne_bytes([byte]);
                }
                d
            }
        };
        detail.code
    })
}
fn set_args(count: usize) -> u32 {
    STATE.with_borrow_mut(|s| {
        s.args.clear();
        s.args.resize(count, 0.0);
        addr(s.args.as_ptr())
    })
}

/// Defines each `extern "C"` export with no mangled name.
macro_rules! exports {
    ($($(#[$m:meta])* fn $name:ident($($a:ident: $t:ty)?) -> $r:ty $b:block)*) => {
        $($(#[$m])* #[unsafe(no_mangle)] pub extern "C" fn $name($($a: $t)?) -> $r $b)*
    };
}
exports! {
    /// Makes the argument list `count` zeros and gives its address (0 above 16777216 values).
    fn rm_aerobasic_wasm_args(count: u32) -> u32 {
        usize::try_from(count).ok().filter(|n| *n <= MAX_VALUES).map_or(0, set_args)
    }
    /// Calls function `function` in `f64`; gives the status.
    fn rm_aerobasic_wasm_call(function: u32) -> i32 { run::<f64>(function) }
    /// Calls function `function` in `f32` (each float argument rounded to `f32`); gives the status.
    fn rm_aerobasic_wasm_call_f32(function: u32) -> i32 { run::<f32>(function) }
    /// Gives the address of the result list of the last call.
    fn rm_aerobasic_wasm_result_ptr() -> u32 { STATE.with_borrow(|s| addr(s.out.as_ptr())) }
    /// Gives the count of values in the result list of the last call.
    fn rm_aerobasic_wasm_result_len() -> u32 {
        STATE.with_borrow(|s| u32::try_from(s.out.len()).unwrap_or(0))
    }
    /// Gives the address of the detail struct (C library layout) of the last call.
    fn rm_aerobasic_wasm_error_ptr() -> u32 {
        STATE.with_borrow(|s| addr(core::ptr::from_ref(&*s.detail)))
    }
    /// Gives the count of function numbers.
    fn rm_aerobasic_wasm_function_count() -> u32 { u32::try_from(FUNCTION_NAMES.len()).unwrap_or(0) }
    /// Gives the address of the zero-terminated name of function `function`, or 0 if unknown.
    fn rm_aerobasic_wasm_function_name(function: u32) -> u32 {
        let name = usize::try_from(function).ok().and_then(|f| FUNCTION_NAMES.get(f));
        name.map_or(0, |n| addr(n.as_ptr()))
    }
    /// Gives the address of the zero-terminated name of a status (`bad_call` for 100).
    fn rm_aerobasic_wasm_status_name(status: i32) -> u32 {
        if status == RM_AEROBASIC_WASM_BAD_CALL { addr(c"bad_call".as_ptr()) }
        else { addr(capi::rm_aerobasic_error_kind_name(status)) }
    }
    /// Gives the address of the zero-terminated crate version.
    fn rm_aerobasic_wasm_version() -> u32 { addr(capi::rm_aerobasic_version()) }
}

