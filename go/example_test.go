package aerobasic_test

import (
	"errors"
	"fmt"

	aero "github.com/ricemath/ricemath-aero-basic/go"
)

func ExampleNaca4Thickness() {
	y, err := aero.Naca4Thickness(0.12, 0.3, aero.TrailingEdgeOpen)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f\n", y)
	// Output:
	// 0.060017
}

func ExampleNaca4Camber() {
	r, err := aero.Naca4Camber(0.02, 0.4, 0.2)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
	// Output:
	// 0.015000 0.050000
}

func ExampleNaca4Surface() {
	r, err := aero.Naca4Surface(0.02, 0.4, 0.12, 0.5, aero.TrailingEdgeOpen)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
	// Output:
	// 0.500588 0.072381 0.499412 -0.033493
}

func ExampleNaca4ThicknessMax() {
	r, err := aero.Naca4ThicknessMax(0.12, aero.TrailingEdgeOpen)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
	// Output:
	// 0.299828 0.060017
}

func ExampleNaca5Constants() {
	r, err := aero.Naca5Constants(0.3, 0.15)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
	// Output:
	// 0.202682 15.919652
}

func ExampleNaca5Camber() {
	r, err := aero.Naca5Camber(0.3, 0.15, 0.2)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
	// Output:
	// 0.017673 -0.022034
}

func ExampleNaca5Surface() {
	r, err := aero.Naca5Surface(0.3, 0.15, 0.12, 0.5, aero.TrailingEdgeOpen)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
	// Output:
	// 0.501169 0.063973 0.498831 -0.041882
}

func ExampleThinNaca4() {
	r, err := aero.ThinNaca4(0.02, 0.4, 0.05)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
	// Output:
	// -0.036255 0.541954 -0.188608 -0.053120
}

func ExampleThinNaca4Fourier() {
	c, err := aero.ThinNaca4Fourier(0.02, 0.4, 1)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f\n", c)
	// Output:
	// 0.081495
}

func ExampleJoukowskiPoint() {
	r, err := aero.JoukowskiPoint(0.1, 0.05, 1.0)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
	// Output:
	// 0.907860 0.161858
}

func ExampleJoukowskiLift() {
	r, err := aero.JoukowskiLift(0.1, 0.05, 0.05)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f %.6f %.6f\n", r[0], r[1], r[2])
	// Output:
	// 0.653739 4.033401 1.318396
}

func ExampleJoukowskiCp() {
	c, err := aero.JoukowskiCp(0.1, 0.05, 0.05, 1.0)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f\n", c)
	// Output:
	// -0.231269
}

func ExampleNaca4Nodes() {
	out := make([][2]float64, 9)
	if err := aero.Naca4Nodes(0.0, 0.0, 0.12, aero.TrailingEdgeClosed, out); err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.6f %.6f\n%.6f %.6f\n", out[0][0], out[0][1], out[4][0], out[4][1])
	// Output:
	// 1.000000 0.000000
	// 0.000000 0.000000
}

func ExampleHessSmith() {
	out := make([][2]float64, 41)
	if err := aero.Naca4Nodes(0.02, 0.4, 0.12, aero.TrailingEdgeClosed, out); err != nil {
		fmt.Println(err)
		return
	}
	work := make([]float64, 41*42)
	cp := make([]float64, 40)
	r, err := aero.HessSmith(out, 0.05, work, cp)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.4f %.4f %.4f\n", r[0], r[1], r[2])
	// Output:
	// 0.6065 0.5849 -0.1999
}

func ExampleLiftingLine() {
	work := make([]float64, 20*21)
	r, err := aero.LiftingLine(8.0, 0.5, 0.05, 0.02, 6.2832, 20, work)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.5f %.6f %.5f\n", r[0], r[1], r[2])
	// Output:
	// 0.20538 0.001722 0.97459
}

func ExampleEllipticWing() {
	r, err := aero.EllipticWing(8.0, 6.2832, 0.05)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("%.5f %.6f\n", r[0], r[1])
	// Output:
	// 0.25133 0.002513
}

func ExampleSolveDense() {
	// docs:start
	a := []float64{2, 1, 5, 1, 3, 10}
	if err := aero.SolveDense(a, 2); err != nil {
		fmt.Println(err)
		return
	}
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
