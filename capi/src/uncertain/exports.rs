//! The `_propagate` exports of every in-scope function.
use super::{Args, Out, airspeed, m, prop, prop1};
use crate::{RmAerobasicErrorDetail, edge, finish, run};
use ricemath_aero_basic as aero;

macro_rules! single {
    ($doc:literal, $f:ident, $f32:ident, $name:literal, $prop:path) => {
        pexport!($doc, $f, $f32, (), [$name], (), |a, names, ps, pos| prop1(
            a, names, ps, pos, $prop
        ));
    };
}

single!(
    "Propagates uncertainty through `thwaites_l_cb` (1 output).",
    rm_aerobasic_thwaites_l_cb_propagate,
    rm_aerobasic_thwaites_l_cb_propagate_f32,
    "lambda",
    aero::thwaites::thwaites_l_cb_propagate
);
single!(
    "Propagates uncertainty through `thwaites_h_cb` (1 output).",
    rm_aerobasic_thwaites_h_cb_propagate,
    rm_aerobasic_thwaites_h_cb_propagate_f32,
    "lambda",
    aero::thwaites::thwaites_h_cb_propagate
);
single!(
    "Propagates uncertainty through `kp_delta_star_ratio` (1 output).",
    rm_aerobasic_kp_delta_star_ratio_propagate,
    rm_aerobasic_kp_delta_star_ratio_propagate_f32,
    "lambda",
    aero::thwaites::kp_delta_star_ratio_propagate
);
single!(
    "Propagates uncertainty through `kp_theta_ratio` (1 output).",
    rm_aerobasic_kp_theta_ratio_propagate,
    rm_aerobasic_kp_theta_ratio_propagate_f32,
    "lambda",
    aero::thwaites::kp_theta_ratio_propagate
);
single!(
    "Propagates uncertainty through `kp_wall_shear_parameter` (1 output).",
    rm_aerobasic_kp_wall_shear_parameter_propagate,
    rm_aerobasic_kp_wall_shear_parameter_propagate_f32,
    "lambda",
    aero::thwaites::kp_wall_shear_parameter_propagate
);
single!(
    "Propagates uncertainty through `head_h1_cb` (1 output).",
    rm_aerobasic_head_h1_cb_propagate,
    rm_aerobasic_head_h1_cb_propagate_f32,
    "h",
    aero::thwaites::head_h1_cb_propagate
);
single!(
    "Propagates uncertainty through `head_entrainment_f_cb` (1 output).",
    rm_aerobasic_head_entrainment_f_cb_propagate,
    rm_aerobasic_head_entrainment_f_cb_propagate_f32,
    "h1",
    aero::thwaites::head_entrainment_f_cb_propagate
);

pexport!(
    "Propagates uncertainty through `ludwieg_tillmann_cf` (1 output; inputs h, `re_theta`).",
    rm_aerobasic_ludwieg_tillmann_cf_propagate,
    rm_aerobasic_ludwieg_tillmann_cf_propagate_f32,
    (),
    ["h", "re_theta"],
    (),
    |a, names, ps, pos| prop1(a, names, ps, pos, |v, s, c| {
        aero::thwaites::ludwieg_tillmann_cf_propagate(v, s, c)
    })
);
pexport!(
    "Propagates uncertainty through `thwaites_lambda` (1 output; inputs theta, nu, dudx).",
    rm_aerobasic_thwaites_lambda_propagate,
    rm_aerobasic_thwaites_lambda_propagate_f32,
    (),
    ["theta", "nu", "dudx"],
    (),
    |a, names, ps, pos| prop1(a, names, ps, pos, |v, s, c| {
        aero::thwaites::thwaites_lambda_propagate(v, s, c)
    })
);
pexport!(
    "Propagates uncertainty through `joukowski_cp` (1 output; inputs mux, muy, alpha, theta).",
    rm_aerobasic_joukowski_cp_propagate,
    rm_aerobasic_joukowski_cp_propagate_f32,
    (),
    ["mux", "muy", "alpha", "theta"],
    (),
    |a, names, ps, pos| prop1(a, names, ps, pos, |v, s, c| {
        aero::joukowski::joukowski_cp_propagate(v, s, c)
    })
);
pexport!("Propagates uncertainty through `thin_naca4_fourier` (1 output; inputs m, p; exact n).", rm_aerobasic_thin_naca4_fourier_propagate, rm_aerobasic_thin_naca4_fourier_propagate_f32, (), ["m", "p"], (n: u32),
    |a, names, ps, pos, n| prop1(a, names, ps, pos, |v, s, c| aero::thin_airfoil::thin_naca4_fourier_propagate(v, s, c, n)));
