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

func naca4Replays[T Float](t *testing.T) map[string]replayReport {
	t.Helper()
	fns := map[string]func(replayCase) ([]T, error){
		"naca4_thickness": func(c replayCase) ([]T, error) {
			v, err := Naca4Thickness(arg[T](c, 0), arg[T](c, 1), edgeOf(c))
			return []T{v}, err
		},
		"naca4_camber": func(c replayCase) ([]T, error) {
			v, err := Naca4Camber(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2))
			return v[:], err
		},
		"naca4_surface": func(c replayCase) ([]T, error) {
			v, err := Naca4Surface(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2), arg[T](c, 3), edgeOf(c))
			return v[:], err
		},
		"naca4_thickness_max": func(c replayCase) ([]T, error) {
			v, err := Naca4ThicknessMax(arg[T](c, 0), edgeOf(c))
			return v[:], err
		},
	}
	out := map[string]replayReport{}
	for name, f := range fns {
		out[name] = replay(t, t, name, f)
	}
	return out
}

func TestNaca4ThicknessRowsF64AndF32(t *testing.T) {
	a, b := naca4Replays[float64](t), naca4Replays[float32](t)
	want := map[string][2]int{"naca4_thickness": {114, 12}, "naca4_camber": {245, 7}, "naca4_surface": {296, 8}, "naca4_thickness_max": {24, 4}}
	for name, w := range want {
		t.Logf("%s float64: %+v; float32: %+v", name, a[name], b[name])
		require(t, a[name].rows == w[0] && a[name].errorRows == w[1], name)
		require(t, b[name].rows == w[0] && b[name].errorRows == w[1], name)
	}
}

func TestNaca4ThicknessScalesWithTAndTheMeanLineIsContinuous(t *testing.T) {
	for _, x := range []float64{0.01, 0.3, 0.77} {
		a, _ := Naca4Thickness(0.06, x, TrailingEdgeOpen)
		b, _ := Naca4Thickness(0.12, x, TrailingEdgeOpen)
		require(t, math.Abs(b-2*a) <= 2*0x1p-52*b, x)
	}
	p := 0.4
	below, _ := Naca4Camber(0.04, p, p-1e-9)
	above, _ := Naca4Camber(0.04, p, p)
	require(t, math.Abs(below[0]-above[0]) < 1e-15 && math.Abs(below[1]) < 1e-9, below)
	s, _ := Naca4Surface(0.04, 0.4, 0.15, 0.2, TrailingEdgeClosed)
	yt, _ := Naca4Thickness(0.15, 0.2, TrailingEdgeClosed)
	mid, _ := Naca4Camber(0.04, 0.4, 0.2)
	require(t, math.Abs(math.Hypot(s[0]-0.2, s[1]-mid[0])-yt) < 1e-15, s)
	require(t, math.Abs((s[2]-0.2)-(0.2-s[0])) < 1e-16, s)
}

func TestNaca4ThicknessMaxIsAMaximum(t *testing.T) {
	m, err := Naca4ThicknessMax(0.12, TrailingEdgeOpen)
	require(t, err == nil, err)
	for _, dx := range []float64{-1e-3, 1e-3} {
		y, _ := Naca4Thickness(0.12, m[0]+dx, TrailingEdgeOpen)
		require(t, y < m[1], y)
	}
	require(t, math.Abs(m[0]-0.2998278780701444) < 1e-15 && math.Abs(m[1]-0.06001727308798681) < 1e-16, m)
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
	require(t, err == nil, err)
	require(t, math.Float64bits(s[0]) == math.Float64bits(s[2]), s)
	require(t, math.Float64bits(s[1]) == math.Float64bits(-s[3]), s)
	open, _ := Naca4Thickness(0.1, 1.0, TrailingEdgeOpen)
	require(t, math.Abs(open-0.00105) < 1e-15, open)
	closed, _ := Naca4Thickness(float32(0.1), 1.0, TrailingEdgeClosed)
	require(t, math.Abs(float64(closed)) < 1e-7, closed)
	m, _ := Naca4ThicknessMax(float32(0.2), TrailingEdgeClosed)
	require(t, math.Abs(float64(m[0])-0.3) < 0.01, m)
	require(t, TrailingEdgeOpen.String() == "Open" && TrailingEdgeClosed.String() == "Closed", "String")
}
