// DO NOT EDIT: written by tools/gen_swift.py from the C headers.

import CRiceMathAeroBasic

/// Result of a measured call: one MeasuredOut for each output.
public struct Naca4CamberResult: Sendable {
    public let yc: MeasuredOut
    public let slope: MeasuredOut
    init(_ c: rm_aero_basic_naca4_camber_result) {
        yc = MeasuredOut(c.yc)
        slope = MeasuredOut(c.slope)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct Naca4CamberResultF32: Sendable {
    public let yc: MeasuredOutF32
    public let slope: MeasuredOutF32
    init(_ c: rm_aero_basic_naca4_camber_result_f32) {
        yc = MeasuredOutF32(c.yc)
        slope = MeasuredOutF32(c.slope)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct Naca4SurfaceResult: Sendable {
    public let xu: MeasuredOut
    public let yu: MeasuredOut
    public let xl: MeasuredOut
    public let yl: MeasuredOut
    init(_ c: rm_aero_basic_naca4_surface_result) {
        xu = MeasuredOut(c.xu)
        yu = MeasuredOut(c.yu)
        xl = MeasuredOut(c.xl)
        yl = MeasuredOut(c.yl)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct Naca4SurfaceResultF32: Sendable {
    public let xu: MeasuredOutF32
    public let yu: MeasuredOutF32
    public let xl: MeasuredOutF32
    public let yl: MeasuredOutF32
    init(_ c: rm_aero_basic_naca4_surface_result_f32) {
        xu = MeasuredOutF32(c.xu)
        yu = MeasuredOutF32(c.yu)
        xl = MeasuredOutF32(c.xl)
        yl = MeasuredOutF32(c.yl)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct Naca4ThicknessMaxResult: Sendable {
    public let x: MeasuredOut
    public let y: MeasuredOut
    init(_ c: rm_aero_basic_naca4_thickness_max_result) {
        x = MeasuredOut(c.x)
        y = MeasuredOut(c.y)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct Naca4ThicknessMaxResultF32: Sendable {
    public let x: MeasuredOutF32
    public let y: MeasuredOutF32
    init(_ c: rm_aero_basic_naca4_thickness_max_result_f32) {
        x = MeasuredOutF32(c.x)
        y = MeasuredOutF32(c.y)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct JoukowskiPointResult: Sendable {
    public let x: MeasuredOut
    public let y: MeasuredOut
    init(_ c: rm_aero_basic_joukowski_point_result) {
        x = MeasuredOut(c.x)
        y = MeasuredOut(c.y)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct JoukowskiPointResultF32: Sendable {
    public let x: MeasuredOutF32
    public let y: MeasuredOutF32
    init(_ c: rm_aero_basic_joukowski_point_result_f32) {
        x = MeasuredOutF32(c.x)
        y = MeasuredOutF32(c.y)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct JoukowskiLiftResult: Sendable {
    public let cl: MeasuredOut
    public let chord: MeasuredOut
    public let gamma: MeasuredOut
    init(_ c: rm_aero_basic_joukowski_lift_result) {
        cl = MeasuredOut(c.cl)
        chord = MeasuredOut(c.chord)
        gamma = MeasuredOut(c.gamma)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct JoukowskiLiftResultF32: Sendable {
    public let cl: MeasuredOutF32
    public let chord: MeasuredOutF32
    public let gamma: MeasuredOutF32
    init(_ c: rm_aero_basic_joukowski_lift_result_f32) {
        cl = MeasuredOutF32(c.cl)
        chord = MeasuredOutF32(c.chord)
        gamma = MeasuredOutF32(c.gamma)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct EllipticWingResult: Sendable {
    public let cl: MeasuredOut
    public let cdi: MeasuredOut
    init(_ c: rm_aero_basic_elliptic_wing_result) {
        cl = MeasuredOut(c.cl)
        cdi = MeasuredOut(c.cdi)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct EllipticWingResultF32: Sendable {
    public let cl: MeasuredOutF32
    public let cdi: MeasuredOutF32
    init(_ c: rm_aero_basic_elliptic_wing_result_f32) {
        cl = MeasuredOutF32(c.cl)
        cdi = MeasuredOutF32(c.cdi)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct Naca5ConstantsResult: Sendable {
    public let m: MeasuredOut
    public let k1: MeasuredOut
    init(_ c: rm_aero_basic_naca5_constants_result) {
        m = MeasuredOut(c.m)
        k1 = MeasuredOut(c.k1)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct Naca5ConstantsResultF32: Sendable {
    public let m: MeasuredOutF32
    public let k1: MeasuredOutF32
    init(_ c: rm_aero_basic_naca5_constants_result_f32) {
        m = MeasuredOutF32(c.m)
        k1 = MeasuredOutF32(c.k1)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct Naca5CamberResult: Sendable {
    public let yc: MeasuredOut
    public let slope: MeasuredOut
    init(_ c: rm_aero_basic_naca5_camber_result) {
        yc = MeasuredOut(c.yc)
        slope = MeasuredOut(c.slope)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct Naca5CamberResultF32: Sendable {
    public let yc: MeasuredOutF32
    public let slope: MeasuredOutF32
    init(_ c: rm_aero_basic_naca5_camber_result_f32) {
        yc = MeasuredOutF32(c.yc)
        slope = MeasuredOutF32(c.slope)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct Naca5SurfaceResult: Sendable {
    public let xu: MeasuredOut
    public let yu: MeasuredOut
    public let xl: MeasuredOut
    public let yl: MeasuredOut
    init(_ c: rm_aero_basic_naca5_surface_result) {
        xu = MeasuredOut(c.xu)
        yu = MeasuredOut(c.yu)
        xl = MeasuredOut(c.xl)
        yl = MeasuredOut(c.yl)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct Naca5SurfaceResultF32: Sendable {
    public let xu: MeasuredOutF32
    public let yu: MeasuredOutF32
    public let xl: MeasuredOutF32
    public let yl: MeasuredOutF32
    init(_ c: rm_aero_basic_naca5_surface_result_f32) {
        xu = MeasuredOutF32(c.xu)
        yu = MeasuredOutF32(c.yu)
        xl = MeasuredOutF32(c.xl)
        yl = MeasuredOutF32(c.yl)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct Naca5ReflexCamberResult: Sendable {
    public let yc: MeasuredOut
    public let slope: MeasuredOut
    init(_ c: rm_aero_basic_naca5_reflex_camber_result) {
        yc = MeasuredOut(c.yc)
        slope = MeasuredOut(c.slope)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct Naca5ReflexCamberResultF32: Sendable {
    public let yc: MeasuredOutF32
    public let slope: MeasuredOutF32
    init(_ c: rm_aero_basic_naca5_reflex_camber_result_f32) {
        yc = MeasuredOutF32(c.yc)
        slope = MeasuredOutF32(c.slope)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct Naca5ReflexSurfaceResult: Sendable {
    public let xu: MeasuredOut
    public let yu: MeasuredOut
    public let xl: MeasuredOut
    public let yl: MeasuredOut
    init(_ c: rm_aero_basic_naca5_reflex_surface_result) {
        xu = MeasuredOut(c.xu)
        yu = MeasuredOut(c.yu)
        xl = MeasuredOut(c.xl)
        yl = MeasuredOut(c.yl)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct Naca5ReflexSurfaceResultF32: Sendable {
    public let xu: MeasuredOutF32
    public let yu: MeasuredOutF32
    public let xl: MeasuredOutF32
    public let yl: MeasuredOutF32
    init(_ c: rm_aero_basic_naca5_reflex_surface_result_f32) {
        xu = MeasuredOutF32(c.xu)
        yu = MeasuredOutF32(c.yu)
        xl = MeasuredOutF32(c.xl)
        yl = MeasuredOutF32(c.yl)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct Naca6MeanLineGHResult: Sendable {
    public let g: MeasuredOut
    public let h: MeasuredOut
    init(_ c: rm_aero_basic_naca6_mean_line_g_h_result) {
        g = MeasuredOut(c.g)
        h = MeasuredOut(c.h)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct Naca6MeanLineGHResultF32: Sendable {
    public let g: MeasuredOutF32
    public let h: MeasuredOutF32
    init(_ c: rm_aero_basic_naca6_mean_line_g_h_result_f32) {
        g = MeasuredOutF32(c.g)
        h = MeasuredOutF32(c.h)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct Naca6MeanLineResult: Sendable {
    public let yc: MeasuredOut
    public let slope: MeasuredOut
    init(_ c: rm_aero_basic_naca6_mean_line_result) {
        yc = MeasuredOut(c.yc)
        slope = MeasuredOut(c.slope)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct Naca6MeanLineResultF32: Sendable {
    public let yc: MeasuredOutF32
    public let slope: MeasuredOutF32
    init(_ c: rm_aero_basic_naca6_mean_line_result_f32) {
        yc = MeasuredOutF32(c.yc)
        slope = MeasuredOutF32(c.slope)
    }
}

/// Result of a measured call: one MeasuredOut for each output.
public struct ThinNaca4Result: Sendable {
    public let alphaL0: MeasuredOut
    public let cl: MeasuredOut
    public let cmLe: MeasuredOut
    public let cmC4: MeasuredOut
    init(_ c: rm_aero_basic_thin_naca4_result) {
        alphaL0 = MeasuredOut(c.alpha_l0)
        cl = MeasuredOut(c.cl)
        cmLe = MeasuredOut(c.cm_le)
        cmC4 = MeasuredOut(c.cm_c4)
    }
}

/// Result of a measured call: one MeasuredOutF32 for each output.
public struct ThinNaca4ResultF32: Sendable {
    public let alphaL0: MeasuredOutF32
    public let cl: MeasuredOutF32
    public let cmLe: MeasuredOutF32
    public let cmC4: MeasuredOutF32
    init(_ c: rm_aero_basic_thin_naca4_result_f32) {
        alphaL0 = MeasuredOutF32(c.alpha_l0)
        cl = MeasuredOutF32(c.cl)
        cmLe = MeasuredOutF32(c.cm_le)
        cmC4 = MeasuredOutF32(c.cm_c4)
    }
}

/// Measured call of `thwaites_l_cb` (1 output).
/// C function: `rm_aero_basic_thwaites_l_cb_u`.
public func thwaitesLCb(lambda: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_thwaites_l_cb_u(rm_measured(value: lambda.value, std_dev: lambda.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `thwaites_l_cb` (1 output).
/// C function: `rm_aero_basic_thwaites_l_cb_f32_u`.
public func thwaitesLCb(lambda: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_thwaites_l_cb_f32_u(rm_measured_f32(value: lambda.value, std_dev: lambda.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `thwaites_h_cb` (1 output).
/// C function: `rm_aero_basic_thwaites_h_cb_u`.
public func thwaitesHCb(lambda: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_thwaites_h_cb_u(rm_measured(value: lambda.value, std_dev: lambda.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `thwaites_h_cb` (1 output).
/// C function: `rm_aero_basic_thwaites_h_cb_f32_u`.
public func thwaitesHCb(lambda: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_thwaites_h_cb_f32_u(rm_measured_f32(value: lambda.value, std_dev: lambda.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `kp_delta_star_ratio` (1 output).
/// C function: `rm_aero_basic_kp_delta_star_ratio_u`.
public func kpDeltaStarRatio(lambda: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_kp_delta_star_ratio_u(rm_measured(value: lambda.value, std_dev: lambda.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `kp_delta_star_ratio` (1 output).
/// C function: `rm_aero_basic_kp_delta_star_ratio_f32_u`.
public func kpDeltaStarRatio(lambda: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_kp_delta_star_ratio_f32_u(rm_measured_f32(value: lambda.value, std_dev: lambda.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `kp_theta_ratio` (1 output).
/// C function: `rm_aero_basic_kp_theta_ratio_u`.
public func kpThetaRatio(lambda: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_kp_theta_ratio_u(rm_measured(value: lambda.value, std_dev: lambda.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `kp_theta_ratio` (1 output).
/// C function: `rm_aero_basic_kp_theta_ratio_f32_u`.
public func kpThetaRatio(lambda: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_kp_theta_ratio_f32_u(rm_measured_f32(value: lambda.value, std_dev: lambda.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `kp_wall_shear_parameter` (1 output).
/// C function: `rm_aero_basic_kp_wall_shear_parameter_u`.
public func kpWallShearParameter(lambda: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_kp_wall_shear_parameter_u(rm_measured(value: lambda.value, std_dev: lambda.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `kp_wall_shear_parameter` (1 output).
/// C function: `rm_aero_basic_kp_wall_shear_parameter_f32_u`.
public func kpWallShearParameter(lambda: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_kp_wall_shear_parameter_f32_u(rm_measured_f32(value: lambda.value, std_dev: lambda.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `head_h1_cb` (1 output).
/// C function: `rm_aero_basic_head_h1_cb_u`.
public func headH1Cb(h: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_head_h1_cb_u(rm_measured(value: h.value, std_dev: h.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `head_h1_cb` (1 output).
/// C function: `rm_aero_basic_head_h1_cb_f32_u`.
public func headH1Cb(h: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_head_h1_cb_f32_u(rm_measured_f32(value: h.value, std_dev: h.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `head_entrainment_f_cb` (1 output).
/// C function: `rm_aero_basic_head_entrainment_f_cb_u`.
public func headEntrainmentFCb(h1: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_head_entrainment_f_cb_u(rm_measured(value: h1.value, std_dev: h1.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `head_entrainment_f_cb` (1 output).
/// C function: `rm_aero_basic_head_entrainment_f_cb_f32_u`.
public func headEntrainmentFCb(h1: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_head_entrainment_f_cb_f32_u(rm_measured_f32(value: h1.value, std_dev: h1.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `ludwieg_tillmann_cf` (1 output; inputs h, `re_theta`).
/// C function: `rm_aero_basic_ludwieg_tillmann_cf_u`.
public func ludwiegTillmannCf(h: Measured, reTheta: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_ludwieg_tillmann_cf_u(rm_measured(value: h.value, std_dev: h.stdDev), rm_measured(value: reTheta.value, std_dev: reTheta.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `ludwieg_tillmann_cf` (1 output; inputs h, `re_theta`).
/// C function: `rm_aero_basic_ludwieg_tillmann_cf_f32_u`.
public func ludwiegTillmannCf(h: MeasuredF32, reTheta: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_ludwieg_tillmann_cf_f32_u(rm_measured_f32(value: h.value, std_dev: h.stdDev), rm_measured_f32(value: reTheta.value, std_dev: reTheta.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `thwaites_lambda` (1 output; inputs theta, nu, dudx).
/// C function: `rm_aero_basic_thwaites_lambda_u`.
public func thwaitesLambda(theta: Measured, nu: Measured, dudx: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_thwaites_lambda_u(rm_measured(value: theta.value, std_dev: theta.stdDev), rm_measured(value: nu.value, std_dev: nu.stdDev), rm_measured(value: dudx.value, std_dev: dudx.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `thwaites_lambda` (1 output; inputs theta, nu, dudx).
/// C function: `rm_aero_basic_thwaites_lambda_f32_u`.
public func thwaitesLambda(theta: MeasuredF32, nu: MeasuredF32, dudx: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_thwaites_lambda_f32_u(rm_measured_f32(value: theta.value, std_dev: theta.stdDev), rm_measured_f32(value: nu.value, std_dev: nu.stdDev), rm_measured_f32(value: dudx.value, std_dev: dudx.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `joukowski_cp` (1 output; inputs mux, muy, alpha, theta).
/// C function: `rm_aero_basic_joukowski_cp_u`.
public func joukowskiCp(mux: Measured, muy: Measured, alpha: Measured, theta: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_joukowski_cp_u(rm_measured(value: mux.value, std_dev: mux.stdDev), rm_measured(value: muy.value, std_dev: muy.stdDev), rm_measured(value: alpha.value, std_dev: alpha.stdDev), rm_measured(value: theta.value, std_dev: theta.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `joukowski_cp` (1 output; inputs mux, muy, alpha, theta).
/// C function: `rm_aero_basic_joukowski_cp_f32_u`.
public func joukowskiCp(mux: MeasuredF32, muy: MeasuredF32, alpha: MeasuredF32, theta: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_joukowski_cp_f32_u(rm_measured_f32(value: mux.value, std_dev: mux.stdDev), rm_measured_f32(value: muy.value, std_dev: muy.stdDev), rm_measured_f32(value: alpha.value, std_dev: alpha.stdDev), rm_measured_f32(value: theta.value, std_dev: theta.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `thin_naca4_fourier` (1 output; inputs m, p; exact n).
/// C function: `rm_aero_basic_thin_naca4_fourier_u`.
public func thinNaca4Fourier(m: Measured, p: Measured, n: UInt32) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_thin_naca4_fourier_u(rm_measured(value: m.value, std_dev: m.stdDev), rm_measured(value: p.value, std_dev: p.stdDev), n, &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `thin_naca4_fourier` (1 output; inputs m, p; exact n).
/// C function: `rm_aero_basic_thin_naca4_fourier_f32_u`.
public func thinNaca4Fourier(m: MeasuredF32, p: MeasuredF32, n: UInt32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_thin_naca4_fourier_f32_u(rm_measured_f32(value: m.value, std_dev: m.stdDev), rm_measured_f32(value: p.value, std_dev: p.stdDev), n, &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `naca4_thickness` (1 output; inputs t, x; exact te).
/// C function: `rm_aero_basic_naca4_thickness_u`.
public func naca4Thickness(t: Measured, x: Measured, te: Int32) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca4_thickness_u(rm_measured(value: t.value, std_dev: t.stdDev), rm_measured(value: x.value, std_dev: x.stdDev), te, &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `naca4_thickness` (1 output; inputs t, x; exact te).
/// C function: `rm_aero_basic_naca4_thickness_f32_u`.
public func naca4Thickness(t: MeasuredF32, x: MeasuredF32, te: Int32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca4_thickness_f32_u(rm_measured_f32(value: t.value, std_dev: t.stdDev), rm_measured_f32(value: x.value, std_dev: x.stdDev), te, &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `naca4_camber` (2 outputs: yc, slope; inputs m, p, x).
/// C function: `rm_aero_basic_naca4_camber_u`.
public func naca4Camber(m: Measured, p: Measured, x: Measured) throws -> Naca4CamberResult {
    var out = rm_aero_basic_naca4_camber_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca4_camber_u(rm_measured(value: m.value, std_dev: m.stdDev), rm_measured(value: p.value, std_dev: p.stdDev), rm_measured(value: x.value, std_dev: x.stdDev), &out, &detail)
    try check(code, detail)
    return Naca4CamberResult(out)
}

/// Measured call of `naca4_camber` (2 outputs: yc, slope; inputs m, p, x).
/// C function: `rm_aero_basic_naca4_camber_f32_u`.
public func naca4Camber(m: MeasuredF32, p: MeasuredF32, x: MeasuredF32) throws -> Naca4CamberResultF32 {
    var out = rm_aero_basic_naca4_camber_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca4_camber_f32_u(rm_measured_f32(value: m.value, std_dev: m.stdDev), rm_measured_f32(value: p.value, std_dev: p.stdDev), rm_measured_f32(value: x.value, std_dev: x.stdDev), &out, &detail)
    try check(code, detail)
    return Naca4CamberResultF32(out)
}

/// Measured call of `naca4_surface` (4 outputs: xu, yu, xl, yl; inputs m, p, t, x; exact te).
/// C function: `rm_aero_basic_naca4_surface_u`.
public func naca4Surface(m: Measured, p: Measured, t: Measured, x: Measured, te: Int32) throws -> Naca4SurfaceResult {
    var out = rm_aero_basic_naca4_surface_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca4_surface_u(rm_measured(value: m.value, std_dev: m.stdDev), rm_measured(value: p.value, std_dev: p.stdDev), rm_measured(value: t.value, std_dev: t.stdDev), rm_measured(value: x.value, std_dev: x.stdDev), te, &out, &detail)
    try check(code, detail)
    return Naca4SurfaceResult(out)
}

/// Measured call of `naca4_surface` (4 outputs: xu, yu, xl, yl; inputs m, p, t, x; exact te).
/// C function: `rm_aero_basic_naca4_surface_f32_u`.
public func naca4Surface(m: MeasuredF32, p: MeasuredF32, t: MeasuredF32, x: MeasuredF32, te: Int32) throws -> Naca4SurfaceResultF32 {
    var out = rm_aero_basic_naca4_surface_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca4_surface_f32_u(rm_measured_f32(value: m.value, std_dev: m.stdDev), rm_measured_f32(value: p.value, std_dev: p.stdDev), rm_measured_f32(value: t.value, std_dev: t.stdDev), rm_measured_f32(value: x.value, std_dev: x.stdDev), te, &out, &detail)
    try check(code, detail)
    return Naca4SurfaceResultF32(out)
}

/// Measured call of `naca4_thickness_max` (2 outputs: x, y; input t; exact te; corr is ignored).
/// C function: `rm_aero_basic_naca4_thickness_max_u`.
public func naca4ThicknessMax(t: Measured, te: Int32) throws -> Naca4ThicknessMaxResult {
    var out = rm_aero_basic_naca4_thickness_max_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca4_thickness_max_u(rm_measured(value: t.value, std_dev: t.stdDev), te, &out, &detail)
    try check(code, detail)
    return Naca4ThicknessMaxResult(out)
}

/// Measured call of `naca4_thickness_max` (2 outputs: x, y; input t; exact te; corr is ignored).
/// C function: `rm_aero_basic_naca4_thickness_max_f32_u`.
public func naca4ThicknessMax(t: MeasuredF32, te: Int32) throws -> Naca4ThicknessMaxResultF32 {
    var out = rm_aero_basic_naca4_thickness_max_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca4_thickness_max_f32_u(rm_measured_f32(value: t.value, std_dev: t.stdDev), te, &out, &detail)
    try check(code, detail)
    return Naca4ThicknessMaxResultF32(out)
}

/// Measured call of `joukowski_point` (2 outputs: x, y; inputs mux, muy, theta).
/// C function: `rm_aero_basic_joukowski_point_u`.
public func joukowskiPoint(mux: Measured, muy: Measured, theta: Measured) throws -> JoukowskiPointResult {
    var out = rm_aero_basic_joukowski_point_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_joukowski_point_u(rm_measured(value: mux.value, std_dev: mux.stdDev), rm_measured(value: muy.value, std_dev: muy.stdDev), rm_measured(value: theta.value, std_dev: theta.stdDev), &out, &detail)
    try check(code, detail)
    return JoukowskiPointResult(out)
}

/// Measured call of `joukowski_point` (2 outputs: x, y; inputs mux, muy, theta).
/// C function: `rm_aero_basic_joukowski_point_f32_u`.
public func joukowskiPoint(mux: MeasuredF32, muy: MeasuredF32, theta: MeasuredF32) throws -> JoukowskiPointResultF32 {
    var out = rm_aero_basic_joukowski_point_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_joukowski_point_f32_u(rm_measured_f32(value: mux.value, std_dev: mux.stdDev), rm_measured_f32(value: muy.value, std_dev: muy.stdDev), rm_measured_f32(value: theta.value, std_dev: theta.stdDev), &out, &detail)
    try check(code, detail)
    return JoukowskiPointResultF32(out)
}

/// Measured call of `joukowski_lift` (3 outputs: cl, chord, gamma; inputs mux, muy, alpha).
/// C function: `rm_aero_basic_joukowski_lift_u`.
public func joukowskiLift(mux: Measured, muy: Measured, alpha: Measured) throws -> JoukowskiLiftResult {
    var out = rm_aero_basic_joukowski_lift_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_joukowski_lift_u(rm_measured(value: mux.value, std_dev: mux.stdDev), rm_measured(value: muy.value, std_dev: muy.stdDev), rm_measured(value: alpha.value, std_dev: alpha.stdDev), &out, &detail)
    try check(code, detail)
    return JoukowskiLiftResult(out)
}

/// Measured call of `joukowski_lift` (3 outputs: cl, chord, gamma; inputs mux, muy, alpha).
/// C function: `rm_aero_basic_joukowski_lift_f32_u`.
public func joukowskiLift(mux: MeasuredF32, muy: MeasuredF32, alpha: MeasuredF32) throws -> JoukowskiLiftResultF32 {
    var out = rm_aero_basic_joukowski_lift_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_joukowski_lift_f32_u(rm_measured_f32(value: mux.value, std_dev: mux.stdDev), rm_measured_f32(value: muy.value, std_dev: muy.stdDev), rm_measured_f32(value: alpha.value, std_dev: alpha.stdDev), &out, &detail)
    try check(code, detail)
    return JoukowskiLiftResultF32(out)
}

/// Measured call of `elliptic_wing` (2 outputs: cl, cdi; inputs `aspect_ratio`, a0, alpha).
/// C function: `rm_aero_basic_elliptic_wing_u`.
public func ellipticWing(aspectRatio: Measured, a0: Measured, alpha: Measured) throws -> EllipticWingResult {
    var out = rm_aero_basic_elliptic_wing_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_elliptic_wing_u(rm_measured(value: aspectRatio.value, std_dev: aspectRatio.stdDev), rm_measured(value: a0.value, std_dev: a0.stdDev), rm_measured(value: alpha.value, std_dev: alpha.stdDev), &out, &detail)
    try check(code, detail)
    return EllipticWingResult(out)
}

/// Measured call of `elliptic_wing` (2 outputs: cl, cdi; inputs `aspect_ratio`, a0, alpha).
/// C function: `rm_aero_basic_elliptic_wing_f32_u`.
public func ellipticWing(aspectRatio: MeasuredF32, a0: MeasuredF32, alpha: MeasuredF32) throws -> EllipticWingResultF32 {
    var out = rm_aero_basic_elliptic_wing_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_elliptic_wing_f32_u(rm_measured_f32(value: aspectRatio.value, std_dev: aspectRatio.stdDev), rm_measured_f32(value: a0.value, std_dev: a0.stdDev), rm_measured_f32(value: alpha.value, std_dev: alpha.stdDev), &out, &detail)
    try check(code, detail)
    return EllipticWingResultF32(out)
}

/// Measured call of `naca5_constants` (2 outputs: m, k1; inputs `design_cl`, p).
/// C function: `rm_aero_basic_naca5_constants_u`.
public func naca5Constants(designCl: Measured, p: Measured) throws -> Naca5ConstantsResult {
    var out = rm_aero_basic_naca5_constants_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca5_constants_u(rm_measured(value: designCl.value, std_dev: designCl.stdDev), rm_measured(value: p.value, std_dev: p.stdDev), &out, &detail)
    try check(code, detail)
    return Naca5ConstantsResult(out)
}

/// Measured call of `naca5_constants` (2 outputs: m, k1; inputs `design_cl`, p).
/// C function: `rm_aero_basic_naca5_constants_f32_u`.
public func naca5Constants(designCl: MeasuredF32, p: MeasuredF32) throws -> Naca5ConstantsResultF32 {
    var out = rm_aero_basic_naca5_constants_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca5_constants_f32_u(rm_measured_f32(value: designCl.value, std_dev: designCl.stdDev), rm_measured_f32(value: p.value, std_dev: p.stdDev), &out, &detail)
    try check(code, detail)
    return Naca5ConstantsResultF32(out)
}

/// Measured call of `naca5_camber` (2 outputs: yc, slope; inputs `design_cl`, p, x).
/// C function: `rm_aero_basic_naca5_camber_u`.
public func naca5Camber(designCl: Measured, p: Measured, x: Measured) throws -> Naca5CamberResult {
    var out = rm_aero_basic_naca5_camber_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca5_camber_u(rm_measured(value: designCl.value, std_dev: designCl.stdDev), rm_measured(value: p.value, std_dev: p.stdDev), rm_measured(value: x.value, std_dev: x.stdDev), &out, &detail)
    try check(code, detail)
    return Naca5CamberResult(out)
}

/// Measured call of `naca5_camber` (2 outputs: yc, slope; inputs `design_cl`, p, x).
/// C function: `rm_aero_basic_naca5_camber_f32_u`.
public func naca5Camber(designCl: MeasuredF32, p: MeasuredF32, x: MeasuredF32) throws -> Naca5CamberResultF32 {
    var out = rm_aero_basic_naca5_camber_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca5_camber_f32_u(rm_measured_f32(value: designCl.value, std_dev: designCl.stdDev), rm_measured_f32(value: p.value, std_dev: p.stdDev), rm_measured_f32(value: x.value, std_dev: x.stdDev), &out, &detail)
    try check(code, detail)
    return Naca5CamberResultF32(out)
}

/// Measured call of `naca5_surface` (4 outputs: xu, yu, xl, yl; inputs `design_cl`, p, t, x; exact te).
/// C function: `rm_aero_basic_naca5_surface_u`.
public func naca5Surface(designCl: Measured, p: Measured, t: Measured, x: Measured, te: Int32) throws -> Naca5SurfaceResult {
    var out = rm_aero_basic_naca5_surface_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca5_surface_u(rm_measured(value: designCl.value, std_dev: designCl.stdDev), rm_measured(value: p.value, std_dev: p.stdDev), rm_measured(value: t.value, std_dev: t.stdDev), rm_measured(value: x.value, std_dev: x.stdDev), te, &out, &detail)
    try check(code, detail)
    return Naca5SurfaceResult(out)
}

/// Measured call of `naca5_surface` (4 outputs: xu, yu, xl, yl; inputs `design_cl`, p, t, x; exact te).
/// C function: `rm_aero_basic_naca5_surface_f32_u`.
public func naca5Surface(designCl: MeasuredF32, p: MeasuredF32, t: MeasuredF32, x: MeasuredF32, te: Int32) throws -> Naca5SurfaceResultF32 {
    var out = rm_aero_basic_naca5_surface_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca5_surface_f32_u(rm_measured_f32(value: designCl.value, std_dev: designCl.stdDev), rm_measured_f32(value: p.value, std_dev: p.stdDev), rm_measured_f32(value: t.value, std_dev: t.stdDev), rm_measured_f32(value: x.value, std_dev: x.stdDev), te, &out, &detail)
    try check(code, detail)
    return Naca5SurfaceResultF32(out)
}

/// Measured call of `naca5_reflex_camber` (2 outputs: yc, slope; exact designation; inputs `design_cl`, x).
/// C function: `rm_aero_basic_naca5_reflex_camber_u`.
public func naca5ReflexCamber(designation: Int32, designCl: Measured, x: Measured) throws -> Naca5ReflexCamberResult {
    var out = rm_aero_basic_naca5_reflex_camber_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca5_reflex_camber_u(designation, rm_measured(value: designCl.value, std_dev: designCl.stdDev), rm_measured(value: x.value, std_dev: x.stdDev), &out, &detail)
    try check(code, detail)
    return Naca5ReflexCamberResult(out)
}

/// Measured call of `naca5_reflex_camber` (2 outputs: yc, slope; exact designation; inputs `design_cl`, x).
/// C function: `rm_aero_basic_naca5_reflex_camber_f32_u`.
public func naca5ReflexCamber(designation: Int32, designCl: MeasuredF32, x: MeasuredF32) throws -> Naca5ReflexCamberResultF32 {
    var out = rm_aero_basic_naca5_reflex_camber_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca5_reflex_camber_f32_u(designation, rm_measured_f32(value: designCl.value, std_dev: designCl.stdDev), rm_measured_f32(value: x.value, std_dev: x.stdDev), &out, &detail)
    try check(code, detail)
    return Naca5ReflexCamberResultF32(out)
}

/// Measured call of `naca5_reflex_surface` (4 outputs: xu, yu, xl, yl; exact designation; inputs `design_cl`, t, x; exact te).
/// C function: `rm_aero_basic_naca5_reflex_surface_u`.
public func naca5ReflexSurface(designation: Int32, designCl: Measured, t: Measured, x: Measured, te: Int32) throws -> Naca5ReflexSurfaceResult {
    var out = rm_aero_basic_naca5_reflex_surface_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca5_reflex_surface_u(designation, rm_measured(value: designCl.value, std_dev: designCl.stdDev), rm_measured(value: t.value, std_dev: t.stdDev), rm_measured(value: x.value, std_dev: x.stdDev), te, &out, &detail)
    try check(code, detail)
    return Naca5ReflexSurfaceResult(out)
}

/// Measured call of `naca5_reflex_surface` (4 outputs: xu, yu, xl, yl; exact designation; inputs `design_cl`, t, x; exact te).
/// C function: `rm_aero_basic_naca5_reflex_surface_f32_u`.
public func naca5ReflexSurface(designation: Int32, designCl: MeasuredF32, t: MeasuredF32, x: MeasuredF32, te: Int32) throws -> Naca5ReflexSurfaceResultF32 {
    var out = rm_aero_basic_naca5_reflex_surface_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca5_reflex_surface_f32_u(designation, rm_measured_f32(value: designCl.value, std_dev: designCl.stdDev), rm_measured_f32(value: t.value, std_dev: t.stdDev), rm_measured_f32(value: x.value, std_dev: x.stdDev), te, &out, &detail)
    try check(code, detail)
    return Naca5ReflexSurfaceResultF32(out)
}

/// Measured call of `naca6_mean_line_g_h` (2 outputs: g, h; input a).
/// C function: `rm_aero_basic_naca6_mean_line_g_h_u`.
public func naca6MeanLineGH(a: Measured) throws -> Naca6MeanLineGHResult {
    var out = rm_aero_basic_naca6_mean_line_g_h_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca6_mean_line_g_h_u(rm_measured(value: a.value, std_dev: a.stdDev), &out, &detail)
    try check(code, detail)
    return Naca6MeanLineGHResult(out)
}

/// Measured call of `naca6_mean_line_g_h` (2 outputs: g, h; input a).
/// C function: `rm_aero_basic_naca6_mean_line_g_h_f32_u`.
public func naca6MeanLineGH(a: MeasuredF32) throws -> Naca6MeanLineGHResultF32 {
    var out = rm_aero_basic_naca6_mean_line_g_h_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca6_mean_line_g_h_f32_u(rm_measured_f32(value: a.value, std_dev: a.stdDev), &out, &detail)
    try check(code, detail)
    return Naca6MeanLineGHResultF32(out)
}

/// Measured call of `naca6_mean_line` (2 outputs: yc, slope; inputs a, `design_cl`, x).
/// C function: `rm_aero_basic_naca6_mean_line_u`.
public func naca6MeanLine(a: Measured, designCl: Measured, x: Measured) throws -> Naca6MeanLineResult {
    var out = rm_aero_basic_naca6_mean_line_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca6_mean_line_u(rm_measured(value: a.value, std_dev: a.stdDev), rm_measured(value: designCl.value, std_dev: designCl.stdDev), rm_measured(value: x.value, std_dev: x.stdDev), &out, &detail)
    try check(code, detail)
    return Naca6MeanLineResult(out)
}

/// Measured call of `naca6_mean_line` (2 outputs: yc, slope; inputs a, `design_cl`, x).
/// C function: `rm_aero_basic_naca6_mean_line_f32_u`.
public func naca6MeanLine(a: MeasuredF32, designCl: MeasuredF32, x: MeasuredF32) throws -> Naca6MeanLineResultF32 {
    var out = rm_aero_basic_naca6_mean_line_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_naca6_mean_line_f32_u(rm_measured_f32(value: a.value, std_dev: a.stdDev), rm_measured_f32(value: designCl.value, std_dev: designCl.stdDev), rm_measured_f32(value: x.value, std_dev: x.stdDev), &out, &detail)
    try check(code, detail)
    return Naca6MeanLineResultF32(out)
}

/// Measured call of `thin_naca4` (4 outputs: `alpha_l0`, cl, `cm_le`, `cm_c4`; inputs m, p, alpha).
/// C function: `rm_aero_basic_thin_naca4_u`.
public func thinNaca4(m: Measured, p: Measured, alpha: Measured) throws -> ThinNaca4Result {
    var out = rm_aero_basic_thin_naca4_result()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_thin_naca4_u(rm_measured(value: m.value, std_dev: m.stdDev), rm_measured(value: p.value, std_dev: p.stdDev), rm_measured(value: alpha.value, std_dev: alpha.stdDev), &out, &detail)
    try check(code, detail)
    return ThinNaca4Result(out)
}

/// Measured call of `thin_naca4` (4 outputs: `alpha_l0`, cl, `cm_le`, `cm_c4`; inputs m, p, alpha).
/// C function: `rm_aero_basic_thin_naca4_f32_u`.
public func thinNaca4(m: MeasuredF32, p: MeasuredF32, alpha: MeasuredF32) throws -> ThinNaca4ResultF32 {
    var out = rm_aero_basic_thin_naca4_result_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_thin_naca4_f32_u(rm_measured_f32(value: m.value, std_dev: m.stdDev), rm_measured_f32(value: p.value, std_dev: p.stdDev), rm_measured_f32(value: alpha.value, std_dev: alpha.stdDev), &out, &detail)
    try check(code, detail)
    return ThinNaca4ResultF32(out)
}

/// Measured call of `mach_from_impact_pressure` (1 output; inputs qc, `static_pressure`).
/// C function: `rm_aero_basic_mach_from_impact_pressure_u`.
public func machFromImpactPressure(qc: Measured, staticPressure: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_mach_from_impact_pressure_u(rm_measured(value: qc.value, std_dev: qc.stdDev), rm_measured(value: staticPressure.value, std_dev: staticPressure.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `mach_from_impact_pressure` (1 output; inputs qc, `static_pressure`).
/// C function: `rm_aero_basic_mach_from_impact_pressure_f32_u`.
public func machFromImpactPressure(qc: MeasuredF32, staticPressure: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_mach_from_impact_pressure_f32_u(rm_measured_f32(value: qc.value, std_dev: qc.stdDev), rm_measured_f32(value: staticPressure.value, std_dev: staticPressure.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `cas_from_mach` (1 output; inputs mach, `static_pressure`).
/// C function: `rm_aero_basic_cas_from_mach_u`.
public func casFromMach(mach: Measured, staticPressure: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_cas_from_mach_u(rm_measured(value: mach.value, std_dev: mach.stdDev), rm_measured(value: staticPressure.value, std_dev: staticPressure.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `cas_from_mach` (1 output; inputs mach, `static_pressure`).
/// C function: `rm_aero_basic_cas_from_mach_f32_u`.
public func casFromMach(mach: MeasuredF32, staticPressure: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_cas_from_mach_f32_u(rm_measured_f32(value: mach.value, std_dev: mach.stdDev), rm_measured_f32(value: staticPressure.value, std_dev: staticPressure.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `tas_from_cas` (1 output; inputs cas, `static_pressure`, temperature).
/// C function: `rm_aero_basic_tas_from_cas_u`.
public func tasFromCas(cas: Measured, staticPressure: Measured, temperature: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_tas_from_cas_u(rm_measured(value: cas.value, std_dev: cas.stdDev), rm_measured(value: staticPressure.value, std_dev: staticPressure.stdDev), rm_measured(value: temperature.value, std_dev: temperature.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `tas_from_cas` (1 output; inputs cas, `static_pressure`, temperature).
/// C function: `rm_aero_basic_tas_from_cas_f32_u`.
public func tasFromCas(cas: MeasuredF32, staticPressure: MeasuredF32, temperature: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_tas_from_cas_f32_u(rm_measured_f32(value: cas.value, std_dev: cas.stdDev), rm_measured_f32(value: staticPressure.value, std_dev: staticPressure.stdDev), rm_measured_f32(value: temperature.value, std_dev: temperature.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Measured call of `total_temperature` (1 output; inputs `static_temperature`, mach, `recovery_factor`).
/// C function: `rm_aero_basic_total_temperature_u`.
public func totalTemperature(staticTemperature: Measured, mach: Measured, recoveryFactor: Measured) throws -> MeasuredOut {
    var out = rm_measured_out()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_total_temperature_u(rm_measured(value: staticTemperature.value, std_dev: staticTemperature.stdDev), rm_measured(value: mach.value, std_dev: mach.stdDev), rm_measured(value: recoveryFactor.value, std_dev: recoveryFactor.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOut(out)
}

/// Measured call of `total_temperature` (1 output; inputs `static_temperature`, mach, `recovery_factor`).
/// C function: `rm_aero_basic_total_temperature_f32_u`.
public func totalTemperature(staticTemperature: MeasuredF32, mach: MeasuredF32, recoveryFactor: MeasuredF32) throws -> MeasuredOutF32 {
    var out = rm_measured_out_f32()
    var detail = RmAerobasicErrorDetail()
    let code = rm_aero_basic_total_temperature_f32_u(rm_measured_f32(value: staticTemperature.value, std_dev: staticTemperature.stdDev), rm_measured_f32(value: mach.value, std_dev: mach.stdDev), rm_measured_f32(value: recoveryFactor.value, std_dev: recoveryFactor.stdDev), &out, &detail)
    try check(code, detail)
    return MeasuredOutF32(out)
}

/// Propagates uncertainty through `thwaites_l_cb` (1 output).
/// C function: `rm_aerobasic_thwaites_l_cb_propagate`.

public func thwaitesLCbPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_thwaites_l_cb_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_thwaites_l_cb_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `thwaites_l_cb` (1 output).
/// C function: `rm_aerobasic_thwaites_l_cb_propagate_f32`.

public func thwaitesLCbPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_thwaites_l_cb_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_thwaites_l_cb_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `thwaites_h_cb` (1 output).
/// C function: `rm_aerobasic_thwaites_h_cb_propagate`.

public func thwaitesHCbPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_thwaites_h_cb_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_thwaites_h_cb_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `thwaites_h_cb` (1 output).
/// C function: `rm_aerobasic_thwaites_h_cb_propagate_f32`.

public func thwaitesHCbPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_thwaites_h_cb_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_thwaites_h_cb_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `kp_delta_star_ratio` (1 output).
/// C function: `rm_aerobasic_kp_delta_star_ratio_propagate`.

public func kpDeltaStarRatioPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_kp_delta_star_ratio_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_kp_delta_star_ratio_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `kp_delta_star_ratio` (1 output).
/// C function: `rm_aerobasic_kp_delta_star_ratio_propagate_f32`.

public func kpDeltaStarRatioPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_kp_delta_star_ratio_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_kp_delta_star_ratio_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `kp_theta_ratio` (1 output).
/// C function: `rm_aerobasic_kp_theta_ratio_propagate`.

public func kpThetaRatioPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_kp_theta_ratio_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_kp_theta_ratio_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `kp_theta_ratio` (1 output).
/// C function: `rm_aerobasic_kp_theta_ratio_propagate_f32`.

public func kpThetaRatioPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_kp_theta_ratio_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_kp_theta_ratio_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `kp_wall_shear_parameter` (1 output).
/// C function: `rm_aerobasic_kp_wall_shear_parameter_propagate`.

public func kpWallShearParameterPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_kp_wall_shear_parameter_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_kp_wall_shear_parameter_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `kp_wall_shear_parameter` (1 output).
/// C function: `rm_aerobasic_kp_wall_shear_parameter_propagate_f32`.

public func kpWallShearParameterPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_kp_wall_shear_parameter_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_kp_wall_shear_parameter_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `head_h1_cb` (1 output).
/// C function: `rm_aerobasic_head_h1_cb_propagate`.

public func headH1CbPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_head_h1_cb_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_head_h1_cb_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `head_h1_cb` (1 output).
/// C function: `rm_aerobasic_head_h1_cb_propagate_f32`.

public func headH1CbPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_head_h1_cb_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_head_h1_cb_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `head_entrainment_f_cb` (1 output).
/// C function: `rm_aerobasic_head_entrainment_f_cb_propagate`.

public func headEntrainmentFCbPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_head_entrainment_f_cb_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_head_entrainment_f_cb_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `head_entrainment_f_cb` (1 output).
/// C function: `rm_aerobasic_head_entrainment_f_cb_propagate_f32`.

public func headEntrainmentFCbPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 1)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_head_entrainment_f_cb_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_head_entrainment_f_cb_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `ludwieg_tillmann_cf` (1 output; inputs h, `re_theta`).
/// C function: `rm_aerobasic_ludwieg_tillmann_cf_propagate`.

public func ludwiegTillmannCfPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_ludwieg_tillmann_cf_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_ludwieg_tillmann_cf_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `ludwieg_tillmann_cf` (1 output; inputs h, `re_theta`).
/// C function: `rm_aerobasic_ludwieg_tillmann_cf_propagate_f32`.

public func ludwiegTillmannCfPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_ludwieg_tillmann_cf_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_ludwieg_tillmann_cf_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `thwaites_lambda` (1 output; inputs theta, nu, dudx).
/// C function: `rm_aerobasic_thwaites_lambda_propagate`.

public func thwaitesLambdaPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_thwaites_lambda_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_thwaites_lambda_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `thwaites_lambda` (1 output; inputs theta, nu, dudx).
/// C function: `rm_aerobasic_thwaites_lambda_propagate_f32`.

public func thwaitesLambdaPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_thwaites_lambda_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_thwaites_lambda_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `joukowski_cp` (1 output; inputs mux, muy, alpha, theta).
/// C function: `rm_aerobasic_joukowski_cp_propagate`.

public func joukowskiCpPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 4)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_joukowski_cp_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_joukowski_cp_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 4)
}

/// Propagates uncertainty through `joukowski_cp` (1 output; inputs mux, muy, alpha, theta).
/// C function: `rm_aerobasic_joukowski_cp_propagate_f32`.

public func joukowskiCpPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 4)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_joukowski_cp_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_joukowski_cp_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 4)
}

/// Propagates uncertainty through `thin_naca4_fourier` (1 output; inputs m, p; exact n).
/// C function: `rm_aerobasic_thin_naca4_fourier_propagate`.

public func thinNaca4FourierPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil, n: UInt32) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_thin_naca4_fourier_propagate(values, stdDevs, correlation, n, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_thin_naca4_fourier_propagate(values, stdDevs, nil, n, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `thin_naca4_fourier` (1 output; inputs m, p; exact n).
/// C function: `rm_aerobasic_thin_naca4_fourier_propagate_f32`.

public func thinNaca4FourierPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil, n: UInt32) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_thin_naca4_fourier_propagate_f32(values, stdDevs, correlation, n, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_thin_naca4_fourier_propagate_f32(values, stdDevs, nil, n, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `naca4_thickness` (1 output; inputs t, x; exact te).
/// C function: `rm_aerobasic_naca4_thickness_propagate`.

public func naca4ThicknessPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil, te: Int32) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca4_thickness_propagate(values, stdDevs, correlation, te, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca4_thickness_propagate(values, stdDevs, nil, te, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `naca4_thickness` (1 output; inputs t, x; exact te).
/// C function: `rm_aerobasic_naca4_thickness_propagate_f32`.

public func naca4ThicknessPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil, te: Int32) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca4_thickness_propagate_f32(values, stdDevs, correlation, te, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca4_thickness_propagate_f32(values, stdDevs, nil, te, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `naca4_camber` (2 outputs: yc, slope; inputs m, p, x).
/// C function: `rm_aerobasic_naca4_camber_propagate`.

public func naca4CamberPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 2)
    var grad = [Double](repeating: 0, count: 6)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca4_camber_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca4_camber_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `naca4_camber` (2 outputs: yc, slope; inputs m, p, x).
/// C function: `rm_aerobasic_naca4_camber_propagate_f32`.

public func naca4CamberPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 2)
    var grad = [Float](repeating: 0, count: 6)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca4_camber_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca4_camber_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `naca4_surface` (4 outputs: xu, yu, xl, yl; inputs m, p, t, x; exact te).
/// C function: `rm_aerobasic_naca4_surface_propagate`.

public func naca4SurfacePropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil, te: Int32) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 4)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 4)
    var grad = [Double](repeating: 0, count: 16)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca4_surface_propagate(values, stdDevs, correlation, te, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca4_surface_propagate(values, stdDevs, nil, te, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 4)
}

/// Propagates uncertainty through `naca4_surface` (4 outputs: xu, yu, xl, yl; inputs m, p, t, x; exact te).
/// C function: `rm_aerobasic_naca4_surface_propagate_f32`.

public func naca4SurfacePropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil, te: Int32) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 4)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 4)
    var grad = [Float](repeating: 0, count: 16)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca4_surface_propagate_f32(values, stdDevs, correlation, te, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca4_surface_propagate_f32(values, stdDevs, nil, te, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 4)
}

/// Propagates uncertainty through `naca4_thickness_max` (2 outputs: x, y; input t; exact te; corr is ignored).
/// C function: `rm_aerobasic_naca4_thickness_max_propagate`.

public func naca4ThicknessMaxPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil, te: Int32) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 2)
    var grad = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca4_thickness_max_propagate(values, stdDevs, correlation, te, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca4_thickness_max_propagate(values, stdDevs, nil, te, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `naca4_thickness_max` (2 outputs: x, y; input t; exact te; corr is ignored).
/// C function: `rm_aerobasic_naca4_thickness_max_propagate_f32`.

public func naca4ThicknessMaxPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil, te: Int32) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 2)
    var grad = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca4_thickness_max_propagate_f32(values, stdDevs, correlation, te, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca4_thickness_max_propagate_f32(values, stdDevs, nil, te, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `joukowski_point` (2 outputs: x, y; inputs mux, muy, theta).
/// C function: `rm_aerobasic_joukowski_point_propagate`.

public func joukowskiPointPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 2)
    var grad = [Double](repeating: 0, count: 6)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_joukowski_point_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_joukowski_point_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `joukowski_point` (2 outputs: x, y; inputs mux, muy, theta).
/// C function: `rm_aerobasic_joukowski_point_propagate_f32`.

public func joukowskiPointPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 2)
    var grad = [Float](repeating: 0, count: 6)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_joukowski_point_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_joukowski_point_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `joukowski_lift` (3 outputs: cl, chord, gamma; inputs mux, muy, alpha).
/// C function: `rm_aerobasic_joukowski_lift_propagate`.

public func joukowskiLiftPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 3)
    var grad = [Double](repeating: 0, count: 9)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_joukowski_lift_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_joukowski_lift_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `joukowski_lift` (3 outputs: cl, chord, gamma; inputs mux, muy, alpha).
/// C function: `rm_aerobasic_joukowski_lift_propagate_f32`.

public func joukowskiLiftPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 3)
    var grad = [Float](repeating: 0, count: 9)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_joukowski_lift_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_joukowski_lift_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `elliptic_wing` (2 outputs: cl, cdi; inputs `aspect_ratio`, a0, alpha).
/// C function: `rm_aerobasic_elliptic_wing_propagate`.

public func ellipticWingPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 2)
    var grad = [Double](repeating: 0, count: 6)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_elliptic_wing_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_elliptic_wing_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `elliptic_wing` (2 outputs: cl, cdi; inputs `aspect_ratio`, a0, alpha).
/// C function: `rm_aerobasic_elliptic_wing_propagate_f32`.

public func ellipticWingPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 2)
    var grad = [Float](repeating: 0, count: 6)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_elliptic_wing_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_elliptic_wing_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `naca5_constants` (2 outputs: m, k1; inputs `design_cl`, p).
/// C function: `rm_aerobasic_naca5_constants_propagate`.

public func naca5ConstantsPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 2)
    var grad = [Double](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca5_constants_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca5_constants_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `naca5_constants` (2 outputs: m, k1; inputs `design_cl`, p).
/// C function: `rm_aerobasic_naca5_constants_propagate_f32`.

public func naca5ConstantsPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 2)
    var grad = [Float](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca5_constants_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca5_constants_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `naca5_camber` (2 outputs: yc, slope; inputs `design_cl`, p, x).
/// C function: `rm_aerobasic_naca5_camber_propagate`.

public func naca5CamberPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 2)
    var grad = [Double](repeating: 0, count: 6)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca5_camber_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca5_camber_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `naca5_camber` (2 outputs: yc, slope; inputs `design_cl`, p, x).
/// C function: `rm_aerobasic_naca5_camber_propagate_f32`.

public func naca5CamberPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 2)
    var grad = [Float](repeating: 0, count: 6)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca5_camber_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca5_camber_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `naca5_surface` (4 outputs: xu, yu, xl, yl; inputs `design_cl`, p, t, x; exact te).
/// C function: `rm_aerobasic_naca5_surface_propagate`.

public func naca5SurfacePropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil, te: Int32) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 4)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 4)
    var grad = [Double](repeating: 0, count: 16)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca5_surface_propagate(values, stdDevs, correlation, te, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca5_surface_propagate(values, stdDevs, nil, te, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 4)
}

/// Propagates uncertainty through `naca5_surface` (4 outputs: xu, yu, xl, yl; inputs `design_cl`, p, t, x; exact te).
/// C function: `rm_aerobasic_naca5_surface_propagate_f32`.

public func naca5SurfacePropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil, te: Int32) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 4)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 4)
    var grad = [Float](repeating: 0, count: 16)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca5_surface_propagate_f32(values, stdDevs, correlation, te, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca5_surface_propagate_f32(values, stdDevs, nil, te, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 4)
}

/// Propagates uncertainty through `naca5_reflex_camber` (2 outputs: yc, slope; exact designation; inputs `design_cl`, x).
/// C function: `rm_aerobasic_naca5_reflex_camber_propagate`.

public func naca5ReflexCamberPropagate(designation: Int32, values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 2)
    var grad = [Double](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca5_reflex_camber_propagate(designation, values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca5_reflex_camber_propagate(designation, values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `naca5_reflex_camber` (2 outputs: yc, slope; exact designation; inputs `design_cl`, x).
/// C function: `rm_aerobasic_naca5_reflex_camber_propagate_f32`.

public func naca5ReflexCamberPropagate(designation: Int32, values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 2)
    var grad = [Float](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca5_reflex_camber_propagate_f32(designation, values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca5_reflex_camber_propagate_f32(designation, values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `naca5_reflex_surface` (4 outputs: xu, yu, xl, yl; exact designation; inputs `design_cl`, t, x; exact te).
/// C function: `rm_aerobasic_naca5_reflex_surface_propagate`.

public func naca5ReflexSurfacePropagate(designation: Int32, values: [Double], stdDevs: [Double], correlation: [Double]? = nil, te: Int32) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 4)
    var grad = [Double](repeating: 0, count: 12)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca5_reflex_surface_propagate(designation, values, stdDevs, correlation, te, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca5_reflex_surface_propagate(designation, values, stdDevs, nil, te, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `naca5_reflex_surface` (4 outputs: xu, yu, xl, yl; exact designation; inputs `design_cl`, t, x; exact te).
/// C function: `rm_aerobasic_naca5_reflex_surface_propagate_f32`.

public func naca5ReflexSurfacePropagate(designation: Int32, values: [Float], stdDevs: [Float], correlation: [Float]? = nil, te: Int32) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 4)
    var grad = [Float](repeating: 0, count: 12)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca5_reflex_surface_propagate_f32(designation, values, stdDevs, correlation, te, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca5_reflex_surface_propagate_f32(designation, values, stdDevs, nil, te, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `naca6_mean_line_g_h` (2 outputs: g, h; input a).
/// C function: `rm_aerobasic_naca6_mean_line_g_h_propagate`.

public func naca6MeanLineGHPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 2)
    var grad = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca6_mean_line_g_h_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca6_mean_line_g_h_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `naca6_mean_line_g_h` (2 outputs: g, h; input a).
/// C function: `rm_aerobasic_naca6_mean_line_g_h_propagate_f32`.

public func naca6MeanLineGHPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 1)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 2)
    var grad = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca6_mean_line_g_h_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca6_mean_line_g_h_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 1)
}

/// Propagates uncertainty through `naca6_mean_line` (2 outputs: yc, slope; inputs a, `design_cl`, x).
/// C function: `rm_aerobasic_naca6_mean_line_propagate`.

public func naca6MeanLinePropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 2)
    var grad = [Double](repeating: 0, count: 6)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca6_mean_line_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca6_mean_line_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `naca6_mean_line` (2 outputs: yc, slope; inputs a, `design_cl`, x).
/// C function: `rm_aerobasic_naca6_mean_line_propagate_f32`.

public func naca6MeanLinePropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 2)
    var grad = [Float](repeating: 0, count: 6)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_naca6_mean_line_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_naca6_mean_line_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `thin_naca4` (4 outputs: `alpha_l0`, cl, `cm_le`, `cm_c4`; inputs m, p, alpha).
/// C function: `rm_aerobasic_thin_naca4_propagate`.

public func thinNaca4Propagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 4)
    var grad = [Double](repeating: 0, count: 12)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_thin_naca4_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_thin_naca4_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `thin_naca4` (4 outputs: `alpha_l0`, cl, `cm_le`, `cm_c4`; inputs m, p, alpha).
/// C function: `rm_aerobasic_thin_naca4_propagate_f32`.

public func thinNaca4Propagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 4)
    var grad = [Float](repeating: 0, count: 12)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_thin_naca4_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_thin_naca4_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `mach_from_impact_pressure` (1 output; inputs qc, `static_pressure`).
/// C function: `rm_aerobasic_mach_from_impact_pressure_propagate`.

public func machFromImpactPressurePropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_mach_from_impact_pressure_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_mach_from_impact_pressure_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `mach_from_impact_pressure` (1 output; inputs qc, `static_pressure`).
/// C function: `rm_aerobasic_mach_from_impact_pressure_propagate_f32`.

public func machFromImpactPressurePropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_mach_from_impact_pressure_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_mach_from_impact_pressure_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `cas_from_mach` (1 output; inputs mach, `static_pressure`).
/// C function: `rm_aerobasic_cas_from_mach_propagate`.

public func casFromMachPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_cas_from_mach_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_cas_from_mach_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `cas_from_mach` (1 output; inputs mach, `static_pressure`).
/// C function: `rm_aerobasic_cas_from_mach_propagate_f32`.

public func casFromMachPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 2)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_cas_from_mach_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_cas_from_mach_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 2)
}

/// Propagates uncertainty through `tas_from_cas` (1 output; inputs cas, `static_pressure`, temperature).
/// C function: `rm_aerobasic_tas_from_cas_propagate`.

public func tasFromCasPropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_tas_from_cas_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_tas_from_cas_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `tas_from_cas` (1 output; inputs cas, `static_pressure`, temperature).
/// C function: `rm_aerobasic_tas_from_cas_propagate_f32`.

public func tasFromCasPropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_tas_from_cas_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_tas_from_cas_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `total_temperature` (1 output; inputs `static_temperature`, mach, `recovery_factor`).
/// C function: `rm_aerobasic_total_temperature_propagate`.

public func totalTemperaturePropagate(values: [Double], stdDevs: [Double], correlation: [Double]? = nil) throws -> PropagateResult {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out](repeating: rm_measured_out(), count: 1)
    var grad = [Double](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_total_temperature_propagate(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_total_temperature_propagate(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResult(outputs: out.map { MeasuredOut($0) }, gradient: grad, inputs: 3)
}

/// Propagates uncertainty through `total_temperature` (1 output; inputs `static_temperature`, mach, `recovery_factor`).
/// C function: `rm_aerobasic_total_temperature_propagate_f32`.

public func totalTemperaturePropagate(values: [Float], stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagateResultF32 {
    try checkPropagate(values.count, stdDevs.count, correlation?.count, inputs: 3)
    var out = [rm_measured_out_f32](repeating: rm_measured_out_f32(), count: 1)
    var grad = [Float](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code: Int32
    if let correlation {
        code = rm_aerobasic_total_temperature_propagate_f32(values, stdDevs, correlation, &out, &grad, &detail)
    } else {
        code = rm_aerobasic_total_temperature_propagate_f32(values, stdDevs, nil, &out, &grad, &detail)
    }
    try check(code, detail)
    return PropagateResultF32(outputs: out.map { MeasuredOutF32($0) }, gradient: grad, inputs: 3)
}
