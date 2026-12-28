import XCTest
@testable import RiceMathAeroBasic

final class SmokeTests: XCTestCase {
    func testHalfThickness() throws {
        XCTAssertGreaterThan(try naca4Thickness(t: 0.12, x: 0.5, te: 0), 0)
    }
}
