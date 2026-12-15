package aerobasic

import (
	"errors"
	"math"
	"testing"
)

func TestBisectFindsTheLastBit(t *testing.T) {
	r, err := bisect(func(x float64) float64 { return x*x - 2 }, 1, 2)
	require(t, err == nil && math.Abs(r-math.Sqrt2) <= 0x1p-52, r)
	r32, err := bisect(func(x float32) float32 { return x*x - 2 }, 0, 2)
	require(t, err == nil && math.Abs(float64(r32)-math.Sqrt2) <= 0x1p-23, r32)
	for _, e := range []float64{1, 2, 3} {
		root, err := bisect(func(x float64) float64 { return x - e }, 1, 3)
		require(t, err == nil && root == e, root)
	}
}

func TestBisectNoBracketAndNaNAreErrors(t *testing.T) {
	var nc *NotConvergedError
	_, err := bisect(func(x float64) float64 { return x*x + 1 }, -1, 1)
	require(t, errors.As(err, &nc) && nc.Steps == 0, err)
	_, err = bisect(func(x float64) float64 { return math.NaN() }, 0, 1)
	require(t, errors.Is(err, ErrNotConverged), err)
}

func TestBisectExactMidpointAndAdjacentEndpoints(t *testing.T) {
	calls := 0
	root, err := bisect(func(x float64) float64 { calls++; return x - 2 }, 1, 3)
	require(t, err == nil && root == 2 && calls == 3, calls)
	lo, calls := 1.0, 0
	root, err = bisect(func(x float64) float64 {
		calls++
		return math.Copysign(1, x-lo-1e-20)
	}, lo, math.Nextafter(lo, 2))
	require(t, err == nil && root == lo && calls == 2, calls)
}
