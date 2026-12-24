package aerobasic

import (
	"errors"
	"math"
	"strings"
	"testing"
)

func twoIn(u0, u1, v0 float64) *Inputs {
	return &Inputs{
		Names:   []string{"a", "b"},
		Values:  []float64{v0, 0.5},
		StdDevs: []float64{u0, u1},
		Ranges:  []Range{{Lo: 0, Hi: 1}, {Lo: 0, Hi: 1}},
	}
}

func TestCorrelatedAndExactInputs(t *testing.T) {
	in := twoIn(0.01, 0.02, 0.5)
	g := []float64{2, 3}
	p, err := Propagate(1.0, g, in, nil)
	if err != nil {
		t.Fatal(err)
	}
	want := math.Sqrt(4*1e-4 + 9*4e-4)
	if math.Abs(p.Output.StdDev-want) > 1e-15 {
		t.Fatalf("identity: %v want %v", p.Output.StdDev, want)
	}
	r := [][]float64{{1, 0.5}, {0.5, 1}}
	p, err = Propagate(1.0, g, in, r)
	if err != nil {
		t.Fatal(err)
	}
	want = math.Sqrt(4*1e-4 + 9*4e-4 + 2*2*3*0.01*0.02*0.5)
	if math.Abs(p.Output.StdDev-want) > 1e-15 {
		t.Fatalf("correlated: %v want %v", p.Output.StdDev, want)
	}
	p, err = Propagate(1.0, g, twoIn(0, 0, 0.5), nil)
	if err != nil || p.Output.StdDev != 0 || len(p.Gradient) != 2 || p.Gradient[1] != 3 {
		t.Fatalf("exact: %v %v", p, err)
	}
	if _, err = Propagate(1.0, g, in, [][]float64{{1, 2}, {2, 1}}); !errors.Is(err, ErrBadCorrelation) {
		t.Fatalf("bad corr: %v", err)
	}
}

func TestInvalidStdDevs(t *testing.T) {
	for _, s := range []float64{-1, math.Inf(1), math.NaN()} {
		_, err := Propagate(1.0, []float64{1, 1}, twoIn(s, 0, 0.5), nil)
		var bad *BadStdDevError
		if !errors.As(err, &bad) || bad.Input != "a" || !strings.Contains(err.Error(), "std_dev") {
			t.Fatalf("%v: %v", s, err)
		}
		if _, err = NewMeasured(1.0, s); !errors.Is(err, ErrBadStdDev) {
			t.Fatalf("new %v: %v", s, err)
		}
	}
	if m := Exact(2.0); m.StdDev != 0 {
		t.Fatal("exact")
	}
}

func TestInputRangeBoundaries(t *testing.T) {
	p, err := Propagate(1.0, []float64{1, 1}, twoIn(0.4, 0, 0.9), nil)
	if err != nil || p.Output.Warning == nil || p.Output.Warning.Input != "a" ||
		!strings.Contains(p.Output.String(), "near_limit: a") {
		t.Fatalf("near: %v %v", p, err)
	}
	_, err = Propagate(1.0, []float64{1, 1}, twoIn(0.1, 0, 1.5), nil)
	var inv *InvalidInputError
	if !errors.As(err, &inv) || !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("range: %v", err)
	}
}

func seamFixture(step float64) ([]Side, []Seam) {
	sides := []Side{
		{Grads: [][]float64{{1, 0}, {0, 1}}, AtSeam: []float64{1, 5}},
		{Grads: [][]float64{{0, 3}, {0, 1}}, AtSeam: []float64{1 + step, 5}},
	}
	return sides, []Seam{{Input: "a", Dist: 0.005, Grad: []float64{1, 0}, Reason: "jump at the seam"}}
}

func TestCornersAndSimultaneousSeams(t *testing.T) {
	sides, seams := seamFixture(0)
	in := twoIn(0.01, 0.01, 0.5)
	// A second seam and a third side: all combinations are compared.
	sides = append(sides, Side{Grads: [][]float64{{2, 0}, {0, 1}}, AtSeam: []float64{1, 5}})
	seams = append(seams, Seam{Input: "b", Dist: 0.001, Grad: []float64{0, 1}, Reason: "jump"})
	vals, errs, err := PropagateParts([]float64{1, 5}, sides, seams, in, nil)
	if err != nil {
		t.Fatal(err)
	}
	if errs[0] != nil || vals[0].Output.StdDev != 0.03 || vals[0].Gradient[1] != 3 {
		t.Fatalf("corner: %v %v", vals[0], errs[0])
	}
	if vals[0].Output.Warning == nil {
		t.Fatal("no warning")
	}
	// Exact continuous seam: no NaN.
	vals, errs, err = PropagateParts([]float64{1, 5}, sides, seams, twoIn(0, 0, 0.5), nil)
	if err != nil || errs[0] != nil || math.IsNaN(vals[0].Output.StdDev) || vals[0].Output.StdDev != 0 {
		t.Fatalf("exact seam: %v %v %v", vals, errs, err)
	}
	// A small step scales the gradient by (u+s)/u.
	sides, seams = seamFixture(0.0001)
	vals, errs, perr := PropagateParts([]float64{1, 5}, sides, seams, in, nil)
	if perr != nil || errs[0] != nil || math.Abs(vals[0].Output.StdDev-0.03-0.0001) > 1e-12 {
		t.Fatalf("step: %v %v", vals[0], errs[0])
	}
}

func TestJumpAvailability(t *testing.T) {
	sides, seams := seamFixture(0.5)
	in := twoIn(0.01, 0.01, 0.5)
	vals, errs, err := PropagateParts([]float64{1, 5}, sides, seams, in, nil)
	if err != nil || !errors.Is(errs[0], ErrUnavailable) || errs[1] != nil {
		t.Fatalf("%v %v %v", vals, errs, err)
	}
	f, err := Fields(vals, errs)
	if err != nil || !math.IsNaN(f[0].Value) || f[0].Err == nil || f[1].Err != nil || f[1].StdDev == 0 {
		t.Fatalf("fields: %v %v", f, err)
	}
	// A single unavailable output is a function error.
	if _, err = Fields(vals[:1], errs[:1]); !errors.Is(err, ErrUnavailable) {
		t.Fatalf("single: %v", err)
	}
	// No usable output is a function error.
	if _, err = Fields(vals[:1], []error{errs[0]}); err == nil {
		t.Fatal("none usable")
	}
}
