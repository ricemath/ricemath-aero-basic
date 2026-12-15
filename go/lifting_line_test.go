package aerobasic

import (
	"errors"
	"math"
	"testing"
)

func replayWing[T Float](t *testing.T, name string) replayReport {
	return replay(t, t, name, func(c replayCase) ([]T, error) {
		if name == "elliptic_wing" {
			v, err := EllipticWing(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2))
			return v[:], err
		}
		n := c.count()
		v, err := LiftingLine(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2), arg[T](c, 3), arg[T](c, 4), n, make([]T, n*(n+1)))
		if err == nil && arg[T](c, 3) == 0 {
			require(t, v[2] <= 1, v)
		}
		return v[:], err
	})
}

func TestLiftingLineRows(t *testing.T) {
	a, b := replayWing[float64](t, "lifting_line"), replayWing[float32](t, "lifting_line")
	t.Logf("float64: %+v; float32: %+v", a, b)
	require(t, a.rows == 31 && b.rows == 31 && a.errorRows == 7 && b.errorRows == 7, a)
}

func TestEllipticWingRows(t *testing.T) {
	a, b := replayWing[float64](t, "elliptic_wing"), replayWing[float32](t, "elliptic_wing")
	t.Logf("float64: %+v; float32: %+v", a, b)
	require(t, a.rows == 12 && b.rows == 12 && a.errorRows == 3 && b.errorRows == 3, a)
}

func TestLiftingLineInducedDragIdentityAndSpanEfficiency(t *testing.T) {
	for _, ar := range []float64{2, 8, 20} {
		for _, taper := range []float64{0, 0.4, 1, 10} {
			for _, washout := range []float64{0, 0.03} {
				v, err := LiftingLine(ar, taper, 0.1, washout, 2*math.Pi, 20, make([]float64, 420))
				drag := v[0] * v[0] / (math.Pi * ar * v[2])
				require(t, err == nil && math.Abs(v[1]-drag) <= 1e-14*math.Abs(drag) && v[2] > 0 && v[2] <= 1, v)
				if ar == 8 && taper == 0.4 && washout == 0 {
					require(t, v[2] > 0.98, v)
				}
			}
		}
	}
}

func TestLiftingLineUntwistedLiftIsLinearInAngle(t *testing.T) {
	w := make([]float64, 420)
	a, ea := LiftingLine(8.0, 0.4, 0.05, 0.0, 2*math.Pi, 20, w)
	b, eb := LiftingLine(8.0, 0.4, 0.1, 0.0, 2*math.Pi, 20, w)
	require(t, ea == nil && eb == nil && math.Abs(b[0]-2*a[0]) <= 8*0x1p-52*math.Abs(b[0]), b)
}

func TestEllipticWingDragIdentityIncludingZeroAndNegativeLift(t *testing.T) {
	for _, ar := range []float64{0.5, 8, 100} {
		for _, alpha := range []float64{-0.1, 0, 0.1} {
			v, err := EllipticWing(ar, 2*math.Pi, alpha)
			drag := v[0] * v[0] / (math.Pi * ar)
			require(t, err == nil && math.Abs(v[1]-drag) <= 0x1p-52*math.Abs(drag), v)
		}
	}
}

func liftingLineOrder[T Float](t *testing.T) {
	nan, inf := T(math.NaN()), T(math.Inf(1))
	w := make([]T, 72)
	for i, a := range [][5]T{{0, -0.1, nan, nan, 0}, {8, -0.1, nan, nan, 0}, {8, 10.1, 0.1, 0, 6}, {8, 0.4, nan, nan, 0}, {8, 0.4, 0.1, inf, 0}, {8, 0.4, 0.1, 0, 0}} {
		wantInvalid(t, errOf(LiftingLine(a[0], a[1], a[2], a[3], a[4], 8, w)), []string{"aspect_ratio", "taper", "taper", "alpha_root", "washout", "a0"}[i])
	}
	for _, n := range []int{-1, 0, 501, int(^uint(0) >> 1)} {
		wantInvalid(t, errOf(LiftingLine(T(8), 0.4, 0.1, 0, 6, n, w)), "n")
	}
	wantInvalid(t, errOf(LiftingLine(T(8), 0.4, 0.1, 0, 6, 8, w[:71])), "work")
	var nf *NotFiniteError
	require(t, errors.As(errOf(LiftingLine(T(8), 0.4, 0, 0, 6, 8, w)), &nf), "zero loading")
	wantInvalid(t, errOf(LiftingLine(T(math.SmallestNonzeroFloat64), 0.4, 0.1, 0, 6, 8, w)), "a")
}

func TestLiftingLineInvalidInputsAreCheckedInArgumentOrder(t *testing.T) {
	liftingLineOrder[float64](t)
	// The smallest float64 becomes zero in float32; matrix overflow is checked separately for float64.
	w := make([]float32, 72)
	wantInvalid(t, errOf(LiftingLine(float32(8), 0.4, 0.1, 0, 6, 8, w[:71])), "work")
	wantInvalid(t, errOf(EllipticWing(0.0, 0.0, math.NaN())), "aspect_ratio")
	wantInvalid(t, errOf(EllipticWing(8.0, 0.0, math.NaN())), "a0")
	wantInvalid(t, errOf(EllipticWing(8.0, 6.0, math.NaN())), "alpha")
	require(t, errors.Is(errOf(EllipticWing(8.0, math.MaxFloat64, math.MaxFloat64)), ErrNotFinite), "overflow")
}

func TestLiftingLineSingleTermAndExtraWorkspace(t *testing.T) {
	w := []float64{123, 123, 123, 123}
	v, err := LiftingLine(8.0, 0.4, 0.1, 0.0, 6.0, 1, w)
	require(t, err == nil && v[0] > 0 && v[1] > 0 && math.Abs(v[2]-1) < 0x1p-52 && w[2] == 123 && w[3] == 123, v)
}
