package aerobasic

import (
	"fmt"
	"math"
	"strconv"
	"testing"
)

func TestJoukowskiLiftTrailingEdgeFlatPlateAndCpSymmetry(t *testing.T) {
	beta := math.Atan2(0.2, 1.1)
	p, err := JoukowskiPoint(0.1, 0.2, -beta)
	require(t, err == nil && math.Abs(p[0]-2) <= 1e-15 && math.Abs(p[1]) <= 1e-15, p)
	l, err := JoukowskiLift(0.1, 0.2, -beta)
	require(t, err == nil && math.Abs(l[2]) <= 1e-16, l)
	l, err = JoukowskiLift(0.0, 0.0, 0.7)
	require(t, err == nil && math.Abs(l[1]-4) <= 1e-15 && math.Abs(l[0]-2*math.Pi*math.Sin(0.7)) <= 1e-14, l)
	up, _ := JoukowskiCp(0.1, 0.0, 0.0, 1.5)
	lo, _ := JoukowskiCp(0.1, 0.0, 0.0, -1.5)
	require(t, math.Abs(up-lo) <= 8*0x1p-52, up-lo)
}

func TestJoukowskiInputErrorsFollowArgumentOrder(t *testing.T) {
	nan, inf := math.NaN(), math.Inf(1)
	wantInvalid(t, errOf(JoukowskiPoint(0.6, nan, nan)), "mux")
	wantInvalid(t, errOf(JoukowskiLift(0.1, nan, nan)), "muy")
	wantInvalid(t, errOf(JoukowskiCp(0.1, 0.2, nan, inf)), "alpha")
	wantInvalid(t, errOf(JoukowskiCp(0.1, 0.2, 0.0, inf)), "theta")
	require(t, fmt.Sprint(errOf(JoukowskiCp(0.0, 0.0, 0.0, 0.0))) == (&NotFiniteError{}).Error(), "0/0")
}

func TestJoukowskiLiftNarrowingKeepsSignNaNAndBoundaries(t *testing.T) {
	minN := math.Float64bits(float64(math.SmallestNonzeroFloat32 * 0x1p23))
	vs := []float64{0, 1, math.MaxFloat32, math.Inf(1), 1e300, 1e-300}
	for k := uint64(0); k < 8; k++ {
		vs = append(vs, math.Float64frombits(minN+k<<26), math.Float64frombits(minN-k<<26))
	}
	for _, v := range vs {
		vs = append(vs, -v)
	}
	for _, v := range append(vs, math.Float64frombits(0x7ff8_0000_0000_0000), math.Float64frombits(0xfff0_0000_0000_0001), math.Float64frombits(0x7ff0_0000_2000_0000)) {
		ours, bits := fromF64[float32](v), math.Float32bits(fromF64[float32](v))
		if math.IsNaN(v) {
			require(t, isNaN(ours) && uint64(bits>>31) == math.Float64bits(v)>>63 && bits&0x0040_0000 != 0, v)
			continue
		}
		cast, _ := strconv.ParseFloat(strconv.FormatFloat(v, 'e', 800, 64), 32)
		require(t, bits == math.Float32bits(float32(cast)), v)
	}
}

func chordCheck[T Float](t *testing.T) {
	t.Helper()
	for _, c := range [][2]float64{{0, 0}, {0.5, 0.5}, {0.25, 0.25}} {
		mux, muy := fromF64[T](c[0]), fromF64[T](c[1])
		l, err := JoukowskiLift(mux, muy, fromF64[T](0.1))
		minX := math.Inf(1)
		for k := 0; k <= 720; k++ {
			p, _ := JoukowskiPoint(mux, muy, fromF64[T](float64(k)*math.Pi/360))
			minX = math.Min(minX, float64(p[0]))
		}
		eps, chord := float64(epsilon[T]()), float64(l[1])
		require(t, err == nil && chord >= 2-minX-8*eps*chord && chord <= 2-minX+1e-3, fmt.Sprint(c, chord, minX))
	}
}

func TestJoukowskiLiftChordAndLeadingEdgeSearchOnTheValidSquare(t *testing.T) {
	chordCheck[float64](t)
	chordCheck[float32](t)
	const mux, muy = 2.0434060017578304e-2, 4.864880685927346e-1
	centre, x, best := math.Pi, 0.0, 0.0
	for _, st := range [][2]float64{{1e-3, 1500}, {1e-6, 2000}, {1e-8, 200}, {1e-11, 5000}} {
		x, best = math.Inf(1), centre
		for k := -int(st[1]); k <= int(st[1]); k++ {
			th := centre + float64(k)*st[0]
			if p, _ := JoukowskiPoint(mux, muy, th); p[0] < x {
				x, best = p[0], th
			}
		}
		centre = best
	}
	l, err := JoukowskiLift(mux, muy, 0.1)
	require(t, err == nil && math.Float64bits(l[1]) == math.Float64bits(2-x), l)
}
