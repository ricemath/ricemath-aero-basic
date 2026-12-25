//! The measured `_u` exports of every in-scope function.
use super::{Args, Out, RmMeasured, RmMeasuredF32, check_sds, m as meas, prop, prop1, u1};
use crate::{RmAerobasicErrorDetail, edge, finish, run};
use ricemath_aero_basic as aero;

macro_rules! single {
    ($doc:literal, $f:ident, $f32:ident, $name:ident, $prop:path) => {
        uexport!($doc, $f, $f32, (), [$name], (), |a, names, ps, pos| prop1(
            a, names, ps, pos, $prop
        ));
    };
}

single!(
    "Measured call of `thwaites_l_cb` (1 output).",
    rm_aero_basic_thwaites_l_cb_u,
    rm_aero_basic_thwaites_l_cb_f32_u,
    lambda,
    aero::thwaites::thwaites_l_cb_propagate
);
single!(
    "Measured call of `thwaites_h_cb` (1 output).",
    rm_aero_basic_thwaites_h_cb_u,
    rm_aero_basic_thwaites_h_cb_f32_u,
    lambda,
    aero::thwaites::thwaites_h_cb_propagate
);
single!(
    "Measured call of `kp_delta_star_ratio` (1 output).",
    rm_aero_basic_kp_delta_star_ratio_u,
    rm_aero_basic_kp_delta_star_ratio_f32_u,
    lambda,
    aero::thwaites::kp_delta_star_ratio_propagate
);
single!(
    "Measured call of `kp_theta_ratio` (1 output).",
    rm_aero_basic_kp_theta_ratio_u,
    rm_aero_basic_kp_theta_ratio_f32_u,
    lambda,
    aero::thwaites::kp_theta_ratio_propagate
);
single!(
    "Measured call of `kp_wall_shear_parameter` (1 output).",
    rm_aero_basic_kp_wall_shear_parameter_u,
    rm_aero_basic_kp_wall_shear_parameter_f32_u,
    lambda,
    aero::thwaites::kp_wall_shear_parameter_propagate
);
single!(
    "Measured call of `head_h1_cb` (1 output).",
    rm_aero_basic_head_h1_cb_u,
    rm_aero_basic_head_h1_cb_f32_u,
    h,
    aero::thwaites::head_h1_cb_propagate
);
single!(
    "Measured call of `head_entrainment_f_cb` (1 output).",
    rm_aero_basic_head_entrainment_f_cb_u,
    rm_aero_basic_head_entrainment_f_cb_f32_u,
    h1,
    aero::thwaites::head_entrainment_f_cb_propagate
);

uexport!(
    "Measured call of `ludwieg_tillmann_cf` (1 output; inputs h, `re_theta`).",
    rm_aero_basic_ludwieg_tillmann_cf_u,
    rm_aero_basic_ludwieg_tillmann_cf_f32_u,
    (),
    [h, re_theta],
    (),
    |a, names, ps, pos| prop1(a, names, ps, pos, |v, s, c| {
        aero::thwaites::ludwieg_tillmann_cf_propagate(v, s, c)
    })
);
uexport!(
    "Measured call of `thwaites_lambda` (1 output; inputs theta, nu, dudx).",
    rm_aero_basic_thwaites_lambda_u,
    rm_aero_basic_thwaites_lambda_f32_u,
    (),
    [theta, nu, dudx],
    (),
    |a, names, ps, pos| prop1(a, names, ps, pos, |v, s, c| {
        aero::thwaites::thwaites_lambda_propagate(v, s, c)
    })
);
uexport!(
    "Measured call of `joukowski_cp` (1 output; inputs mux, muy, alpha, theta).",
    rm_aero_basic_joukowski_cp_u,
    rm_aero_basic_joukowski_cp_f32_u,
    (),
    [mux, muy, alpha, theta],
    (),
    |a, names, ps, pos| prop1(a, names, ps, pos, |v, s, c| {
        aero::joukowski::joukowski_cp_propagate(v, s, c)
    })
);
uexport!("Measured call of `thin_naca4_fourier` (1 output; inputs m, p; exact n).", rm_aero_basic_thin_naca4_fourier_u, rm_aero_basic_thin_naca4_fourier_f32_u, (), [m, p], (n: u32),
    |a, names, ps, pos, n| prop1(a, names, ps, pos, |v, s, c| aero::thin_airfoil::thin_naca4_fourier_propagate(v, s, c, n)));
uexport!("Measured call of `naca4_thickness` (1 output; inputs t, x; exact te).", rm_aero_basic_naca4_thickness_u, rm_aero_basic_naca4_thickness_f32_u, (), [t, x], (te: i32),
    |a, names, ps, pos, te| prop1(a, names, ps, pos, |v, s, c| aero::naca4::naca4_thickness_propagate(v, s, c, edge(te)?)));

