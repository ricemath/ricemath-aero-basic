package aerobasic

import (
	"fmt"
	"math"
	"testing"
)

func TestJoukowskiLiftTrailingEdgeFlatPlateAndCpSymmetry(t *testing.T) {
	for _, c := range [][2]float64{{0, 0}, {0.1, 0.2}, {0.5, 0.5}} {
		beta := math.Atan2(c[1], 1+c[0])
		p, e1 := JoukowskiPoint(c[0], c[1], -beta)
		l, e2 := JoukowskiLift(c[0], c[1], -beta)
		require(t, e1 == nil && e2 == nil && math.Abs(p[0]-2) <= 1e-15 && math.Abs(p[1]) <= 1e-15 && math.Abs(l[2]) <= 1e-16, p)
	}
	for _, alpha := range []float64{-0.4, 0, 0.1, 0.7} {
		l, err := JoukowskiLift(0.0, 0.0, alpha)
		require(t, err == nil && math.Abs(l[1]-4) <= 1e-15 && math.Abs(l[0]-2*math.Pi*math.Sin(alpha)) <= 1e-14, l)
	}
	for _, theta := range []float64{0.5, 1.5, 3} {
		up, e1 := JoukowskiCp(0.1, 0.0, 0.0, theta)
		lo, e2 := JoukowskiCp(0.1, 0.0, 0.0, -theta)
		require(t, e1 == nil && e2 == nil && math.Abs(up-lo) <= 8*0x1p-52, up-lo)
	}
}

func TestJoukowskiInputErrorsFollowArgumentOrder(t *testing.T) {
	nan, inf := math.NaN(), math.Inf(1)
	wantInvalid(t, errOf(JoukowskiPoint(0.6, nan, nan)), "mux")
	wantInvalid(t, errOf(JoukowskiLift(0.1, nan, nan)), "muy")
	wantInvalid(t, errOf(JoukowskiCp(0.1, 0.2, nan, inf)), "alpha")
	wantInvalid(t, errOf(JoukowskiCp(0.1, 0.2, 0.0, inf)), "theta")
	require(t, fmt.Sprint(errOf(JoukowskiCp(0.0, 0.0, 0.0, 0.0))) == (&NotFiniteError{}).Error(), "0/0")
}
