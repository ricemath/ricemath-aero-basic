//! The functions of the module. Each one converts its arguments, releases the GIL while the core
//! calculates, and converts the result or the error. The order is the order of the C library.

use pyo3::prelude::*;
use ricemath_aero_basic as aero;

use crate::convert::{self, edge};

/// The largest panel count of `naca4_nodes` and station count of the wing methods in the core.
const MAX_PANELS: usize = 100_000;
const MAX_STATIONS: usize = 500;

/// The length of the work buffer of `n` stations; 0 when the core refuses `n`.
fn square(n: usize) -> usize {
    if n <= MAX_STATIONS { n * (n + 1) } else { 0 }
}

/// The Python type of an argument: `real`, `code` (trailing edge), `order`, `size` or a list.
macro_rules! kind {
    (real) => { f64 };
    (code) => { i32 };
    (order) => { u32 };
    (size) => { usize };
    (list) => { &Bound<'_, PyAny> };
}

/// The core value of an argument: only a `real` changes its type.
macro_rules! value {
    (real, $t:ty, $x:ident) => {
        <$t as aero::Float>::from_f64($x)
    };
    ($kind:ident, $t:ty, $x:ident) => {
        $x
    };
}

/// One form of a function. `[..]` holds the parameters of the C function. `let` gives values that
/// need the interpreter. The last two parts are the core call and the conversion of its result.
macro_rules! form {
    ($doc:literal, $name:ident, $t:ty, ($($a:ident: $k:ident),*), [$($c:literal),*],
     {$($v:ident = $from:ident($($p:expr),*)),*}, $call:expr, $finish:expr) => {
        #[doc = $doc]
        #[pyfunction]
        fn $name(py: Python<'_>, $($a: kind!($k)),*) -> PyResult<Py<PyAny>> {
            type Real = $t;
            $(let $a = value!($k, Real, $a);)*
            $(let $v = convert::$from::<Real>($($p),*)?;)*
            let result = py.detach(move || $call);
            result.map_err(|e| convert::raise(py, &e, &[$($c),*])).and_then(|v| ($finish)(py, v))
        }
    };
}

/// Both forms of each function, and `register`, which adds them to the module.
macro_rules! functions {
    ($($doc:literal $name:ident $name32:ident $args:tt $names:tt $lets:tt => $call:expr, $finish:expr;)*) => {
        $(
            form!($doc, $name, f64, $args, $names, $lets, $call, $finish);
            form!($doc, $name32, f32, $args, $names, $lets, $call, $finish);
        )*
        /// Adds each function to the module `m`.
        pub(crate) fn register(m: &Bound<'_, PyModule>) -> PyResult<()> {
            $(
                m.add_function(wrap_pyfunction!($name, m)?)?;
                m.add_function(wrap_pyfunction!($name32, m)?)?;
            )*
            m.add_function(wrap_pyfunction!(lifting_line_nonlinear, m)?)?;
            m.add_function(wrap_pyfunction!(lifting_line_nonlinear_f32, m)?)?;
            Ok(())
        }
    };
}

fn family6(code: i32) -> Result<aero::naca6::Naca6Family, aero::Error> {
    use aero::naca6::Naca6Family as F;
    match code {
        63 => Ok(F::S63),
        64 => Ok(F::S64),
        65 => Ok(F::S65),
        66 => Ok(F::S66),
        _ => Err(aero::Error::InvalidInput {
            name: "family",
            reason: "must be 63, 64, 65 or 66",
        }),
    }
}
fn designation(code: i32) -> Result<u16, aero::Error> {
    u16::try_from(code).map_err(|_| aero::Error::InvalidInput {
        name: "designation",
        reason: "must be a supported reflexed designation",
    })
}

functions! {
    "Constants m, k1 and k2/k1 of a reflexed 5-digit mean line."
    naca5_reflex_constants naca5_reflex_constants_f32 (designation: code) ["designation", "out"]
    {} => aero::naca5_reflexed::naca5_reflex_constants::<Real>(self::designation(designation)?), convert::named("Naca5ReflexConstants");

    "Height (chord) and slope of a reflexed 5-digit mean line."
    naca5_reflex_camber naca5_reflex_camber_f32 (designation: code, design_cl: real, x: real) ["designation", "design_cl", "x", "out"]
    {} => aero::naca5_reflexed::naca5_reflex_camber(self::designation(designation)?, design_cl, x), convert::named("Camber");

    "Surface points (chord) of a reflexed 5-digit section."
    naca5_reflex_surface naca5_reflex_surface_f32 (designation: code, design_cl: real, t: real, x: real, te: code) ["designation", "design_cl", "t", "x", "te", "out"]
    {} => aero::naca5_reflexed::naca5_reflex_surface(self::designation(designation)?, design_cl, t, x, edge(te)?), convert::named("Surface");

    "Height (chord) and slope of a 6-series mean line."
    naca6_mean_line naca6_mean_line_f32 (a: real, design_cl: real, x: real) ["a", "design_cl", "x", "out"]
    {} => aero::naca6::naca6_mean_line(a, design_cl, x), convert::named("Camber");

    "Constants g and h of a 6-series mean line."
    naca6_mean_line_g_h naca6_mean_line_g_h_f32 (a: real) ["a", "out"]
    {} => aero::naca6::naca6_mean_line_g_h(a), convert::named("Naca6MeanLineGH");

    "Half thickness and slope of a 63, 64, 65 or 66 section; family is 63, 64, 65 or 66."
    naca6_thickness naca6_thickness_f32 (family: code, t: real, x: real) ["family", "t", "x", "out"]
    {} => aero::naca6::naca6_thickness(family6(family)?, t, x), convert::named("Naca6Thickness");

    "Chord place of the largest thickness of a 6-series family at t = 0.12."
    naca6_thickness_max naca6_thickness_max_f32 (family: code) ["family", "out"]
    {} => aero::naca6::naca6_thickness_max::<Real>(family6(family)?), convert::float;

    "Leading edge radius (chord) of a 6-series section."
    naca6_leading_edge_radius naca6_leading_edge_radius_f32 (family: code, t: real) ["family", "t", "out"]
    {} => aero::naca6::naca6_leading_edge_radius(family6(family)?, t), convert::float;

    "Surface points (chord) of a 6-series section."
    naca6_surface naca6_surface_f32 (family: code, t: real, a: real, design_cl: real, x: real) ["family", "t", "a", "design_cl", "x", "out"]
    {} => aero::naca6::naca6_surface(family6(family)?, t, a, design_cl, x), convert::named("Surface");

    "Solve a dense linear system.\n\n`a` holds `n` rows of `n + 1` values (the last one is the right side), as rows or flat. Returns the `n` solution values. `a` is not changed."
    solve_dense solve_dense_f32 (a: list, n: size) ["a", "a_len", "n", "out"]
    {matrix = flat(a, n.saturating_add(1))} => {
        let mut matrix = matrix;
        aero::solve_dense(&mut matrix, n)?;
        Ok(matrix.chunks_exact(n + 1).filter_map(|row| row.last().copied()).collect())
    }, convert::tuple;

    "Half thickness (chord) of a NACA 4-digit section of thickness ratio `t` at the chord position `x`."
    naca4_thickness naca4_thickness_f32 (t: real, x: real, te: code) ["t", "x", "te", "out"]
    {} => aero::naca4_thickness(t, x, edge(te)?), convert::float;

    "Mean line of a NACA 4-digit section (maximum camber `m` at `p`) at the chord position `x`."
    naca4_camber naca4_camber_f32 (m: real, p: real, x: real) ["m", "p", "x", "out"]
    {} => aero::naca4_camber(m, p, x), convert::named("Camber");

    "Upper and lower surface point of a NACA 4-digit section at the chord position `x`."
    naca4_surface naca4_surface_f32 (m: real, p: real, t: real, x: real, te: code)
    ["m", "p", "t", "x", "te", "out"]
    {} => aero::naca4_surface(m, p, t, x, edge(te)?), convert::named("Surface");

    "Chord position and value of the maximum half thickness of a NACA 4-digit section."
    naca4_thickness_max naca4_thickness_max_f32 (t: real, te: code) ["t", "te", "out"]
    {} => aero::naca4_thickness_max(t, edge(te)?), convert::named("ThicknessMax");

    "Point of a Joukowski airfoil: circle offsets `mux` and `muy`, circle angle `theta` (rad)."
    joukowski_point joukowski_point_f32 (mux: real, muy: real, theta: real)
    ["mux", "muy", "theta", "out"]
    {} => aero::joukowski_point(mux, muy, theta), convert::named("Point");

    "Lift coefficient, chord and circulation of a Joukowski airfoil at the incidence `alpha` (rad)."
    joukowski_lift joukowski_lift_f32 (mux: real, muy: real, alpha: real)
    ["mux", "muy", "alpha", "out"]
    {} => aero::joukowski_lift(mux, muy, alpha), convert::named("JoukowskiLift");

    "Surface pressure coefficient of a Joukowski airfoil at the circle angle `theta` (rad)."
    joukowski_cp joukowski_cp_f32 (mux: real, muy: real, alpha: real, theta: real)
    ["mux", "muy", "alpha", "theta", "out"]
    {} => aero::joukowski_cp(mux, muy, alpha, theta), convert::float;

    "Prandtl lifting line of an unswept trapezoidal wing with `n` terms.\n\n`alpha_root` and `washout` are in rad; `a0` is the section lift slope (1/rad)."
    lifting_line lifting_line_f32
    (aspect_ratio: real, taper: real, alpha_root: real, washout: real, a0: real, n: size)
    ["aspect_ratio", "taper", "alpha_root", "washout", "a0", "n", "work", "work_len", "out"]
    {} => {
        let mut work = vec![0.0; square(n)];
        aero::lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n, &mut work)
    }, convert::named("LiftingLine");

    "Lift and induced drag coefficient of an elliptic wing at the incidence `alpha` (rad)."
    elliptic_wing elliptic_wing_f32 (aspect_ratio: real, a0: real, alpha: real)
    ["aspect_ratio", "a0", "alpha", "out"]
    {} => aero::elliptic_wing(aspect_ratio, a0, alpha), convert::named("WingLift");

    "Constants of the standard NACA 5-digit mean line for a design lift and a camber position `p`."
    naca5_constants naca5_constants_f32 (design_cl: real, p: real) ["design_cl", "p", "out"]
    {} => aero::naca5_constants(design_cl, p), convert::named("Naca5Constants");

    "Mean line of a NACA 5-digit section at the chord position `x`."
    naca5_camber naca5_camber_f32 (design_cl: real, p: real, x: real)
    ["design_cl", "p", "x", "out"]
    {} => aero::naca5_camber(design_cl, p, x), convert::named("Camber");

    "Upper and lower surface point of a NACA 5-digit section at the chord position `x`."
    naca5_surface naca5_surface_f32 (design_cl: real, p: real, t: real, x: real, te: code)
    ["design_cl", "p", "t", "x", "te", "out"]
    {} => aero::naca5_surface(design_cl, p, t, x, edge(te)?),
    convert::named("Surface");

    "The `n + 1` nodes of `n` cosine-spaced panels on a NACA 4-digit section.\n\nThe nodes go from the lower trailing edge to the leading edge to the upper trailing edge."
    naca4_nodes naca4_nodes_f32 (m: real, p: real, t: real, te: code, n: size)
    ["m", "p", "t", "te", "out", "out_len"]
    {} => {
        // The core refuses a count above the limit: one panel more is enough to get its error.
        let mut out = vec![[0.0; 2]; n.min(MAX_PANELS + 1) + 1];
        aero::naca4_nodes(m, p, t, edge(te)?, &mut out).map(|()| out)
    }, convert::points;

    "Hess-Smith panel method for clockwise `nodes` (x, y pairs) at the incidence `alpha` (rad)."
    hess_smith hess_smith_f32 (nodes: list, alpha: real)
    ["nodes", "nodes_len", "alpha", "work", "work_len", "cp", "cp_len", "out"]
    {points = pairs(nodes)} => {
        let mut work = vec![0.0; points.len() * (points.len() + 1)];
        let mut cp = vec![0.0; points.len().saturating_sub(1)];
        aero::hess_smith(&points, alpha, &mut work, &mut cp).map(|v| (v, cp))
    }, convert::panel;

    "Thin-airfoil theory of a NACA 4-digit mean line at the incidence `alpha` (rad)."
    thin_naca4 thin_naca4_f32 (m: real, p: real, alpha: real) ["m", "p", "alpha", "out"]
    {} => aero::thin_naca4(m, p, alpha), convert::named("ThinAirfoil");

    "Fourier coefficient `n` (from 1) of the slope of a NACA 4-digit mean line."
    thin_naca4_fourier thin_naca4_fourier_f32 (m: real, p: real, n: order) ["m", "p", "n", "out"]
    {} => aero::thin_naca4_fourier(m, p, n), convert::float;

    "Horseshoe vortex lattice of a flat swept tapered wing with `n` strips.\n\n`sweep` (leading edge) and `alpha` are in rad; `n` is even."
    vlm vlm_f32 (aspect_ratio: real, taper: real, sweep: real, alpha: real, n: size)
    ["aspect_ratio", "taper", "sweep", "alpha", "n", "work", "work_len", "out"]
    {} => {
        let mut work = vec![0.0; square(n)];
        aero::vlm(aspect_ratio, taper, sweep, alpha, n, &mut work)
    }, convert::named("WingLift");
    "Full-span lifting line with station angles in radians."
    lifting_line_general lifting_line_general_f32
    (aspect_ratio: real, taper: real, alpha: list, a0: real)
    ["aspect_ratio", "taper", "alpha", "alpha_len", "a0", "work", "work_len", "out"]
    {angles = flat(alpha, 1)} => {
        let mut work = vec![0.0; square(angles.len())];
        aero::lifting_line_general::lifting_line_general(aspect_ratio, taper, &angles, a0, &mut work)
    }, convert::named("WingMoment");

    "Vortex lattice with spacing, dihedral, camber slopes and a moment reference."
    vlm_general vlm_general_f32
    (aspect_ratio: real, taper: real, sweep: real, alpha: real, strips: size, rows: size,
     options: list)
    ["aspect_ratio", "taper", "sweep", "alpha", "strips", "rows", "spacing", "dihedral", "camber_slope", "camber_slope_len", "moment_ref", "work", "work_len", "out"]
    {settings = lattice_options(options)} => {
        let (spacing, dihedral, slopes, moment_ref) = settings;
        let spacing = match spacing {
            0 => aero::vlm_general::Spacing::Equal,
            1 => aero::vlm_general::Spacing::Cosine,
            _ => return Err(aero::Error::InvalidInput {name: "spacing", reason: "must be 0 or 1"}),
        };
        let options = aero::vlm_general::VlmOptions {spacing, dihedral, camber_slope: &slopes, moment_ref};
        let n = if strips <= 100 && rows <= 8 { strips * rows } else { 0 };
        let mut work = vec![0.0; square(n)];
        aero::vlm_general::vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, &options, &mut work)
    }, convert::named("WingMoment");

    "Boundary layer function `thwaites_theta` of the core."
    thwaites_theta thwaites_theta_f32 (x: list, u: list, nu: real) ["x", "u", "len", "nu", "out"]
    {x = flat(x, 1), u = flat(u, 1)} => aero::thwaites::thwaites_theta(&x, &u, nu), convert::float;

    "Boundary layer function `thwaites_lambda` of the core."
    thwaites_lambda thwaites_lambda_f32 (theta: real, nu: real, dudx: real) ["theta", "nu", "dudx", "out"]
    {} => aero::thwaites::thwaites_lambda(theta, nu, dudx), convert::float;

    "Boundary layer function `thwaites_l_cb` of the core."
    thwaites_l_cb thwaites_l_cb_f32 (lam: real) ["lambda", "out"]
    {} => aero::thwaites::thwaites_l_cb(lam), convert::float;

    "Boundary layer function `thwaites_h_cb` of the core."
    thwaites_h_cb thwaites_h_cb_f32 (lam: real) ["lambda", "out"]
    {} => aero::thwaites::thwaites_h_cb(lam), convert::float;

    "Boundary layer function `kp_delta_star_ratio` of the core."
    kp_delta_star_ratio kp_delta_star_ratio_f32 (lam: real) ["lambda", "out"]
    {} => aero::thwaites::kp_delta_star_ratio(lam), convert::float;

    "Boundary layer function `kp_theta_ratio` of the core."
    kp_theta_ratio kp_theta_ratio_f32 (lam: real) ["lambda", "out"]
    {} => aero::thwaites::kp_theta_ratio(lam), convert::float;

    "Boundary layer function `kp_wall_shear_parameter` of the core."
    kp_wall_shear_parameter kp_wall_shear_parameter_f32 (lam: real) ["lambda", "out"]
    {} => aero::thwaites::kp_wall_shear_parameter(lam), convert::float;

    "Boundary layer function `head_h1_cb` of the core."
    head_h1_cb head_h1_cb_f32 (h: real) ["h", "out"]
    {} => aero::thwaites::head_h1_cb(h), convert::float;

    "Boundary layer function `head_entrainment_f_cb` of the core."
    head_entrainment_f_cb head_entrainment_f_cb_f32 (h1: real) ["h1", "out"]
    {} => aero::thwaites::head_entrainment_f_cb(h1), convert::float;

    "Boundary layer function `ludwieg_tillmann_cf` of the core."
    ludwieg_tillmann_cf ludwieg_tillmann_cf_f32 (h: real, re_theta: real) ["h", "re_theta", "out"]
    {} => aero::thwaites::ludwieg_tillmann_cf(h, re_theta), convert::float;

    "Temperature (K), pressure (Pa), density (kg/m^3) and speed of sound (m/s) of the 1976 standard atmosphere at the geopotential altitude `h` (m), -5000 to 84852."
    standard_atmosphere standard_atmosphere_f32 (h: real) ["h", "out"]
    {} => aero::atmosphere::standard_atmosphere(h), convert::named("Atmosphere");

    "Geopotential altitude (m) for the geometric altitude `z` (m) and the earth radius `r0` (m)."
    geopotential_altitude geopotential_altitude_f32 (z: real, r0: real) ["z", "r0", "out"]
    {} => aero::atmosphere::geopotential_altitude(z, r0), convert::float;

    "Geometric altitude (m) for the geopotential altitude `h` (m) and the earth radius `r0` (m)."
    geometric_altitude geometric_altitude_f32 (h: real, r0: real) ["h", "r0", "out"]
    {} => aero::atmosphere::geometric_altitude(h, r0), convert::float;

    "Geopotential altitude (m) at which the standard pressure is `p` (Pa)."
    pressure_altitude pressure_altitude_f32 (p: real) ["p", "out"]
    {} => aero::atmosphere::pressure_altitude(p), convert::float;

    "Geopotential altitude (m) at which the standard density is `rho` (kg/m^3)."
    density_altitude density_altitude_f32 (rho: real) ["rho", "out"]
    {} => aero::atmosphere::density_altitude(rho), convert::float;

    "Prandtl-Glauert correction of an incompressible `value` at the Mach number `mach`; a linear theory for thin bodies below the critical Mach number."
    prandtl_glauert prandtl_glauert_f32 (value: real, mach: real) ["value", "mach", "out"]
    {} => aero::atmosphere::prandtl_glauert(value, mach), convert::float;
}

