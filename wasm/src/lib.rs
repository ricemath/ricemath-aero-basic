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
pub const FUNCTION_NAMES: [&CStr; 18] = [
    c"solve_dense",
    c"naca4_thickness",
    c"naca4_camber",
    c"naca4_surface",
    c"naca4_thickness_max",
    c"joukowski_point",
    c"joukowski_lift",
    c"joukowski_cp",
    c"lifting_line",
    c"elliptic_wing",
    c"naca5_constants",
    c"naca5_camber",
    c"naca5_surface",
    c"naca4_nodes",
    c"hess_smith",
    c"thin_naca4",
    c"thin_naca4_fourier",
    c"vlm",
];

/// C parameter names per function number; a core error gets the C code of its parameter.
const PARAMS: [&[&str]; 18] = [
    &["a", "a_len", "n", "out"],
    &["t", "x", "te", "out"],
    &["m", "p", "x", "out"],
    &["m", "p", "t", "x", "te", "out"],
    &["t", "te", "out"],
    &["mux", "muy", "theta", "out"],
    &["mux", "muy", "alpha", "out"],
    &["mux", "muy", "alpha", "theta", "out"],
    &[
        "aspect_ratio",
        "taper",
        "alpha_root",
        "washout",
        "a0",
        "n",
        "work",
        "work_len",
        "out",
    ],
    &["aspect_ratio", "a0", "alpha", "out"],
    &["design_cl", "p", "out"],
    &["design_cl", "p", "x", "out"],
    &["design_cl", "p", "t", "x", "te", "out"],
    &["m", "p", "t", "te", "out", "out_len"],
    &[
        "nodes",
        "nodes_len",
        "alpha",
        "work",
        "work_len",
        "cp",
        "cp_len",
        "out",
    ],
    &["m", "p", "alpha", "out"],
    &["m", "p", "n", "out"],
    &[
        "aspect_ratio",
        "taper",
        "sweep",
        "alpha",
        "n",
        "work",
        "work_len",
        "out",
    ],
];

/// Failure of [`call`].
#[derive(Debug)]
pub enum Fault {
    /// The call itself is wrong (status 100), with a static explanation.
    BadCall(&'static str),
    /// The core function returned an error; the C library form of it.
    Core(capi::Fault),
}

enum Inner {
    Bad(&'static str),
    Core(Error),
}
impl From<Error> for Inner {
    fn from(e: Error) -> Self {
        Inner::Core(e)
    }
}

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
    whole(v).filter(|n| *n <= MAX_VALUES).ok_or(Inner::Bad(
        "a count must be a whole number from 0 to 16777216",
    ))
}
fn sized(len: Option<usize>) -> Result<usize, Inner> {
    len.filter(|n| *n <= MAX_VALUES)
        .ok_or(Inner::Bad("a list is above 16777216 values"))
}
fn work_of<T: Float>(n: usize) -> Result<Vec<T>, Inner> {
    let len = sized(n.checked_add(1).and_then(|w| w.checked_mul(n)))?.max(1);
    Ok(vec![T::ZERO; len])
}
fn edge(v: f64) -> Result<TrailingEdge, Error> {
    match whole(v) {
        Some(0) => Ok(TrailingEdge::Open),
        Some(1) => Ok(TrailingEdge::Closed),
        _ => Err(Error::InvalidInput {
            name: "te",
            reason: "must be 0 (open) or 1 (closed)",
        }),
    }
}
fn fixed<const N: usize>(args: &[f64]) -> Result<[f64; N], Inner> {
    <[f64; N]>::try_from(args).map_err(|_| Inner::Bad("wrong argument count"))
}
fn g<T: Float>(v: f64) -> T {
    T::from_f64(v)
}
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
    let result = if args.len() > MAX_VALUES {
        Err(Inner::Bad("the argument list is above 16777216 values"))
    } else {
        body::<T>(f, args, out)
    };
    result.map_err(|e| {
        out.clear();
        match e {
            Inner::Bad(reason) => Fault::BadCall(reason),
            Inner::Core(e) => {
                let names = PARAMS.get(f).copied().unwrap_or(&[]);
                let p: Vec<&[&str]> = names.iter().map(core::slice::from_ref).collect();
                Fault::Core(capi::fault_of(&e, &p))
            }
        }
    })
}

