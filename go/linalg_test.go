package aerobasic

import (
	"errors"
	"fmt"
	"math"
	"strings"
	"testing"
)

func TestSolveDenseReplay(t *testing.T) {
	a := replayDense(t, SolveDense[float64])
	b := replayDense(t, SolveDense[float32])
	t.Logf("float64: %+v; float32: %+v", a, b)
	if a.rows != 31 || a.errorRows != 4 || b.rows != 31 || b.errorRows != 4 {
		t.Fatal("wrong replay counts")
	}
}

func TestSolveDenseResidualIsSmall(t *testing.T) {
	m := [3][3]float64{{4, -1, 0.5}, {1, 3, -2}, {0.25, 2, 5}}
	b := [3]float64{1, -2, 3}
	a := make([]float64, 0, 12)
	for i, r := range m {
		a = append(a, r[:]...)
		a = append(a, b[i])
	}
	if err := SolveDense(a, 3); err != nil {
		t.Fatal(err)
	}
	for i, r := range m {
		s := 0.0
		for j, p := range r {
			s = float64(p*a[j*4+3]) + s
		}
		if math.Abs(s-b[i]) >= 1e-14 {
			t.Errorf("row %d: residual %g", i, s-b[i])
		}
	}
}

func TestSolveDenseRowSwap(t *testing.T) {
	a := []float64{0, 1, 3, 2, 1, 5}
	if err := SolveDense(a, 2); err != nil {
		t.Fatal(err)
	}
	if a[2] != 1 || a[5] != 3 {
		t.Fatal(a)
	}
	b := []float32{4, 2}
	if err := SolveDense(b, 1); err != nil {
		t.Fatal(err)
	}
	if b[1] != 0.5 {
		t.Fatal(b)
	}
}

func TestSolveDenseErrors(t *testing.T) {
	for _, c := range []struct {
		a            []float64
		n            int
		want         error
		name, reason string
	}{
		{[]float64{1, 2, 3}, 2, ErrInvalidInput, "a", "length must be n * (n + 1)"},
		{nil, 0, ErrInvalidInput, "n", "must be at least 1"},
		{nil, -1, ErrInvalidInput, "n", "must be at least 1"},
		{nil, int(^uint(0) >> 1), ErrInvalidInput, "n", "n + 1 must fit in usize"},
		{nil, int(^uint(0)>>1) - 1, ErrInvalidInput, "a", "length must be n * (n + 1)"},
		{[]float64{math.NaN(), 1}, 1, ErrInvalidInput, "a", "must be finite"},
		{[]float64{1, math.Inf(1)}, 1, ErrInvalidInput, "a", "must be finite"},
		{[]float64{1, 2, 1, 2, 4, 1}, 2, ErrSingular, "", ""},
		{[]float64{1e-300, 1e300}, 1, ErrNotFinite, "", ""},
	} {
		err := SolveDense(c.a, c.n)
		if !errors.Is(err, c.want) {
			t.Errorf("n=%d: %v", c.n, err)
		}
		var invalid *InvalidInputError
		if c.name != "" && (!errors.As(err, &invalid) || invalid.Name != c.name || invalid.Reason != c.reason) {
			t.Errorf("wrong input error: %v", err)
		}
	}
}

type replayRecorder struct{ messages []string }

func (r *replayRecorder) Errorf(format string, args ...any) {
	r.messages = append(r.messages, fmt.Sprintf(format, args...))
}

func TestReplayRejectsChangedValue(t *testing.T) {
	r := &replayRecorder{}
	replay[float64](t, r, "solve_dense", func(c replayCase) ([]float64, error) {
		if c.want != "-" {
			return nil, c.expectedError()
		}
		out := make([]float64, c.index+1)
		out[c.index] = c.o * (1 + 1e-6)
		return out, nil
	})
	if len(r.messages) != 1 || !strings.HasPrefix(r.messages[0], "failed rows") {
		t.Fatalf("wrong failure report: %v", r.messages)
	}
	empty := &replayRecorder{}
	replay[float64](t, empty, "missing", func(replayCase) ([]float64, error) { return nil, nil })
	if len(empty.messages) != 1 {
		t.Fatal("missing function was accepted")
	}
}
