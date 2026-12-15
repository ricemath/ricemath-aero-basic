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
	require(t, a.rows == 31 && a.errorRows == 4 && b.rows == 31 && b.errorRows == 4, "replay counts")
}

func TestSolveDenseResidualIsSmall(t *testing.T) {
	m := [3][3]float64{{4, -1, 0.5}, {1, 3, -2}, {0.25, 2, 5}}
	b := [3]float64{1, -2, 3}
	a := []float64{4, -1, 0.5, 1, 1, 3, -2, -2, 0.25, 2, 5, 3}
	require(t, SolveDense(a, 3) == nil, "solve failed")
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
	require(t, SolveDense(a, 2) == nil, "solve failed")
	require(t, a[2] == 1 && a[5] == 3, a)
	b := []float32{4, 2}
	require(t, SolveDense(b, 1) == nil, "solve failed")
	require(t, b[1] == 0.5, b)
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
		require(t, errors.Is(err, c.want), err)
		var invalid *InvalidInputError
		require(t, c.name == "" || (errors.As(err, &invalid) && invalid.Name == c.name && invalid.Reason == c.reason), err)
	}
}

type replayRecorder struct{ messages []string }

func (r *replayRecorder) Errorf(format string, args ...any) {
	r.messages = append(r.messages, fmt.Sprintf(format, args...))
}

func TestReplayRejectsChangedValue(t *testing.T) {
	r := &replayRecorder{}
	replay[float64](t, r, "solve_dense", func(c replayCase) ([]float64, error) {
		if c.want == "Singular" {
			return nil, &SingularError{}
		}
		if c.want != "-" {
			return nil, &InvalidInputError{Name: strings.TrimPrefix(c.want, "InvalidInput:")}
		}
		out := make([]float64, c.index+1)
		out[c.index] = c.o * (1 + 1e-6)
		return out, nil
	})
	require(t, len(r.messages) == 1 && strings.HasPrefix(r.messages[0], "failed rows"), r.messages)
	empty := &replayRecorder{}
	replay[float64](t, empty, "missing", func(replayCase) ([]float64, error) { return nil, nil })
	require(t, len(empty.messages) == 1, "missing function was accepted")
}

func TestReplayFloatHelpers(t *testing.T) {
	nan := math.NaN()
	for i, ok := range []bool{
		is32[float32]() && !is32[float64]() && epsilon[float32]() == 0x1p-23 && epsilon[float64]() == 0x1p-52,
		toF64(fromU32[float32](16777217)) == 16777216 && fromF64[float32](0.1) == float32(0.1),
		abs(-2.0) == 2 && sqrt(4.0) == 2 && hypot(0.0, 2) == 2 && cos(0.0) == 1 && sin(0.0) == 0 && tan(0.0) == 0 && atan2(0.0, 1) == 0 && ln(1.0) == 0,
		fmin(nan, 1) == 1 && isNaN(fmin(1, nan)) && fmax(nan, 1) == 1 && isNaN(fmax(1, nan)) && fmin(1.0, 2) == 1 && fmax(2.0, 1) == 2,
		errors.Is(checkFinite("x", nan), ErrInvalidInput) && errors.Is(checkPositive("x", 0.0), ErrInvalidInput) && errors.Is(checkPositive("x", nan), ErrInvalidInput),
		errors.Is(checkIn("x", 2.0, 0, 1), ErrInvalidInput) && errors.Is(checkIn("x", nan, 0, 1), ErrInvalidInput),
		checkPositive("x", 1.0) == nil && checkIn("x", 0.0, 0, 1) == nil && checkIn("x", 1.0, 0, 1) == nil,
	} {
		require(t, ok, i)
	}
}

func require(t *testing.T, ok bool, detail any) {
	t.Helper()
	if !ok {
		t.Fatal(detail)
	}
}
