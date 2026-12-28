import XCTest
@testable import RiceMathAeroBasic

typealias Call = @Sendable (_ a: [Double], _ te: Int32, _ n: Int) throws -> [Double]

private func f(_ a: [Double]) -> [Float] { a.map { Float($0) } }
private func d(_ a: [Float]) -> [Double] { a.map { Double($0) } }

/// The calls of the replay data, in double.
private let doubleCalls: [String: Call] = [
    "elliptic_wing": { a, _, _ in try ellipticWing(aspectRatio: a[0], a0: a[1], alpha: a[2]) },
    "joukowski_cp": { a, _, _ in
        [try joukowskiCp(mux: a[0], muy: a[1], alpha: a[2], theta: a[3])] },
    "joukowski_lift": { a, _, _ in try joukowskiLift(mux: a[0], muy: a[1], alpha: a[2]) },
    "joukowski_point": { a, _, _ in try joukowskiPoint(mux: a[0], muy: a[1], theta: a[2]) },
    "naca4_camber": { a, _, _ in try naca4Camber(m: a[0], p: a[1], x: a[2]) },
    "naca4_surface": { a, te, _ in try naca4Surface(m: a[0], p: a[1], t: a[2], x: a[3], te: te) },
    "naca4_thickness": { a, te, _ in [try naca4Thickness(t: a[0], x: a[1], te: te)] },
    "naca4_thickness_max": { a, te, _ in try naca4ThicknessMax(t: a[0], te: te) },
    "naca5_camber": { a, _, _ in try naca5Camber(designCl: a[0], p: a[1], x: a[2]) },
    "naca5_constants": { a, _, _ in try naca5Constants(designCl: a[0], p: a[1]) },
    "naca5_surface": { a, te, _ in
        try naca5Surface(designCl: a[0], p: a[1], t: a[2], x: a[3], te: te) },
    "thin_naca4": { a, _, _ in try thinNaca4(m: a[0], p: a[1], alpha: a[2]) },
    "thin_naca4_fourier": { a, _, n in
        [try thinNaca4Fourier(m: a[0], p: a[1], n: UInt32(n))] },
    "naca4_nodes": { a, te, n in
        try naca4Nodes(m: a[0], p: a[1], t: a[2], te: te, count: n + 1) },
    "lifting_line": { a, _, n in
        try liftingLine(
            aspectRatio: a[0], taper: a[1], alphaRoot: a[2], washout: a[3], a0: a[4], n: n) },
    "vlm": { a, _, n in try vlm(aspectRatio: a[0], taper: a[1], sweep: a[2], alpha: a[3], n: n) },
    "solve_dense": { a, _, _ in
        var n = Int(((1 + 4 * Double(a.count)).squareRoot() - 1) / 2)
        if n * (n + 1) != a.count { n = 0 }
        return try solveDense(a, n: n)
    },
    "hess_smith": { a, _, _ in
        let r = try hessSmith(nodes: Array(a.dropFirst()), alpha: a[0])
        return r.values + r.pressureCoefficients
    },
]