fn body<T: Float>(f: usize, args: &[f64], out: &mut Vec<f64>) -> Result<(), Inner> {
    match f {
        0 => {
            let len = args.len();
            let n = (1..=len)
                .take_while(|n| n * n <= len)
                .find(|n| n * (n + 1) == len)
                .unwrap_or(0);
            let mut a: Vec<T> = args.iter().map(|v| g(*v)).collect();
            aero::solve_dense(&mut a, n)?;
            out.extend(
                a.chunks_exact(n + 1)
                    .filter_map(|r| r.last())
                    .map(|v| v.to_f64()),
            );
        }
        1 => {
            let [t, x, te] = fixed(args)?;
            put(out, [aero::naca4_thickness::<T>(g(t), g(x), edge(te)?)?]);
        }
        2 => {
            let [m, p, x] = fixed(args)?;
            put(out, aero::naca4_camber::<T>(g(m), g(p), g(x))?);
        }
        3 => {
            let [m, p, t, x, te] = fixed(args)?;
            put(
                out,
                aero::naca4_surface::<T>(g(m), g(p), g(t), g(x), edge(te)?)?,
            );
        }
        4 => {
            let [t, te] = fixed(args)?;
            put(out, aero::naca4_thickness_max::<T>(g(t), edge(te)?)?);
        }
        5 => {
            let [mux, muy, theta] = fixed(args)?;
            put(out, aero::joukowski_point::<T>(g(mux), g(muy), g(theta))?);
        }
        6 => {
            let [mux, muy, alpha] = fixed(args)?;
            put(out, aero::joukowski_lift::<T>(g(mux), g(muy), g(alpha))?);
        }
        7 => {
            let [mux, muy, alpha, theta] = fixed(args)?;
            put(
                out,
                [aero::joukowski_cp::<T>(g(mux), g(muy), g(alpha), g(theta))?],
            );
        }
        8 => {
            let [ar, taper, root, washout, a0, n] = fixed(args)?;
            let n = count(n)?;
            let mut work = work_of::<T>(n)?;
            put(
                out,
                aero::lifting_line(g(ar), g(taper), g(root), g(washout), g(a0), n, &mut work)?,
            );
        }
        9 => {
            let [ar, a0, alpha] = fixed(args)?;
            put(out, aero::elliptic_wing::<T>(g(ar), g(a0), g(alpha))?);
        }
        10 => {
            let [cl, p] = fixed(args)?;
            put(out, aero::naca5_constants::<T>(g(cl), g(p))?);
        }
        11 => {
            let [cl, p, x] = fixed(args)?;
            put(out, aero::naca5_camber::<T>(g(cl), g(p), g(x))?);
        }
        12 => {
            let [cl, p, t, x, te] = fixed(args)?;
            put(
                out,
                aero::naca5_surface::<T>(g(cl), g(p), g(t), g(x), edge(te)?)?,
            );
        }
        13 => {
            let [m, p, t, te, n] = fixed(args)?;
            let nodes = count(n)?.checked_add(1);
            sized(nodes.and_then(|k| k.checked_mul(2)))?;
            let mut o = vec![[T::ZERO; 2]; nodes.unwrap_or(1)];
            aero::naca4_nodes::<T>(g(m), g(p), g(t), edge(te)?, &mut o)?;
            out.extend(o.iter().flatten().map(|v| v.to_f64()));
        }
        14 => {
            let (alpha, rest) = args
                .split_first()
                .ok_or(Inner::Bad("wrong argument count"))?;
            if rest.len() % 2 != 0 {
                return Err(Inner::Bad("wrong argument count"));
            }
            let nodes: Vec<[T; 2]> = rest
                .chunks_exact(2)
                .filter_map(|c| match c {
                    [x, y] => Some([g(*x), g(*y)]),
                    _ => None,
                })
                .collect();
            let n = nodes.len().saturating_sub(1);
            let mut work = work_of::<T>(n + 1)?;
            let mut cp = vec![T::ZERO; n];
            put(
                out,
                aero::hess_smith(&nodes, g(*alpha), &mut work, &mut cp)?,
            );
            out.extend(cp.iter().map(|v| v.to_f64()));
        }
        15 => {
            let [m, p, alpha] = fixed(args)?;
            put(out, aero::thin_naca4::<T>(g(m), g(p), g(alpha))?);
        }
        16 => {
            let [m, p, n] = fixed(args)?;
            let n = u32::try_from(count(n)?).map_err(|_| Inner::Bad("count too large"))?;
            put(out, [aero::thin_naca4_fourier::<T>(g(m), g(p), n)?]);
        }
        17 => {
            let [ar, taper, sweep, alpha, n] = fixed(args)?;
            let n = count(n)?;
            let mut work = work_of::<T>(n)?;
            put(
                out,
                aero::vlm(g(ar), g(taper), g(sweep), g(alpha), n, &mut work)?,
            );
        }
        _ => return Err(Inner::Bad("unknown function number")),
    }
    Ok(())
}

