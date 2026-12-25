//! Measured calls of the WebAssembly module: the `_propagate` exports of the C library, called
//! on the stored argument list. No formula of its own.
use ricemath_aero_basic::Float;
use ricemath_aero_basic_capi::RmAerobasicErrorDetail;
use ricemath_aero_basic_capi::uncertain::Out;
use ricemath_aero_basic_capi::uncertain::exports as e;

/// Layout per function number: (lead exact count, measured count, tail exact count, outputs).
/// All zero when the function has no measured form.
#[rustfmt::skip]
const SHAPES: [(u32, u32, u32, u32); 60] = [
    (0,0,0,0), (0,2,1,1), (0,3,0,2), (0,4,1,4), (0,1,1,2), (0,3,0,2), (0,3,0,3), (0,4,0,1),
    (0,0,0,0), (0,3,0,2), (0,2,0,2), (0,3,0,2), (0,4,1,4), (0,0,0,0), (0,0,0,0), (0,3,0,4),
    (0,2,1,1), (0,0,0,0), (0,0,0,0), (0,3,0,1), (0,1,0,1), (0,1,0,1), (0,1,0,1), (0,1,0,1),
    (0,1,0,1), (0,1,0,1), (0,1,0,1), (0,2,0,1), (0,0,0,0), (0,0,0,0), (0,0,0,0), (1,2,0,2),
    (1,3,1,4), (0,3,0,2), (0,1,0,2),
    (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0),
    (0,2,0,1), (0,2,0,1), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,3,0,1), (0,0,0,0), (0,0,0,0),
    (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,0,0,0), (0,3,0,1),
];
/// The status and the detail record of one measured call.
type Answer = (i32, Box<RmAerobasicErrorDetail>);

/// The packed layout of function `f` for the JavaScript wrapper: lead, measured count << 8,
/// tail << 16, outputs << 24; zero for a function with no measured form.
pub(crate) fn info(f: usize) -> u32 {
    SHAPES
        .get(f)
        .filter(|s| s.1 > 0)
        .map_or(0, |s| s.0 | (s.1 << 8) | (s.2 << 16) | (s.3 << 24))
}

/// Runs measured function `f` on `args` = lead exact values, the values, the deviations, tail
/// exact values. Writes per output: value, deviation, note, then the gradient. `None` when the
/// function has no measured form or the list has the wrong length.
#[rustfmt::skip]
pub(crate) fn run<T: Float>(f: usize, args: &[f64], out: &mut Vec<f64>) -> Option<Answer> {
    let &(nl, n, nt, k) = SHAPES.get(f).filter(|s| s.1 > 0)?;
    let (nl, n, nt, k) = (usize::try_from(nl).ok()?, usize::try_from(n).ok()?, usize::try_from(nt).ok()?, usize::try_from(k).ok()?);
    if args.len() != nl + 2 * n + nt { return None; }
    let code = |v: Option<&f64>| v.map_or(-1.0, |x| *x);
    let (lead, ti) = (crate::count_i32(code(args.first().filter(|_| nl > 0))), crate::count_i32(code(args.get(nl + 2 * n))));
    let tu = u32::try_from(ti).unwrap_or(u32::MAX);
    let vals: Vec<T> = args.get(nl..nl + n)?.iter().map(|x| T::from_f64(*x)).collect();
    let sds: Vec<T> = args.get(nl + n..nl + 2 * n)?.iter().map(|x| T::from_f64(*x)).collect();
    let blank = Out { value: T::ZERO, std_dev: T::ZERO, note: 0, reserved: 0 };
    let mut outs = vec![blank; k];
    let mut grad = vec![T::ZERO; k * n];
    let mut detail = Box::<RmAerobasicErrorDetail>::default();
    let ptrs = (vals.as_ptr(), sds.as_ptr(), outs.as_mut_ptr(), grad.as_mut_ptr(), &raw mut *detail);
    let status = apply::<T>(f, (lead, ti, tu), ptrs);
    out.clear();
    if status == 0 {
        for (j, o) in outs.iter().enumerate() {
            out.extend([o.value.to_f64(), o.std_dev.to_f64(), f64::from(o.note)]);
            out.extend(grad.iter().skip(j * n).take(n).map(|x| x.to_f64()));
        }
    }
    Some((status, detail))
}

