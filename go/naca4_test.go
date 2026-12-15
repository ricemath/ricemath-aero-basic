package aerobasic

import (
	"errors"
	"math"
	"testing"
)

func wantInvalid(t *testing.T, err error, name string) {
	t.Helper()
	var ii *InvalidInputError
	require(t, errors.As(err, &ii) && ii.Name == name && errors.Is(err, ErrInvalidInput), err)
}

func edgeOf(c replayCase) TrailingEdge {
	if c.trailingEdge() == "closed" {
		return TrailingEdgeClosed
	}
	return TrailingEdgeOpen
}

func naca4Replay[T Float](t *testing.T, name string) replayReport {
	t.Helper()
	return replay(t, t, name, func(c replayCase) ([]T, error) {
		switch name {
		case "naca4_thickness":
			v, err := Naca4Thickness(arg[T](c, 0), arg[T](c, 1), edgeOf(c))
			return []T{v}, err
		case "naca4_camber":
			v, err := Naca4Camber(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2))
			return v[:], err
		case "naca4_surface":
			v, err := Naca4Surface(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2), arg[T](c, 3), edgeOf(c))
			return v[:], err
		}
		v, err := Naca4ThicknessMax(arg[T](c, 0), edgeOf(c))
		return v[:], err
	})
}

func TestNaca4ThicknessRowsF64AndF32(t *testing.T) {
	want := map[string][2]int{"naca4_thickness": {114, 12}, "naca4_camber": {245, 7}, "naca4_surface": {296, 8}, "naca4_thickness_max": {24, 4}}
	for name, w := range want {
		a, b := naca4Replay[float64](t, name), naca4Replay[float32](t, name)
		t.Logf("%s float64: %+v; float32: %+v", name, a, b)
		require(t, a.rows == w[0] && a.errorRows == w[1] && b.rows == w[0] && b.errorRows == w[1], name)
	}
}

func TestNaca4ThicknessScalesWithTAndTheMeanLineIsContinuous(t *testing.T) {
	a, _ := Naca4Thickness(0.06, 0.3, TrailingEdgeOpen)
	b, _ := Naca4Thickness(0.12, 0.3, TrailingEdgeOpen)
	require(t, math.Abs(b-2*a) <= 2*0x1p-52*b, b)
	below, _ := Naca4Camber(0.04, 0.4, 0.4-1e-9)
	above, _ := Naca4Camber(0.04, 0.4, 0.4)
	require(t, math.Abs(below[0]-above[0]) < 1e-15 && math.Abs(below[1]) < 1e-9, below)
}

func TestNaca4ThicknessMaxIsAMaximum(t *testing.T) {
	m, err := Naca4ThicknessMax(0.12, TrailingEdgeOpen)
	require(t, err == nil && math.Abs(m[0]-0.2998278780701444) < 1e-15, m)
	for _, dx := range []float64{-1e-3, 1e-3} {
		y, _ := Naca4Thickness(0.12, m[0]+dx, TrailingEdgeOpen)
		require(t, y < m[1], y)
	}
}

func TestNaca4ThicknessInputsAreChecked(t *testing.T) {
	_, err := Naca4Thickness(0.0, 0.5, TrailingEdgeOpen)
	wantInvalid(t, err, "t")
	_, err = Naca4Thickness(float32(0.12), 1.5, TrailingEdgeClosed)
	wantInvalid(t, err, "x")
	_, err = Naca4Camber(0.02, 0.0, 0.5)
	wantInvalid(t, err, "p")
	_, err = Naca4Camber(0.6, 0.4, 0.5)
	wantInvalid(t, err, "m")
	_, err = Naca4Surface(0.02, 0.4, 2.0, 0.5, TrailingEdgeOpen)
	wantInvalid(t, err, "t")
	_, err = Naca4ThicknessMax(math.NaN(), TrailingEdgeOpen)
	wantInvalid(t, err, "t")
}

func TestNaca4SurfaceSymmetricSectionAndTrailingEdges(t *testing.T) {
	s, err := Naca4Surface(0.0, 0.0, 0.12, 0.25, TrailingEdgeOpen)
	require(t, err == nil && s[0] == s[2] && s[1] == -s[3], s)
	open, _ := Naca4Thickness(0.1, 1.0, TrailingEdgeOpen)
	closed, _ := Naca4Thickness(float32(0.1), 1.0, TrailingEdgeClosed)
	require(t, math.Abs(open-0.00105) < 1e-15 && math.Abs(float64(closed)) < 1e-7, open)
	require(t, TrailingEdgeOpen.String() == "Open" && TrailingEdgeClosed.String() == "Closed", "String")
}
