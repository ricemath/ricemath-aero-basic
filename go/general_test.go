package aerobasic

import (
	"errors"
	"math"
	"os"
	"strconv"
	"strings"
	"testing"
)

func generalRows(t *testing.T, file string) [][]string {
	t.Helper()
	raw, err := os.ReadFile("../tests/data/lifting_line_general.tsv")
	if file == "vlm_general" {
		raw, err = os.ReadFile("../tests/data/vlm_general.tsv")
	}
	if err != nil {
		t.Fatal(err)
	}
	var rows [][]string
	for _, line := range strings.Split(strings.TrimSpace(string(raw)), "\n") {
		if strings.HasPrefix(line, "#") || strings.HasPrefix(line, "function") {
			continue
		}
		rows = append(rows, strings.Split(line, "\t"))
	}
	return rows
}

func generalNumber(t *testing.T, s string) float64 {
	t.Helper()
	v, e := strconv.ParseFloat(s, 64)
	if e != nil {
		t.Fatal(e)
	}
	return v
}

func testGeneralReferences[T Float](t *testing.T) {
	t.Helper()
	for _, f := range generalRows(t, "lifting_line_general") {
		var a []T
		for _, s := range strings.Split(f[3], ",") {
			a = append(a, T(generalNumber(t, s)))
		}
		work := make([]T, len(a)*(len(a)+1))
		var v [3]T
		var err error
		if f[0] == "lifting_line_general" {
			v, err = LiftingLineGeneral(a[0], a[1], a[4:], a[2], work)
		} else {
			v, err = LiftingLineNonlinear(a[0], a[1], a[4:], func(_ int, x T) T { return T(a[2]*x) / T(1+T(T(a[3]*x)*x)) }, [2]T{0.025, epsilon[T]() * 0.5}, 20000, work)
		}
		if err != nil {
			t.Fatal(f, err)
		}
		i, e := strconv.Atoi(f[4])
		if e != nil {
			t.Fatal(e)
		}
		want := generalNumber(t, f[5])
		bound := generalNumber(t, f[7]) * float64(epsilon[T]()) * math.Max(0.01, math.Abs(want))
		if math.Abs(float64(v[i])-want) > bound {
			t.Fatalf("%v got %v bound %g", f, v, bound)
		}
	}
}

func testVlmGeneralReferences[T Float](t *testing.T) {
	t.Helper()
	for _, f := range generalRows(t, "vlm_general") {
		if is32[T]() && f[1] == "converge_16" {
			continue
		}
		a := strings.Split(f[2], ",")
		p := func(i int) T { return T(generalNumber(t, a[i])) }
		n, e := strconv.Atoi(a[5])
		if e != nil {
			t.Fatal(e)
		}
		m, e := strconv.Atoi(a[6])
		if e != nil {
			t.Fatal(e)
		}
		o := VlmOptions[T]{Dihedral: p(4), MomentRef: [2]T{p(8), p(9)}}
		if a[7] == "cosine" {
			o.Spacing = Cosine
		}
		if a[10] != "-" {
			for _, s := range strings.Split(a[10], ";") {
				o.CamberSlope = append(o.CamberSlope, T(generalNumber(t, s)))
			}
		}
		v, err := VlmGeneral(p(0), p(1), p(2), p(3), n, m, o, make([]T, n*m*(n*m+1)))
		if err != nil {
			t.Fatal(f, err)
		}
		i, e := strconv.Atoi(f[3])
		if e != nil {
			t.Fatal(e)
		}
		want := generalNumber(t, f[4])
		tol := 1e-10
		if is32[T]() {
			tol = 2e-3
		}
		if math.Abs(float64(v[i])-want) >= tol*math.Max(1e-3, math.Abs(want)) {
			t.Fatalf("%v got %v", f, v)
		}
	}
}

func TestGeneralReferences(t *testing.T) {
	testGeneralReferences[float64](t)
	testGeneralReferences[float32](t)
	testVlmGeneralReferences[float64](t)
	testVlmGeneralReferences[float32](t)
}

func TestGeneralInvalid(t *testing.T) {
	_, e := LiftingLineGeneral(0., 1., []float64{0.1}, 6., make([]float64, 2))
	if !errors.Is(e, ErrInvalidInput) {
		t.Fatal(e)
	}
	_, e = LiftingLineNonlinear(8., 1., []float64{0.1}, func(_ int, a float64) float64 { return a }, [2]float64{0, 1e-10}, 100, make([]float64, 2))
	if !errors.Is(e, ErrInvalidInput) {
		t.Fatal(e)
	}
	_, e = VlmGeneral(8., 1., 0., 0.1, 3, 1, VlmOptions[float64]{}, make([]float64, 12))
	if !errors.Is(e, ErrInvalidInput) {
		t.Fatal(e)
	}
}

func TestGeneralEdges(t *testing.T) {
	alpha := []float64{0.03, 0.06, 0.1, 0.12}
	work := make([]float64, 24)
	for i := range work {
		work[i] = 123
	}
	a, e := LiftingLineGeneral(8., 0.4, alpha, 6., work)
	if e != nil {
		t.Fatal(e)
	}
	b, e := LiftingLineGeneral(8., 0.4, []float64{0.12, 0.1, 0.06, 0.03}, 6., work)
	if e != nil {
		t.Fatal(e)
	}
	if math.Abs(a[0]-b[0]) > 1e-14 || math.Abs(a[1]-b[1]) > 1e-14 || math.Abs(a[2]+b[2]) > 1e-14 || a[2] <= 0 {
		t.Fatal(a, b)
	}
	for _, v := range work[20:] {
		if v != 123 {
			t.Fatal("tail overwritten")
		}
	}
	_, e = LiftingLineNonlinear(8., 1., []float64{0.1}, func(_ int, _ float64) float64 { return math.NaN() }, [2]float64{0.1, 1e-12}, 100, work)
	if !errors.Is(e, ErrNotFinite) {
		t.Fatal(e)
	}
	_, e = LiftingLineNonlinear(8., 1., []float64{0.1}, func(_ int, a float64) float64 { return 6 * a }, [2]float64{1e-30, 1e-12}, 2, work)
	var nc *NotConvergedError
	if !errors.As(e, &nc) || nc.Steps != 2 {
		t.Fatal(e)
	}
	zero, e := LiftingLineGeneral(8., 0., []float64{0}, 6., work)
	if e != nil || zero != [3]float64{} {
		t.Fatal(zero, e)
	}
	_, e = VlmGeneral(8., 1., 0., 0.1, 2, 1, VlmOptions[float64]{CamberSlope: []float64{0.1}}, work)
	if !errors.Is(e, ErrInvalidInput) {
		t.Fatal(e)
	}
	_, e = VlmGeneral(8., 1., 0., 0.1, 2, 1, VlmOptions[float64]{Dihedral: 1.21}, work)
	if !errors.Is(e, ErrInvalidInput) {
		t.Fatal(e)
	}
}
