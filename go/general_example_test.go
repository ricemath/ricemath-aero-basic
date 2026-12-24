package aerobasic_test

import (
	"fmt"

	aero "ricemath.com/aero-basic"
)

func ExampleLiftingLineGeneral() {
	r, err := aero.LiftingLineGeneral(8.0, 0.4, []float64{0.06, 0.1, 0.12}, 6.0, make([]float64, 12))
	if err != nil {
		panic(err)
	}
	fmt.Printf("%.6f %.6f %.6f\n", r[0], r[1], r[2])
	// Output:
	// 0.466521 0.009426 0.020240
}

func ExampleLiftingLineNonlinear() {
	r, err := aero.LiftingLineNonlinear(8.0, 0.4, []float64{0.06, 0.1, 0.12},
		func(_ int, a float64) float64 { return 6 * a / (1 + a*a) },
		[2]float64{0.1, 1e-10}, 2000, make([]float64, 6))
	if err != nil {
		panic(err)
	}
	fmt.Printf("%.6f %.6f %.6f\n", r[0], r[1], r[2])
	// Output:
	// 0.464112 0.009325 0.019985
}

func ExampleVlmGeneral() {
	r, err := aero.VlmGeneral(6.0, 1.0, 0.0, 0.1, 10, 1, aero.VlmOptions[float64]{}, make([]float64, 110))
	if err != nil {
		panic(err)
	}
	fmt.Printf("%.6f %.6f %.6f\n", r[0], r[1], r[2])
	// Output:
	// 0.443139 0.009611 -0.110231
}
