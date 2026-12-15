package aerobasic

import (
	"fmt"
	"math"
	"strconv"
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

func TestJoukowskiLiftNarrowingKeepsSignNaNAndBoundaries(t *testing.T) {
	minN := math.Float64bits(float64(math.SmallestNonzeroFloat32 * 0x1p23))
	vs := []float64{0, 1, math.MaxFloat32, math.Inf(1), 1e300, 1e-300, math.Float64frombits(0x7ff8_0000_0000_0000), math.Float64frombits(0xfff0_0000_0000_0001), math.Float64frombits(0x7ff0_0000_2000_0000), math.Float64frombits(0x7ff8_0000_2000_0000), math.Float64frombits(0xfff0_0000_2000_0000), math.Float64frombits(0xfff8_0000_2000_0000), math.Float64frombits(minN), float64(math.Float32frombits(0x007f_ffff)), float64(math.SmallestNonzeroFloat32) / 2, float64(math.SmallestNonzeroFloat32) * 0.75, float64(math.Float32frombits(0x007f_ffff)) + float64(math.SmallestNonzeroFloat32)/2, float64(math.Float32frombits(0x007f_ffff)) + float64(math.SmallestNonzeroFloat32)*0.75, float64(math.MaxFloat32) + 0x1p103, float64(math.MaxFloat32) + 0x1p102}
	for k := uint64(0); k < 64; k++ {
		vs = append(vs, math.Float64frombits(minN+k<<26), math.Float64frombits(minN-k<<26))
	}
	for i := range vs {
		vs = append(vs, -vs[i])
	}
	for _, v := range vs {
		ours, bits := fromF64[float32](v), math.Float32bits(fromF64[float32](v))
		if math.IsNaN(v) {
			require(t, isNaN(ours) && uint64(bits>>31) == math.Float64bits(v)>>63 && bits == uint32(math.Float64bits(v)>>32)&0x8000_0000|uint32(math.Float64bits(v)>>29)&0x007f_ffff|0x7fc0_0000, v)
			continue
		}
		cast, _ := strconv.ParseFloat(strconv.FormatFloat(v, 'e', 800, 64), 32)
		require(t, bits == math.Float32bits(float32(cast)), v)
	}
}

func chordCheck[T Float](t *testing.T) {
	t.Helper()
	for k := 0; k < 121; k++ {
		c := [2]float64{float64(k/11) * 0.05, float64(k%11) * 0.05}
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
		x = math.Inf(1)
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
