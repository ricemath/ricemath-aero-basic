package aerobasic

import (
	"io/fs"
	"math"
	"os"
	"strconv"
	"strings"
	"testing"
)

// dataRows reads a reference file of tests/data in place: function, args, index, o, k.
func dataRows(t *testing.T, name string) [][5]string {
	t.Helper()
	b, err := fs.ReadFile(os.DirFS("testdata/data"), name)
	require(t, err == nil, err)
	var rows [][5]string
	for _, line := range strings.Split(string(b), "\n") {
		if line == "" || strings.HasPrefix(line, "#") || strings.HasPrefix(line, "function") {
			continue
		}
		f := strings.Split(line, "\t")
		require(t, len(f) == 6, line)
		rows = append(rows, [5]string{f[0], f[2], f[3], f[4], f[5]})
	}
	return rows
}

func replayData[T Float](t *testing.T, file string, call func(fn string, a []float64) ([]T, error)) int {
	t.Helper()
	eps := float64(epsilon[T]())
	n := 0
	for _, r := range dataRows(t, file) {
		var a []float64
		for _, s := range strings.Split(r[1], ",") {
			v, err := strconv.ParseFloat(s, 64)
			require(t, err == nil, err)
			a = append(a, v)
		}
		idx, errI := strconv.Atoi(r[2])
		require(t, errI == nil, errI)
		o, errO := strconv.ParseFloat(r[3], 64)
		require(t, errO == nil, errO)
		k, errK := strconv.ParseFloat(r[4], 64)
		require(t, errK == nil, errK)
		v, err := call(r[0], a)
		require(t, err == nil && idx < len(v), r)
		if math.Abs(float64(v[idx])-o) > k*eps*math.Max(0.01, math.Abs(o)) {
			t.Errorf("%v: got %g", r, v[idx])
		}
		n++
	}
	return n
}

func reflexRows[T Float](t *testing.T) int {
	return replayData(t, "naca5_reflexed.tsv", func(fn string, a []float64) ([]T, error) {
		d := int(a[0])
		switch fn {
		case "naca5_reflex_constants":
			v, e := Naca5ReflexConstants[T](d)
			return v[:], e
		case "naca5_reflex_camber":
			v, e := Naca5ReflexCamber(d, fromF64[T](a[1]), fromF64[T](a[2]))
			return v[:], e
		}
		return nil, nil // the file has no surface rows
	})
}

func TestNaca5ReflexReferenceRows(t *testing.T) {
	require(t, reflexRows[float64](t) == 252 && reflexRows[float32](t) == 252, "rows")
}

func TestNaca5ReflexSurfaceUsesMeanLine(t *testing.T) {
	m, errM := Naca5ReflexCamber(221, 0.3, 0.3)
	require(t, errM == nil, errM)
	yt, errY := Naca4Thickness(0.12, 0.3, TrailingEdgeOpen)
	require(t, errY == nil, errY)
	s, e := Naca5ReflexSurface(221, 0.3, 0.12, 0.3, TrailingEdgeOpen)
	h := math.Hypot(1, m[1])
	require(t, e == nil && math.Abs(s[1]-(m[0]+yt/h)) < 1e-15 && math.Abs(s[3]-(m[0]-yt/h)) < 1e-15, s)
}

func TestNaca6ReferenceRows(t *testing.T) {
	call := func(fn string, a []float64) ([]float64, error) {
		if fn == "naca6_mean_line_g_h" {
			v, e := Naca6MeanLineGH(a[0])
			return v[:], e
		}
		v, e := Naca6MeanLine(a[0], a[1], a[2])
		return v[:], e
	}
	call32 := func(fn string, a []float64) ([]float32, error) {
		if fn == "naca6_mean_line_g_h" {
			v, e := Naca6MeanLineGH(float32(a[0]))
			return v[:], e
		}
		v, e := Naca6MeanLine(float32(a[0]), float32(a[1]), float32(a[2]))
		return v[:], e
	}
	require(t, replayData(t, "naca6.tsv", call) == 152, "f64 rows")
	require(t, replayData(t, "naca6.tsv", call32) == 152, "f32 rows")
}

func TestNaca5ReflexInvalidInputs(t *testing.T) {
	wantInvalid(t, errOf(Naca5ReflexConstants[float64](222)), "designation")
	wantInvalid(t, errOf(Naca5ReflexCamber(221, 0.0, 0.5)), "design_cl")
	wantInvalid(t, errOf(Naca5ReflexCamber(221, 0.3, 1.5)), "x")
	wantInvalid(t, errOf(Naca5ReflexSurface(221, 0.3, 0.0, 0.5, TrailingEdgeOpen)), "t")
}

func TestNaca6InvalidInputs(t *testing.T) {
	wantInvalid(t, errOf(Naca6MeanLineGH(1.0)), "a")
	wantInvalid(t, errOf(Naca6MeanLine(0.8, 0.4, 0.0)), "x")
	wantInvalid(t, errOf(Naca6MeanLine(0.8, 2.5, 0.5)), "design_cl")
	wantInvalid(t, errOf(Naca6MeanLine(-0.1, 0.4, 0.5)), "a")
}