/// Both precisions of the callback solver; Python exceptions stay inside the interpreter.
macro_rules! nonlinear_form {
    ($name:ident, $t:ty) => {
        /// Full-span nonlinear lifting line with a Python section curve.
        #[pyfunction]
        fn $name(
            py: Python<'_>,
            aspect_ratio: f64,
            taper: f64,
            alpha: &Bound<'_, PyAny>,
            section: &Bound<'_, PyAny>,
            damping: f64,
            tolerance: f64,
            max_steps: u32,
        ) -> PyResult<Py<PyAny>> {
            use aero::Float;
            let angles = convert::flat::<$t>(alpha, 1)?;
            let mut work = vec![<$t>::ZERO; 2 * angles.len()];
            let mut error = None;
            let result = aero::lifting_line_general::lifting_line_nonlinear(
                <$t>::from_f64(aspect_ratio),
                <$t>::from_f64(taper),
                &angles,
                |station, angle: $t| match section
                    .call1((station, angle.to_f64()))
                    .and_then(|v| v.extract::<f64>())
                {
                    Ok(value) => <$t>::from_f64(value),
                    Err(e) => {
                        error = Some(e);
                        <$t>::from_f64(f64::NAN)
                    }
                },
                [<$t>::from_f64(damping), <$t>::from_f64(tolerance)],
                max_steps,
                &mut work,
            );
            if let Some(e) = error {
                return Err(e);
            }
            let result = result.map_err(|e| {
                convert::raise(
                    py,
                    &e,
                    &[
                        "aspect_ratio",
                        "taper",
                        "alpha",
                        "alpha_len",
                        "section",
                        "context",
                        "damping",
                        "tolerance",
                        "max_steps",
                        "work",
                        "work_len",
                        "out",
                    ],
                )
            })?;
            convert::named("WingMoment")(py, result)
        }
    };
}
nonlinear_form!(lifting_line_nonlinear, f64);
nonlinear_form!(lifting_line_nonlinear_f32, f32);
