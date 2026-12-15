package aerobasic

import (
	"errors"
	"fmt"
	"math"
	"strconv"
	"strings"
	"testing"

	"github.com/ricemath/ricemath-aero-basic/go/internal/fixture"
)

type replayReport struct {
	rows, errorRows, xRows int
	worst                  float64
}
type replayCase struct {
	function, method, label, want string
	args                          []float64
	index                         int
	o, scale, k, x                float64
}
type replaySink interface{ Errorf(string, ...any) }

func (c replayCase) count() int {
	_, s, _ := strings.Cut(c.method, ":")
	n, _ := strconv.Atoi(s)
	return n
}
func (c replayCase) trailingEdge() string {
	for _, edge := range []string{"open", "closed"} {
		if strings.HasPrefix(c.method, edge) {
			return edge
		}
	}
	return ""
}
func arg[T Float](c replayCase, i int) T {
	if i < 0 || i >= len(c.args) {
		return fromF64[T](math.NaN())
	}
	return fromF64[T](c.args[i])
}
func (c replayCase) expectedError() error {
	if name, ok := strings.CutPrefix(c.want, "InvalidInput:"); ok {
		return &InvalidInputError{Name: name}
	}
	switch c.want {
	case "NotFinite":
		return &NotFiniteError{}
	case "NotConverged":
		return &NotConvergedError{}
	case "Singular":
		return &SingularError{}
	default:
		return nil
	}
}
func errorMatches(c replayCase, err error) bool {
	var invalid *InvalidInputError
	if name, ok := strings.CutPrefix(c.want, "InvalidInput:"); ok {
		return errors.As(err, &invalid) && invalid.Name == name
	}
	return c.expectedError() != nil && errors.Is(err, errorKind(c.expectedError()))
}
func errorKind(err error) error {
	for _, kind := range []error{ErrInvalidInput, ErrNotFinite, ErrNotConverged, ErrSingular} {
		if errors.Is(err, kind) {
			return kind
		}
	}
	return nil
}
func number(t *testing.T, s string) float64 {
	t.Helper()
	v, ok, err := fixture.Float(s)
	if err != nil {
		t.Fatal(err)
	}
	if !ok {
		return math.NaN()
	}
	return v
}
func readReplay[T Float](t *testing.T) (string, []replayCase) {
	t.Helper()
	name := "cases.tsv"
	if is32[T]() {
		name = "cases_f32.tsv"
	}
	table, err := fixture.Read("../tests/fixtures/" + name)
	if err != nil {
		t.Fatal(err)
	}
	if strings.Join(table.Columns, ",") != "function,method,case,args,index,error,o,scale,k,x" {
		t.Fatal("bad columns")
	}
	cases := make([]replayCase, 0, len(table.Rows))
	seen := make(map[string]bool)
	for _, r := range table.Rows {
		args, err := fixture.Floats(r[3], ",")
		if err != nil {
			t.Fatal(err)
		}
		index, err := strconv.Atoi(r[4])
		if err != nil || index < 0 {
			t.Fatal("bad index")
		}
		c := replayCase{r[0], r[1], r[2], r[5], args, index, number(t, r[6]), number(t, r[7]), number(t, r[8]), number(t, r[9])}
		valid := c.k >= 16 && c.scale > 0 && isFinite(c.o)
		if c.want != "-" {
			valid = isNaN(c.o) && isNaN(c.k) && r[9] == "-"
		}
		_, count, hasCount := strings.Cut(c.method, ":")
		parsed, parseErr := strconv.ParseUint(count, 10, 64)
		if !valid || len(args) == 0 || (hasCount && (parseErr != nil || uint64(c.count()) != parsed)) {
			t.Fatalf("bad row: %v", r)
		}
		_ = arg[T](c, 0)
		_ = c.trailingEdge()
		cases = append(cases, c)
		seen[c.function] = true
	}
	for _, fn := range strings.Fields("naca4_thickness naca4_camber naca4_surface naca4_thickness_max solve_dense thin_naca4 thin_naca4_fourier naca5_constants naca5_camber naca5_surface joukowski_point joukowski_lift joukowski_cp hess_smith naca4_nodes lifting_line elliptic_wing vlm") {
		if !seen[fn] {
			t.Fatalf("%s: no rows of %s", name, fn)
		}
	}
	return name, cases
}

// replay checks every method and component with the Rust bounds: O uses
// k*eps*scale; X adds abs(x-o). Collect all failures in one Errorf.
// The case callback supports scalar, vector, count and trailing-edge shapes.
func replay[T Float](t *testing.T, sink replaySink, function string, f func(replayCase) ([]T, error)) replayReport {
	t.Helper()
	name, cases := readReplay[T](t)
	report := replayReport{}
	failures := make([]string, 0)
	eps := float64(epsilon[T]())
	for _, c := range cases {
		if c.function != function {
			continue
		}
		report.rows++
		at := fmt.Sprintf("%s %s %s %s index=%d", name, function, c.method, c.label, c.index)
		values, err := f(c)
		if c.want != "-" {
			report.errorRows++
			if !errorMatches(c, err) {
				failures = append(failures, fmt.Sprintf("%s: expected %s, got %v", at, c.want, err))
			}
			continue
		}
		if err != nil || c.index >= len(values) {
			failures = append(failures, fmt.Sprintf("%s: missing result or error %v", at, err))
			continue
		}
		y := float64(values[c.index])
		bound := c.k * eps * c.scale
		report.worst = math.Max(report.worst, math.Abs(y-c.o)/(eps*c.scale))
		if math.Abs(y-c.o) > bound || math.IsNaN(y) {
			failures = append(failures, fmt.Sprintf("%s: route O: got %g, oracle %g, bound %g", at, y, c.o, bound))
		}
		if !math.IsNaN(c.x) {
			report.xRows++
			if math.Abs(y-c.x) > bound+math.Abs(c.x-c.o) {
				failures = append(failures, fmt.Sprintf("%s: route X: got %g, x %g", at, y, c.x))
			}
		}
	}
	if report.rows == 0 {
		failures = append(failures, "no rows of "+function)
	}
	if len(failures) > 0 {
		sink.Errorf("failed rows: %d\n%s", len(failures), strings.Join(failures, "\n"))
	}
	return report
}
func replayDense[T Float](t *testing.T, f func([]T, int) error) replayReport {
	t.Helper()
	return replay(t, t, "solve_dense", func(c replayCase) ([]T, error) {
		n := 0
		for i := 1; i <= len(c.args); i++ {
			if i*(i+1) == len(c.args) {
				n = i
				break
			}
		}
		a := make([]T, len(c.args))
		for i := range a {
			a[i] = arg[T](c, i)
		}
		if err := f(a, n); err != nil {
			return nil, err
		}
		out := make([]T, n)
		for i := range out {
			out[i] = a[i*(n+1)+n]
		}
		return out, nil
	})
}