pexport!("Propagates uncertainty through `naca4_thickness` (1 output; inputs t, x; exact te).", rm_aerobasic_naca4_thickness_propagate, rm_aerobasic_naca4_thickness_propagate_f32, (), ["t", "x"], (te: i32),
    |a, names, ps, pos, te| prop1(a, names, ps, pos, |v, s, c| aero::naca4::naca4_thickness_propagate(v, s, c, edge(te)?)));

pexport!(
    "Propagates uncertainty through `naca4_camber` (2 outputs: yc, slope; inputs m, p, x).",
    rm_aerobasic_naca4_camber_propagate,
    rm_aerobasic_naca4_camber_propagate_f32,
    (),
    ["m", "p", "x"],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::naca4::naca4_camber_propagate,
        |v, s| aero::naca4::naca4_camber_u(m(v, s, 0)?, m(v, s, 1)?, m(v, s, 2)?)
            .map(|u| [u.yc, u.slope])
    )
);
pexport!("Propagates uncertainty through `naca4_surface` (4 outputs: xu, yu, xl, yl; inputs m, p, t, x; exact te).", rm_aerobasic_naca4_surface_propagate, rm_aerobasic_naca4_surface_propagate_f32, (), ["m", "p", "t", "x"], (te: i32),
    |a, names, ps, pos, te| prop(a, names, ps, pos, |v, s, c| aero::naca4::naca4_surface_propagate(v, s, c, edge(te)?),
        |v, s| aero::naca4::naca4_surface_u(m(v, s, 0)?, m(v, s, 1)?, m(v, s, 2)?, m(v, s, 3)?, edge(te)?).map(|u| [u.xu, u.yu, u.xl, u.yl])));
pexport!("Propagates uncertainty through `naca4_thickness_max` (2 outputs: x, y; input t; exact te; corr is ignored).", rm_aerobasic_naca4_thickness_max_propagate, rm_aerobasic_naca4_thickness_max_propagate_f32, (), ["t"], (te: i32),
    |a, names, ps, pos, te| prop(a, names, ps, pos, |v, s, _c| aero::naca4::naca4_thickness_max_propagate(v, s, edge(te)?),
        |v, s| aero::naca4::naca4_thickness_max_u(m(v, s, 0)?, edge(te)?).map(|u| [u.x, u.y])));
