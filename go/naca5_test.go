package aerobasic

import (
	"math"
	"testing"
)

func replayNaca5[T Float](t *testing.T, name string) replayReport {
	return replay(t, t, name, func(c replayCase) ([]T, error) {
		a := func(i int) T { return arg[T](c, i) }
		switch name {
		case "naca5_constants":
			v, e := Naca5Constants(a(0), a(1))
			return v[:], e
		case "naca5_camber":
			v, e := Naca5Camber(a(0), a(1), a(2))
			return v[:], e
		default:
			te := TrailingEdgeOpen
			if c.trailingEdge() == "closed" {
				te = TrailingEdgeClosed
			}
			v, e := Naca5Surface(a(0), a(1), a(2), a(3), te)
			return v[:], e
		}
	})
}

func TestNaca5ConstantsCamberSurfaceRows(t *testing.T) {
	for i, name := range []string{"naca5_constants", "naca5_camber", "naca5_surface"} {
		a, b := replayNaca5[float64](t, name), replayNaca5[float32](t, name)
		t.Logf("%s float64: %+v; float32: %+v", name, a, b)
		rows, bad := []int{27, 74, 84}[i], []int{5, 2, 4}[i]
		require(t, a.rows == rows && b.rows == rows && a.errorRows == bad && b.errorRows == bad, name)
	}
}

func TestNaca5CamberSlopeIsZeroAtLargestCamber(t *testing.T) {
	for _, p := range []float64{0.05, 0.15, 0.25} {
		v, e := Naca5Camber(0.3, p, p)
		require(t, e == nil && math.Abs(v[1]) < 1e-13, v)
	}
}

func TestNaca5CamberScalesWithDesignCl(t *testing.T) {
	for _, p := range []float64{0.05, 0.15, 0.4} {
		for _, x := range []float64{0, 1e-8, 0.1, p, 0.5, 1} {
			for _, cl := range []float64{0.15, 1} {
				a, ea := Naca5Camber(cl, p, x)
				b, eb := Naca5Camber(2*cl, p, x)
				scale := math.Max(math.Max(math.Abs(a[0]), math.Abs(b[0])), 2*cl/10)
				require(t, ea == nil && eb == nil && math.Abs(b[0]-2*a[0]) <= 8*0x1p-52*scale, b)
			}
		}
	}
}

func TestNaca5CamberMeanLineIsContinuousAtM(t *testing.T) {
	for _, p := range []float64{0.05, 0.15, 0.25, 0.4} {
		c, e := Naca5Constants(0.3, p)
		m, k := c[0], c[1]
		at, ea := Naca5Camber(0.3, p, m)
		below, eb := Naca5Camber(0.3, p, math.Nextafter(m, 0))
		front := k / 6 * (m * (m*(m-3*m) + m*m*(3-m)))
		back := k * m * m * m / 6 * (1 - m)
		require(t, e == nil && ea == nil && eb == nil && m > p && m < 1 && math.Abs(at[0]-below[0]) < 1e-15 && math.Abs(front-back) < 1e-15 && math.Abs(at[0]-back) < 1e-15, c)
	}
}

func TestNaca5ConstantsOf230MeanLine(t *testing.T) {
	c, e := Naca5Constants(0.3, 0.15)
	require(t, e == nil && math.Abs(c[0]-0.202682) < 1e-6 && math.Abs(c[1]-15.91965) < 1e-4, c)
}

func naca5InputNames[T Float](t *testing.T) {
	for _, p := range []T{0.049, 0.41} {
		wantInvalid(t, errOf(Naca5Constants(T(0.3), p)), "p")
	}
	wantInvalid(t, errOf(Naca5Camber(T(0), 0.15, 0.5)), "design_cl")
	for i, a := range [][4]T{{0.3, 0.15, 0, 0.5}, {0, 0.01, 0, -1}, {0.3, 0.49, 0, -1}, {0.3, 0.15, 0, -1}, {0.3, 0.15, 0.12, 1.5}} {
		wantInvalid(t, errOf(Naca5Surface(a[0], a[1], a[2], a[3], TrailingEdgeClosed)), []string{"t", "design_cl", "p", "t", "x"}[i])
	}
	for _, a := range [][2]T{{2, 0.05}, {0.001, 0.4}} {
		require(t, errOf(Naca5Constants(a[0], a[1])) == nil, a)
	}
	for _, a := range [][3]T{{0.3, 0.05, 0}, {0.3, 0.4, 1}} {
		require(t, errOf(Naca5Camber(a[0], a[1], a[2])) == nil, a)
	}
	require(t, errOf(Naca5Surface(T(0.3), 0.15, 1, 1, TrailingEdgeClosed)) == nil, "upper endpoints")
	require(t, errOf(Naca5Surface(T(0.3), 0.15, 1e-6, 0, TrailingEdgeOpen)) == nil, "lower endpoints")
}

func TestNaca5SurfaceRejectedInputsNameArgument(t *testing.T) {
	naca5InputNames[float64](t)
	naca5InputNames[float32](t)
}
