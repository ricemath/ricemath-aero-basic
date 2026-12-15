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

func checkJoukowskiRows(t *testing.T, name string, rows, errRows int) {
	t.Helper()
	a, b := joukowskiReplay[float64](t, name), joukowskiReplay[float32](t, name)
	t.Logf("%s float64: %+v; float32: %+v", name, a, b)
	require(t, a.rows == rows && a.errorRows == errRows && b.rows == rows && b.errorRows == errRows, name)
}

func TestJoukowskiPointRowsF64AndF32(t *testing.T) {
	checkJoukowskiRows(t, "joukowski_point", 101, 3)
}

func TestJoukowskiLiftRowsF64AndF32(t *testing.T) {
	checkJoukowskiRows(t, "joukowski_lift", 82, 2)
}

func TestJoukowskiCpRowsF64AndF32(t *testing.T) {
	checkJoukowskiRows(t, "joukowski_cp", 66, 2)
}

func TestJoukowskiTrailingEdgeAndZeroCirculation(t *testing.T) {
	for _, c := range [][2]float64{{0, 0}, {0.1, 0.2}, {0.5, 0.5}} {
		beta := math.Atan2(c[1], 1+c[0])
		p, err := JoukowskiPoint(c[0], c[1], -beta)
		require(t, err == nil && math.Abs(p[0]-2) <= 1e-15 && math.Abs(p[1]) <= 1e-15, p)
		l, err := JoukowskiLift(c[0], c[1], -beta)
		require(t, err == nil && math.Abs(l[2]) <= 1e-16, l)
	}
}

func TestJoukowskiLiftFlatPlateChordAndLift(t *testing.T) {
	for _, alpha := range []float64{-0.4, 0, 0.1, 0.7} {
		l, err := JoukowskiLift(0.0, 0.0, alpha)
		require(t, err == nil && math.Abs(l[1]-4) <= 1e-15, l)
		require(t, math.Abs(l[0]-2*math.Pi*math.Sin(alpha)) <= 1e-14, l)
	}
}

func TestJoukowskiCpSymmetricPressureAtZeroIncidence(t *testing.T) {
	for _, theta := range []float64{0.5, 1.5, 3} {
		up, _ := JoukowskiCp(0.1, 0.0, 0.0, theta)
		lo, _ := JoukowskiCp(0.1, 0.0, 0.0, -theta)
		require(t, math.Abs(up-lo) <= 8*0x1p-52, up-lo)
	}
}

func TestJoukowskiInputErrorsFollowArgumentOrder(t *testing.T) {
	nan, inf := math.NaN(), math.Inf(1)
	for _, bad := range []float64{-0.1, 0.6, nan, inf} {
		_, err := JoukowskiPoint(bad, bad, nan)
		wantInvalid(t, err, "mux")
		_, err = JoukowskiLift(0.1, bad, nan)
		wantInvalid(t, err, "muy")
		_, err = JoukowskiCp(bad, bad, nan, nan)
		wantInvalid(t, err, "mux")
		_, err = JoukowskiCp(0.1, bad, nan, nan)
		wantInvalid(t, err, "muy")
	}
	_, err := JoukowskiPoint(0.1, 0.2, inf)
	wantInvalid(t, err, "theta")
	_, err = JoukowskiLift(0.1, 0.2, nan)
	wantInvalid(t, err, "alpha")
	_, err = JoukowskiCp(0.1, 0.2, nan, inf)
	wantInvalid(t, err, "alpha")
	_, err = JoukowskiCp(0.1, 0.2, 0.0, inf)
	wantInvalid(t, err, "theta")
	_, err = JoukowskiCp(0.0, 0.0, 0.0, 0.0)
	require(t, err != nil && fmt.Sprint(err) == (&NotFiniteError{}).Error(), err)
}

func TestJoukowskiLiftReferenceRows(t *testing.T) {
	require(t, joukowskiReplay[float64](t, "joukowski_lift").rows > 0, "f64 rows")
	require(t, joukowskiReplay[float32](t, "joukowski_lift").rows > 0, "f32 rows")
}