pexport!(
    "Propagates uncertainty through `joukowski_point` (2 outputs: x, y; inputs mux, muy, theta).",
    rm_aerobasic_joukowski_point_propagate,
    rm_aerobasic_joukowski_point_propagate_f32,
    (),
    ["mux", "muy", "theta"],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::joukowski::joukowski_point_propagate,
        |v, s| aero::joukowski::joukowski_point_u(m(v, s, 0)?, m(v, s, 1)?, m(v, s, 2)?)
            .map(|u| [u.x, u.y])
    )
);
pexport!(
    "Propagates uncertainty through `joukowski_lift` (3 outputs: cl, chord, gamma; inputs mux, muy, alpha).",
    rm_aerobasic_joukowski_lift_propagate,
    rm_aerobasic_joukowski_lift_propagate_f32,
    (),
    ["mux", "muy", "alpha"],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::joukowski::joukowski_lift_propagate,
        |v, s| aero::joukowski::joukowski_lift_u(m(v, s, 0)?, m(v, s, 1)?, m(v, s, 2)?)
            .map(|u| [u.cl, u.chord, u.gamma])
    )
);
pexport!(
    "Propagates uncertainty through `elliptic_wing` (2 outputs: cl, cdi; inputs `aspect_ratio`, a0, alpha).",
    rm_aerobasic_elliptic_wing_propagate,
    rm_aerobasic_elliptic_wing_propagate_f32,
    (),
    ["aspect_ratio", "a0", "alpha"],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::lifting_line::elliptic_wing_propagate,
        |v, s| aero::lifting_line::elliptic_wing_u(m(v, s, 0)?, m(v, s, 1)?, m(v, s, 2)?)
            .map(|u| [u.cl, u.cdi])
    )
);
pexport!(
    "Propagates uncertainty through `naca5_constants` (2 outputs: m, k1; inputs `design_cl`, p).",
    rm_aerobasic_naca5_constants_propagate,
    rm_aerobasic_naca5_constants_propagate_f32,
    (),
    ["design_cl", "p"],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::naca5::naca5_constants_propagate,
        |v, s| aero::naca5::naca5_constants_u(m(v, s, 0)?, m(v, s, 1)?).map(|u| [u.m, u.k1])
    )
);
pexport!(
    "Propagates uncertainty through `naca5_camber` (2 outputs: yc, slope; inputs `design_cl`, p, x).",
    rm_aerobasic_naca5_camber_propagate,
    rm_aerobasic_naca5_camber_propagate_f32,
    (),
    ["design_cl", "p", "x"],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::naca5::naca5_camber_propagate,
        |v, s| aero::naca5::naca5_camber_u(m(v, s, 0)?, m(v, s, 1)?, m(v, s, 2)?)
            .map(|u| [u.yc, u.slope])
    )
);
pexport!("Propagates uncertainty through `naca5_surface` (4 outputs: xu, yu, xl, yl; inputs `design_cl`, p, t, x; exact te).", rm_aerobasic_naca5_surface_propagate, rm_aerobasic_naca5_surface_propagate_f32, (), ["design_cl", "p", "t", "x"], (te: i32),
    |a, names, ps, pos, te| prop(a, names, ps, pos, |v, s, c| aero::naca5::naca5_surface_propagate(v, s, c, edge(te)?),
        |v, s| aero::naca5::naca5_surface_u(m(v, s, 0)?, m(v, s, 1)?, m(v, s, 2)?, m(v, s, 3)?, edge(te)?).map(|u| [u.xu, u.yu, u.xl, u.yl])));
pexport!("Propagates uncertainty through `naca5_reflex_camber` (2 outputs: yc, slope; exact designation; inputs `design_cl`, x).", rm_aerobasic_naca5_reflex_camber_propagate, rm_aerobasic_naca5_reflex_camber_propagate_f32, (designation: i32), ["design_cl", "x"], (),
    |designation, a, names, ps, pos| prop(a, names, ps, pos, |v, s, c| aero::naca5_reflexed::naca5_reflex_camber_propagate(crate::designation(designation)?, v, s, c),
        |v, s| aero::naca5_reflexed::naca5_reflex_camber_u(crate::designation(designation)?, m(v, s, 0)?, m(v, s, 1)?).map(|u| [u.yc, u.slope])));
pexport!("Propagates uncertainty through `naca5_reflex_surface` (4 outputs: xu, yu, xl, yl; exact designation; inputs `design_cl`, t, x; exact te).", rm_aerobasic_naca5_reflex_surface_propagate, rm_aerobasic_naca5_reflex_surface_propagate_f32, (designation: i32), ["design_cl", "t", "x"], (te: i32),
    |designation, a, names, ps, pos, te| prop(a, names, ps, pos, |v, s, c| aero::naca5_reflexed::naca5_reflex_surface_propagate(crate::designation(designation)?, v, s, c, edge(te)?),
        |v, s| aero::naca5_reflexed::naca5_reflex_surface_u(crate::designation(designation)?, m(v, s, 0)?, m(v, s, 1)?, m(v, s, 2)?, edge(te)?).map(|u| [u.xu, u.yu, u.xl, u.yl])));
