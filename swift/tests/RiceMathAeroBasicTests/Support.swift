import Foundation
import XCTest

/// The root of the repository: this file is in swift/tests/RiceMathAeroBasicTests.
let repositoryRoot: URL = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()

/// Read a tab file of the repository; a missing file is a failure, never a skip.
func readLines(_ path: String) throws -> [[String]] {
    let url = repositoryRoot.appendingPathComponent(path)
    let text = try String(contentsOf: url, encoding: .utf8)
    return text.split(separator: "\n", omittingEmptySubsequences: true)
        .filter { !$0.hasPrefix("#") && !$0.hasPrefix("function") }
        .map { $0.split(separator: "\t", omittingEmptySubsequences: false).map(String.init) }
}

/// Parse a number of a data file, with the words nan, inf and -inf.
func number(_ text: String) -> Double {
    Double(text) ?? .nan
}

/// The ulp of 1 for the precision of the row.
func unit(_ small: Bool) -> Double {
    small ? Double(Float.ulpOfOne) : Double.ulpOfOne
}