/// The calls of the replay data, in float.
private let floatCalls: [String: Call] = [
    "elliptic_wing": { a, _, _ in
        let x = f(a)
        return d(try ellipticWing(aspectRatio: x[0], a0: x[1], alpha: x[2])) },
    "joukowski_cp": { a, _, _ in
        let x = f(a)
        return [Double(try joukowskiCp(mux: x[0], muy: x[1], alpha: x[2], theta: x[3]))] },
    "joukowski_lift": { a, _, _ in
        let x = f(a)
        return d(try joukowskiLift(mux: x[0], muy: x[1], alpha: x[2])) },
    "joukowski_point": { a, _, _ in
        let x = f(a)
        return d(try joukowskiPoint(mux: x[0], muy: x[1], theta: x[2])) },
    "naca4_camber": { a, _, _ in
        let x = f(a)
        return d(try naca4Camber(m: x[0], p: x[1], x: x[2])) },
    "naca4_surface": { a, te, _ in
        let x = f(a)
        return d(try naca4Surface(m: x[0], p: x[1], t: x[2], x: x[3], te: te)) },
    "naca4_thickness": { a, te, _ in
        let x = f(a)
        return [Double(try naca4Thickness(t: x[0], x: x[1], te: te))] },
    "naca4_thickness_max": { a, te, _ in d(try naca4ThicknessMax(t: f(a)[0], te: te)) },
    "naca5_camber": { a, _, _ in
        let x = f(a)
        return d(try naca5Camber(designCl: x[0], p: x[1], x: x[2])) },
    "naca5_constants": { a, _, _ in
        let x = f(a)
        return d(try naca5Constants(designCl: x[0], p: x[1])) },
    "naca5_surface": { a, te, _ in
        let x = f(a)
        return d(try naca5Surface(designCl: x[0], p: x[1], t: x[2], x: x[3], te: te)) },
    "thin_naca4": { a, _, _ in
        let x = f(a)
        return d(try thinNaca4(m: x[0], p: x[1], alpha: x[2])) },
    "thin_naca4_fourier": { a, _, n in
        let x = f(a)
        return [Double(try thinNaca4Fourier(m: x[0], p: x[1], n: UInt32(n)))] },
    "naca4_nodes": { a, te, n in
        let x = f(a)
        return d(try naca4Nodes(m: x[0], p: x[1], t: x[2], te: te, count: n + 1)) },
    "lifting_line": { a, _, n in
        let x = f(a)
        return d(try liftingLine(
            aspectRatio: x[0], taper: x[1], alphaRoot: x[2], washout: x[3], a0: x[4], n: n)) },
    "vlm": { a, _, n in
        let x = f(a)
        return d(try vlm(aspectRatio: x[0], taper: x[1], sweep: x[2], alpha: x[3], n: n)) },
    "solve_dense": { a, _, _ in
        var n = Int(((1 + 4 * Double(a.count)).squareRoot() - 1) / 2)
        if n * (n + 1) != a.count { n = 0 }
        return d(try solveDense(f(a), n: n))
    },
    "hess_smith": { a, _, _ in
        let r = try hessSmith(nodes: f(Array(a.dropFirst())), alpha: f(a)[0])
        return d(r.values + r.pressureCoefficients)
    },
]

private func kindName(_ text: String) -> String {
    switch text.split(separator: ":").first.map(String.init) ?? "" {
    case "InvalidInput": return "invalidInput"
    case "NotFinite": return "notFinite"
    case "Singular": return "singular"
    case let other: return other
    }
}

final class ReplayTests: XCTestCase {
    /// Replay tests/fixtures/cases.tsv and cases_f32.tsv at the tolerance of the Java test.
    func testCaseRows() throws {
        var count = 0
        var names = Set<String>()
        for small in [false, true] {
            let rows = try readLines(
                small ? "tests/fixtures/cases_f32.tsv" : "tests/fixtures/cases.tsv")
            XCTAssertGreaterThan(rows.count, 100)
            for r in rows {
                let call = try XCTUnwrap(
                    (small ? floatCalls : doubleCalls)[r[0]], "no call for \(r[0])")
                names.insert(r[0])
                let a = r[3].split(separator: ",").map { number(String($0)) }
                let n = r[1].contains(":") ? Int(r[1].split(separator: ":")[1])! : 0
                let te: Int32 = r[1].hasPrefix("closed") ? 1 : 0
                do {
                    let result = try call(a, te, n)
                    XCTAssertEqual(r[5], "-", "expected an error: \(r)")
                    let y = result[Int(r[4])!]
                    let o = number(r[6])
                    let bound = number(r[8]) * unit(small) * number(r[7])
                    XCTAssertLessThanOrEqual(abs(y - o), bound, "route O \(r) actual=\(y)")
                    if r[9] != "-" {
                        let x = number(r[9])
                        XCTAssertLessThanOrEqual(abs(y - x), bound + abs(x - o), "route X \(r)")
                    }
                } catch let error as AeroBasicError {
                    XCTAssertEqual("\(error.kind)", kindName(r[5]), "error \(r)")
                }
                count += 1
            }
        }
        XCTAssertGreaterThan(count, 2000)
        print("replay: \(count) rows of cases.tsv and cases_f32.tsv, \(names.count) functions")
    }

