package aerobasic_test

import (
	"errors"
	"fmt"

	aero "github.com/ricemath/ricemath-aero-basic/go"
)

func ExampleNaca4Thickness() {
	y, _ := aero.Naca4Thickness(0.12, 0.3, aero.TrailingEdgeOpen)
	fmt.Printf("%.6f\n", y)
	// Output:
	// 0.060017
}

func ExampleNaca4Camber() {
	r, _ := aero.Naca4Camber(0.02, 0.4, 0.2)
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
	// Output:
	// 0.015000 0.050000
}

func ExampleNaca4Surface() {
	r, _ := aero.Naca4Surface(0.02, 0.4, 0.12, 0.5, aero.TrailingEdgeOpen)
	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
	// Output:
	// 0.500588 0.072381 0.499412 -0.033493
}

func ExampleNaca4ThicknessMax() {
	r, _ := aero.Naca4ThicknessMax(0.12, aero.TrailingEdgeOpen)
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
	// Output:
	// 0.299828 0.060017
}

func ExampleNaca5Constants() {
	r, _ := aero.Naca5Constants(0.3, 0.15)
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
	// Output:
	// 0.202682 15.919652
}

func ExampleNaca5Camber() {
	r, _ := aero.Naca5Camber(0.3, 0.15, 0.2)
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
	// Output:
	// 0.017673 -0.022034
}

func ExampleNaca5Surface() {
	r, _ := aero.Naca5Surface(0.3, 0.15, 0.12, 0.5, aero.TrailingEdgeOpen)
	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
	// Output:
	// 0.501169 0.063973 0.498831 -0.041882
}

func ExampleThinNaca4() {
	r, _ := aero.ThinNaca4(0.02, 0.4, 0.05)
	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
	// Output:
	// -0.036255 0.541954 -0.188608 -0.053120
}

func ExampleThinNaca4Fourier() {
	c, _ := aero.ThinNaca4Fourier(0.02, 0.4, 1)
	fmt.Printf("%.6f\n", c)
	// Output:
	// 0.081495
}

func ExampleJoukowskiPoint() {
	r, _ := aero.JoukowskiPoint(0.1, 0.05, 1.0)
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
	// Output:
	// 0.907860 0.161858
}

func ExampleJoukowskiLift() {
	r, _ := aero.JoukowskiLift(0.1, 0.05, 0.05)
	fmt.Printf("%.6f %.6f %.6f\n", r[0], r[1], r[2])
	// Output:
	// 0.653739 4.033401 1.318396
}

func ExampleJoukowskiCp() {
	c, _ := aero.JoukowskiCp(0.1, 0.05, 0.05, 1.0)
	fmt.Printf("%.6f\n", c)
	// Output:
	// -0.231269
}

func ExampleNaca4Nodes() {
	out := make([][2]float64, 9)
	_ = aero.Naca4Nodes(0.0, 0.0, 0.12, aero.TrailingEdgeClosed, out)
	fmt.Printf("%.6f %.6f\n%.6f %.6f\n", out[0][0], out[0][1], out[4][0], out[4][1])
	// Output:
	// 1.000000 0.000000
	// 0.000000 0.000000
}

func ExampleHessSmith() {
	out := make([][2]float64, 41)
	_ = aero.Naca4Nodes(0.02, 0.4, 0.12, aero.TrailingEdgeClosed, out)
	work := make([]float64, 41*42)
	cp := make([]float64, 40)
	r, _ := aero.HessSmith(out, 0.05, work, cp)
	fmt.Printf("%.4f %.4f %.4f\n", r[0], r[1], r[2])
	// Output:
	// 0.6065 0.5849 -0.1999
}

func ExampleLiftingLine() {
	work := make([]float64, 20*21)
	r, _ := aero.LiftingLine(8.0, 0.5, 0.05, 0.02, 6.2832, 20, work)
	fmt.Printf("%.5f %.6f %.5f\n", r[0], r[1], r[2])
	// Output:
	// 0.20538 0.001722 0.97459
}

func ExampleEllipticWing() {
	r, _ := aero.EllipticWing(8.0, 6.2832, 0.05)
	fmt.Printf("%.5f %.6f\n", r[0], r[1])
	// Output:
	// 0.25133 0.002513
}

func ExampleSolveDense() {
	// docs:start
	a := []float64{2, 1, 5, 1, 3, 10}
	_ = aero.SolveDense(a, 2)
	fmt.Printf("%.4f %.4f\n", a[2], a[5])
	// docs:end
	// Output:
	// 1.0000 3.0000
}

func Example_errors() {
	// docs:start
	_, err := aero.Naca4Thickness(1.5, 0.3, aero.TrailingEdgeOpen)
	fmt.Println(errors.Is(err, aero.ErrInvalidInput))
	var bad *aero.InvalidInputError
	if errors.As(err, &bad) {
		fmt.Println(bad.Name)
	}
	fmt.Println(err)
	// docs:end
	// Output:
	// true
	// t
	// invalid input t: must be at most 1
}
