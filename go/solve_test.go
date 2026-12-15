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
	for _, c := range [][2]float64{{1, 1}, {3, 3}, {2, 2}} {
		root, err := bisect(func(x float64) float64 { return x - c[0] }, 1, 3)
		require(t, err == nil && math.Float64bits(root) == math.Float64bits(c[1]), root)
	}
	tiny, err := bisect(func(x float64) float64 { return x - 1e-300 }, 0, 1)
	require(t, err == nil && math.Abs(tiny-1e-300) <= 1e-315, tiny)
}

func TestBisectNoBracketAndNaNAreErrors(t *testing.T) {
	var nc *NotConvergedError
	_, err := bisect(func(x float64) float64 { return x*x + 1 }, -1, 1)
	require(t, errors.As(err, &nc) && nc.Steps == 0, err)
	_, err = bisect(func(x float32) float32 { return 1 - x }, 0, 2)
	require(t, errors.As(err, &nc) && nc.Steps == 0, err)
	_, err = bisect(func(x float64) float64 {
		if x > 0.7 {
			return math.NaN()
		}
		return x - 0.9
	}, 0, 1)
	require(t, errors.Is(err, ErrNotConverged), err)
	_, err = bisect(func(x float64) float64 { return x - 0.5 }, math.NaN(), 1)
	require(t, err != nil, "NaN end")
	require(t, isNaN(math.NaN()), "isNaN")
}

func TestBisectExactMidpointStopsAfterThreeEvaluations(t *testing.T) {
	calls := 0
	root, err := bisect(func(x float64) float64 { calls++; return x - 2 }, 1, 3)
	require(t, err == nil && root == 2 && calls == 3, calls)
}

func TestBisectAdjacentEndpointsWithEqualResidualsChooseLow(t *testing.T) {
	lo := 1.0
	hi := math.Float64frombits(math.Float64bits(lo) + 1)
	calls := 0
	root, err := bisect(func(x float64) float64 {
		calls++
		if x == lo {
			return -1
		}
		return 1
	}, lo, hi)
	require(t, err == nil && root == lo && calls == 2, calls)
}