struct State {
    args: Vec<f64>,
    out: Vec<f64>,
    detail: Box<RmAerobasicErrorDetail>,
}
std::thread_local! {
    static STATE: RefCell<State> = RefCell::new(State {
        args: Vec::new(),
        out: Vec::new(),
        detail: Box::default(),
    });
}
fn addr<T: ?Sized>(p: *const T) -> u32 {
    u32::try_from(p.cast::<u8>().addr()).unwrap_or(0)
}
/// Runs function `function` on the stored argument list in the type `T`, stores the result
/// list and the detail struct, and gives the status: 0, the C code of a core error, or 100.
fn run<T: Float>(function: u32) -> i32 {
    STATE.with_borrow_mut(|s| {
        let State { args, out, detail } = s;
        **detail = match call::<T>(function, args, out) {
            Ok(()) => RmAerobasicErrorDetail::default(),
            Err(Fault::Core(f)) => f.detail(),
            Err(Fault::BadCall(reason)) => {
                let mut d = RmAerobasicErrorDetail {
                    code: RM_AEROBASIC_WASM_BAD_CALL,
                    ..Default::default()
                };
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

/// Makes the argument list `count` zeros and gives its address (0 above 16777216 values).
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_wasm_args(count: u32) -> u32 {
    match usize::try_from(count) {
        Ok(n) if n <= MAX_VALUES => set_args(n),
        _ => 0,
    }
}
/// Calls function `function` in `f64`; gives the status.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_wasm_call(function: u32) -> i32 {
    run::<f64>(function)
}
/// Calls function `function` in `f32` (each float argument rounded to `f32`); gives the status.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_wasm_call_f32(function: u32) -> i32 {
    run::<f32>(function)
}
/// Gives the address of the result list of the last call.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_wasm_result_ptr() -> u32 {
    STATE.with_borrow(|s| addr(s.out.as_ptr()))
}
/// Gives the count of values in the result list of the last call.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_wasm_result_len() -> u32 {
    STATE.with_borrow(|s| u32::try_from(s.out.len()).unwrap_or(0))
}
/// Gives the address of the detail struct (C library layout) of the last call.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_wasm_error_ptr() -> u32 {
    STATE.with_borrow(|s| addr(core::ptr::from_ref(&*s.detail)))
}
/// Gives the count of function numbers.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_wasm_function_count() -> u32 {
    u32::try_from(FUNCTION_NAMES.len()).unwrap_or(0)
}
/// Gives the address of the zero-terminated name of function `function`, or 0 if unknown.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_wasm_function_name(function: u32) -> u32 {
    usize::try_from(function)
        .ok()
        .and_then(|f| FUNCTION_NAMES.get(f))
        .map_or(0, |n| addr(n.as_ptr()))
}
/// Gives the address of the zero-terminated name of a status (`bad_call` for 100).
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_wasm_status_name(status: i32) -> u32 {
    if status == RM_AEROBASIC_WASM_BAD_CALL {
        addr(c"bad_call".as_ptr())
    } else {
        addr(capi::rm_aerobasic_error_kind_name(status))
    }
}
/// Gives the address of the zero-terminated crate version.
#[unsafe(no_mangle)]
pub extern "C" fn rm_aerobasic_wasm_version() -> u32 {
    addr(capi::rm_aerobasic_version())
}

