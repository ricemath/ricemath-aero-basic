package aerobasic

import (
	"fmt"
	"testing"
)

func TestProbe(t *testing.T) {
	p, _ := ThwaitesLambda(0.002, 1.5e-5, 2.0)
	u, err := ThwaitesLambdaU(Measured[float64]{Value: 0.002, StdDev: 0.0001}, Measured[float64]{Value: 1.5e-5}, Measured[float64]{Value: 2.0, StdDev: 0.1})
	fmt.Printf("%.6f | %.6f %.6f %v\n", p, u.Value, u.StdDev, err)
}
