// DO NOT EDIT: written by tools/gen_swift.py from the C headers.

import CRiceMathAeroBasic

/// The kind of an error. The first seven kinds come from the C error code.
public enum ErrorKind: Int32, Sendable {
    case invalidInput = 1
    case notFinite = 2
    case notConverged = 3
    case singular = 4
    case nullPointer = 5
    case panic = 6
    case unknownError = 7
    case badStdDev = 8
    case badCorrelation = 9
    case unavailable = 10
}

/// The error that a call throws.
public struct AeroBasicError: Error, Sendable, CustomStringConvertible {
    /// The kind of the error.
    public let kind: ErrorKind
    /// The packed C code.
    public let code: Int32
    /// The one-based position of the argument at fault, or 0.
    public let argument: Int
    /// The name of the C argument at fault.
    public let field: String
    /// The reason in words.
    public let reason: String

    init(kind: ErrorKind, field: String, reason: String) {
        self.kind = kind
        code = kind.rawValue
        argument = 0
        self.field = field
        self.reason = reason
    }

    init(code: Int32, detail: RmAerobasicErrorDetail) {
        var copy = detail
        let kindValue = rm_aerobasic_error_kind(code)
        kind = ErrorKind(rawValue: kindValue) ?? .unknownError
        self.code = code
        argument = Int(code >> 8)
        field = withUnsafeBytes(of: &copy.field) { bytes in
            String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
        }
        reason = withUnsafeBytes(of: &copy.reason) { bytes in
            String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
        }
    }

    public var description: String { "\(kind): \(field): \(reason)" }
}

func check(_ code: Int32, _ detail: RmAerobasicErrorDetail) throws {
    if code != 0 { throw AeroBasicError(code: code, detail: detail) }
}

func checkPropagate(_ values: Int, _ devs: Int, _ corr: Int?, inputs: Int) throws {
    if values != inputs {
        throw AeroBasicError(kind: .invalidInput, field: "values", reason: "wrong count")
    }
    if devs != inputs {
        throw AeroBasicError(kind: .invalidInput, field: "std_devs", reason: "wrong count")
    }
    if let corr, corr != inputs * inputs {
        throw AeroBasicError(kind: .badCorrelation, field: "corr", reason: "wrong count")
    }
}

/// The note of a result with a standard deviation.
public enum Note: UInt32, Sendable {
    /// The result is normal.
    case none = 0
    /// An input is near the limit of its range.
    case nearLimit = 1
    /// The result is not available.
    case unavailable = 2
}

/// An input with a standard deviation (double).
public struct Measured: Sendable {
    public var value: Double
    public var stdDev: Double
    public init(_ value: Double, stdDev: Double = 0) {
        self.value = value
        self.stdDev = stdDev
    }
}

/// An input with a standard deviation (float).
public struct MeasuredF32: Sendable {
    public var value: Float
    public var stdDev: Float
    public init(_ value: Float, stdDev: Float = 0) {
        self.value = value
        self.stdDev = stdDev
    }
}

/// A result with a standard deviation and its note (double).
public struct MeasuredOut: Sendable {
    public let value: Double
    public let stdDev: Double
    public let note: Note
    /// For a near-limit note: the zero-based input at the limit, else nil.
    public let inputIndex: Int?

    init(_ c: rm_measured_out) {
        value = c.value
        stdDev = c.std_dev
        note = Note(rawValue: c.note & 255) ?? .unavailable
        let at = Int((c.note >> 8) & 255) - 1
        inputIndex = at >= 0 ? at : nil
    }
}

/// A result with a standard deviation and its note (float).
public struct MeasuredOutF32: Sendable {
    public let value: Float
    public let stdDev: Float
    public let note: Note
    /// For a near-limit note: the zero-based input at the limit, else nil.
    public let inputIndex: Int?

    init(_ c: rm_measured_out_f32) {
        value = c.value
        stdDev = c.std_dev
        note = Note(rawValue: c.note & 255) ?? .unavailable
        let at = Int((c.note >> 8) & 255) - 1
        inputIndex = at >= 0 ? at : nil
    }
}

/// Result of a propagate call (double): one entry for each output; the gradient has one row
/// of `inputs` numbers for each output.
public struct PropagateResult: Sendable {
    public let outputs: [MeasuredOut]
    public let gradient: [Double]
    public let inputs: Int
}

/// Result of a propagate call (float).
public struct PropagateResultF32: Sendable {
    public let outputs: [MeasuredOutF32]
    public let gradient: [Float]
    public let inputs: Int
}