pexport!(
    "Propagates uncertainty through `naca6_mean_line_g_h` (2 outputs: g, h; input a).",
    rm_aerobasic_naca6_mean_line_g_h_propagate,
    rm_aerobasic_naca6_mean_line_g_h_propagate_f32,
    (),
    ["a"],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::naca6::naca6_mean_line_g_h_propagate,
        |v, s| aero::naca6::naca6_mean_line_g_h_u(m(v, s, 0)?).map(|u| [u.g, u.h])
    )
);
pexport!(
    "Propagates uncertainty through `naca6_mean_line` (2 outputs: yc, slope; inputs a, `design_cl`, x).",
    rm_aerobasic_naca6_mean_line_propagate,
    rm_aerobasic_naca6_mean_line_propagate_f32,
    (),
    ["a", "design_cl", "x"],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::naca6::naca6_mean_line_propagate,
        |v, s| aero::naca6::naca6_mean_line_u(m(v, s, 0)?, m(v, s, 1)?, m(v, s, 2)?)
            .map(|u| [u.yc, u.slope])
    )
);
pexport!(
    "Propagates uncertainty through `thin_naca4` (4 outputs: `alpha_l0`, cl, `cm_le`, `cm_c4`; inputs m, p, alpha).",
    rm_aerobasic_thin_naca4_propagate,
    rm_aerobasic_thin_naca4_propagate_f32,
    (),
    ["m", "p", "alpha"],
    (),
    |a, names, ps, pos| prop(
        a,
        names,
        ps,
        pos,
        aero::thin_airfoil::thin_naca4_propagate,
        |v, s| aero::thin_airfoil::thin_naca4_u(m(v, s, 0)?, m(v, s, 1)?, m(v, s, 2)?)
            .map(|u| [u.alpha_l0, u.cl, u.cm_le, u.cm_c4])
    )
);
pexport!(
    "Propagates uncertainty through `mach_from_impact_pressure` (1 output; inputs qc, `static_pressure`).",
    rm_aerobasic_mach_from_impact_pressure_propagate,
    rm_aerobasic_mach_from_impact_pressure_propagate_f32,
    (),
    ["qc", "static_pressure"],
    (),
    |a, names, ps, pos| prop1(
        a,
        names,
        ps,
        pos,
        airspeed::mach_from_impact_pressure_propagate
    )
);
pexport!(
    "Propagates uncertainty through `cas_from_mach` (1 output; inputs mach, `static_pressure`).",
    rm_aerobasic_cas_from_mach_propagate,
    rm_aerobasic_cas_from_mach_propagate_f32,
    (),
    ["mach", "static_pressure"],
    (),
    |a, names, ps, pos| prop1(a, names, ps, pos, airspeed::cas_from_mach_propagate)
);
pexport!(
    "Propagates uncertainty through `tas_from_cas` (1 output; inputs cas, `static_pressure`, temperature).",
    rm_aerobasic_tas_from_cas_propagate,
    rm_aerobasic_tas_from_cas_propagate_f32,
    (),
    ["cas", "static_pressure", "temperature"],
    (),
    |a, names, ps, pos| prop1(a, names, ps, pos, airspeed::tas_from_cas_propagate)
);
pexport!(
    "Propagates uncertainty through `total_temperature` (1 output; inputs `static_temperature`, mach, `recovery_factor`).",
    rm_aerobasic_total_temperature_propagate,
    rm_aerobasic_total_temperature_propagate_f32,
    (),
    ["static_temperature", "mach", "recovery_factor"],
    (),
    |a, names, ps, pos| prop1(a, names, ps, pos, airspeed::total_temperature_propagate)
);
