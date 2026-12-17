package aerobasic

import (
	"errors"
	"math"
	"strconv"
	"strings"
	"testing"
)

func replayThin[T Float](t *testing.T, name string) replayReport {
	return replay(t, t, name, func(c replayCase) ([]T, error) {
		if name == "thin_naca4" {
			v, e := ThinNaca4(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2))
			return v[:], e
		}
		n, perr := strconv.ParseUint(strings.TrimPrefix(c.method, "n:"), 10, 32)
		if perr != nil {
			t.Fatal(perr)
		}
		v, e := ThinNaca4Fourier(arg[T](c, 0), arg[T](c, 1), uint32(n))
		return []T{v}, e
	})
}

func TestThinNaca4RowsF64AndF32(t *testing.T) {
	a, b := replayThin[float64](t, "thin_naca4"), replayThin[float32](t, "thin_naca4")
	t.Logf("float64: %+v; float32: %+v", a, b)
	require(t, a.rows == 107 && a.errorRows == 3 && b.rows == 107 && b.errorRows == 3, a)
}

func TestThinNaca4FourierRowsF64AndF32(t *testing.T) {
	a, b := replayThin[float64](t, "thin_naca4_fourier"), replayThin[float32](t, "thin_naca4_fourier")
	t.Logf("float64: %+v; float32: %+v", a, b)
	require(t, a.rows == 29 && a.errorRows == 1 && b.rows == 29 && b.errorRows == 1, a)
}

func TestThinFourierF32PreservesAccuracyAtHighOrders(t *testing.T) {
	for _, mp := range [][2]float32{{0.06, 0.1}, {0.09, 0.9}, {0.02, 0.4}} {
		for _, n := range []uint32{37, 200, 100000} {
			ref, rerr := ThinNaca4Fourier(float64(mp[0]), float64(mp[1]), n)
			if rerr != nil {
				t.Fatal(rerr)
			}
			got, err := ThinNaca4Fourier(mp[0], mp[1], n)
			bound := 64 * float64(0x1p-23) * math.Abs(ref)
			require(t, err == nil && math.Abs(float64(got)-ref) <= bound, got)
		}
	}
}

func TestThinFlatPlateHasNoCamberLoading(t *testing.T) {
	for _, p := range []float64{0, 0.4, 0.95} {
		for _, alpha := range []float64{0, 0.05, -0.1, 0.4} {
			v, err := ThinNaca4(0, p, alpha)
			require(t, err == nil && math.Float64bits(v[0]) == 0 && math.Float64bits(v[3]) == 0, v)
			require(t, math.Abs(v[1]-(math.Pi+math.Pi)*alpha) <= 8*0x1p-52, v)
		}
		for _, n := range []uint32{1, 7, 64, 200, 100000} {
			a, err := ThinNaca4Fourier(0, p, n)
			require(t, err == nil && math.Float64bits(a) == 0, a)
		}
	}
}

func TestThinLiftIsLinearInAlphaAndQuarterChordMomentIsFixed(t *testing.T) {
	zero, zeroErr := ThinNaca4(0.02, 0.4, 0)
	if zeroErr != nil {
		t.Fatal(zeroErr)
	}
	mid, midErr := ThinNaca4(0.02, 0.4, 0.05)
	if midErr != nil {
		t.Fatal(midErr)
	}
	high, highErr := ThinNaca4(0.02, 0.4, 0.1)
	if highErr != nil {
		t.Fatal(highErr)
	}
	tol := 8 * 0x1p-52
	require(t, math.Abs(zero[3]-mid[3]) <= tol && math.Abs(zero[3]-high[3]) <= tol, mid)
	first, second := mid[1]-zero[1], high[1]-mid[1]
	require(t, math.Abs(second-first) <= tol && math.Abs(first-(math.Pi+math.Pi)*0.05) <= tol, first)
}

func TestThinLeadingEdgeMomentIsQuarterChordMinusLiftOverFour(t *testing.T) {
	for _, s := range [][3]float64{{0, 0, 0.1}, {0.02, 0.4, 0}, {0.02, 0.4, 0.05}, {0.02, 0.4, 0.1}, {0.05, 0.05, -0.1}, {0.05, 0.95, 0.05}} {
		v, err := ThinNaca4(s[0], s[1], s[2])
		require(t, err == nil && math.Abs(v[2]-(v[3]-v[1]/4)) <= 1e-14, s)
	}
}

func TestThinNaca2412ZeroLiftAngleIsAboutMinus2Degrees(t *testing.T) {
	v, err := ThinNaca4(0.02, 0.4, 0)
	require(t, err == nil && math.Abs(v[0]*180/math.Pi+2.077) <= 1e-3, v)
}

func TestThinInputErrorsNameTheFirstBadArgument(t *testing.T) {
	nan := math.NaN()
	names := func(err error) string {
		var e *InvalidInputError
		if errors.As(err, &e) {
			return e.Name
		}
		return ""
	}
	_, e1 := ThinNaca4(0.02, 0, 0.1)
	_, e2 := ThinNaca4(0.02, 0.4, nan)
	_, e3 := ThinNaca4Fourier(0.02, 0.4, 0)
	_, e4 := ThinNaca4(nan, 0, nan)
	_, e5 := ThinNaca4Fourier(0.02, 0.4, 100001)
	_, e6 := ThinNaca4Fourier(0.02, 0.4, 100000)
	require(t, names(e1) == "p" && names(e2) == "alpha" && names(e3) == "n" && names(e4) == "m" && names(e5) == "n" && e6 == nil, e1)
}

func thinForeOnly(t float64) thinFactors[float64] {
	return thinFactors[float64]{fore: 1, sinB: math.Sin(t), cosB: math.Cos(t), theta: t}
}

func TestThinGapUsesTheDirectFormAtABreakAngleOfExactlyOne(t *testing.T) {
	s := thinForeOnly(1)
	direct := s.integral0() - s.integral1()
	require(t, math.Float64bits(direct) != math.Float64bits(foreGapSeries(1.0)), direct)
	require(t, math.Float64bits(s.integralGap()) == math.Float64bits(direct), direct)
}

func TestThinGapUsesTheSeriesJustBelowOne(t *testing.T) {
	x := math.Float64frombits(math.Float64bits(1) - 1)
	require(t, math.Float64bits(thinForeOnly(x).integralGap()) == math.Float64bits(foreGapSeries(x)), x)
}
