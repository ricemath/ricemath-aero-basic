import Foundation
import XCTest
@testable import RiceMathAeroBasic

/// Compare the wrapper with direct C calls. The gate writes the C results to the file that
/// the variable RICEMATH_NATIVE_RESULTS names.
final class NativeTests: XCTestCase {
    func testTwelveDirectCResults() throws {
        let path = try XCTUnwrap(
            ProcessInfo.processInfo.environment["RICEMATH_NATIVE_RESULTS"],
            "RICEMATH_NATIVE_RESULTS is not set")
        let text = try String(contentsOfFile: path, encoding: .utf8)
        var count = 0
        for row in text.split(separator: "\n") {
            let fields = row.split(separator: " ").map(String.init)
            let small = fields[0].hasSuffix("_f32")
            let name = fields[0].replacingOccurrences(of: "_f32", with: "")
            let wanted = try XCTUnwrap(Double(fields[1]))
            let x: [Double] = [0, 0.25, 0.5, 1]
            let u: [Double] = [5, 5, 5, 5]
            let got: Double
            switch (name, small) {
            case ("thwaites_theta", false): got = try thwaitesTheta(x: x, u: u, nu: 1e-5)
            case ("thwaites_theta", true):
                got = Double(try thwaitesTheta(x: x.map { Float($0) }, u: u.map { Float($0) }, nu: 1e-5))
            case ("thwaites_lambda", false): got = try thwaitesLambda(theta: 0.001, nu: 1e-5, dudx: 0.1)
            case ("thwaites_lambda", true):
                got = Double(try thwaitesLambda(theta: 0.001, nu: 1e-5, dudx: 0.1) as Float)
            case ("thwaites_h_cb", false): got = try thwaitesHCb(lambda: 0.02)
            case ("thwaites_h_cb", true): got = Double(try thwaitesHCb(lambda: Float(0.02)))
            case ("kp_delta_star_ratio", false): got = try kpDeltaStarRatio(lambda: 0.02)
            case ("kp_delta_star_ratio", true): got = Double(try kpDeltaStarRatio(lambda: Float(0.02)))
            case ("kp_theta_ratio", false): got = try kpThetaRatio(lambda: 0.02)
            case ("kp_theta_ratio", true): got = Double(try kpThetaRatio(lambda: Float(0.02)))
            case ("kp_wall_shear_parameter", false): got = try kpWallShearParameter(lambda: 0.02)
            case ("kp_wall_shear_parameter", true):
                got = Double(try kpWallShearParameter(lambda: Float(0.02)))
            default:
                XCTFail("unknown row \(row)")
                continue
            }
            XCTAssertEqual(got.bitPattern, wanted.bitPattern, "\(row)")
            count += 1
        }
        XCTAssertEqual(count, 12, "missing C reference rows")
    }
}