func TestJoukowskiLiftNarrowingPreservesNaNPayloadBits(t *testing.T) {
	for _, c := range [][2]uint64{
		{0x7ff0_0000_2000_0000, 0x7fc0_0001},
		{0x7ff8_0000_2000_0000, 0x7fc0_0001},
		{0xfff0_0000_2000_0000, 0xffc0_0001},
		{0xfff8_0000_2000_0000, 0xffc0_0001},
	} {
		got := math.Float32bits(fromF64[float32](math.Float64frombits(c[0])))
		require(t, uint64(got) == c[1], fmt.Sprintf("%#x: got %#x", c[0], got))
	}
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

func TestJoukowskiLiftNarrowingKeepsTheSignBitOnEveryClass(t *testing.T) {
	minNormal := float64(math.SmallestNonzeroFloat32 * 0x1p23)
	maxSub := float64(math.Float32frombits(0x007f_ffff))
	for _, v := range []float64{0, 1, minNormal, maxSub, math.MaxFloat32, math.Inf(1), 1e300, 1e-300} {
		sameAsCast(t, v)
		sameAsCast(t, -v)
	}
}

func TestJoukowskiLiftNarrowingOfNaNAndInfinity(t *testing.T) {
	for _, bits := range []uint64{0x7ff8_0000_0000_0000, 0xfff8_0000_0000_0000, 0x7ff0_0000_0000_0001, 0xfff0_0000_0000_0001} {
		sameAsCast(t, math.Float64frombits(bits))
	}
	sameAsCast(t, math.Inf(1))
	sameAsCast(t, math.Inf(-1))
}

func TestJoukowskiLiftNarrowingAtTheNormalAndSubnormalBoundary(t *testing.T) {
	minNormal := float64(math.SmallestNonzeroFloat32 * 0x1p23)
	for k := uint64(0); k < 64; k++ {
		sameAsCast(t, math.Float64frombits(math.Float64bits(minNormal)+k<<26))
		sameAsCast(t, math.Float64frombits(math.Float64bits(minNormal)-k<<26))
	}
	maxSub := float64(math.Float32frombits(0x007f_ffff))
	tiny := float64(math.Float32frombits(1))
	halfUlp := tiny / 2
	for _, v := range []float64{maxSub + halfUlp, maxSub + halfUlp*1.5, tiny / 2, tiny * 0.75} {
		sameAsCast(t, v)
	}
	maxHalf := math.MaxFloat32 - float64(math.Float32frombits(0x7f7f_fffe))
	sameAsCast(t, math.MaxFloat32+maxHalf/2)
	sameAsCast(t, math.MaxFloat32+maxHalf/4)
}

func TestJoukowskiLiftLeadingEdgeSearchOnTheValidSquare(t *testing.T) {
	for _, c := range [][2]float64{{0, 0}, {0.5, 0}, {0, 0.5}, {0.5, 0.5}, {0.25, 0.25}} {
		l, err := JoukowskiLift(c[0], c[1], 0.1)
		require(t, err == nil && isFinite(l[0]) && l[1] > 0 && isFinite(l[2]), l)
		_, err = JoukowskiLift(float32(c[0]), float32(c[1]), float32(0.1))
		require(t, err == nil, err)
	}
	l, _ := JoukowskiLift(0.0, 0.0, 0.3)
	require(t, l[1] == 4, l)
}

// TestJoukowskiLiftBreakAngleOfExactlyOne ports only the search of the Rust test for inputs
// whose break angle is exactly 1 rad; thin_naca4 is not part of this row.
func TestJoukowskiLiftBreakAngleOfExactlyOne(t *testing.T) {
	p0 := (1 - math.Cos(1)) / 2
	hits := 0
	for k := uint64(0); k < 400; k++ {
		p := math.Float64frombits(math.Float64bits(p0) - 200 + k)
		s := 2 * math.Sqrt(float64(p*(1-p)))
		if atan2(s, 1-(p+p)) == 1 {
			hits++
		}
	}
	require(t, hits > 0, hits)
}

func chordIsTheLargestExtent[T Float](t *testing.T) {
	t.Helper()
	eps := float64(epsilon[T]())
	for i := 0; i <= 10; i++ {
		for j := 0; j <= 10; j++ {
			mux, muy := fromF64[T](float64(i)*0.05), fromF64[T](float64(j)*0.05)
			l, err := JoukowskiLift(mux, muy, fromF64[T](0.1))
			require(t, err == nil, err)
			chord := float64(l[1])
			minX := math.Inf(1)
			for k := 0; k <= 720; k++ {
				p, err := JoukowskiPoint(mux, muy, fromF64[T](float64(k)*math.Pi/360))
				require(t, err == nil, err)
				minX = math.Min(minX, float64(p[0]))
			}
			require(t, chord >= 2-minX-8*eps*chord, fmt.Sprintf("%v %v: chord %v below %v", mux, muy, chord, 2-minX))
			require(t, chord <= 2-minX+1e-3, fmt.Sprintf("%v %v: chord %v above %v", mux, muy, chord, 2-minX))
		}
	}
}

func TestJoukowskiLiftChordIsTheLargestSurfaceExtentF64(t *testing.T) {
	chordIsTheLargestExtent[float64](t)
}

func TestJoukowskiLiftChordIsTheLargestSurfaceExtentF32(t *testing.T) {
	chordIsTheLargestExtent[float32](t)
}

func smallestX(mux, muy, centre, step float64, n int) (x, theta float64) {
	x = math.Inf(1)
	for k := -n; k <= n; k++ {
		th := centre + float64(k)*step
		p, _ := JoukowskiPoint(mux, muy, th)
		if p[0] < x {
			x, theta = p[0], th
		}
	}
	return x, theta
}

func TestJoukowskiLiftChordReachesTheSmallestSurfaceXToTheLastBit(t *testing.T) {
	mux, muy := 2.0434060017578304e-2, 4.864880685927346e-1
	_, coarse := smallestX(mux, muy, math.Pi, 1e-3, 1500)
	_, fine := smallestX(mux, muy, coarse, 1e-6, 2000)
	_, finer := smallestX(mux, muy, fine, 1e-8, 200)
	x, _ := smallestX(mux, muy, finer, 1e-11, 5000)
	l, err := JoukowskiLift(mux, muy, 0.1)
	require(t, err == nil && math.Float64bits(l[1]) == math.Float64bits(2-x), l)
}
