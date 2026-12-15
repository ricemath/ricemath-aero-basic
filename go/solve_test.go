package aerobasic

import (
	"errors"
	"math"
	"testing"
)

func TestBisectLastBitNoBracketMidpointAndAdjacentEndpoints(t *testing.T) {
	r, err := bisect(func(x float64) float64 { return x*x - 2 }, 1, 2)
	require(t, err == nil && math.Abs(r-math.Sqrt2) <= 0x1p-52, r)
	var nc *NotConvergedError
	_, err = bisect(func(x float64) float64 { return x*x + 1 }, -1, 1)
	require(t, errors.As(err, &nc) && nc.Steps == 0, err)
	_, err = bisect(func(x float64) float64 { return math.NaN() }, 0, 1)
	require(t, errors.Is(err, ErrNotConverged), err)
	calls := 0
	r, err = bisect(func(x float64) float64 { calls++; return x - 2 }, 1, 3)
	require(t, err == nil && r == 2 && calls == 3, calls)
	r, err = bisect(func(x float64) float64 { return math.Copysign(1, x-1-1e-20) }, 1, math.Nextafter(1, 2))
	require(t, err == nil && r == 1, r)
}