uexport!(
    "Measured call of `naca4_camber` (2 outputs: yc, slope; inputs m, p, x).",
    rm_aero_basic_naca4_camber_u,
    rm_aero_basic_naca4_camber_f32_u,
    (),
    [m, p, x],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::naca4::naca4_camber_propagate,
        |v, s| aero::naca4::naca4_camber_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?)
            .map(|u| [u.yc, u.slope])
    )
);
uexport!("Measured call of `naca4_surface` (4 outputs: xu, yu, xl, yl; inputs m, p, t, x; exact te).", rm_aero_basic_naca4_surface_u, rm_aero_basic_naca4_surface_f32_u, (), [m, p, t, x], (te: i32),
    |a, names, ps, pos, te| prop(a, names, ps, pos, |v, s, c| aero::naca4::naca4_surface_propagate(v, s, c, edge(te)?),
        |v, s| aero::naca4::naca4_surface_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?, meas(v, s, 3)?, edge(te)?).map(|u| [u.xu, u.yu, u.xl, u.yl])));
uexport!("Measured call of `naca4_thickness_max` (2 outputs: x, y; input t; exact te; corr is ignored).", rm_aero_basic_naca4_thickness_max_u, rm_aero_basic_naca4_thickness_max_f32_u, (), [t], (te: i32),
    |a, names, ps, pos, te| prop(a, names, ps, pos, |v, s, _c| aero::naca4::naca4_thickness_max_propagate(v, s, edge(te)?),
        |v, s| aero::naca4::naca4_thickness_max_u(meas(v, s, 0)?, edge(te)?).map(|u| [u.x, u.y])));
uexport!(
    "Measured call of `joukowski_point` (2 outputs: x, y; inputs mux, muy, theta).",
    rm_aero_basic_joukowski_point_u,
    rm_aero_basic_joukowski_point_f32_u,
    (),
    [mux, muy, theta],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::joukowski::joukowski_point_propagate,
        |v, s| aero::joukowski::joukowski_point_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?)
            .map(|u| [u.x, u.y])
    )
);
uexport!(
    "Measured call of `joukowski_lift` (3 outputs: cl, chord, gamma; inputs mux, muy, alpha).",
    rm_aero_basic_joukowski_lift_u,
    rm_aero_basic_joukowski_lift_f32_u,
    (),
    [mux, muy, alpha],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::joukowski::joukowski_lift_propagate,
        |v, s| aero::joukowski::joukowski_lift_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?)
            .map(|u| [u.cl, u.chord, u.gamma])
    )
);
uexport!(
    "Measured call of `elliptic_wing` (2 outputs: cl, cdi; inputs `aspect_ratio`, a0, alpha).",
    rm_aero_basic_elliptic_wing_u,
    rm_aero_basic_elliptic_wing_f32_u,
    (),
    [aspect_ratio, a0, alpha],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::lifting_line::elliptic_wing_propagate,
        |v, s| aero::lifting_line::elliptic_wing_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?)
            .map(|u| [u.cl, u.cdi])
    )
);
uexport!(
    "Measured call of `naca5_constants` (2 outputs: m, k1; inputs `design_cl`, p).",
    rm_aero_basic_naca5_constants_u,
    rm_aero_basic_naca5_constants_f32_u,
    (),
    [design_cl, p],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::naca5::naca5_constants_propagate,
        |v, s| aero::naca5::naca5_constants_u(meas(v, s, 0)?, meas(v, s, 1)?).map(|u| [u.m, u.k1])
    )
);
uexport!(
    "Measured call of `naca5_camber` (2 outputs: yc, slope; inputs `design_cl`, p, x).",
    rm_aero_basic_naca5_camber_u,
    rm_aero_basic_naca5_camber_f32_u,
    (),
    [design_cl, p, x],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::naca5::naca5_camber_propagate,
        |v, s| aero::naca5::naca5_camber_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?)
            .map(|u| [u.yc, u.slope])
    )
);
uexport!("Measured call of `naca5_surface` (4 outputs: xu, yu, xl, yl; inputs `design_cl`, p, t, x; exact te).", rm_aero_basic_naca5_surface_u, rm_aero_basic_naca5_surface_f32_u, (), [design_cl, p, t, x], (te: i32),
    |a, names, ps, pos, te| prop(a, names, ps, pos, |v, s, c| aero::naca5::naca5_surface_propagate(v, s, c, edge(te)?),
        |v, s| aero::naca5::naca5_surface_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?, meas(v, s, 3)?, edge(te)?).map(|u| [u.xu, u.yu, u.xl, u.yl])));
