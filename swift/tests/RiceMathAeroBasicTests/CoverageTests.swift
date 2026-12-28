import Foundation
import XCTest

/// Return the C functions that have no call in the wrapper text and no reason line.
func missingFunctions(headers: [String], wrapper: String, reasons: Set<String>) -> [String] {
    var names = Set<String>()
    for header in headers {
        for match in header.matches(of: /int32_t (rm_\w+)\(/) { names.insert(String(match.1)) }
    }
    return names.filter { name in
        !wrapper.contains("\(name)(") && !reasons.contains(name)
    }.sorted()
}

final class CoverageTests: XCTestCase {
    private func text(_ path: String) throws -> String {
        try String(contentsOf: repositoryRoot.appendingPathComponent(path), encoding: .utf8)
    }

    private func wrapperText() throws -> String {
        let folder = repositoryRoot.appendingPathComponent("swift/Sources/RiceMathAeroBasic")
        let files = try FileManager.default.contentsOfDirectory(atPath: folder.path)
            .filter { $0.hasSuffix(".swift") }
        XCTAssertFalse(files.isEmpty, "no wrapper file")
        return try files.map { try String(contentsOf: folder.appendingPathComponent($0), encoding: .utf8) }
            .joined(separator: "\n")
    }

    /// Each C function of the headers has a call in the wrapper or a reason line.
    func testEveryHeaderFunctionHasACallOrAReason() throws {
        let headers = try ["ricemath_aerobasic.h", "ricemath_aero_basic_uncertain.h"]
            .map { try text("capi/include/\($0)") }
        let names = headers.flatMap { $0.matches(of: /int32_t (rm_\w+)\(/).map { String($0.1) } }
        XCTAssertFalse(names.isEmpty, "the headers hold no function")
        let reasons = try readLines("swift/not-in-this-package.tsv")
        for row in reasons {
            XCTAssertEqual(row.count, 2, "a reason line needs a function, a tab and a reason: \(row)")
            XCTAssertTrue(names.contains(row[0]), "the reason line names no header function: \(row[0])")
            XCTAssertFalse(row[1].isEmpty, "no reason for \(row[0])")
        }
        let missing = missingFunctions(
            headers: headers, wrapper: try wrapperText(), reasons: Set(reasons.map { $0[0] }))
        XCTAssertEqual(missing, [], "no Swift call and no line in swift/not-in-this-package.tsv")
        print("coverage: \(names.count) header functions checked")
    }

    /// A function with no call and no reason line fails, and the failure names it.
    func testMissingFunctionIsNamed() {
        let header = "int32_t rm_aerobasic_alpha(double x);\nint32_t rm_aerobasic_beta(double x);"
        let wrapper = "let c = rm_aerobasic_alpha(1)"
        XCTAssertEqual(
            missingFunctions(headers: [header], wrapper: wrapper, reasons: []),
            ["rm_aerobasic_beta"])
        XCTAssertEqual(
            missingFunctions(headers: [header], wrapper: wrapper, reasons: ["rm_aerobasic_beta"]), [])
    }

    /// An empty header text gives no name; the first test fails on that.
    func testNoHeaderGivesNoName() {
        XCTAssertEqual(missingFunctions(headers: [""], wrapper: "", reasons: []), [])
    }
}
