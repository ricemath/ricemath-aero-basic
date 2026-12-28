import XCTest
@testable import RiceMathAeroBasic

/// Errors, measured calls and the four-thread check.
final class SmokeTests: XCTestCase {
    func testHalfThickness() throws {
        let value = try naca4Thickness(t: 0.12, x: 0.5, te: 0)
        XCTAssertEqual(value, 0.0529, accuracy: 0.001)
    }

    func testOutOfRangeInputThrowsInvalidInput() {
        XCTAssertThrowsError(try naca4Thickness(t: -0.12, x: 0.5, te: 0)) { error in
            let e = error as? AeroBasicError
            XCTAssertEqual(e?.kind, .invalidInput)
            XCTAssertEqual(e?.field, "t")
            XCTAssertEqual(e?.argument, 1)
            XCTAssertFalse(e?.reason.isEmpty ?? true)
        }
    }

    func testNotFiniteInputThrowsNotFinite() {
        XCTAssertThrowsError(try naca4Thickness(t: .nan, x: 0.5, te: 0)) { error in
            XCTAssertTrue([.invalidInput, .notFinite].contains((error as? AeroBasicError)?.kind))
        }
        XCTAssertThrowsError(try naca4Thickness(t: Float.infinity, x: 0.5, te: 0)) { error in
            XCTAssertTrue([.invalidInput, .notFinite].contains((error as? AeroBasicError)?.kind))
        }
    }

    func testSingularSystemThrowsSingular() {
        XCTAssertThrowsError(try solveDense([1, 2, 3, 2, 4, 6] as [Double], n: 2)) { error in
            XCTAssertEqual((error as? AeroBasicError)?.kind, .singular)
        }
    }

    func testWrongLengthIsAnErrorNotACrash() {
        XCTAssertThrowsError(try thwaitesTheta(x: [0, 1], u: [1], nu: 1e-5))
        XCTAssertThrowsError(try vlmGeneral(
            aspectRatio: 6, taper: 1, sweep: 0, alpha: 0.1, strips: 6, rows: 1,
            spacing: .equal, dihedral: 0, momentRef: [0]))
    }

    func testDoubleAndFloatAgree() throws {
        let big = try naca4Camber(m: 0.02, p: 0.4, x: 0.3)
        let small = try naca4Camber(m: Float(0.02), p: Float(0.4), x: Float(0.3))
        XCTAssertEqual(big.count, 2)
        XCTAssertEqual(Double(small[0]), big[0], accuracy: 1e-6)
    }

    func testMeasuredCallKeepsTheNominalValue() throws {
        let plain = try naca4Thickness(t: 0.12, x: 0.5, te: 0)
        let measured = try naca4Thickness(
            t: Measured(0.12, stdDev: 0.01), x: Measured(0.5), te: 0)
        XCTAssertEqual(measured.value.bitPattern, plain.bitPattern)
        XCTAssertGreaterThan(measured.stdDev, 0)
        XCTAssertEqual(measured.note, .none)
    }

    func testNegativeStdDevThrows() {
        XCTAssertThrowsError(try naca4Thickness(
            t: Measured(0.12, stdDev: -1), x: Measured(0.5), te: 0)) { error in
            XCTAssertEqual((error as? AeroBasicError)?.kind, .badStdDev)
        }
    }

    func testPropagateCallGivesGradientRows() throws {
        let result = try naca4CamberPropagate(
            values: [0.02, 0.4, 0.3], stdDevs: [0.001, 0, 0])
        XCTAssertEqual(result.outputs.count, 2)
        XCTAssertEqual(result.gradient.count, 6)
        XCTAssertThrowsError(try naca4CamberPropagate(values: [0.02], stdDevs: [0.001]))
    }

    func testFourThreadsGiveTheSerialResult() async throws {
        let expected = try (0..<200).map { try naca4Thickness(t: 0.12, x: Double($0) / 200, te: 0) }
        let results = await withTaskGroup(of: [Double].self) { group in
            for _ in 0..<4 {
                group.addTask {
                    (0..<200).map { (try? naca4Thickness(t: 0.12, x: Double($0) / 200, te: 0)) ?? -1 }
                }
            }
            var all: [[Double]] = []
            for await item in group { all.append(item) }
            return all
        }
        XCTAssertEqual(results.count, 4)
        for item in results { XCTAssertEqual(item, expected) }
    }

    func testNonlinearLiftingLineMatchesLinearForALinearSection() throws {
        let linear = try liftingLineGeneral(aspectRatio: 8, taper: 0.4, alpha: [0.1], a0: 6)
        let nonlinear = try liftingLineNonlinear(
            aspectRatio: 8, taper: 0.4, alpha: [0.1], damping: 0.1, tolerance: 1e-12,
            maxSteps: 1000, section: { _, angle in 6 * angle })
        XCTAssertEqual(linear.count, 3)
        for (a, b) in zip(linear, nonlinear) { XCTAssertEqual(a, b, accuracy: 1e-6) }
        XCTAssertGreaterThan(linear[0], 0)
    }

    func testVortexLatticeAndPanelCallsRun() throws {
        let lattice = try vlmGeneral(
            aspectRatio: 6, taper: 1, sweep: 0, alpha: 0.1, strips: 6, rows: 1,
            spacing: .cosine, dihedral: 0)
        XCTAssertGreaterThan(lattice[0], 0)
        let nodes = try naca4Nodes(m: 0, p: 0, t: 0.12, te: 1, count: 41)
        XCTAssertEqual(nodes.count, 82)
        let panel = try hessSmith(nodes: nodes, alpha: 0.05)
        XCTAssertEqual(panel.values.count, 3)
        XCTAssertEqual(panel.pressureCoefficients.count, 40)
    }
}
