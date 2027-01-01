//! WebAssembly module of `ricemath-aero-basic`: a plain C ABI, one numbered call export for `f64`
//! and one for `f32`, no import. Errors use the codes and detail struct of the C library; status
//! 100 is a bad call. See `docs/wasm.md`.
mod measured;
mod number_forms;
use core::cell::RefCell;
use core::ffi::{CStr, c_char};
use ricemath_aero_basic as aero;
use ricemath_aero_basic::thwaites;
use ricemath_aero_basic::{Error, Float, TrailingEdge};
use ricemath_aero_basic_capi::{self as capi, RmAerobasicErrorDetail};
/// Status of a bad call: a wrong argument count, an unknown number or a list that is too long.
pub const RM_AEROBASIC_WASM_BAD_CALL: i32 = 100;
/// The largest count of values in an argument, result or work list.
pub const MAX_VALUES: usize = 16_777_216;
/// Function names; the index is the function number (the order of the C export lines).
#[rustfmt::skip]
pub const FUNCTION_NAMES: [&CStr; 79] = [
    c"solve_dense", c"naca4_thickness", c"naca4_camber", c"naca4_surface", c"naca4_thickness_max",
    c"joukowski_point", c"joukowski_lift", c"joukowski_cp", c"lifting_line", c"elliptic_wing",
    c"naca5_constants", c"naca5_camber", c"naca5_surface", c"naca4_nodes", c"hess_smith",
    c"thin_naca4", c"thin_naca4_fourier", c"vlm",
    c"thwaites_theta", c"thwaites_lambda", c"thwaites_l_cb", c"thwaites_h_cb", c"kp_delta_star_ratio",
    c"kp_theta_ratio", c"kp_wall_shear_parameter", c"head_h1_cb", c"head_entrainment_f_cb",
    c"ludwieg_tillmann_cf", c"lifting_line_general", c"vlm_general",
    c"naca5_reflex_constants", c"naca5_reflex_camber", c"naca5_reflex_surface",
    c"naca6_mean_line", c"naca6_mean_line_g_h",
    c"standard_atmosphere", c"geopotential_altitude", c"geometric_altitude", c"pressure_altitude",
    c"density_altitude", c"prandtl_glauert",
    c"impact_pressure_gamma", c"impact_pressure", c"mach_from_impact_pressure_gamma", c"mach_from_impact_pressure", c"cas_from_mach", c"mach_from_cas", c"tas_from_mach", c"mach_from_tas", c"cas_from_tas", c"tas_from_cas", c"eas_from_mach", c"eas_from_tas", c"tas_from_eas", c"eas_from_cas", c"dynamic_pressure_gamma", c"dynamic_pressure", c"dynamic_pressure_from_tas", c"compressibility_ratio", c"total_temperature", c"static_temperature", c"knots_to_ms", c"feet_to_m", c"impact_pressure_at_altitude", c"cas_from_mach_at_altitude", c"mach_from_cas_at_altitude", c"tas_from_mach_at_altitude", c"tas_from_cas_at_altitude", c"cas_from_tas_at_altitude", c"eas_from_cas_at_altitude", c"dynamic_pressure_at_altitude", c"sutherland_viscosity", c"kinematic_viscosity", c"reynolds_number", c"reynolds_per_length",
    c"naca6_thickness", c"naca6_thickness_max", c"naca6_leading_edge_radius", c"naca6_surface",
];
/// C parameter names per function number; a core error gets the C code of its parameter.
#[rustfmt::skip]
const PARAMS: [&[&str]; 79] = [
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
    &["x", "u", "len", "nu", "out"], &["theta", "nu", "dudx", "out"], &["lambda", "out"], &["lambda", "out"],
    &["lambda", "out"], &["lambda", "out"], &["lambda", "out"], &["h", "out"], &["h1", "out"],
    &["h", "re_theta", "out"],
    &["aspect_ratio", "taper", "alpha", "a0", "work", "out"],
    &["aspect_ratio", "taper", "sweep", "alpha", "strips", "rows", "dihedral", "camber_slope", "moment_ref", "work", "out"],
    &["designation", "out"], &["designation", "design_cl", "x", "out"],
    &["designation", "design_cl", "t", "x", "te", "out"],
    &["a", "design_cl", "x", "out"], &["a", "out"],
    &["h", "out"], &["z", "r0", "out"], &["h", "r0", "out"], &["p", "out"], &["rho", "out"],
    &["value", "mach", "out"],
    &["mach", "static_pressure", "gamma"],
    &["mach", "static_pressure"],
    &["qc", "static_pressure", "gamma"],
    &["qc", "static_pressure"],
    &["mach", "static_pressure"],
    &["cas", "static_pressure"],
    &["mach", "temperature"],
    &["tas", "temperature"],
    &["tas", "static_pressure", "temperature"],
    &["cas", "static_pressure", "temperature"],
    &["mach", "static_pressure"],
    &["tas", "density"],
    &["eas", "density"],
    &["cas", "static_pressure"],
    &["mach", "static_pressure", "gamma"],
    &["mach", "static_pressure"],
    &["tas", "density"],
    &["mach"],
    &["static_temperature", "mach", "recovery_factor"],
    &["total_temperature", "mach", "recovery_factor"],
    &["knots"],
    &["feet"],
    &["mach", "altitude"],
    &["mach", "altitude"],
    &["cas", "altitude"],
    &["mach", "altitude"],
    &["cas", "altitude"],
    &["tas", "altitude"],
    &["cas", "altitude"],
    &["mach", "altitude"],
    &["t", "mu_ref", "t_ref", "s"],
    &["mu", "density"],
    &["density", "speed", "length", "mu"],
    &["mach", "static_pressure", "temperature", "mu"],
    &["family", "t", "x"],
    &["family"],
    &["family", "t"],
    &["family", "t", "a", "design_cl", "x"],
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
#[rustfmt::skip]
fn whole(v: f64) -> Option<usize> {
    let (bits, exp) = (v.to_bits(), (v.to_bits() >> 52) & 0x7ff);
    if bits << 1 == 0 { return Some(0); }
    if bits >> 63 != 0 || !(1023..=1075).contains(&exp) { return None; }
    let (shift, mant) = (1075 - exp, (bits & ((1 << 52) - 1)) | (1 << 52));
    if mant & ((1 << shift) - 1) == 0 { usize::try_from(mant >> shift).ok() } else { None }
}
#[rustfmt::skip]
fn count(v: f64) -> Result<usize, Inner> {
    whole(v).filter(|n| *n <= MAX_VALUES).ok_or(Inner::Bad("a count must be a whole number from 0 to 16777216"))
}
#[rustfmt::skip]
fn sized(len: Option<usize>) -> Result<usize, Inner> { len.filter(|n| *n <= MAX_VALUES).ok_or(Inner::Bad("a list is above 16777216 values")) }
#[rustfmt::skip]
fn work_of<T: Float>(n: usize) -> Result<Vec<T>, Inner> { Ok(vec![T::ZERO; sized(n.checked_add(1).and_then(|w| w.checked_mul(n)))?.max(1)]) }
#[rustfmt::skip]
fn edge(v: f64) -> Result<TrailingEdge, Error> {
    let bad = Error::InvalidInput { name: "te", reason: "must be 0 (open) or 1 (closed)" };
    [TrailingEdge::Open, TrailingEdge::Closed].get(whole(v).unwrap_or(2)).copied().ok_or(bad)
}
fn family(v: f64) -> Result<aero::naca6::Naca6Family, Error> {
    use aero::naca6::Naca6Family::{S63, S64, S65, S66};
    let bad = Error::InvalidInput {
        name: "family",
        reason: "must be 63, 64, 65 or 66",
    };
    match whole(v) {
        Some(63) => Ok(S63),
        Some(64) => Ok(S64),
        Some(65) => Ok(S65),
        Some(66) => Ok(S66),
        _ => Err(bad),
    }
}
#[rustfmt::skip]
fn designation(v: f64) -> Result<u16, Error> {
    whole(v)
        .and_then(|n| u16::try_from(n).ok())
        .ok_or(Error::InvalidInput {
            name: "designation",
            reason: "must be a supported whole-number designation",
        })
}
#[rustfmt::skip]
fn fixed<const N: usize>(args: &[f64]) -> Result<[f64; N], Inner> { args.try_into().map_err(|_| Inner::Bad("wrong argument count")) }
#[rustfmt::skip]
fn g<T: Float>(v: f64) -> T { T::from_f64(v) }
#[rustfmt::skip]
fn put<T: Float>(out: &mut Vec<f64>, values: impl IntoIterator<Item = T>) { out.extend(values.into_iter().map(T::to_f64)); }
/// Calls function number `function` on `args` in the float type `T`; writes the results to `out`.
/// No formula of its own: the core function with the argument order of its test closure.
/// # Errors
/// [`Fault::BadCall`] for a wrong count, an unknown number or a list above 16777216 values;
/// [`Fault::Core`] with the C library code and detail for an error of the core function.
#[rustfmt::skip]
pub fn call<T: Float>(function: u32, args: &[f64], out: &mut Vec<f64>) -> Result<(), Fault> {
    out.clear();
    let f = usize::try_from(function).unwrap_or(usize::MAX);
    let result = sized(Some(args.len())).and_then(|_| body::<T>(f, args, out));
    result.map_err(|e| {
        out.clear();
        match e { Inner::Bad(reason) => Fault::BadCall(reason), Inner::Core(e) => Fault::Core(fault_of(f, &e)) }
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
    ($args:ident, $out:ident, [$($a:ident),*] => $e:expr) => {{ let [$($a),*] = fixed($args)?; put($out, $e); }};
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
        8 => { let [ar, taper, root, washout, a0, n] = fixed(args)?; let n = count(n)?;
            put(out, aero::lifting_line::<T>(g(ar), g(taper), g(root), g(washout), g(a0), n, &mut work_of(n)?)?); }
        9 => scalar!(args, out, [ar, a0, alpha] => aero::elliptic_wing::<T>(g(ar), g(a0), g(alpha))?),
        10 => scalar!(args, out, [cl, p] => aero::naca5_constants::<T>(g(cl), g(p))?),
        11 => scalar!(args, out, [cl, p, x] => aero::naca5_camber::<T>(g(cl), g(p), g(x))?),
        12 => scalar!(args, out, [cl, p, t, x, te] => aero::naca5_surface::<T>(g(cl), g(p), g(t), g(x), edge(te)?)?),
        13 => { let [m, p, t, te, n] = fixed(args)?; let nodes = count(n)?.checked_add(1);
            let mut o = vec![[T::ZERO; 2]; sized(nodes.and_then(|k| k.checked_mul(2)))? / 2];
            aero::naca4_nodes::<T>(g(m), g(p), g(t), edge(te)?, &mut o)?; put(out, o.into_iter().flatten()); }
        14 => panel::<T>(args, out)?,
        15 => scalar!(args, out, [m, p, alpha] => aero::thin_naca4::<T>(g(m), g(p), g(alpha))?),
        16 => { let [m, p, n] = fixed(args)?; let n = u32::try_from(count(n)?).map_err(|_| Inner::Bad("count too large"))?;
            put(out, [aero::thin_naca4_fourier::<T>(g(m), g(p), n)?]); }
        17 => { let [ar, taper, sweep, alpha, n] = fixed(args)?; let n = count(n)?;
            put(out, aero::vlm::<T>(g(ar), g(taper), g(sweep), g(alpha), n, &mut work_of(n)?)?); }
        18 => theta::<T>(args, out)?,
        19 => scalar!(args, out, [theta, nu, dudx] => [thwaites::thwaites_lambda::<T>(g(theta), g(nu), g(dudx))?]),
        20 => scalar!(args, out, [l] => [thwaites::thwaites_l_cb::<T>(g(l))?]),
        21 => scalar!(args, out, [l] => [thwaites::thwaites_h_cb::<T>(g(l))?]),
        22 => scalar!(args, out, [l] => [thwaites::kp_delta_star_ratio::<T>(g(l))?]),
        23 => scalar!(args, out, [l] => [thwaites::kp_theta_ratio::<T>(g(l))?]),
        24 => scalar!(args, out, [l] => [thwaites::kp_wall_shear_parameter::<T>(g(l))?]),
        25 => scalar!(args, out, [h] => [thwaites::head_h1_cb::<T>(g(h))?]),
        26 => scalar!(args, out, [h1] => [thwaites::head_entrainment_f_cb::<T>(g(h1))?]),
        27 => scalar!(args, out, [h, re] => [thwaites::ludwieg_tillmann_cf::<T>(g(h), g(re))?]),
        28 => general_lifting::<T>(args, out)?,
        29 => general_vlm::<T>(args, out)?,
        30 => scalar!(args, out, [d] => aero::naca5_reflexed::naca5_reflex_constants::<T>(designation(d)?)?),
        31 => scalar!(args, out, [d, cl, x] => aero::naca5_reflexed::naca5_reflex_camber::<T>(designation(d)?, g(cl), g(x))?),
        32 => scalar!(args, out, [d, cl, t, x, te] => aero::naca5_reflexed::naca5_reflex_surface::<T>(designation(d)?, g(cl), g(t), g(x), edge(te)?)?),
        33 => scalar!(args, out, [a, cl, x] => aero::naca6::naca6_mean_line::<T>(g(a), g(cl), g(x))?),
        34 => scalar!(args, out, [a] => aero::naca6::naca6_mean_line_g_h::<T>(g(a))?),
        35 => scalar!(args, out, [h] => aero::atmosphere::standard_atmosphere::<T>(g(h))?),
        36 => scalar!(args, out, [z, r0] => [aero::atmosphere::geopotential_altitude::<T>(g(z), g(r0))?]),
        37 => scalar!(args, out, [h, r0] => [aero::atmosphere::geometric_altitude::<T>(g(h), g(r0))?]),
        38 => scalar!(args, out, [p] => [aero::atmosphere::pressure_altitude::<T>(g(p))?]),
        39 => scalar!(args, out, [rho] => [aero::atmosphere::density_altitude::<T>(g(rho))?]),
        40 => scalar!(args, out, [v, mach] => [aero::atmosphere::prandtl_glauert::<T>(g(v), g(mach))?]),
        41..=74 => airspeed::<T>(f, args, out)?,
        75 => scalar!(args, out, [fam, t, x] => aero::naca6::naca6_thickness::<T>(family(fam)?, g(t), g(x))?),
        76 => scalar!(args, out, [fam] => [aero::naca6::naca6_thickness_max::<T>(family(fam)?)?]),
        77 => scalar!(args, out, [fam, t] => [aero::naca6::naca6_leading_edge_radius::<T>(family(fam)?, g(t))?]),
        78 => scalar!(args, out, [fam, t, a, cl, x] => aero::naca6::naca6_surface::<T>(family(fam)?, g(t), g(a), g(cl), g(x))?),
        _ => return Err(Inner::Bad("unknown function number")),
    }
    Ok(())
}
/// Functions 41 to 74: the airspeed and viscosity functions, each with scalar inputs and one result.
#[rustfmt::skip]
fn airspeed<T: Float>(f: usize, args: &[f64], out: &mut Vec<f64>) -> Result<(), Inner> {
    match f {
        41 => scalar!(args, out, [mach, static_pressure, gamma] => [aero::airspeed::impact_pressure_gamma::<T>(g(mach), g(static_pressure), g(gamma))?]),
        42 => scalar!(args, out, [mach, static_pressure] => [aero::airspeed::impact_pressure::<T>(g(mach), g(static_pressure))?]),
        43 => scalar!(args, out, [qc, static_pressure, gamma] => [aero::airspeed::mach_from_impact_pressure_gamma::<T>(g(qc), g(static_pressure), g(gamma))?]),
        44 => scalar!(args, out, [qc, static_pressure] => [aero::airspeed::mach_from_impact_pressure::<T>(g(qc), g(static_pressure))?]),
        45 => scalar!(args, out, [mach, static_pressure] => [aero::airspeed::cas_from_mach::<T>(g(mach), g(static_pressure))?]),
        46 => scalar!(args, out, [cas, static_pressure] => [aero::airspeed::mach_from_cas::<T>(g(cas), g(static_pressure))?]),
        47 => scalar!(args, out, [mach, temperature] => [aero::airspeed::tas_from_mach::<T>(g(mach), g(temperature))?]),
        48 => scalar!(args, out, [tas, temperature] => [aero::airspeed::mach_from_tas::<T>(g(tas), g(temperature))?]),
        49 => scalar!(args, out, [tas, static_pressure, temperature] => [aero::airspeed::cas_from_tas::<T>(g(tas), g(static_pressure), g(temperature))?]),
        50 => scalar!(args, out, [cas, static_pressure, temperature] => [aero::airspeed::tas_from_cas::<T>(g(cas), g(static_pressure), g(temperature))?]),
        51 => scalar!(args, out, [mach, static_pressure] => [aero::airspeed::eas_from_mach::<T>(g(mach), g(static_pressure))?]),
        52 => scalar!(args, out, [tas, density] => [aero::airspeed::eas_from_tas::<T>(g(tas), g(density))?]),
        53 => scalar!(args, out, [eas, density] => [aero::airspeed::tas_from_eas::<T>(g(eas), g(density))?]),
        54 => scalar!(args, out, [cas, static_pressure] => [aero::airspeed::eas_from_cas::<T>(g(cas), g(static_pressure))?]),
        55 => scalar!(args, out, [mach, static_pressure, gamma] => [aero::airspeed::dynamic_pressure_gamma::<T>(g(mach), g(static_pressure), g(gamma))?]),
        56 => scalar!(args, out, [mach, static_pressure] => [aero::airspeed::dynamic_pressure::<T>(g(mach), g(static_pressure))?]),
        57 => scalar!(args, out, [tas, density] => [aero::airspeed::dynamic_pressure_from_tas::<T>(g(tas), g(density))?]),
        58 => scalar!(args, out, [mach] => [aero::airspeed::compressibility_ratio::<T>(g(mach))?]),
        59 => scalar!(args, out, [static_temperature, mach, recovery_factor] => [aero::airspeed::total_temperature::<T>(g(static_temperature), g(mach), g(recovery_factor))?]),
        60 => scalar!(args, out, [total_temperature, mach, recovery_factor] => [aero::airspeed::static_temperature::<T>(g(total_temperature), g(mach), g(recovery_factor))?]),
        61 => scalar!(args, out, [knots] => [aero::airspeed::knots_to_ms::<T>(g(knots))?]),
        62 => scalar!(args, out, [feet] => [aero::airspeed::feet_to_m::<T>(g(feet))?]),
        63 => scalar!(args, out, [mach, altitude] => [aero::airspeed::impact_pressure_at_altitude::<T>(g(mach), g(altitude))?]),
        64 => scalar!(args, out, [mach, altitude] => [aero::airspeed::cas_from_mach_at_altitude::<T>(g(mach), g(altitude))?]),
        65 => scalar!(args, out, [cas, altitude] => [aero::airspeed::mach_from_cas_at_altitude::<T>(g(cas), g(altitude))?]),
        66 => scalar!(args, out, [mach, altitude] => [aero::airspeed::tas_from_mach_at_altitude::<T>(g(mach), g(altitude))?]),
        67 => scalar!(args, out, [cas, altitude] => [aero::airspeed::tas_from_cas_at_altitude::<T>(g(cas), g(altitude))?]),
        68 => scalar!(args, out, [tas, altitude] => [aero::airspeed::cas_from_tas_at_altitude::<T>(g(tas), g(altitude))?]),
        69 => scalar!(args, out, [cas, altitude] => [aero::airspeed::eas_from_cas_at_altitude::<T>(g(cas), g(altitude))?]),
        70 => scalar!(args, out, [mach, altitude] => [aero::airspeed::dynamic_pressure_at_altitude::<T>(g(mach), g(altitude))?]),
        71 => scalar!(args, out, [t, mu_ref, t_ref, s] => [aero::viscosity::sutherland_viscosity::<T>(g(t), g(mu_ref), g(t_ref), g(s))?]),
        72 => scalar!(args, out, [mu, density] => [aero::viscosity::kinematic_viscosity::<T>(g(mu), g(density))?]),
        73 => scalar!(args, out, [density, speed, length, mu] => [aero::viscosity::reynolds_number::<T>(g(density), g(speed), g(length), g(mu))?]),
        74 => scalar!(args, out, [mach, static_pressure, temperature, mu] => [aero::viscosity::reynolds_per_length::<T>(g(mach), g(static_pressure), g(temperature), g(mu))?]),
        _ => return Err(Inner::Bad("unknown function number")),
    }
    Ok(())
}
/// `solve_dense`: the list is the matrix of `n` rows of `n + 1` values; the result the solution.
#[rustfmt::skip]
fn solve<T: Float>(args: &[f64], out: &mut Vec<f64>) -> Result<(), Inner> {
    let len = args.len();
    let n = (1..=len).take_while(|n| n * n <= len).find(|n| n * (n + 1) == len).unwrap_or(0);
    let mut a: Vec<T> = args.iter().map(|v| g(*v)).collect();
    aero::solve_dense(&mut a, n)?;
    put(out, a.chunks_exact(n + 1).filter_map(|r| r.last().copied()));
    Ok(())
}
/// `hess_smith`: `alpha`, then the nodes as x, y pairs; the result the 3 values, then `cp`.
#[rustfmt::skip]
fn panel<T: Float>(args: &[f64], out: &mut Vec<f64>) -> Result<(), Inner> {
    let bad = || Inner::Bad("wrong argument count");
    let (alpha, rest) = args.split_first().filter(|(_, r)| r.len() % 2 == 0).ok_or_else(bad)?;
    let pair = |c: &[f64]| <[f64; 2]>::try_from(c).ok().map(|[x, y]| [g(x), g(y)]);
    let nodes: Vec<[T; 2]> = rest.chunks_exact(2).filter_map(pair).collect();
    let mut cp = vec![T::ZERO; nodes.len().saturating_sub(1)];
    put(out, aero::hess_smith(&nodes, g(*alpha), &mut work_of(nodes.len())?, &mut cp)?);
    put(out, cp);
    Ok(())
}
/// `thwaites_theta`: the list is `nu`, then `n` values of `x`, then `n` values of `u`.
#[rustfmt::skip]
fn theta<T: Float>(args: &[f64], out: &mut Vec<f64>) -> Result<(), Inner> {
    let bad = || Inner::Bad("wrong argument count");
    let (nu, rest) = args.split_first().filter(|(_, r)| r.len() % 2 == 0).ok_or_else(bad)?;
    let (x, u) = rest.split_at(rest.len() / 2);
    let (x, u): (Vec<T>, Vec<T>) = (x.iter().map(|v| g(*v)).collect(), u.iter().map(|v| g(*v)).collect());
    put(out, [thwaites::thwaites_theta(&x, &u, g(*nu))?]);
    Ok(())
}
#[derive(Default)]
#[rustfmt::skip]
struct State { args: Vec<f64>, wide: Vec<i64>, out: Vec<f64>, exact: Vec<i64>, detail: Box<RmAerobasicErrorDetail> }
std::thread_local! { static STATE: RefCell<State> = RefCell::default(); }
#[rustfmt::skip]
fn addr<T: ?Sized>(p: *const T) -> u32 { u32::try_from(p.cast::<u8>().addr()).unwrap_or(0) }
/// Runs function `function` on the stored argument list in the type `T`, stores the result
/// list and the detail struct, and gives the status: 0, the C code of a core error, or 100.
#[rustfmt::skip]
fn run<T: Float>(function: u32) -> i32 {
    STATE.with_borrow_mut(|s| {
        let State { args, out, detail, .. } = s;
        **detail = match call::<T>(function, args, out) {
            Ok(()) => RmAerobasicErrorDetail::default(),
            Err(Fault::Core(f)) => f.detail(),
            Err(Fault::BadCall(reason)) => {
                let mut d = RmAerobasicErrorDetail { code: RM_AEROBASIC_WASM_BAD_CALL, ..Default::default() };
                let room = d.reason.len() - 1;
                d.reason.iter_mut().zip(reason.bytes().take(room)).for_each(|(c, b)| *c = c_char::from_ne_bytes([b]));
                d
            }
        };
        detail.code
    })
}
/// A whole count of at most `i32::MAX` as `i32`, else -1 (the C export then reports the error).
#[rustfmt::skip]
fn count_i32(v: f64) -> i32 { whole(v).and_then(|n| i32::try_from(n).ok()).unwrap_or(-1) }
/// Runs measured function `function` on the stored list; stores the result list and the detail.
#[rustfmt::skip]
fn run_measured<T: Float>(function: u32) -> i32 {
    STATE.with_borrow_mut(|s| {
        let State { args, out, detail, .. } = s;
        let f = usize::try_from(function).unwrap_or(usize::MAX);
        **detail = if let Some((_, d)) = measured::run::<T>(f, args, out) {
            *d
        } else {
            out.clear();
            let mut d = RmAerobasicErrorDetail { code: RM_AEROBASIC_WASM_BAD_CALL, ..Default::default() };
            let text = "no measured form or a wrong argument count";
            d.reason.iter_mut().zip(text.bytes()).for_each(|(c, b)| *c = c_char::from_ne_bytes([b]));
            d
        };
        detail.code
    })
}
/// Runs the ratio form (`ratio`) or the integer form of function `function` on the stored whole-number list.
#[rustfmt::skip]
fn run_form(function: u32, ratio: bool) -> i32 {
    STATE.with_borrow_mut(|s| {
        let State { wide, out, exact, detail, .. } = s;
        let f = usize::try_from(function).unwrap_or(usize::MAX);
        let found = if ratio { number_forms::run_ratio(f, wide, out, exact, detail) } else { number_forms::run_i64(f, wide, out, exact, detail) };
        if let Some(status) = found.filter(|status| *status == 0) { **detail = RmAerobasicErrorDetail::default(); return status; }
        if let Some(status) = found { out.clear(); exact.clear(); return status; }
        out.clear();
        exact.clear();
        let mut d = RmAerobasicErrorDetail { code: RM_AEROBASIC_WASM_BAD_CALL, ..Default::default() };
        let text = "no such form or a wrong argument count";
        d.reason.iter_mut().zip(text.bytes()).for_each(|(c, b)| *c = c_char::from_ne_bytes([b]));
        **detail = d;
        RM_AEROBASIC_WASM_BAD_CALL
    })
}
#[rustfmt::skip]
fn set_wide(count: usize) -> u32 { STATE.with_borrow_mut(|s| { s.wide = vec![0; count]; addr(s.wide.as_ptr()) }) }
#[rustfmt::skip]
fn set_args(count: usize) -> u32 { STATE.with_borrow_mut(|s| { s.args = vec![0.0; count]; addr(s.args.as_ptr()) }) }
/// Defines each `extern "C"` export with no mangled name.
macro_rules! exports {
    ($($(#[$m:meta])* fn $name:ident($($a:ident: $t:ty)?) -> $r:ty $b:block)*) => {
        $($(#[$m])* #[unsafe(no_mangle)] pub extern "C" fn $name($($a: $t)?) -> $r $b)*
    };
}
exports! {
    /// Makes the argument list `count` zeros and gives its address (0 above 16777216 values).
    fn rm_aerobasic_wasm_args(count: u32) -> u32 { usize::try_from(count).ok().filter(|n| *n <= MAX_VALUES).map_or(0, set_args) }
    /// Makes the whole-number list `count` zeros and gives its address (0 above 16777216 values).
    fn rm_aerobasic_wasm_args_i64(count: u32) -> u32 { usize::try_from(count).ok().filter(|n| *n <= MAX_VALUES).map_or(0, set_wide) }
    /// Calls the ratio form of function `function` (each real argument is a numerator and a denominator); gives the status.
    fn rm_aerobasic_wasm_call_ratio(function: u32) -> i32 { run_form(function, true) }
    /// Calls the integer form of function `function`; gives the status.
    fn rm_aerobasic_wasm_call_i64(function: u32) -> i32 { run_form(function, false) }
    /// Gives the address of the exact result (numerator, denominator) of the last ratio or integer call.
    fn rm_aerobasic_wasm_exact_ptr() -> u32 { STATE.with_borrow(|s| addr(s.exact.as_ptr())) }
    /// Gives the count of whole numbers in the exact result of the last call (0 or 2).
    fn rm_aerobasic_wasm_exact_len() -> u32 { STATE.with_borrow(|s| u32::try_from(s.exact.len()).unwrap_or(0)) }
    /// Calls function `function` in `f64`; gives the status.
    fn rm_aerobasic_wasm_call(function: u32) -> i32 { run::<f64>(function) }
    /// Calls function `function` in `f32` (each float argument rounded to `f32`); gives the status.
    fn rm_aerobasic_wasm_call_f32(function: u32) -> i32 { run::<f32>(function) }
    /// Measured call of function `function` in `f64` on the list: lead exact values, values, deviations, tail exact values. The result list holds, per output, value, deviation, note and the gradient.
    fn rm_aerobasic_wasm_measured(function: u32) -> i32 { run_measured::<f64>(function) }
    /// Measured call in `f32`; see `rm_aerobasic_wasm_measured`.
    fn rm_aerobasic_wasm_measured_f32(function: u32) -> i32 { run_measured::<f32>(function) }
    /// Gives the packed layout of the measured form of function `function` (lead, measured count << 8, tail << 16, outputs << 24), or 0 when it has none.
    fn rm_aerobasic_wasm_measured_info(function: u32) -> u32 { measured::info(usize::try_from(function).unwrap_or(usize::MAX)) }
    /// Gives the address of the zero-terminated text of an encoded note of a measured result.
    fn rm_aerobasic_wasm_note_text(note: u32) -> u32 { addr(capi::uncertain::rm_aero_basic_note_text(note)) }
    /// Gives the address of the result list of the last call.
    fn rm_aerobasic_wasm_result_ptr() -> u32 { STATE.with_borrow(|s| addr(s.out.as_ptr())) }
    /// Gives the count of values in the result list of the last call.
    fn rm_aerobasic_wasm_result_len() -> u32 { STATE.with_borrow(|s| u32::try_from(s.out.len()).unwrap_or(0)) }
    /// Gives the address of the detail struct (C library layout) of the last call.
    fn rm_aerobasic_wasm_error_ptr() -> u32 { STATE.with_borrow(|s| addr(core::ptr::from_ref(&*s.detail))) }
    /// Gives the count of function numbers.
    fn rm_aerobasic_wasm_function_count() -> u32 { u32::try_from(FUNCTION_NAMES.len()).unwrap_or(0) }
    /// Gives the address of the zero-terminated name of function `function`, or 0 if unknown.
    fn rm_aerobasic_wasm_function_name(function: u32) -> u32 { FUNCTION_NAMES.get(usize::try_from(function).unwrap_or(usize::MAX)).map_or(0, |n| addr(n.as_ptr())) }
    /// Gives the address of the zero-terminated name of a status (`bad_call` for 100).
    fn rm_aerobasic_wasm_status_name(status: i32) -> u32 {
        if status == RM_AEROBASIC_WASM_BAD_CALL { addr(c"bad_call".as_ptr()) }
        else if status & 255 == 8 { addr(c"bad_std_dev".as_ptr()) }
        else if status & 255 == 9 { addr(c"bad_correlation".as_ptr()) }
        else if status & 255 == 10 { addr(c"unavailable".as_ptr()) }
        else { addr(capi::rm_aerobasic_error_kind_name(status)) }
    }
    /// Gives the address of the zero-terminated crate version.
    fn rm_aerobasic_wasm_version() -> u32 { addr(capi::rm_aerobasic_version()) }
}
/// Full-span angles follow the three scalar inputs [AR, taper, a0].
fn general_lifting<T: Float>(args: &[f64], out: &mut Vec<f64>) -> Result<(), Inner> {
    let (head, tail) = args
        .split_at_checked(3)
        .ok_or(Inner::Bad("expected AR, taper, a0, then station angles"))?;
    let [ar, taper, a0] = fixed(head)?;
    let alpha: Vec<T> = tail.iter().copied().map(g).collect();
    let result = aero::lifting_line_general::lifting_line_general(
        g(ar),
        g(taper),
        &alpha,
        g(a0),
        &mut work_of(alpha.len())?,
    )?;
    put(out, result);
    Ok(())
}
/// Lattice scalar inputs followed by optional panel slopes.
fn general_vlm<T: Float>(args: &[f64], out: &mut Vec<f64>) -> Result<(), Inner> {
    let (head, tail) = args.split_at_checked(10).ok_or(Inner::Bad(
        "expected ten lattice inputs, then optional slopes",
    ))?;
    let [
        ar,
        taper,
        sweep,
        alpha,
        strips,
        rows,
        spacing,
        dihedral,
        xref,
        zref,
    ] = fixed(head)?;
    let spacing = match whole(spacing) {
        Some(0) => aero::vlm_general::Spacing::Equal,
        Some(1) => aero::vlm_general::Spacing::Cosine,
        _ => return Err(Inner::Bad("spacing must be 0 (equal) or 1 (cosine)")),
    };
    let slopes: Vec<T> = tail.iter().copied().map(g).collect();
    let options = aero::vlm_general::VlmOptions {
        spacing,
        dihedral: g(dihedral),
        camber_slope: &slopes,
        moment_ref: [g(xref), g(zref)],
    };
    let (n, m) = (count(strips)?, count(rows)?);
    let size = sized(n.checked_mul(m))?;
    put(
        out,
        aero::vlm_general::vlm_general(
            g(ar),
            g(taper),
            g(sweep),
            g(alpha),
            n,
            m,
            &options,
            &mut work_of(size)?,
        )?,
    );
    Ok(())
}

#[cfg(test)]
#[rustfmt::skip]
mod tests {
    use super::*;
    use TrailingEdge::{Closed, Open};
    fn v<T: Float>(r: impl IntoIterator<Item = T>) -> Vec<f64> { r.into_iter().map(Float::to_f64).collect() }
    /// One valid call per function and the core called directly in `T`.
    fn cases<T: Float>() -> Vec<(u32, Vec<f64>, Vec<f64>)> {
        let (m, p, t, x, a) = (g::<T>(0.02), g::<T>(0.4), g::<T>(0.12), g::<T>(0.3), g::<T>(0.1));
        let (cl, p5, mx, my) = (g::<T>(0.3), g::<T>(0.15), g::<T>(0.1), g::<T>(0.05));
        let sa = vec![2.0, 1.0, 3.0, 1.0, 3.0, 5.0];
        let mut s: Vec<T> = sa.iter().map(|x| g(*x)).collect();
        aero::solve_dense(&mut s, 2).unwrap();
        let mut nodes = vec![[T::ZERO; 2]; 9];
        aero::naca4_nodes(m, p, t, Closed, &mut nodes).unwrap();
        let hs = [vec![0.05], v(nodes.iter().flatten().copied())].concat();
        let (w, mut cp) = (&mut [T::ZERO; 90], vec![T::ZERO; 8]);
        let mut panel = v(aero::hess_smith(&nodes, g(0.05), w, &mut cp).unwrap());
        panel.extend(v(cp));
        vec![
            (0, sa, s.chunks_exact(3).map(|r| r[2].to_f64()).collect()),
            (1, vec![0.12, 0.3, 1.0], v([aero::naca4_thickness(t, x, Closed).unwrap()])),
            (2, vec![0.02, 0.4, 0.3], v(aero::naca4_camber(m, p, x).unwrap())),
            (3, vec![0.02, 0.4, 0.12, 0.3, 0.0], v(aero::naca4_surface(m, p, t, x, Open).unwrap())),
            (4, vec![0.12, 0.0], v(aero::naca4_thickness_max(t, Open).unwrap())),
            (5, vec![0.1, 0.05, 0.3], v(aero::joukowski_point(mx, my, x).unwrap())),
            (6, vec![0.1, 0.05, 0.1], v(aero::joukowski_lift(mx, my, a).unwrap())),
            (7, vec![0.1, 0.05, 0.1, 0.3], v([aero::joukowski_cp(mx, my, a, x).unwrap()])),
            (8, vec![6.0, 0.5, 0.1, 0.02, 6.2, 6.0], v(aero::lifting_line(g(6.0), g(0.5), a, m, g(6.2), 6, w).unwrap())),
            (9, vec![6.0, 6.2, 0.1], v(aero::elliptic_wing::<T>(g(6.0), g(6.2), a).unwrap())),
            (10, vec![0.3, 0.15], v(aero::naca5_constants(cl, p5).unwrap())),
            (11, vec![0.3, 0.15, 0.3], v(aero::naca5_camber(cl, p5, x).unwrap())),
            (12, vec![0.3, 0.15, 0.12, 0.3, 1.0], v(aero::naca5_surface(cl, p5, t, x, Closed).unwrap())),
            (13, vec![0.02, 0.4, 0.12, 1.0, 8.0], v(nodes.iter().flatten().copied())),
            (14, hs, panel),
            (15, vec![0.02, 0.4, 0.1], v(aero::thin_naca4(m, p, a).unwrap())),
            (16, vec![0.02, 0.4, 2.0], v([aero::thin_naca4_fourier(m, p, 2).unwrap()])),
            (17, vec![6.0, 0.5, 0.2, 0.1, 6.0], v(aero::vlm(g(6.0), g(0.5), g(0.2), a, 6, w).unwrap())),
            (18, vec![1.5e-5, 0.0, 0.5, 1.0, 1.0, 1.1, 1.2], v([thwaites::thwaites_theta(&[g::<T>(0.0), g(0.5), g(1.0)], &[g::<T>(1.0), g(1.1), g(1.2)], g(1.5e-5)).unwrap()])),
            (19, vec![0.001, 1.5e-5, 10.0], v([thwaites::thwaites_lambda(g::<T>(0.001), g(1.5e-5), g(10.0)).unwrap()])),
            (20, vec![0.05], v([thwaites::thwaites_l_cb(g::<T>(0.05)).unwrap()])),
            (21, vec![-0.05], v([thwaites::thwaites_h_cb(g::<T>(-0.05)).unwrap()])),
            (22, vec![3.0], v([thwaites::kp_delta_star_ratio(g::<T>(3.0)).unwrap()])),
            (23, vec![3.0], v([thwaites::kp_theta_ratio(g::<T>(3.0)).unwrap()])),
            (24, vec![-3.0], v([thwaites::kp_wall_shear_parameter(g::<T>(-3.0)).unwrap()])),
            (25, vec![1.4], v([thwaites::head_h1_cb(g::<T>(1.4)).unwrap()])),
            (26, vec![4.0], v([thwaites::head_entrainment_f_cb(g::<T>(4.0)).unwrap()])),
            (27, vec![1.4, 1000.0], v([thwaites::ludwieg_tillmann_cf(g::<T>(1.4), g(1000.0)).unwrap()])),
            (28, vec![8.0, 0.4, 6.0, 0.06, 0.1, 0.12], v(aero::lifting_line_general::lifting_line_general(g(8.0),g(0.4),&[g::<T>(0.06),g(0.1),g(0.12)],g(6.0),w).unwrap())),
            (29, vec![6.0, 1.0, 0.0, 0.1, 6.0, 1.0, 0.0, 0.0, 0.0, 0.0], v(aero::vlm_general::vlm_general(g(6.0),g(1.0),g(0.0),g(0.1),6,1,&aero::vlm_general::VlmOptions::plain(),w).unwrap())),
            (35, vec![5000.0], v(aero::atmosphere::standard_atmosphere(g::<T>(5000.0)).unwrap())),
            (36, vec![10000.0, 6_356_766.0], v([aero::atmosphere::geopotential_altitude(g::<T>(10000.0), g(6_356_766.0)).unwrap()])),
            (37, vec![9984.0, 6_356_766.0], v([aero::atmosphere::geometric_altitude(g::<T>(9984.0), g(6_356_766.0)).unwrap()])),
            (38, vec![50000.0], v([aero::atmosphere::pressure_altitude(g::<T>(50000.0)).unwrap()])),
            (39, vec![0.5], v([aero::atmosphere::density_altitude(g::<T>(0.5)).unwrap()])),
            (40, vec![-0.6, 0.6], v([aero::atmosphere::prandtl_glauert(g::<T>(-0.6), g(0.6)).unwrap()])),
        ]
    }
    fn core_bits<T: Float>() {
        let bits = |l: &[f64]| l.iter().map(|x| x.to_bits()).collect::<Vec<_>>();
        for (i, (f, args, want)) in cases::<T>().into_iter().enumerate() {
            let mut out = Vec::new(); call::<T>(f, &args, &mut out).unwrap();
            assert!((f as usize == i || f >= 35) && !want.is_empty() && bits(&out) == bits(&want), "function {f}");
        }
    }
    #[test]
    fn each_function_gives_the_core_bits_f64_and_f32() { core_bits::<f64>(); core_bits::<f32>(); }
    fn stored(function: u32, args: &[f64], f32: bool) -> (i32, Vec<f64>, RmAerobasicErrorDetail) {
        set_args(args.len()); STATE.with_borrow_mut(|s| s.args.copy_from_slice(args));
        let status = if f32 { run::<f32>(function) } else { run::<f64>(function) };
        STATE.with_borrow(|s| (status, s.out.clone(), *s.detail))
    }
    #[test]
    fn one_core_error_per_module_gives_its_c_code_and_field() {
        let (nan, w) = (f64::NAN, &mut [0.0; 2]);
        let cases: Vec<(u32, Vec<f64>, Error)> = vec![
            (0, vec![0.0, 1.0], aero::solve_dense(&mut [0.0, 1.0], 1).unwrap_err()),
            (1, vec![-0.1, 0.3, 0.0], aero::naca4_thickness(-0.1, 0.3, Open).unwrap_err()),
            (5, vec![nan, 0.0, 0.3], aero::joukowski_point(nan, 0.0, 0.3).unwrap_err()),
            (8, vec![-6.0, 0.5, 0.1, 0.0, 6.2, 1.0], aero::lifting_line(-6.0, 0.5, 0.1, 0.0, 6.2, 1, w).unwrap_err()),
            (10, vec![0.3, -0.15], aero::naca5_constants(0.3, -0.15).unwrap_err()),
            (13, vec![0.02, 0.4, 0.12, 0.0, 0.0], aero::naca4_nodes(0.02, 0.4, 0.12, Open, &mut [[0.0; 2]]).unwrap_err()),
            (14, vec![0.1, 1.0, 0.0], aero::hess_smith(&[[1.0, 0.0]], 0.1, w, &mut []).unwrap_err()),
            (15, vec![0.02, nan, 0.1], aero::thin_naca4(0.02, nan, 0.1).unwrap_err()),
            (17, vec![-6.0, 0.5, 0.2, 0.1, 1.0], aero::vlm(-6.0, 0.5, 0.2, 0.1, 1, w).unwrap_err()),
            (18, vec![1.5e-5, 0.1, 0.5, 1.0, 1.0], thwaites::thwaites_theta(&[0.1, 0.5], &[1.0, 1.0], 1.5e-5).unwrap_err()),
            (19, vec![0.001, -1.0, 1.0], thwaites::thwaites_lambda(0.001, -1.0, 1.0).unwrap_err()),
            (20, vec![0.5], thwaites::thwaites_l_cb(0.5).unwrap_err()),
            (21, vec![nan], thwaites::thwaites_h_cb(nan).unwrap_err()),
            (22, vec![13.0], thwaites::kp_delta_star_ratio(13.0).unwrap_err()),
            (23, vec![13.0], thwaites::kp_theta_ratio(13.0).unwrap_err()),
            (24, vec![-13.0], thwaites::kp_wall_shear_parameter(-13.0).unwrap_err()),
            (25, vec![1.1], thwaites::head_h1_cb(1.1).unwrap_err()),
            (26, vec![3.0], thwaites::head_entrainment_f_cb(3.0).unwrap_err()),
            (27, vec![1.0, 1000.0], thwaites::ludwieg_tillmann_cf(1.0, 1000.0).unwrap_err()),
            (35, vec![84852.1], aero::atmosphere::standard_atmosphere(84852.1_f64).unwrap_err()),
            (36, vec![-6_356_766.0, 6_356_766.0], aero::atmosphere::geopotential_altitude(-6_356_766.0_f64, 6_356_766.0).unwrap_err()),
            (37, vec![6_356_766.0, 6_356_766.0], aero::atmosphere::geometric_altitude(6_356_766.0_f64, 6_356_766.0).unwrap_err()),
            (38, vec![1e6], aero::atmosphere::pressure_altitude(1e6_f64).unwrap_err()),
            (39, vec![100.0], aero::atmosphere::density_altitude(100.0_f64).unwrap_err()),
            (40, vec![1.0, 1.0], aero::atmosphere::prandtl_glauert(1.0_f64, 1.0).unwrap_err()),
        ];
        for (f, args, e) in cases {
            let want = fault_of(f as usize, &e).detail();
            let (status, out, detail) = stored(f, &args, false);
            assert_eq!((status, detail), (want.code, want), "function {f}");
            assert!(status != 0 && status != RM_AEROBASIC_WASM_BAD_CALL && out.is_empty());
        }
    }
    #[test]
    fn a_wrong_count_or_unknown_number_gives_100_and_an_empty_result() {
        assert_eq!(stored(15, &[0.02, 0.4, 0.1], false).0, 0);
        let calls = [(15, vec![0.0; 2]), (1, vec![0.1; 4]), (14, vec![0.1, 1.0]), (28, vec![]), (18, vec![0.0; 2]), (17, vec![6.0, 0.5, 0.2, 0.1, 0.5])];
        for ((f, args), f32) in calls.iter().flat_map(|c| [(c, false), (c, true)]) {
            let (status, out, detail) = stored(*f, args, f32);
            assert_eq!((status, out.len(), detail.code), (100, 0, 100), "function {f}");
        }
        let mut out = vec![1.0];
        assert!(matches!(call::<f64>(0, &vec![0.0; MAX_VALUES + 1], &mut out), Err(Fault::BadCall(_))) && out.is_empty());
        assert_eq!(rm_aerobasic_wasm_args(u32::try_from(MAX_VALUES + 1).unwrap()), 0);
        assert_eq!(rm_aerobasic_wasm_function_name(79), 0);
    }
    #[test]
    fn function_names_count_the_c_export_lines() {
        let exports: std::collections::BTreeSet<&str> = include_str!("../../capi/src/lib.rs")
            .lines()
            .filter(|line| line.starts_with("export!("))
            .map(|line| {
                line.split_once("\", ")
                    .unwrap()
                    .1
                    .split(',')
                    .next()
                    .unwrap()
                    .strip_prefix("rm_aerobasic_")
                    .unwrap()
            })
            .collect();
        let names: std::collections::BTreeSet<&str> = FUNCTION_NAMES
            .iter()
            .map(|name| name.to_str().unwrap())
            .collect();
        // The import-free wasm ABI cannot pass a section callback; the page explains it.
        let mut expected = exports;
        let doc = include_str!("../../docs/wasm.md");
        assert!(expected.remove("lifting_line_nonlinear"));
        assert!(doc.contains("Not in this language: lifting_line_nonlinear"));
        // The four 6-series thickness forms are function numbers 75 to 78 of the module.
        for name in ["naca6_thickness", "naca6_thickness_max", "naca6_leading_edge_radius", "naca6_surface"] {
            assert!(names.contains(name), "{name}");
            assert!(!doc.contains(&format!("Not in this language: {name}")), "{name}");
        }
        assert_eq!(names, expected);
        assert_eq!((FUNCTION_NAMES.len(), rm_aerobasic_wasm_function_count()), (names.len(), 79));
        // Existing function numbers stay stable as C exports and bindings grow.
        assert_eq!(FUNCTION_NAMES[28..30], [c"lifting_line_general", c"vlm_general"]);
    }
}
