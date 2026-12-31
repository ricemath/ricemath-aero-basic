// Package aerobasic calculates the shape and the lift of wings. It gives the
// outline of a NACA 4-digit or 5-digit airfoil, the lift of a thin airfoil, a
// Joukowski airfoil, a straight wing (lifting line) and a swept wing (vortex
// lattice), and a dense linear solver. Lengths are fractions of the chord and
// angles are in radians. The package uses the Go standard library only.
//
// Install it with:
//
//	go get ricemath.com/aero-basic
//
// Import it as aerobasic:
//
//	import aerobasic "ricemath.com/aero-basic"
//
// Example: the top and bottom surface points of a NACA 2412 airfoil at
// x = 0.5 of the chord:
//
//	r, _ := aerobasic.Naca4Surface(0.02, 0.4, 0.12, 0.5, aerobasic.TrailingEdgeOpen)
//	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
//
// The functions are listed in the Functions section of the README.md of this
// module.
package aerobasic
