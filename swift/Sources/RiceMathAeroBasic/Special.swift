// DO NOT EDIT: written by tools/gen_swift.py from the C headers.

import CRiceMathAeroBasic


/// Result of `hessSmith`: three values and the pressure coefficient of each panel.
public struct HessSmithResult: Sendable {
    public let values: [Double]
    public let pressureCoefficients: [Double]
}


/// Solves a dense system in caller equation units. `a` is copied; the result has `n` values.
/// C function: `rm_aerobasic_solve_dense`.
public func solveDense(_ a: [Double], n: Int) throws -> [Double] {
    var matrix = a
    var out = [Double](repeating: 0, count: n)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_solve_dense(&matrix, matrix.count, n, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes `count` nodes of a NACA 4-digit section as x, y pairs (`2 * count` values).
/// C function: `rm_aerobasic_naca4_nodes`.
public func naca4Nodes(m: Double, p: Double, t: Double, te: Int32, count: Int) throws -> [Double] {
    var out = [Double](repeating: 0, count: 2 * count)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_nodes(m, p, t, te, &out, count, &detail)
    try check(code, detail)
    return out
}

/// Solves the panel flow. `nodes` are x, y pairs. The result holds 3 values and the pressure
/// coefficient of each panel.
/// C function: `rm_aerobasic_hess_smith`.
public func hessSmith(nodes: [Double], alpha: Double) throws -> HessSmithResult {
    let count = nodes.count / 2
    var work = [Double](repeating: 0, count: count * (count + 1))
    var cp = [Double](repeating: 0, count: max(0, count - 1))
    var out = [Double](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_hess_smith(
        nodes, count, alpha, &work, work.count, &cp, cp.count, &out, &detail)
    try check(code, detail)
    return HessSmithResult(values: out, pressureCoefficients: cp)
}

/// Writes the three lifting-line results (lift, induced drag, root moment) for `n` terms.
/// C function: `rm_aerobasic_lifting_line`.
public func liftingLine(
    aspectRatio: Double, taper: Double, alphaRoot: Double, washout: Double, a0: Double, n: Int
) throws -> [Double] {
    var work = [Double](repeating: 0, count: n * (n + 1))
    var out = [Double](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_lifting_line(
        aspectRatio, taper, alphaRoot, washout, a0, n, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the vortex-lattice lift and induced drag for `n` strips.
/// C function: `rm_aerobasic_vlm`.
public func vlm(aspectRatio: Double, taper: Double, sweep: Double, alpha: Double, n: Int) throws -> [Double] {
    var work = [Double](repeating: 0, count: n * (n + 1))
    var out = [Double](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_vlm(
        aspectRatio, taper, sweep, alpha, n, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the vortex-lattice lift, induced drag and moment. `momentRef` holds x and z.
/// C function: `rm_aerobasic_vlm_general`.
public func vlmGeneral(
    aspectRatio: Double, taper: Double, sweep: Double, alpha: Double, strips: Int, rows: Int,
    spacing: Spacing, dihedral: Double, camberSlope: [Double] = [], momentRef: [Double] = [0, 0]
) throws -> [Double] {
    guard momentRef.count == 2 else {
        throw AeroBasicError(kind: .invalidInput, field: "moment_ref", reason: "two values")
    }
    let panels = strips * rows
    var work = [Double](repeating: 0, count: panels * (panels + 1))
    var out = [Double](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_vlm_general(
        aspectRatio, taper, sweep, alpha, strips, rows, spacing.rawValue, dihedral,
        camberSlope, camberSlope.count, momentRef, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes lift, induced drag and rolling moment for the station angles in `alpha`.
/// C function: `rm_aerobasic_lifting_line_general`.
public func liftingLineGeneral(
    aspectRatio: Double, taper: Double, alpha: [Double], a0: Double
) throws -> [Double] {
    var work = [Double](repeating: 0, count: alpha.count * (alpha.count + 1))
    var out = [Double](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_lifting_line_general(
        aspectRatio, taper, alpha, alpha.count, a0, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the momentum thickness at the last station; `x` and `u` have the same length.
/// C function: `rm_aerobasic_thwaites_theta`.
public func thwaitesTheta(x: [Double], u: [Double], nu: Double) throws -> Double {
    guard x.count == u.count else {
        throw AeroBasicError(kind: .invalidInput, field: "u", reason: "x and u differ in length")
    }
    var out: Double = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thwaites_theta(x, u, x.count, nu, &out, &detail)
    try check(code, detail)
    return out
}


/// Result of `hessSmith`: three values and the pressure coefficient of each panel.
public struct HessSmithResultF32: Sendable {
    public let values: [Float]
    public let pressureCoefficients: [Float]
}


/// Solves a dense system in caller equation units. `a` is copied; the result has `n` values.
/// C function: `rm_aerobasic_solve_dense_f32`.
public func solveDense(_ a: [Float], n: Int) throws -> [Float] {
    var matrix = a
    var out = [Float](repeating: 0, count: n)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_solve_dense_f32(&matrix, matrix.count, n, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes `count` nodes of a NACA 4-digit section as x, y pairs (`2 * count` values).
/// C function: `rm_aerobasic_naca4_nodes_f32`.
public func naca4Nodes(m: Float, p: Float, t: Float, te: Int32, count: Int) throws -> [Float] {
    var out = [Float](repeating: 0, count: 2 * count)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_naca4_nodes_f32(m, p, t, te, &out, count, &detail)
    try check(code, detail)
    return out
}

/// Solves the panel flow. `nodes` are x, y pairs. The result holds 3 values and the pressure
/// coefficient of each panel.
/// C function: `rm_aerobasic_hess_smith_f32`.
public func hessSmith(nodes: [Float], alpha: Float) throws -> HessSmithResultF32 {
    let count = nodes.count / 2
    var work = [Float](repeating: 0, count: count * (count + 1))
    var cp = [Float](repeating: 0, count: max(0, count - 1))
    var out = [Float](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_hess_smith_f32(
        nodes, count, alpha, &work, work.count, &cp, cp.count, &out, &detail)
    try check(code, detail)
    return HessSmithResultF32(values: out, pressureCoefficients: cp)
}

/// Writes the three lifting-line results (lift, induced drag, root moment) for `n` terms.
/// C function: `rm_aerobasic_lifting_line_f32`.
public func liftingLine(
    aspectRatio: Float, taper: Float, alphaRoot: Float, washout: Float, a0: Float, n: Int
) throws -> [Float] {
    var work = [Float](repeating: 0, count: n * (n + 1))
    var out = [Float](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_lifting_line_f32(
        aspectRatio, taper, alphaRoot, washout, a0, n, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the vortex-lattice lift and induced drag for `n` strips.
/// C function: `rm_aerobasic_vlm_f32`.
public func vlm(aspectRatio: Float, taper: Float, sweep: Float, alpha: Float, n: Int) throws -> [Float] {
    var work = [Float](repeating: 0, count: n * (n + 1))
    var out = [Float](repeating: 0, count: 2)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_vlm_f32(
        aspectRatio, taper, sweep, alpha, n, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the vortex-lattice lift, induced drag and moment. `momentRef` holds x and z.
/// C function: `rm_aerobasic_vlm_general_f32`.
public func vlmGeneral(
    aspectRatio: Float, taper: Float, sweep: Float, alpha: Float, strips: Int, rows: Int,
    spacing: Spacing, dihedral: Float, camberSlope: [Float] = [], momentRef: [Float] = [0, 0]
) throws -> [Float] {
    guard momentRef.count == 2 else {
        throw AeroBasicError(kind: .invalidInput, field: "moment_ref", reason: "two values")
    }
    let panels = strips * rows
    var work = [Float](repeating: 0, count: panels * (panels + 1))
    var out = [Float](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_vlm_general_f32(
        aspectRatio, taper, sweep, alpha, strips, rows, spacing.rawValue, dihedral,
        camberSlope, camberSlope.count, momentRef, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes lift, induced drag and rolling moment for the station angles in `alpha`.
/// C function: `rm_aerobasic_lifting_line_general_f32`.
public func liftingLineGeneral(
    aspectRatio: Float, taper: Float, alpha: [Float], a0: Float
) throws -> [Float] {
    var work = [Float](repeating: 0, count: alpha.count * (alpha.count + 1))
    var out = [Float](repeating: 0, count: 3)
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_lifting_line_general_f32(
        aspectRatio, taper, alpha, alpha.count, a0, &work, work.count, &out, &detail)
    try check(code, detail)
    return out
}

/// Writes the momentum thickness at the last station; `x` and `u` have the same length.
/// C function: `rm_aerobasic_thwaites_theta_f32`.
public func thwaitesTheta(x: [Float], u: [Float], nu: Float) throws -> Float {
    guard x.count == u.count else {
        throw AeroBasicError(kind: .invalidInput, field: "u", reason: "x and u differ in length")
    }
    var out: Float = 0
    var detail = RmAerobasicErrorDetail()
    let code = rm_aerobasic_thwaites_theta_f32(x, u, x.count, nu, &out, &detail)
    try check(code, detail)
    return out
}

/// How the panels of `vlmGeneral` are spaced.
public enum Spacing: Int32, Sendable {
    case equal = 0
    case cosine = 1
}