/// One call of a C export; the pointers are valid for it (see `apply`).
macro_rules! go {
    ($call:expr) => {
        // SAFETY: the caller of `apply64` and `apply32` sized every pointer for the export of the function.
        unsafe { $call }
    };
}
type Exact = (i32, i32, u32);
type Ptrs<T> = (
    *const T,
    *const T,
    *mut Out<T>,
    *mut T,
    *mut RmAerobasicErrorDetail,
);

/// Picks the `f64` or the `f32` export by the size of `T`.
#[rustfmt::skip]
fn apply<T: Float>(f: usize, exact: Exact, p: Ptrs<T>) -> i32 {
    if size_of::<T>() == 8 {
        // SAFETY: `T` is `f64` here (the only 8-byte `Float`); `run` sized each pointer from the layout table.
        unsafe { apply64(f, exact, (p.0.cast(), p.1.cast(), p.2.cast(), p.3.cast(), p.4)) }
    } else {
        // SAFETY: `T` is `f32` here; `run` sized each pointer from the layout table.
        unsafe { apply32(f, exact, (p.0.cast(), p.1.cast(), p.2.cast(), p.3.cast(), p.4)) }
    }
}

#[rustfmt::skip]
unsafe fn apply64(f: usize, (lead, ti, tu): Exact, (v, s, o, g, d): Ptrs<f64>) -> i32 {
    let c = core::ptr::null();
    // `c` is null: the inputs are independent.
    match f {
        1 => go!(e::rm_aerobasic_naca4_thickness_propagate(v, s, c, ti, o, g, d)),
        2 => go!(e::rm_aerobasic_naca4_camber_propagate(v, s, c, o, g, d)),
        3 => go!(e::rm_aerobasic_naca4_surface_propagate(v, s, c, ti, o, g, d)),
        4 => go!(e::rm_aerobasic_naca4_thickness_max_propagate(v, s, c, ti, o, g, d)),
        5 => go!(e::rm_aerobasic_joukowski_point_propagate(v, s, c, o, g, d)),
        6 => go!(e::rm_aerobasic_joukowski_lift_propagate(v, s, c, o, g, d)),
        7 => go!(e::rm_aerobasic_joukowski_cp_propagate(v, s, c, o, g, d)),
        9 => go!(e::rm_aerobasic_elliptic_wing_propagate(v, s, c, o, g, d)),
        10 => go!(e::rm_aerobasic_naca5_constants_propagate(v, s, c, o, g, d)),
        11 => go!(e::rm_aerobasic_naca5_camber_propagate(v, s, c, o, g, d)),
        12 => go!(e::rm_aerobasic_naca5_surface_propagate(v, s, c, ti, o, g, d)),
        15 => go!(e::rm_aerobasic_thin_naca4_propagate(v, s, c, o, g, d)),
        16 => go!(e::rm_aerobasic_thin_naca4_fourier_propagate(v, s, c, tu, o, g, d)),
        19 => go!(e::rm_aerobasic_thwaites_lambda_propagate(v, s, c, o, g, d)),
        20 => go!(e::rm_aerobasic_thwaites_l_cb_propagate(v, s, c, o, g, d)),
        21 => go!(e::rm_aerobasic_thwaites_h_cb_propagate(v, s, c, o, g, d)),
        22 => go!(e::rm_aerobasic_kp_delta_star_ratio_propagate(v, s, c, o, g, d)),
        23 => go!(e::rm_aerobasic_kp_theta_ratio_propagate(v, s, c, o, g, d)),
        24 => go!(e::rm_aerobasic_kp_wall_shear_parameter_propagate(v, s, c, o, g, d)),
        25 => go!(e::rm_aerobasic_head_h1_cb_propagate(v, s, c, o, g, d)),
        26 => go!(e::rm_aerobasic_head_entrainment_f_cb_propagate(v, s, c, o, g, d)),
        27 => go!(e::rm_aerobasic_ludwieg_tillmann_cf_propagate(v, s, c, o, g, d)),
        31 => go!(e::rm_aerobasic_naca5_reflex_camber_propagate(lead, v, s, c, o, g, d)),
        32 => go!(e::rm_aerobasic_naca5_reflex_surface_propagate(lead, v, s, c, ti, o, g, d)),
        33 => go!(e::rm_aerobasic_naca6_mean_line_propagate(v, s, c, o, g, d)),
        34 => go!(e::rm_aerobasic_naca6_mean_line_g_h_propagate(v, s, c, o, g, d)),
        44 => go!(e::rm_aerobasic_mach_from_impact_pressure_propagate(v, s, c, o, g, d)),
        45 => go!(e::rm_aerobasic_cas_from_mach_propagate(v, s, c, o, g, d)),
        50 => go!(e::rm_aerobasic_tas_from_cas_propagate(v, s, c, o, g, d)),
        59 => go!(e::rm_aerobasic_total_temperature_propagate(v, s, c, o, g, d)),
        _ => -1,
    }
}

