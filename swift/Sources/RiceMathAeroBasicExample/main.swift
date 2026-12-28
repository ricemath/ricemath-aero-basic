import Foundation
import RiceMathAeroBasic

let half = try naca4Thickness(t: 0.12, x: 0.5, te: 0)
print(String(format: "Half thickness: %.6f chord", half))

let measured = try naca4Thickness(t: Measured(0.12, stdDev: 0.01), x: Measured(0.5), te: 0)
print(String(format: "Measured: %.6f +/- %.6f (%@)", measured.value, measured.stdDev, "\(measured.note)"))

let lattice = try vlmGeneral(
    aspectRatio: 6, taper: 1, sweep: 0, alpha: 0.1, strips: 6, rows: 1,
    spacing: .equal, dihedral: 0)
print(String(format: "Lattice: %.6f %.6f %.6f", lattice[0], lattice[1], lattice[2]))

do {
    _ = try naca4Thickness(t: -0.12, x: 0.5, te: 0)
} catch let error as AeroBasicError {
    print("\(error.kind): \(error.field)")
}