#[cfg(test)]
mod tests {
    use super::*;
    fn v<T: Float>(r: impl IntoIterator<Item = T>) -> Vec<f64> {
        r.into_iter().map(Float::to_f64).collect()
    }
    /// One valid call per function and the core called directly in `T`.
    fn cases<T: Float>() -> Vec<(u32, Vec<f64>, Vec<f64>)> {
        let h = 0.5;
        let a = vec![2.0, 1.0, 3.0, 1.0, 3.0, 5.0];
        let mut s: Vec<T> = a.iter().map(|x| g(*x)).collect();
        aero::solve_dense(&mut s, 2).unwrap();
        let mut nodes = vec![[T::ZERO; 2]; 9];
        aero::naca4_nodes(g(0.02), g(0.4), g(0.12), TrailingEdge::Closed, &mut nodes).unwrap();
        let mut hs = vec![0.05];
        hs.extend(v(nodes.iter().flatten().copied()));
        let (mut work, mut cp) = (vec![T::ZERO; 90], vec![T::ZERO; 8]);
        let flat: Vec<[T; 2]> = nodes.clone();
        let mut panel = v(aero::hess_smith(&flat, g(0.05), &mut work, &mut cp).unwrap());
        panel.extend(v(cp));
        let mut w = vec![T::ZERO; 42];
        let ll = v(aero::lifting_line(g(6.0), g(h), g(0.1), g(0.02), g(6.2), 6, &mut w).unwrap());
        let vl = v(aero::vlm(g(6.0), g(h), g(0.2), g(0.1), 6, &mut w).unwrap());
        let (m, p, t, x) = (g::<T>(0.02), g::<T>(0.4), g::<T>(0.12), g::<T>(0.3));
        let (cl, p5) = (g::<T>(0.3), g::<T>(0.15));
        let (mx, my) = (g::<T>(0.1), g::<T>(0.05));
        vec![
            (0, a, s.chunks_exact(3).map(|r| r[2].to_f64()).collect()),
            (
                1,
                vec![0.12, 0.3, 1.0],
                v([aero::naca4_thickness(t, x, TrailingEdge::Closed).unwrap()]),
            ),
            (
                2,
                vec![0.02, 0.4, 0.3],
                v(aero::naca4_camber(m, p, x).unwrap()),
            ),
            (
                3,
                vec![0.02, 0.4, 0.12, 0.3, 0.0],
                v(aero::naca4_surface(m, p, t, x, TrailingEdge::Open).unwrap()),
            ),
            (
                4,
                vec![0.12, 0.0],
                v(aero::naca4_thickness_max(t, TrailingEdge::Open).unwrap()),
            ),
            (
                5,
                vec![0.1, 0.05, 0.3],
                v(aero::joukowski_point(mx, my, x).unwrap()),
            ),
            (
                6,
                vec![0.1, 0.05, 0.1],
                v(aero::joukowski_lift(mx, my, g(0.1)).unwrap()),
            ),
            (
                7,
                vec![0.1, 0.05, 0.1, 0.3],
                v([aero::joukowski_cp(mx, my, g(0.1), x).unwrap()]),
            ),
            (8, vec![6.0, h, 0.1, 0.02, 6.2, 6.0], ll),
            (
                9,
                vec![6.0, 6.2, 0.1],
                v(aero::elliptic_wing::<T>(g(6.0), g(6.2), g(0.1)).unwrap()),
            ),
            (
                10,
                vec![0.3, 0.15],
                v(aero::naca5_constants(cl, p5).unwrap()),
            ),
            (
                11,
                vec![0.3, 0.15, 0.3],
                v(aero::naca5_camber(cl, p5, x).unwrap()),
            ),
            (
                12,
                vec![0.3, 0.15, 0.12, 0.3, 1.0],
                v(aero::naca5_surface(cl, p5, t, x, TrailingEdge::Closed).unwrap()),
            ),
            (
                13,
                vec![0.02, 0.4, 0.12, 1.0, 8.0],
                v(nodes.iter().flatten().copied()),
            ),
            (14, hs, panel),
            (
                15,
                vec![0.02, 0.4, 0.1],
                v(aero::thin_naca4(m, p, g(0.1)).unwrap()),
            ),
            (
                16,
                vec![0.02, 0.4, 2.0],
                v([aero::thin_naca4_fourier(m, p, 2).unwrap()]),
            ),
            (17, vec![6.0, h, 0.2, 0.1, 6.0], vl),
        ]
    }
    fn core_bits<T: Float>() {
        let all = cases::<T>();
        assert_eq!(all.len(), FUNCTION_NAMES.len());
        for (f, args, want) in all {
            let mut out = Vec::new();
            call::<T>(f, &args, &mut out).unwrap();
            let bits = |l: &[f64]| l.iter().map(|x| x.to_bits()).collect::<Vec<_>>();
            assert_eq!(bits(&out), bits(&want), "function {f}");
            assert!(!out.is_empty(), "function {f}");
        }
    }
    #[test]
    fn each_function_gives_the_core_bits_f64_and_f32() {
        core_bits::<f64>();
        core_bits::<f32>();
    }
    fn stored(function: u32, args: &[f64], f32: bool) -> (i32, Vec<f64>, RmAerobasicErrorDetail) {
        set_args(args.len());
        STATE.with_borrow_mut(|s| s.args.copy_from_slice(args));
        let status = if f32 {
            run::<f32>(function)
        } else {
            run::<f64>(function)
        };
        STATE.with_borrow(|s| (status, s.out.clone(), *s.detail))
    }
    #[test]
    fn one_core_error_per_module_gives_its_c_code_and_field() {
        let nan = f64::NAN;
        let te = || TrailingEdge::Open;
        let mut w = vec![0.0; 2];
        let cases: Vec<(u32, Vec<f64>, Error)> = vec![
            (
                0,
                vec![0.0, 1.0],
                aero::solve_dense(&mut [0.0, 1.0], 1).unwrap_err(),
            ),
            (
                1,
                vec![-0.1, 0.3, 0.0],
                aero::naca4_thickness(-0.1, 0.3, te()).unwrap_err(),
            ),
            (
                5,
                vec![nan, 0.0, 0.3],
                aero::joukowski_point(nan, 0.0, 0.3).unwrap_err(),
            ),
            (
                8,
                vec![-6.0, 0.5, 0.1, 0.0, 6.2, 1.0],
                aero::lifting_line(-6.0, 0.5, 0.1, 0.0, 6.2, 1, &mut w).unwrap_err(),
            ),
            (
                10,
                vec![0.3, -0.15],
                aero::naca5_constants(0.3, -0.15).unwrap_err(),
            ),
            (
                13,
                vec![0.02, 0.4, 0.12, 0.0, 0.0],
                aero::naca4_nodes(0.02, 0.4, 0.12, te(), &mut [[0.0; 2]]).unwrap_err(),
            ),
            (
                14,
                vec![0.1, 1.0, 0.0],
                aero::hess_smith(&[[1.0, 0.0]], 0.1, &mut w, &mut []).unwrap_err(),
            ),
            (
                15,
                vec![0.02, nan, 0.1],
                aero::thin_naca4(0.02, nan, 0.1).unwrap_err(),
            ),
            (
                17,
                vec![-6.0, 0.5, 0.2, 0.1, 1.0],
                aero::vlm(-6.0, 0.5, 0.2, 0.1, 1, &mut w).unwrap_err(),
            ),
        ];
        for (f, args, e) in cases {
            let p: Vec<&[&str]> = PARAMS[f as usize]
                .iter()
                .map(core::slice::from_ref)
                .collect();
            let want = capi::fault_of(&e, &p).detail();
            let (status, out, detail) = stored(f, &args, false);
            assert_eq!(
                (status, detail.code),
                (want.code, want.code),
                "function {f}"
            );
            assert!(status != 0 && status != RM_AEROBASIC_WASM_BAD_CALL && out.is_empty());
            assert_eq!(detail.field, want.field, "function {f}");
            assert_eq!(detail.reason, want.reason, "function {f}");
        }
    }
    #[test]
    fn a_wrong_count_or_unknown_number_gives_100_and_an_empty_result() {
        assert_eq!(stored(15, &[0.02, 0.4, 0.1], false).0, 0);
        for (f, args) in [
            (15, vec![0.02, 0.4]),
            (1, vec![0.1; 4]),
            (14, vec![0.1, 1.0]),
            (18, vec![]),
            (17, vec![6.0, 0.5, 0.2, 0.1, 0.5]),
        ] {
            for f32 in [false, true] {
                let (status, out, detail) = stored(f, &args, f32);
                assert_eq!(
                    (status, out.len(), detail.code),
                    (100, 0, 100),
                    "function {f}"
                );
            }
        }
        let mut out = vec![1.0];
        let big = vec![0.0; MAX_VALUES + 1];
        assert!(matches!(
            call::<f64>(0, &big, &mut out),
            Err(Fault::BadCall(_))
        ));
        assert!(out.is_empty());
        assert_eq!(
            rm_aerobasic_wasm_args(u32::try_from(MAX_VALUES + 1).unwrap()),
            0
        );
        assert_eq!(rm_aerobasic_wasm_function_name(18), 0);
    }
    #[test]
    fn function_names_count_the_c_export_lines() {
        let lines = include_str!("../../capi/src/lib.rs").lines();
        let exports = lines.filter(|l| l.starts_with("export!(")).count();
        // All 18 core functions of this row have a C export line; none is added after them.
        assert_eq!(FUNCTION_NAMES.len(), exports);
        assert_eq!(rm_aerobasic_wasm_function_count(), 18);
        for (name, line) in FUNCTION_NAMES.iter().zip(
            include_str!("../../capi/src/lib.rs")
                .lines()
                .filter(|l| l.starts_with("export!(")),
        ) {
            let c = format!(" rm_aerobasic_{},", name.to_str().unwrap());
            assert!(line.contains(&c), "{line}");
        }
    }
}