uexport!("Measured call of `naca5_reflex_camber` (2 outputs: yc, slope; exact designation; inputs `design_cl`, x).", rm_aero_basic_naca5_reflex_camber_u, rm_aero_basic_naca5_reflex_camber_f32_u, (designation: i32), [design_cl, x], (),
    |designation, a, names, ps, pos| prop(a, names, ps, pos, |v, s, c| aero::naca5_reflexed::naca5_reflex_camber_propagate(crate::designation(designation)?, v, s, c),
        |v, s| aero::naca5_reflexed::naca5_reflex_camber_u(crate::designation(designation)?, meas(v, s, 0)?, meas(v, s, 1)?).map(|u| [u.yc, u.slope])));
uexport!("Measured call of `naca5_reflex_surface` (4 outputs: xu, yu, xl, yl; exact designation; inputs `design_cl`, t, x; exact te).", rm_aero_basic_naca5_reflex_surface_u, rm_aero_basic_naca5_reflex_surface_f32_u, (designation: i32), [design_cl, t, x], (te: i32),
    |designation, a, names, ps, pos, te| prop(a, names, ps, pos, |v, s, c| aero::naca5_reflexed::naca5_reflex_surface_propagate(crate::designation(designation)?, v, s, c, edge(te)?),
        |v, s| aero::naca5_reflexed::naca5_reflex_surface_u(crate::designation(designation)?, meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?, edge(te)?).map(|u| [u.xu, u.yu, u.xl, u.yl])));
uexport!(
    "Measured call of `naca6_mean_line_g_h` (2 outputs: g, h; input a).",
    rm_aero_basic_naca6_mean_line_g_h_u,
    rm_aero_basic_naca6_mean_line_g_h_f32_u,
    (),
    [a],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::naca6::naca6_mean_line_g_h_propagate,
        |v, s| aero::naca6::naca6_mean_line_g_h_u(meas(v, s, 0)?).map(|u| [u.g, u.h])
    )
);
uexport!(
    "Measured call of `naca6_mean_line` (2 outputs: yc, slope; inputs a, `design_cl`, x).",
    rm_aero_basic_naca6_mean_line_u,
    rm_aero_basic_naca6_mean_line_f32_u,
    (),
    [a, design_cl, x],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::naca6::naca6_mean_line_propagate,
        |v, s| aero::naca6::naca6_mean_line_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?)
            .map(|u| [u.yc, u.slope])
    )
);
uexport!(
    "Measured call of `thin_naca4` (4 outputs: `alpha_l0`, cl, `cm_le`, `cm_c4`; inputs m, p, alpha).",
    rm_aero_basic_thin_naca4_u,
    rm_aero_basic_thin_naca4_f32_u,
    (),
    [m, p, alpha],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::thin_airfoil::thin_naca4_propagate,
        |v, s| aero::thin_airfoil::thin_naca4_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?)
            .map(|u| [u.alpha_l0, u.cl, u.cm_le, u.cm_c4])
    )
);
uexport!(
    "Measured call of `mach_from_impact_pressure` (1 output; inputs qc, `static_pressure`).",
    rm_aero_basic_mach_from_impact_pressure_u,
    rm_aero_basic_mach_from_impact_pressure_f32_u,
    (),
    [qc, static_pressure],
    (),
    |a, names, ps, pos| u1(a, names, ps, pos, |v, s| {
        aero::airspeed::mach_from_impact_pressure_u(meas(v, s, 0)?, meas(v, s, 1)?)
    })
);
uexport!(
    "Measured call of `cas_from_mach` (1 output; inputs mach, `static_pressure`).",
    rm_aero_basic_cas_from_mach_u,
    rm_aero_basic_cas_from_mach_f32_u,
    (),
    [mach, static_pressure],
    (),
    |a, names, ps, pos| u1(a, names, ps, pos, |v, s| {
        aero::airspeed::cas_from_mach_u(meas(v, s, 0)?, meas(v, s, 1)?)
    })
);
uexport!(
    "Measured call of `tas_from_cas` (1 output; inputs cas, `static_pressure`, temperature).",
    rm_aero_basic_tas_from_cas_u,
    rm_aero_basic_tas_from_cas_f32_u,
    (),
    [cas, static_pressure, temperature],
    (),
    |a, names, ps, pos| u1(a, names, ps, pos, |v, s| {
        aero::airspeed::tas_from_cas_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?)
    })
);
uexport!(
    "Measured call of `total_temperature` (1 output; inputs `static_temperature`, mach, `recovery_factor`).",
    rm_aero_basic_total_temperature_u,
    rm_aero_basic_total_temperature_f32_u,
    (),
    [static_temperature, mach, recovery_factor],
    (),
    |a, names, ps, pos| u1(a, names, ps, pos, |v, s| {
        aero::airspeed::total_temperature_u(meas(v, s, 0)?, meas(v, s, 1)?, meas(v, s, 2)?)
    })
);
