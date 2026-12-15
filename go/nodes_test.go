package aerobasic

import (
	"math"
	"testing"
)

func replayNodes[T Float](t *testing.T) replayReport {
	return replay(t, t, "naca4_nodes", func(c replayCase) ([]T, error) {
		out := make([][2]T, c.count()+1)
		te := TrailingEdgeOpen
		if c.trailingEdge() == "closed" {
			te = TrailingEdgeClosed
		}
		err := Naca4Nodes(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2), te, out)
		values := make([]T, 0, 2*len(out))
		for _, p := range out {
			values = append(values, p[:]...)
		}
		return values, err
	})
}

func TestNaca4NodesRows(t *testing.T) {
	a, b := replayNodes[float64](t), replayNodes[float32](t)
	t.Logf("float64: %+v; float32: %+v", a, b)
	require(t, a.rows == 52 && b.rows == 52 && a.errorRows == 3 && b.errorRows == 3, a)
}

func nodesGeometry[T Float](t *testing.T) {
	for _, n := range []int{4, 16, 24} {
		for _, te := range []TrailingEdge{TrailingEdgeOpen, TrailingEdgeClosed} {
			out := make([][2]T, n+1)
			require(t, Naca4Nodes(T(0), 0, 0.12, te, out) == nil, "nodes")
			require(t, out[0][0] == 1 && out[n][0] == 1 && out[n/2] == [2]T{}, out)
			for i := 0; i <= n; i++ {
				require(t, out[i][0] == out[n-i][0] && out[i][1] == -out[n-i][1], i)
				if i < n/2 {
					require(t, out[i][0] > out[i+1][0], i)
				}
				if i >= n/2 && i < n {
					require(t, out[i][0] < out[i+1][0], i)
				}
			}
			if te == TrailingEdgeClosed {
				require(t, abs(out[0][1]-out[n][1]) <= epsilon[T](), out[0])
			}
		}
	}
}

func TestNaca4NodesSymmetricGeometry(t *testing.T) {
	nodesGeometry[float64](t)
	nodesGeometry[float32](t)
}

func TestNaca4NodesCamberedTraversal(t *testing.T) {
	out := make([][2]float64, 25)
	require(t, Naca4Nodes(0.02, 0.4, 0.12, TrailingEdgeOpen, out) == nil, "nodes")
	for _, i := range []int{0, 3, 12, 21, 24} {
		s := math.Sin(math.Pi * math.Abs(float64(i-12)) / 24)
		v, err := Naca4Surface(0.02, 0.4, 0.12, s*s, TrailingEdgeOpen)
		want := [2]float64{v[0], v[1]}
		if i <= 12 {
			want = [2]float64{v[2], v[3]}
		}
		require(t, err == nil && out[i] == want, i)
	}
}

func nodesInvalid[T Float](t *testing.T) {
	nan, inf := T(math.NaN()), T(math.Inf(1))
	cases := []struct {
		m, p, v T
		size    int
		name    string
	}{
		{0, 0, .12, 0, "out"},
		{0, 0, .12, 1, "out"},
		{0, 0, .12, 3, "out"},
		{0, 0, .12, 8, "out"},
		{0, 0, .12, 100003, "out"},
		{0, 0, -.12, 5, "t"},
		{0, 0, 0, 0, "t"},
		{0, 0, 1.01, 0, "t"},
		{0, 0, inf, 0, "t"},
		{0, 0, nan, 0, "t"},
		{.02, 0, -.12, 0, "p"},
		{0, 1, .12, 0, "p"},
		{0, nan, .12, 0, "p"},
		{-.01, 0, .12, 0, "m"},
		{.51, 0, .12, 0, "m"},
		{nan, nan, nan, 8, "m"},
	}
	for _, c := range cases {
		out := make([][2]T, c.size)
		for i := range out {
			out[i] = [2]T{7, 7}
		}
		wantInvalid(t, Naca4Nodes(c.m, c.p, c.v, TrailingEdgeOpen, out), c.name)
		for _, p := range out {
			require(t, p == [2]T{7, 7}, p)
		}
	}
}

func TestNaca4NodesInvalidArgumentOrderBeforeWriting(t *testing.T) {
	nodesInvalid[float64](t)
	nodesInvalid[float32](t)
}

func TestNaca4NodesMaximumPanelCount(t *testing.T) {
	out := make([][2]float32, 100001)
	require(t, Naca4Nodes(float32(0), 0, .12, TrailingEdgeClosed, out) == nil, "maximum")
	require(t, out[50000] == [2]float32{}, out[50000])
	for _, p := range out {
		require(t, isFinite(p[0]) && isFinite(p[1]), p)
	}
}
