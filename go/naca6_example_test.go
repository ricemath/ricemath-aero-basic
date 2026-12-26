package aerobasic_test

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

// docs:naca6:start
func ExampleNaca6Thickness() {
	v, err := aerobasic.Naca6Thickness(aerobasic.Naca6S64, 0.12, 0.4)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("y=%.4f\n", v[0])
	_, err = aerobasic.Naca6Thickness(aerobasic.Naca6S64, 0.5, 0.4)
	fmt.Println(err)
	// Output:
	// y=0.0598
	// invalid input "t": is outside its stated range
}

// docs:naca6:end
