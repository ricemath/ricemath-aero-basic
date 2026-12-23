package aerobasic

import (
	"math"
	"testing"
)

// TestUncertainCallKeepsInputOrder checks that the U call reads one Measured per input
// in the order of the plain call, so swapping two inputs changes the result.
func TestUncertainCallKeepsInputOrder(t *testing.T) {
	a, err := ThwaitesLambdaU(Exact(0.002), Exact(1.5e-5), Exact(2.0))
	if err != nil {
		t.Fatal(err)
	}
	b, err := ThwaitesLambdaU(Exact(1.5e-5), Exact(0.002), Exact(2.0))
	if err != nil {
		t.Fatal(err)
	}
	plain, err := ThwaitesLambda(0.002, 1.5e-5, 2.0)
	if err != nil {
		t.Fatal(err)
	}
	if math.Float64bits(a.Value) != math.Float64bits(plain) {
		t.Errorf("exact inputs: %v vs plain %v", a.Value, plain)
	}
	if a.StdDev != 0 {
		t.Errorf("exact inputs give std_dev %v", a.StdDev)
	}
	if math.Float64bits(a.Value) == math.Float64bits(b.Value) {
		t.Error("swapped inputs gave the same value")
	}
}
