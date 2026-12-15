package aerobasic

import (
	"errors"
	"math"
	"testing"
)

func errOf[V any](_ V, err error) error { return err }

func wantInvalid(t *testing.T, err error, name string) {
	t.Helper()
	var ii *InvalidInputError
	require(t, errors.As(err, &ii) && ii.Name == name && errors.Is(err, ErrInvalidInput), err)
}

// call runs the replayed function name of the 7 functions of this part on the row c.
func call[T Float](name string, c replayCase) ([]T, error) {
	a := func(i int) T { return arg[T](c, i) }
	te := TrailingEdgeOpen
	if c.trailingEdge() == "closed" {
		te = TrailingEdgeClosed
	}
	switch name {
	case "naca4_thickness":
		v, err := Naca4Thickness(a(0), a(1), te)
		return []T{v}, err
	case "naca4_camber":
		v, err := Naca4Camber(a(0), a(1), a(2))
		return v[:], err
	case "naca4_surface":
		v, err := Naca4Surface(a(0), a(1), a(2), a(3), te)
		return v[:], err
	case "naca4_thickness_max":
		v, err := Naca4ThicknessMax(a(0), te)
		return v[:], err
	case "joukowski_point":
		v, err := JoukowskiPoint(a(0), a(1), a(2))
		return v[:], err
	case "joukowski_lift":
		v, err := JoukowskiLift(a(0), a(1), a(2))
		return v[:], err
	}
	v, err := JoukowskiCp(a(0), a(1), a(2), a(3))
	return []T{v}, err
}

func TestNaca4ThicknessReplayOfTheSevenFunctions(t *testing.T) {
	names := []string{"naca4_thickness", "naca4_camber", "naca4_surface", "naca4_thickness_max", "joukowski_point", "joukowski_lift", "joukowski_cp"}
	rows, bad := []int{114, 245, 296, 24, 101, 82, 66}, []int{12, 7, 8, 4, 3, 2, 2}
	for i, name := range names {
		w := [2]int{rows[i], bad[i]}
		a := replay(t, t, name, func(c replayCase) ([]float64, error) { return call[float64](name, c) })
		b := replay(t, t, name, func(c replayCase) ([]float32, error) { return call[float32](name, c) })
		t.Logf("%s float64: %+v; float32: %+v", name, a, b)
		require(t, a.rows == w[0] && a.errorRows == w[1] && b.rows == w[0] && b.errorRows == w[1], name)
	}
}

func TestNaca4ThicknessScalesAndMaxIsAMaximum(t *testing.T) {
	a, _ := Naca4Thickness(0.06, 0.3, TrailingEdgeOpen)
	b, _ := Naca4Thickness(0.12, 0.3, TrailingEdgeOpen)
	require(t, math.Abs(b-2*a) <= 2*0x1p-52*b, b)
	m, err := Naca4ThicknessMax(0.12, TrailingEdgeOpen)
	require(t, err == nil && math.Abs(m[0]-0.2998278780701444) < 1e-15, m)
	y, _ := Naca4Thickness(0.12, m[0]+1e-3, TrailingEdgeOpen)
	require(t, y < m[1], y)
}

func TestNaca4ThicknessInputsAreChecked(t *testing.T) {
	wantInvalid(t, errOf(Naca4Thickness(0.0, 0.5, TrailingEdgeOpen)), "t")
	wantInvalid(t, errOf(Naca4Thickness(float32(0.12), 1.5, TrailingEdgeClosed)), "x")
	wantInvalid(t, errOf(Naca4Camber(0.02, 0.0, 0.5)), "p")
	wantInvalid(t, errOf(Naca4Camber(0.6, 0.4, 0.5)), "m")
	wantInvalid(t, errOf(Naca4Surface(0.02, 0.4, 2.0, 0.5, TrailingEdgeOpen)), "t")
	wantInvalid(t, errOf(Naca4ThicknessMax(math.NaN(), TrailingEdgeOpen)), "t")
}

func TestNaca4SurfaceSymmetricSectionAndTrailingEdges(t *testing.T) {
	s, err := Naca4Surface(0.0, 0.0, 0.12, 0.25, TrailingEdgeOpen)
	require(t, err == nil && s[0] == s[2] && s[1] == -s[3], s)
	open, _ := Naca4Thickness(0.1, 1.0, TrailingEdgeOpen)
	closed, _ := Naca4Thickness(float32(0.1), 1.0, TrailingEdgeClosed)
	require(t, math.Abs(open-0.00105) < 1e-15 && math.Abs(float64(closed)) < 1e-7, open)
	require(t, TrailingEdgeOpen.String() == "Open" && TrailingEdgeClosed.String() == "Closed", "String")
}
