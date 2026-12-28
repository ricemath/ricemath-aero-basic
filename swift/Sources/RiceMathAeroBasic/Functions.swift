// DO NOT EDIT: written by tools/gen_swift.py from the C headers.

import CRiceMathAeroBasic

/// Writes the half thickness at x to out (1 value).
/// C function: `rm_aerobasic_naca4_thickness`.
public func naca4Thickness(t: Double, x: Double, te: Int32) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_thickness(t, x, te, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the half thickness at x to out (1 value).
/// C function: `rm_aerobasic_naca4_thickness_f32`.
public func naca4Thickness(t: Float, x: Float, te: Int32) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_thickness_f32(t, x, te, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes camber and slope at x to out (2 values).
/// C function: `rm_aerobasic_naca4_camber`.
public func naca4Camber(m: Double, p: Double, x: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_camber(m, p, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes camber and slope at x to out (2 values).
/// C function: `rm_aerobasic_naca4_camber_f32`.
public func naca4Camber(m: Float, p: Float, x: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_camber_f32(m, p, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes xu, yu, xl, yl at x to out (4 values).
/// C function: `rm_aerobasic_naca4_surface`.
public func naca4Surface(m: Double, p: Double, t: Double, x: Double, te: Int32) throws -> [Double] {
    var out = [Double](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_surface(m, p, t, x, te, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes xu, yu, xl, yl at x to out (4 values).
/// C function: `rm_aerobasic_naca4_surface_f32`.
public func naca4Surface(m: Float, p: Float, t: Float, x: Float, te: Int32) throws -> [Float] {
    var out = [Float](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_surface_f32(m, p, t, x, te, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the x and value of the maximum thickness to out (2 values).
/// C function: `rm_aerobasic_naca4_thickness_max`.
public func naca4ThicknessMax(t: Double, te: Int32) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_thickness_max(t, te, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the x and value of the maximum thickness to out (2 values).
/// C function: `rm_aerobasic_naca4_thickness_max_f32`.
public func naca4ThicknessMax(t: Float, te: Int32) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_thickness_max_f32(t, te, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the x and y of the mapped point to out (2 values).
/// C function: `rm_aerobasic_joukowski_point`.
public func joukowskiPoint(mux: Double, muy: Double, theta: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_joukowski_point(mux, muy, theta, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the x and y of the mapped point to out (2 values).
/// C function: `rm_aerobasic_joukowski_point_f32`.
public func joukowskiPoint(mux: Float, muy: Float, theta: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_joukowski_point_f32(mux, muy, theta, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the lift values to out (3 values).
/// C function: `rm_aerobasic_joukowski_lift`.
public func joukowskiLift(mux: Double, muy: Double, alpha: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_joukowski_lift(mux, muy, alpha, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the lift values to out (3 values).
/// C function: `rm_aerobasic_joukowski_lift_f32`.
public func joukowskiLift(mux: Float, muy: Float, alpha: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_joukowski_lift_f32(mux, muy, alpha, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the pressure coefficient to out (1 value).
/// C function: `rm_aerobasic_joukowski_cp`.
public func joukowskiCp(mux: Double, muy: Double, alpha: Double, theta: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_joukowski_cp(mux, muy, alpha, theta, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the pressure coefficient to out (1 value).
/// C function: `rm_aerobasic_joukowski_cp_f32`.
public func joukowskiCp(mux: Float, muy: Float, alpha: Float, theta: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_joukowski_cp_f32(mux, muy, alpha, theta, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the elliptic-wing results to out (2 values).
/// C function: `rm_aerobasic_elliptic_wing`.
public func ellipticWing(aspectRatio: Double, a0: Double, alpha: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_elliptic_wing(aspectRatio, a0, alpha, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the elliptic-wing results to out (2 values).
/// C function: `rm_aerobasic_elliptic_wing_f32`.
public func ellipticWing(aspectRatio: Float, a0: Float, alpha: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_elliptic_wing_f32(aspectRatio, a0, alpha, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the two NACA 5-digit constants to out (2 values).
/// C function: `rm_aerobasic_naca5_constants`.
public func naca5Constants(designCl: Double, p: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_constants(designCl, p, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the two NACA 5-digit constants to out (2 values).
/// C function: `rm_aerobasic_naca5_constants_f32`.
public func naca5Constants(designCl: Float, p: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_constants_f32(designCl, p, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes camber and slope at x to out (2 values).
/// C function: `rm_aerobasic_naca5_camber`.
public func naca5Camber(designCl: Double, p: Double, x: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_camber(designCl, p, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes camber and slope at x to out (2 values).
/// C function: `rm_aerobasic_naca5_camber_f32`.
public func naca5Camber(designCl: Float, p: Float, x: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_camber_f32(designCl, p, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes xu, yu, xl, yl at x to out (4 values).
/// C function: `rm_aerobasic_naca5_surface`.
public func naca5Surface(designCl: Double, p: Double, t: Double, x: Double, te: Int32) throws -> [Double] {
    var out = [Double](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_surface(designCl, p, t, x, te, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes xu, yu, xl, yl at x to out (4 values).
/// C function: `rm_aerobasic_naca5_surface_f32`.
public func naca5Surface(designCl: Float, p: Float, t: Float, x: Float, te: Int32) throws -> [Float] {
    var out = [Float](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_surface_f32(designCl, p, t, x, te, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes m, k1 and k2/k1 of a reflexed NACA 5-digit mean line to out (3 values).
/// C function: `rm_aerobasic_naca5_reflex_constants`.
public func naca5ReflexConstants(designation: Int32) throws -> [Double] {
    var out = [Double](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_reflex_constants(designation, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes m, k1 and k2/k1 of a reflexed NACA 5-digit mean line to out (3 values).
/// C function: `rm_aerobasic_naca5_reflex_constants_f32`.
public func naca5ReflexConstantsF32(designation: Int32) throws -> [Float] {
    var out = [Float](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_reflex_constants_f32(designation, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes camber and slope of a reflexed NACA 5-digit mean line at x to out (2 values).
/// C function: `rm_aerobasic_naca5_reflex_camber`.
public func naca5ReflexCamber(designation: Int32, designCl: Double, x: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_reflex_camber(designation, designCl, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes camber and slope of a reflexed NACA 5-digit mean line at x to out (2 values).
/// C function: `rm_aerobasic_naca5_reflex_camber_f32`.
public func naca5ReflexCamber(designation: Int32, designCl: Float, x: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_reflex_camber_f32(designation, designCl, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes xu, yu, xl, yl of a reflexed NACA 5-digit section at x to out (4 values).
/// C function: `rm_aerobasic_naca5_reflex_surface`.
public func naca5ReflexSurface(designation: Int32, designCl: Double, t: Double, x: Double, te: Int32) throws -> [Double] {
    var out = [Double](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_reflex_surface(designation, designCl, t, x, te, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes xu, yu, xl, yl of a reflexed NACA 5-digit section at x to out (4 values).
/// C function: `rm_aerobasic_naca5_reflex_surface_f32`.
public func naca5ReflexSurface(designation: Int32, designCl: Float, t: Float, x: Float, te: Int32) throws -> [Float] {
    var out = [Float](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca5_reflex_surface_f32(designation, designCl, t, x, te, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes yc and slope of a NACA 6-series mean line at x to out (2 values).
/// C function: `rm_aerobasic_naca6_mean_line`.
public func naca6MeanLine(a: Double, designCl: Double, x: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_mean_line(a, designCl, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes yc and slope of a NACA 6-series mean line at x to out (2 values).
/// C function: `rm_aerobasic_naca6_mean_line_f32`.
public func naca6MeanLine(a: Float, designCl: Float, x: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_mean_line_f32(a, designCl, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes g and h of a NACA 6-series mean line to out (2 values).
/// C function: `rm_aerobasic_naca6_mean_line_g_h`.
public func naca6MeanLineGH(a: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_mean_line_g_h(a, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes g and h of a NACA 6-series mean line to out (2 values).
/// C function: `rm_aerobasic_naca6_mean_line_g_h_f32`.
public func naca6MeanLineGH(a: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_mean_line_g_h_f32(a, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the half thickness and slope of a NACA 6-series section at x to out (2 values); family is 63, 64, 65 or 66.
/// C function: `rm_aerobasic_naca6_thickness`.
public func naca6Thickness(family: Int32, t: Double, x: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_thickness(family, t, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the half thickness and slope of a NACA 6-series section at x to out (2 values); family is 63, 64, 65 or 66.
/// C function: `rm_aerobasic_naca6_thickness_f32`.
public func naca6Thickness(family: Int32, t: Float, x: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_thickness_f32(family, t, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes x of the maximum thickness of a NACA 6-series family at t = 0.12 to out (1 value).
/// C function: `rm_aerobasic_naca6_thickness_max`.
public func naca6ThicknessMax(family: Int32) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_thickness_max(family, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes x of the maximum thickness of a NACA 6-series family at t = 0.12 to out (1 value).
/// C function: `rm_aerobasic_naca6_thickness_max_f32`.
public func naca6ThicknessMaxF32(family: Int32) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_thickness_max_f32(family, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the leading edge radius of a NACA 6-series section to out (1 value).
/// C function: `rm_aerobasic_naca6_leading_edge_radius`.
public func naca6LeadingEdgeRadius(family: Int32, t: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_leading_edge_radius(family, t, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the leading edge radius of a NACA 6-series section to out (1 value).
/// C function: `rm_aerobasic_naca6_leading_edge_radius_f32`.
public func naca6LeadingEdgeRadius(family: Int32, t: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_leading_edge_radius_f32(family, t, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes xu, yu, xl, yl of a NACA 6-series section at x to out (4 values).
/// C function: `rm_aerobasic_naca6_surface`.
public func naca6Surface(family: Int32, t: Double, a: Double, designCl: Double, x: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_surface(family, t, a, designCl, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes xu, yu, xl, yl of a NACA 6-series section at x to out (4 values).
/// C function: `rm_aerobasic_naca6_surface_f32`.
public func naca6Surface(family: Int32, t: Float, a: Float, designCl: Float, x: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca6_surface_f32(family, t, a, designCl, x, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the thin-airfoil results to out (4 values).
/// C function: `rm_aerobasic_thin_naca4`.
public func thinNaca4(m: Double, p: Double, alpha: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thin_naca4(m, p, alpha, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the thin-airfoil results to out (4 values).
/// C function: `rm_aerobasic_thin_naca4_f32`.
public func thinNaca4(m: Float, p: Float, alpha: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thin_naca4_f32(m, p, alpha, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes Fourier coefficient n to out (1 value).
/// C function: `rm_aerobasic_thin_naca4_fourier`.
public func thinNaca4Fourier(m: Double, p: Double, n: UInt32) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thin_naca4_fourier(m, p, n, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes Fourier coefficient n to out (1 value).
/// C function: `rm_aerobasic_thin_naca4_fourier_f32`.
public func thinNaca4Fourier(m: Float, p: Float, n: UInt32) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thin_naca4_fourier_f32(m, p, n, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Thwaites pressure-gradient parameter to out (1 value).
/// C function: `rm_aerobasic_thwaites_lambda`.
public func thwaitesLambda(theta: Double, nu: Double, dudx: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thwaites_lambda(theta, nu, dudx, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Thwaites pressure-gradient parameter to out (1 value).
/// C function: `rm_aerobasic_thwaites_lambda_f32`.
public func thwaitesLambda(theta: Float, nu: Float, dudx: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thwaites_lambda_f32(theta, nu, dudx, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Thwaites shear correlation l to out (1 value).
/// C function: `rm_aerobasic_thwaites_l_cb`.
public func thwaitesLCb(lambda: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thwaites_l_cb(lambda, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Thwaites shear correlation l to out (1 value).
/// C function: `rm_aerobasic_thwaites_l_cb_f32`.
public func thwaitesLCb(lambda: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thwaites_l_cb_f32(lambda, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the shape factor H of the Thwaites method to out (1 value).
/// C function: `rm_aerobasic_thwaites_h_cb`.
public func thwaitesHCb(lambda: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thwaites_h_cb(lambda, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the shape factor H of the Thwaites method to out (1 value).
/// C function: `rm_aerobasic_thwaites_h_cb_f32`.
public func thwaitesHCb(lambda: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thwaites_h_cb_f32(lambda, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the displacement thickness ratio of the quartic profile to out (1 value).
/// C function: `rm_aerobasic_kp_delta_star_ratio`.
public func kpDeltaStarRatio(lambda: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_kp_delta_star_ratio(lambda, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the displacement thickness ratio of the quartic profile to out (1 value).
/// C function: `rm_aerobasic_kp_delta_star_ratio_f32`.
public func kpDeltaStarRatio(lambda: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_kp_delta_star_ratio_f32(lambda, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the momentum thickness ratio of the quartic profile to out (1 value).
/// C function: `rm_aerobasic_kp_theta_ratio`.
public func kpThetaRatio(lambda: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_kp_theta_ratio(lambda, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the momentum thickness ratio of the quartic profile to out (1 value).
/// C function: `rm_aerobasic_kp_theta_ratio_f32`.
public func kpThetaRatio(lambda: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_kp_theta_ratio_f32(lambda, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the wall shear parameter of the quartic profile to out (1 value).
/// C function: `rm_aerobasic_kp_wall_shear_parameter`.
public func kpWallShearParameter(lambda: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_kp_wall_shear_parameter(lambda, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the wall shear parameter of the quartic profile to out (1 value).
/// C function: `rm_aerobasic_kp_wall_shear_parameter_f32`.
public func kpWallShearParameter(lambda: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_kp_wall_shear_parameter_f32(lambda, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Head entrainment shape parameter H1 to out (1 value).
/// C function: `rm_aerobasic_head_h1_cb`.
public func headH1Cb(h: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_head_h1_cb(h, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Head entrainment shape parameter H1 to out (1 value).
/// C function: `rm_aerobasic_head_h1_cb_f32`.
public func headH1Cb(h: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_head_h1_cb_f32(h, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Head entrainment function F to out (1 value).
/// C function: `rm_aerobasic_head_entrainment_f_cb`.
public func headEntrainmentFCb(h1: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_head_entrainment_f_cb(h1, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Head entrainment function F to out (1 value).
/// C function: `rm_aerobasic_head_entrainment_f_cb_f32`.
public func headEntrainmentFCb(h1: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_head_entrainment_f_cb_f32(h1, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Ludwieg-Tillmann skin-friction coefficient to out (1 value).
/// C function: `rm_aerobasic_ludwieg_tillmann_cf`.
public func ludwiegTillmannCf(h: Double, reTheta: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_ludwieg_tillmann_cf(h, reTheta, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Ludwieg-Tillmann skin-friction coefficient to out (1 value).
/// C function: `rm_aerobasic_ludwieg_tillmann_cf_f32`.
public func ludwiegTillmannCf(h: Float, reTheta: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_ludwieg_tillmann_cf_f32(h, reTheta, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes temperature K, pressure Pa, density kg/m^3 and speed of sound m/s at geopotential altitude h m to out (4 values).
/// C function: `rm_aerobasic_standard_atmosphere`.
public func standardAtmosphere(h: Double) throws -> [Double] {
    var out = [Double](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_standard_atmosphere(h, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes temperature K, pressure Pa, density kg/m^3 and speed of sound m/s at geopotential altitude h m to out (4 values).
/// C function: `rm_aerobasic_standard_atmosphere_f32`.
public func standardAtmosphere(h: Float) throws -> [Float] {
    var out = [Float](repeating: 0, count: 4)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_standard_atmosphere_f32(h, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the geopotential altitude in m for geometric altitude z m and earth radius r0 m to out (1 value).
/// C function: `rm_aerobasic_geopotential_altitude`.
public func geopotentialAltitude(z: Double, r0: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_geopotential_altitude(z, r0, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the geopotential altitude in m for geometric altitude z m and earth radius r0 m to out (1 value).
/// C function: `rm_aerobasic_geopotential_altitude_f32`.
public func geopotentialAltitude(z: Float, r0: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_geopotential_altitude_f32(z, r0, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the geometric altitude in m for geopotential altitude h m and earth radius r0 m to out (1 value).
/// C function: `rm_aerobasic_geometric_altitude`.
public func geometricAltitude(h: Double, r0: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_geometric_altitude(h, r0, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the geometric altitude in m for geopotential altitude h m and earth radius r0 m to out (1 value).
/// C function: `rm_aerobasic_geometric_altitude_f32`.
public func geometricAltitude(h: Float, r0: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_geometric_altitude_f32(h, r0, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the geopotential altitude in m of the standard pressure p Pa to out (1 value).
/// C function: `rm_aerobasic_pressure_altitude`.
public func pressureAltitude(p: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_pressure_altitude(p, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the geopotential altitude in m of the standard pressure p Pa to out (1 value).
/// C function: `rm_aerobasic_pressure_altitude_f32`.
public func pressureAltitude(p: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_pressure_altitude_f32(p, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the geopotential altitude in m of the standard density rho kg/m^3 to out (1 value).
/// C function: `rm_aerobasic_density_altitude`.
public func densityAltitude(rho: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_density_altitude(rho, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the geopotential altitude in m of the standard density rho kg/m^3 to out (1 value).
/// C function: `rm_aerobasic_density_altitude_f32`.
public func densityAltitude(rho: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_density_altitude_f32(rho, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Prandtl-Glauert corrected value for an incompressible value and a Mach number to out (1 value).
/// C function: `rm_aerobasic_prandtl_glauert`.
public func prandtlGlauert(value: Double, mach: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_prandtl_glauert(value, mach, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the Prandtl-Glauert corrected value for an incompressible value and a Mach number to out (1 value).
/// C function: `rm_aerobasic_prandtl_glauert_f32`.
public func prandtlGlauert(value: Float, mach: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_prandtl_glauert_f32(value, mach, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `impact_pressure_gamma` (SI units) to out (1 value).
/// C function: `rm_aerobasic_impact_pressure_gamma`.
public func impactPressureGamma(mach: Double, staticPressure: Double, gamma: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_impact_pressure_gamma(mach, staticPressure, gamma, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `impact_pressure_gamma` (SI units) to out (1 value).
/// C function: `rm_aerobasic_impact_pressure_gamma_f32`.
public func impactPressureGamma(mach: Float, staticPressure: Float, gamma: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_impact_pressure_gamma_f32(mach, staticPressure, gamma, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `impact_pressure` (SI units) to out (1 value).
/// C function: `rm_aerobasic_impact_pressure`.
public func impactPressure(mach: Double, staticPressure: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_impact_pressure(mach, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `impact_pressure` (SI units) to out (1 value).
/// C function: `rm_aerobasic_impact_pressure_f32`.
public func impactPressure(mach: Float, staticPressure: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_impact_pressure_f32(mach, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `mach_from_impact_pressure_gamma` (SI units) to out (1 value).
/// C function: `rm_aerobasic_mach_from_impact_pressure_gamma`.
public func machFromImpactPressureGamma(qc: Double, staticPressure: Double, gamma: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_mach_from_impact_pressure_gamma(qc, staticPressure, gamma, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `mach_from_impact_pressure_gamma` (SI units) to out (1 value).
/// C function: `rm_aerobasic_mach_from_impact_pressure_gamma_f32`.
public func machFromImpactPressureGamma(qc: Float, staticPressure: Float, gamma: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_mach_from_impact_pressure_gamma_f32(qc, staticPressure, gamma, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `mach_from_impact_pressure` (SI units) to out (1 value).
/// C function: `rm_aerobasic_mach_from_impact_pressure`.
public func machFromImpactPressure(qc: Double, staticPressure: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_mach_from_impact_pressure(qc, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `mach_from_impact_pressure` (SI units) to out (1 value).
/// C function: `rm_aerobasic_mach_from_impact_pressure_f32`.
public func machFromImpactPressure(qc: Float, staticPressure: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_mach_from_impact_pressure_f32(qc, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `cas_from_mach` (SI units) to out (1 value).
/// C function: `rm_aerobasic_cas_from_mach`.
public func casFromMach(mach: Double, staticPressure: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_cas_from_mach(mach, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `cas_from_mach` (SI units) to out (1 value).
/// C function: `rm_aerobasic_cas_from_mach_f32`.
public func casFromMach(mach: Float, staticPressure: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_cas_from_mach_f32(mach, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `mach_from_cas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_mach_from_cas`.
public func machFromCas(cas: Double, staticPressure: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_mach_from_cas(cas, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `mach_from_cas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_mach_from_cas_f32`.
public func machFromCas(cas: Float, staticPressure: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_mach_from_cas_f32(cas, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `tas_from_mach` (SI units) to out (1 value).
/// C function: `rm_aerobasic_tas_from_mach`.
public func tasFromMach(mach: Double, temperature: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_tas_from_mach(mach, temperature, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `tas_from_mach` (SI units) to out (1 value).
/// C function: `rm_aerobasic_tas_from_mach_f32`.
public func tasFromMach(mach: Float, temperature: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_tas_from_mach_f32(mach, temperature, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `mach_from_tas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_mach_from_tas`.
public func machFromTas(tas: Double, temperature: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_mach_from_tas(tas, temperature, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `mach_from_tas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_mach_from_tas_f32`.
public func machFromTas(tas: Float, temperature: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_mach_from_tas_f32(tas, temperature, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `cas_from_tas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_cas_from_tas`.
public func casFromTas(tas: Double, staticPressure: Double, temperature: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_cas_from_tas(tas, staticPressure, temperature, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `cas_from_tas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_cas_from_tas_f32`.
public func casFromTas(tas: Float, staticPressure: Float, temperature: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_cas_from_tas_f32(tas, staticPressure, temperature, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `tas_from_cas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_tas_from_cas`.
public func tasFromCas(cas: Double, staticPressure: Double, temperature: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_tas_from_cas(cas, staticPressure, temperature, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `tas_from_cas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_tas_from_cas_f32`.
public func tasFromCas(cas: Float, staticPressure: Float, temperature: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_tas_from_cas_f32(cas, staticPressure, temperature, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `eas_from_mach` (SI units) to out (1 value).
/// C function: `rm_aerobasic_eas_from_mach`.
public func easFromMach(mach: Double, staticPressure: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_eas_from_mach(mach, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `eas_from_mach` (SI units) to out (1 value).
/// C function: `rm_aerobasic_eas_from_mach_f32`.
public func easFromMach(mach: Float, staticPressure: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_eas_from_mach_f32(mach, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `eas_from_tas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_eas_from_tas`.
public func easFromTas(tas: Double, density: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_eas_from_tas(tas, density, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `eas_from_tas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_eas_from_tas_f32`.
public func easFromTas(tas: Float, density: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_eas_from_tas_f32(tas, density, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `tas_from_eas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_tas_from_eas`.
public func tasFromEas(eas: Double, density: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_tas_from_eas(eas, density, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `tas_from_eas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_tas_from_eas_f32`.
public func tasFromEas(eas: Float, density: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_tas_from_eas_f32(eas, density, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `eas_from_cas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_eas_from_cas`.
public func easFromCas(cas: Double, staticPressure: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_eas_from_cas(cas, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `eas_from_cas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_eas_from_cas_f32`.
public func easFromCas(cas: Float, staticPressure: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_eas_from_cas_f32(cas, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `dynamic_pressure_gamma` (SI units) to out (1 value).
/// C function: `rm_aerobasic_dynamic_pressure_gamma`.
public func dynamicPressureGamma(mach: Double, staticPressure: Double, gamma: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_dynamic_pressure_gamma(mach, staticPressure, gamma, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `dynamic_pressure_gamma` (SI units) to out (1 value).
/// C function: `rm_aerobasic_dynamic_pressure_gamma_f32`.
public func dynamicPressureGamma(mach: Float, staticPressure: Float, gamma: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_dynamic_pressure_gamma_f32(mach, staticPressure, gamma, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `dynamic_pressure` (SI units) to out (1 value).
/// C function: `rm_aerobasic_dynamic_pressure`.
public func dynamicPressure(mach: Double, staticPressure: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_dynamic_pressure(mach, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `dynamic_pressure` (SI units) to out (1 value).
/// C function: `rm_aerobasic_dynamic_pressure_f32`.
public func dynamicPressure(mach: Float, staticPressure: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_dynamic_pressure_f32(mach, staticPressure, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `dynamic_pressure_from_tas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_dynamic_pressure_from_tas`.
public func dynamicPressureFromTas(tas: Double, density: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_dynamic_pressure_from_tas(tas, density, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `dynamic_pressure_from_tas` (SI units) to out (1 value).
/// C function: `rm_aerobasic_dynamic_pressure_from_tas_f32`.
public func dynamicPressureFromTas(tas: Float, density: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_dynamic_pressure_from_tas_f32(tas, density, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `compressibility_ratio` (SI units) to out (1 value).
/// C function: `rm_aerobasic_compressibility_ratio`.
public func compressibilityRatio(mach: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_compressibility_ratio(mach, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `compressibility_ratio` (SI units) to out (1 value).
/// C function: `rm_aerobasic_compressibility_ratio_f32`.
public func compressibilityRatio(mach: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_compressibility_ratio_f32(mach, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `total_temperature` (SI units) to out (1 value).
/// C function: `rm_aerobasic_total_temperature`.
public func totalTemperature(staticTemperature: Double, mach: Double, recoveryFactor: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_total_temperature(staticTemperature, mach, recoveryFactor, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `total_temperature` (SI units) to out (1 value).
/// C function: `rm_aerobasic_total_temperature_f32`.
public func totalTemperature(staticTemperature: Float, mach: Float, recoveryFactor: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_total_temperature_f32(staticTemperature, mach, recoveryFactor, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `static_temperature` (SI units) to out (1 value).
/// C function: `rm_aerobasic_static_temperature`.
public func staticTemperature(totalTemperature: Double, mach: Double, recoveryFactor: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_static_temperature(totalTemperature, mach, recoveryFactor, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `static_temperature` (SI units) to out (1 value).
/// C function: `rm_aerobasic_static_temperature_f32`.
public func staticTemperature(totalTemperature: Float, mach: Float, recoveryFactor: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_static_temperature_f32(totalTemperature, mach, recoveryFactor, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `knots_to_ms` (SI units) to out (1 value).
/// C function: `rm_aerobasic_knots_to_ms`.
public func knotsToMs(knots: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_knots_to_ms(knots, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `knots_to_ms` (SI units) to out (1 value).
/// C function: `rm_aerobasic_knots_to_ms_f32`.
public func knotsToMs(knots: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_knots_to_ms_f32(knots, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `feet_to_m` (SI units) to out (1 value).
/// C function: `rm_aerobasic_feet_to_m`.
public func feetToM(feet: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_feet_to_m(feet, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `feet_to_m` (SI units) to out (1 value).
/// C function: `rm_aerobasic_feet_to_m_f32`.
public func feetToM(feet: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_feet_to_m_f32(feet, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `impact_pressure_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_impact_pressure_at_altitude`.
public func impactPressureAtAltitude(mach: Double, altitude: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_impact_pressure_at_altitude(mach, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `impact_pressure_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_impact_pressure_at_altitude_f32`.
public func impactPressureAtAltitude(mach: Float, altitude: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_impact_pressure_at_altitude_f32(mach, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `cas_from_mach_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_cas_from_mach_at_altitude`.
public func casFromMachAtAltitude(mach: Double, altitude: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_cas_from_mach_at_altitude(mach, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `cas_from_mach_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_cas_from_mach_at_altitude_f32`.
public func casFromMachAtAltitude(mach: Float, altitude: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_cas_from_mach_at_altitude_f32(mach, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `mach_from_cas_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_mach_from_cas_at_altitude`.
public func machFromCasAtAltitude(cas: Double, altitude: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_mach_from_cas_at_altitude(cas, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `mach_from_cas_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_mach_from_cas_at_altitude_f32`.
public func machFromCasAtAltitude(cas: Float, altitude: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_mach_from_cas_at_altitude_f32(cas, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `tas_from_mach_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_tas_from_mach_at_altitude`.
public func tasFromMachAtAltitude(mach: Double, altitude: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_tas_from_mach_at_altitude(mach, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `tas_from_mach_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_tas_from_mach_at_altitude_f32`.
public func tasFromMachAtAltitude(mach: Float, altitude: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_tas_from_mach_at_altitude_f32(mach, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `tas_from_cas_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_tas_from_cas_at_altitude`.
public func tasFromCasAtAltitude(cas: Double, altitude: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_tas_from_cas_at_altitude(cas, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `tas_from_cas_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_tas_from_cas_at_altitude_f32`.
public func tasFromCasAtAltitude(cas: Float, altitude: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_tas_from_cas_at_altitude_f32(cas, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `cas_from_tas_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_cas_from_tas_at_altitude`.
public func casFromTasAtAltitude(tas: Double, altitude: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_cas_from_tas_at_altitude(tas, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `cas_from_tas_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_cas_from_tas_at_altitude_f32`.
public func casFromTasAtAltitude(tas: Float, altitude: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_cas_from_tas_at_altitude_f32(tas, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `eas_from_cas_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_eas_from_cas_at_altitude`.
public func easFromCasAtAltitude(cas: Double, altitude: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_eas_from_cas_at_altitude(cas, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `eas_from_cas_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_eas_from_cas_at_altitude_f32`.
public func easFromCasAtAltitude(cas: Float, altitude: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_eas_from_cas_at_altitude_f32(cas, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `dynamic_pressure_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_dynamic_pressure_at_altitude`.
public func dynamicPressureAtAltitude(mach: Double, altitude: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_dynamic_pressure_at_altitude(mach, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `dynamic_pressure_at_altitude` (SI units) to out (1 value).
/// C function: `rm_aerobasic_dynamic_pressure_at_altitude_f32`.
public func dynamicPressureAtAltitude(mach: Float, altitude: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_dynamic_pressure_at_altitude_f32(mach, altitude, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `sutherland_viscosity` (SI units) to out (1 value).
/// C function: `rm_aerobasic_sutherland_viscosity`.
public func sutherlandViscosity(t: Double, muRef: Double, tRef: Double, s: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_sutherland_viscosity(t, muRef, tRef, s, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `sutherland_viscosity` (SI units) to out (1 value).
/// C function: `rm_aerobasic_sutherland_viscosity_f32`.
public func sutherlandViscosity(t: Float, muRef: Float, tRef: Float, s: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_sutherland_viscosity_f32(t, muRef, tRef, s, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `kinematic_viscosity` (SI units) to out (1 value).
/// C function: `rm_aerobasic_kinematic_viscosity`.
public func kinematicViscosity(mu: Double, density: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_kinematic_viscosity(mu, density, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `kinematic_viscosity` (SI units) to out (1 value).
/// C function: `rm_aerobasic_kinematic_viscosity_f32`.
public func kinematicViscosity(mu: Float, density: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_kinematic_viscosity_f32(mu, density, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `reynolds_number` (SI units) to out (1 value).
/// C function: `rm_aerobasic_reynolds_number`.
public func reynoldsNumber(density: Double, speed: Double, length: Double, mu: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_reynolds_number(density, speed, length, mu, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `reynolds_number` (SI units) to out (1 value).
/// C function: `rm_aerobasic_reynolds_number_f32`.
public func reynoldsNumber(density: Float, speed: Float, length: Float, mu: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_reynolds_number_f32(density, speed, length, mu, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `reynolds_per_length` (SI units) to out (1 value).
/// C function: `rm_aerobasic_reynolds_per_length`.
public func reynoldsPerLength(mach: Double, staticPressure: Double, temperature: Double, mu: Double) throws -> Double {
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_reynolds_per_length(mach, staticPressure, temperature, mu, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the result of `reynolds_per_length` (SI units) to out (1 value).
/// C function: `rm_aerobasic_reynolds_per_length_f32`.
public func reynoldsPerLength(mach: Float, staticPressure: Float, temperature: Float, mu: Float) throws -> Float {
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_reynolds_per_length_f32(mach, staticPressure, temperature, mu, &out, &detail)
    try check(code, detail)
    return out
}
