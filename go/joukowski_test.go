package aerobasic

import (
	"fmt"
	"math"
	"strconv"
	"testing"
)

func joukowskiReplay[T Float](t *testing.T, name string) replayReport {
	t.Helper()
	return replay(t, t, name, func(c replayCase) ([]T, error) {
		switch name {
		case "joukowski_point":
			v, err := JoukowskiPoint(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2))
			return v[:], err
		case "joukowski_lift":
			v, err := JoukowskiLift(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2))
			return v[:], err
		}
		v, err := JoukowskiCp(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2), arg[T](c, 3))
		return []T{v}, err
	})
}

func TestJoukowskiPointLiftCpRowsF64AndF32(t *testing.T) {
	want := map[string][2]int{"joukowski_point": {101, 3}, "joukowski_lift": {82, 2}, "joukowski_cp": {66, 2}}
	for name, w := range want {
		a, b := joukowskiReplay[float64](t, name), joukowskiReplay[float32](t, name)
		t.Logf("%s float64: %+v; float32: %+v", name, a, b)
		require(t, a.rows == w[0] && a.errorRows == w[1] && b.rows == w[0] && b.errorRows == w[1], name)
	}
}

func TestJoukowskiLiftTrailingEdgeZeroCirculationAndFlatPlate(t *testing.T) {
	for _, c := range [][2]float64{{0, 0}, {0.1, 0.2}, {0.5, 0.5}} {
		beta := math.Atan2(c[1], 1+c[0])
		p, err := JoukowskiPoint(c[0], c[1], -beta)
		require(t, err == nil && math.Abs(p[0]-2) <= 1e-15 && math.Abs(p[1]) <= 1e-15, p)
		l, err := JoukowskiLift(c[0], c[1], -beta)
		require(t, err == nil && math.Abs(l[2]) <= 1e-16, l)
	}
	for _, alpha := range []float64{-0.4, 0.1, 0.7} {
		l, err := JoukowskiLift(0.0, 0.0, alpha)
		require(t, err == nil && math.Abs(l[1]-4) <= 1e-15 && math.Abs(l[0]-2*math.Pi*math.Sin(alpha)) <= 1e-14, l)
	}
}

func TestJoukowskiCpSymmetricPressureAndInputErrors(t *testing.T) {
	up, _ := JoukowskiCp(0.1, 0.0, 0.0, 1.5)
	lo, _ := JoukowskiCp(0.1, 0.0, 0.0, -1.5)
	require(t, math.Abs(up-lo) <= 8*0x1p-52, up-lo)
	nan, inf := math.NaN(), math.Inf(1)
	_, err := JoukowskiPoint(0.6, nan, nan)
	wantInvalid(t, err, "mux")
	_, err = JoukowskiLift(0.1, nan, nan)
	wantInvalid(t, err, "muy")
	_, err = JoukowskiCp(0.1, 0.2, nan, inf)
	wantInvalid(t, err, "alpha")
	_, err = JoukowskiCp(0.1, 0.2, 0.0, inf)
	wantInvalid(t, err, "theta")
	_, err = JoukowskiCp(0.0, 0.0, 0.0, 0.0)
	require(t, fmt.Sprint(err) == (&NotFiniteError{}).Error(), err)
}

// sameAsCast checks the narrowing against the exact decimal expansion parsed as float32.
func sameAsCast(t *testing.T, v float64) {
	t.Helper()
	ours := fromF64[float32](v)
	if math.IsNaN(v) {
		bits := math.Float32bits(ours)
		require(t, isNaN(ours) && uint64(bits>>31) == math.Float64bits(v)>>63 && bits&0x0040_0000 != 0, v)
		return
	}
	cast, _ := strconv.ParseFloat(strconv.FormatFloat(v, 'e', 800, 64), 32)
	require(t, math.Float32bits(ours) == math.Float32bits(float32(cast)), v)
}

func TestJoukowskiLiftNarrowingKeepsSignNaNAndBoundaries(t *testing.T) {
	minNormal := float64(math.SmallestNonzeroFloat32 * 0x1p23)
	maxSub := float64(math.Float32frombits(0x007f_ffff))
	for _, v := range []float64{0, 1, minNormal, maxSub, math.MaxFloat32, math.Inf(1), 1e300, 1e-300, maxSub * 1.0000001} {
		sameAsCast(t, v)
		sameAsCast(t, -v)
	}
	for _, bits := range []uint64{0x7ff8_0000_0000_0000, 0xfff8_0000_0000_0000, 0x7ff0_0000_0000_0001, 0xfff0_0000_0000_0001} {
		sameAsCast(t, math.Float64frombits(bits))
	}
	for k := uint64(0); k < 64; k++ {
		sameAsCast(t, math.Float64frombits(math.Float64bits(minNormal)+k<<26))
		sameAsCast(t, math.Float64frombits(math.Float64bits(minNormal)-k<<26))
	}
	got := math.Float32bits(fromF64[float32](math.Float64frombits(0x7ff0_0000_2000_0000)))
	require(t, got == 0x7fc0_0001, got)
}

func TestJoukowskiLiftChordAndLeadingEdgeSearchOnTheValidSquare(t *testing.T) {
	chordCheck[float64](t)
	chordCheck[float32](t)
	const mux, muy = 2.0434060017578304e-2, 4.864880685927346e-1
	centre, x := math.Pi, 0.0
	for _, st := range [][2]float64{{1e-3, 1500}, {1e-6, 2000}, {1e-8, 200}, {1e-11, 5000}} {
		x = math.Inf(1)
		best := centre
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

func chordCheck[T Float](t *testing.T) {
	t.Helper()
	for _, c := range [][2]float64{{0, 0}, {0.5, 0}, {0, 0.5}, {0.5, 0.5}, {0.25, 0.25}} {
		mux, muy := fromF64[T](c[0]), fromF64[T](c[1])
		l, err := JoukowskiLift(mux, muy, fromF64[T](0.1))
		require(t, err == nil && l[1] > 0, l)
		minX := math.Inf(1)
		for k := 0; k <= 720; k++ {
			p, _ := JoukowskiPoint(mux, muy, fromF64[T](float64(k)*math.Pi/360))
			minX = math.Min(minX, float64(p[0]))
		}
		eps, chord := float64(epsilon[T]()), float64(l[1])
		require(t, chord >= 2-minX-8*eps*chord && chord <= 2-minX+1e-3, fmt.Sprint(c, chord, minX))
	}
}