#[rustfmt::skip]
unsafe fn apply32(f: usize, (lead, ti, tu): Exact, (v, s, o, g, d): Ptrs<f32>) -> i32 {
    let c = core::ptr::null();
    // `c` is null: the inputs are independent.
    match f {
        1 => go!(e::rm_aerobasic_naca4_thickness_propagate_f32(v, s, c, ti, o, g, d)),
        2 => go!(e::rm_aerobasic_naca4_camber_propagate_f32(v, s, c, o, g, d)),
        3 => go!(e::rm_aerobasic_naca4_surface_propagate_f32(v, s, c, ti, o, g, d)),
        4 => go!(e::rm_aerobasic_naca4_thickness_max_propagate_f32(v, s, c, ti, o, g, d)),
        5 => go!(e::rm_aerobasic_joukowski_point_propagate_f32(v, s, c, o, g, d)),
        6 => go!(e::rm_aerobasic_joukowski_lift_propagate_f32(v, s, c, o, g, d)),
        7 => go!(e::rm_aerobasic_joukowski_cp_propagate_f32(v, s, c, o, g, d)),
        9 => go!(e::rm_aerobasic_elliptic_wing_propagate_f32(v, s, c, o, g, d)),
        10 => go!(e::rm_aerobasic_naca5_constants_propagate_f32(v, s, c, o, g, d)),
        11 => go!(e::rm_aerobasic_naca5_camber_propagate_f32(v, s, c, o, g, d)),
        12 => go!(e::rm_aerobasic_naca5_surface_propagate_f32(v, s, c, ti, o, g, d)),
        15 => go!(e::rm_aerobasic_thin_naca4_propagate_f32(v, s, c, o, g, d)),
        16 => go!(e::rm_aerobasic_thin_naca4_fourier_propagate_f32(v, s, c, tu, o, g, d)),
        19 => go!(e::rm_aerobasic_thwaites_lambda_propagate_f32(v, s, c, o, g, d)),
        20 => go!(e::rm_aerobasic_thwaites_l_cb_propagate_f32(v, s, c, o, g, d)),
        21 => go!(e::rm_aerobasic_thwaites_h_cb_propagate_f32(v, s, c, o, g, d)),
        22 => go!(e::rm_aerobasic_kp_delta_star_ratio_propagate_f32(v, s, c, o, g, d)),
        23 => go!(e::rm_aerobasic_kp_theta_ratio_propagate_f32(v, s, c, o, g, d)),
        24 => go!(e::rm_aerobasic_kp_wall_shear_parameter_propagate_f32(v, s, c, o, g, d)),
        25 => go!(e::rm_aerobasic_head_h1_cb_propagate_f32(v, s, c, o, g, d)),
        26 => go!(e::rm_aerobasic_head_entrainment_f_cb_propagate_f32(v, s, c, o, g, d)),
        27 => go!(e::rm_aerobasic_ludwieg_tillmann_cf_propagate_f32(v, s, c, o, g, d)),
        31 => go!(e::rm_aerobasic_naca5_reflex_camber_propagate_f32(lead, v, s, c, o, g, d)),
        32 => go!(e::rm_aerobasic_naca5_reflex_surface_propagate_f32(lead, v, s, c, ti, o, g, d)),
        33 => go!(e::rm_aerobasic_naca6_mean_line_propagate_f32(v, s, c, o, g, d)),
        34 => go!(e::rm_aerobasic_naca6_mean_line_g_h_propagate_f32(v, s, c, o, g, d)),
        44 => go!(e::rm_aerobasic_mach_from_impact_pressure_propagate_f32(v, s, c, o, g, d)),
        45 => go!(e::rm_aerobasic_cas_from_mach_propagate_f32(v, s, c, o, g, d)),
        50 => go!(e::rm_aerobasic_tas_from_cas_propagate_f32(v, s, c, o, g, d)),
        59 => go!(e::rm_aerobasic_total_temperature_propagate_f32(v, s, c, o, g, d)),
        _ => -1,
    }
}