    /// Replay the boundary-layer rows in both precisions.
    func testBoundaryLayerRows() throws {
        let rows = try readLines("tests/fixtures/x38_boundary_layer.tsv")
        XCTAssertFalse(rows.isEmpty)
        for r in rows {
            let a = r[2].split(separator: ",").map { number(String($0)) }
            let want = number(r[3])
            let small: Float
            let big: Double
            switch r[0] {
            case "head_entrainment_f_cb":
                big = try headEntrainmentFCb(h1: a[0])
                small = try headEntrainmentFCb(h1: Float(a[0]))
            case "head_h1_cb":
                big = try headH1Cb(h: a[0])
                small = try headH1Cb(h: Float(a[0]))
            case "ludwieg_tillmann_cf":
                big = try ludwiegTillmannCf(h: a[0], reTheta: a[1])
                small = try ludwiegTillmannCf(h: Float(a[0]), reTheta: Float(a[1]))
            case "thwaites_l_cb":
                big = try thwaitesLCb(lambda: a[0])
                small = try thwaitesLCb(lambda: Float(a[0]))
            default:
                XCTFail("no call for \(r[0])")
                continue
            }
            XCTAssertLessThanOrEqual(abs(big - want), 1e-12 * abs(want), "\(r)")
            XCTAssertLessThanOrEqual(abs(Double(small) - want), 1e-4 * abs(want), "float \(r)")
        }
    }

    /// Replay the reflexed NACA 5-digit and NACA 6-series rows in both precisions.
    func testFamilyRows() throws {
        var count = 0
        for file in ["naca5_reflexed", "naca6"] {
            for r in try readLines("tests/data/\(file).tsv") {
                let a = r[2].split(separator: ",").map { number(String($0)) }
                let want = number(r[4])
                for small in [false, true] {
                    let values: [Double]
                    switch r[0] {
                    case "naca5_reflex_constants":
                        values = small
                            ? d(try naca5ReflexConstantsF32(designation: Int32(a[0])))
                            : try naca5ReflexConstants(designation: Int32(a[0]))
                    case "naca5_reflex_camber":
                        values = small
                            ? d(try naca5ReflexCamber(
                                designation: Int32(a[0]), designCl: Float(a[1]), x: Float(a[2])))
                            : try naca5ReflexCamber(designation: Int32(a[0]), designCl: a[1], x: a[2])
                    case "naca6_mean_line":
                        values = small
                            ? d(try naca6MeanLine(
                                a: Float(a[0]), designCl: Float(a[1]), x: Float(a[2])))
                            : try naca6MeanLine(a: a[0], designCl: a[1], x: a[2])
                    case "naca6_mean_line_g_h":
                        values = small
                            ? d(try naca6MeanLineGH(a: Float(a[0])))
                            : try naca6MeanLineGH(a: a[0])
                    default:
                        XCTFail("no call for \(r[0])")
                        continue
                    }
                    let bound = number(r[5]) * unit(small) * max(0.01, abs(want))
                    XCTAssertLessThanOrEqual(abs(values[Int(r[3])!] - want), bound, "\(r)")
                    count += 1
                }
            }
        }
        XCTAssertGreaterThan(count, 500)
    }

    /// Replay the NACA 6-series thickness rows.
    func testNaca6ThicknessRows() throws {
        for r in try readLines("tests/data/naca6_thickness.tsv") {
            let v = r[2].split(separator: ",").map { number(String($0)) }
            let t = v[1] / 100
            let x = v[2] / 100
            let want = number(r[4])
            let tol = number(r[5]) * 1e-5
            let family = Int32(v[0])
            let big = try naca6Thickness(family: family, t: t, x: x)
            XCTAssertLessThanOrEqual(abs(big[Int(r[3])!] - want), tol)
            let small = try naca6Thickness(family: family, t: Float(t), x: Float(x))
            XCTAssertLessThanOrEqual(abs(Double(small[Int(r[3])!]) - want), tol + 1e-6)
        }
        XCTAssertGreaterThan(try naca6ThicknessMax(family: 64), 0.3)
    }

    /// Say which functions have no replay data. This is a note, not a failure.
    func testNamesFunctionsWithoutReplayData() throws {
        let replayed = Set(doubleCalls.keys).union([
            "head_entrainment_f_cb", "head_h1_cb", "ludwieg_tillmann_cf", "thwaites_l_cb",
            "naca5_reflex_constants", "naca5_reflex_camber", "naca6_mean_line",
            "naca6_mean_line_g_h", "naca6_thickness",
        ])
        let url = repositoryRoot.appendingPathComponent(
            "swift/Sources/RiceMathAeroBasic/Functions.swift")
        let sources = try String(contentsOf: url, encoding: .utf8)
        let all = Set(sources.matches(of: /rm_aerobasic_(\w+?)(?:_f32)?\(/).map { String($0.1) })
        let without = all.subtracting(replayed).sorted()
        print("no replay data in the repository for: \(without.joined(separator: ", "))")
        XCTAssertFalse(replayed.isEmpty)
    }
}
