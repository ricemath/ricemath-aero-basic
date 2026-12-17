//go:build cgo

package aerobasiccgo

import (
	"errors"
	"fmt"
	"math"
	"strconv"
	"strings"
	"sync"
	"testing"
	"unsafe"

	aerobasic "github.com/ricemath/ricemath-aero-basic/go"
	"github.com/ricemath/ricemath-aero-basic/go/internal/fixture"
)

type float interface{ float32 | float64 }

type edgeKind = aerobasic.TrailingEdge

type row struct {
	fn, method, want string
	args             []float64
	idx              int
	o, scale, k      float64
}

func loadRows(tb testing.TB, file string) []row {
	tb.Helper()
	table, err := fixture.Read("../../tests/fixtures/" + file)
	if err != nil {
		tb.Fatal(err)
	}
	rows := make([]row, 0, len(table.Rows))
	for _, f := range table.Rows {
		args, e1 := fixture.Floats(f[3], ",")
		idx, e2 := strconv.Atoi(f[4])
		o, _, e3 := fixture.Float(f[6])
		scale, _, e4 := fixture.Float(f[7])
		k, _, e5 := fixture.Float(f[8])
		if err := errors.Join(e1, e2, e3, e4, e5); err != nil {
			tb.Fatal(err)
		}
		rows = append(rows, row{f[0], f[1], f[5], args, idx, o, scale, k})
	}
	return rows
}

// pick gives the pure Go function g, or the cgo function of the float type T.
func pick[T float, F any](cgo bool, g F, c64, c32 any) F {
	var z T
	switch {
	case !cgo:
		return g
	case unsafe.Sizeof(z) == 8:
		return as[F](c64)
	}
	return as[F](c32)
}

// as gives v as an F. A wrong type is a fault of this test file.
func as[F any](v any) F {
	f, ok := v.(F)
	if !ok {
		panic(fmt.Sprintf("pick: %T has the wrong type", v))
	}
	return f
}

// flat gives the values of a scalar or array result.
func flat[T float](v any, err error) ([]T, error) {
	switch a := v.(type) {
	case T:
		return []T{a}, err
	case [2]T:
		return a[:], err
	case [3]T:
		return a[:], err
	case [4]T:
		return a[:], err
	}
	panic(fmt.Sprintf("flat: unexpected result type %T", v))
}

// call runs the function of row r, with cgo or pure Go, and gives all result values.
func call[T float](r *row, cgo bool) ([]T, error) {
	x := func(i int) T {
		if i < len(r.args) {
			return T(r.args[i])
		}
		return T(math.NaN())
	}
	te, n := aerobasic.TrailingEdgeOpen, 0
	if strings.HasPrefix(r.method, "closed") {
		te = aerobasic.TrailingEdgeClosed
	}
	_, s, _ := strings.Cut(r.method, ":")
	if count, err := strconv.Atoi(s); err == nil {
		n = count
	}
	work := make([]T, max(n*(n+1), 1))
	switch r.fn {
	case "naca4_thickness":
		return flat[T](pick[T](cgo, aerobasic.Naca4Thickness[T], Naca4Thickness, Naca4ThicknessF32)(x(0), x(1), te))
	case "naca4_camber":
		return flat[T](pick[T](cgo, aerobasic.Naca4Camber[T], Naca4Camber, Naca4CamberF32)(x(0), x(1), x(2)))
	case "naca4_surface":
		return flat[T](pick[T](cgo, aerobasic.Naca4Surface[T], Naca4Surface, Naca4SurfaceF32)(x(0), x(1), x(2), x(3), te))
	case "naca4_thickness_max":
		return flat[T](pick[T](cgo, aerobasic.Naca4ThicknessMax[T], Naca4ThicknessMax, Naca4ThicknessMaxF32)(x(0), te))
	case "joukowski_point":
		return flat[T](pick[T](cgo, aerobasic.JoukowskiPoint[T], JoukowskiPoint, JoukowskiPointF32)(x(0), x(1), x(2)))
	case "joukowski_lift":
		return flat[T](pick[T](cgo, aerobasic.JoukowskiLift[T], JoukowskiLift, JoukowskiLiftF32)(x(0), x(1), x(2)))
	case "joukowski_cp":
		return flat[T](pick[T](cgo, aerobasic.JoukowskiCp[T], JoukowskiCp, JoukowskiCpF32)(x(0), x(1), x(2), x(3)))
	case "lifting_line", "elliptic_wing", "naca5_constants", "naca5_camber", "naca5_surface", "thin_naca4", "thin_naca4_fourier", "vlm":
		return callWing[T](r, cgo, x, te, n, work)
	case "naca4_nodes":
		return callNodes[T](r, cgo, te, n)
	case "hess_smith":
		return callHess[T](r, cgo)
	}
	return callSolve[T](r, cgo)
}

// callWing runs the lifting-line, NACA 5-digit and thin-airfoil rows with the arguments of call.
func callWing[T float](r *row, cgo bool, x func(int) T, te edgeKind, n int, work []T) ([]T, error) {
	switch r.fn {
	case "lifting_line":
		return flat[T](pick[T](cgo, aerobasic.LiftingLine[T], LiftingLine, LiftingLineF32)(x(0), x(1), x(2), x(3), x(4), n, work))
	case "elliptic_wing":
		return flat[T](pick[T](cgo, aerobasic.EllipticWing[T], EllipticWing, EllipticWingF32)(x(0), x(1), x(2)))
	case "naca5_constants":
		return flat[T](pick[T](cgo, aerobasic.Naca5Constants[T], Naca5Constants, Naca5ConstantsF32)(x(0), x(1)))
	case "naca5_camber":
		return flat[T](pick[T](cgo, aerobasic.Naca5Camber[T], Naca5Camber, Naca5CamberF32)(x(0), x(1), x(2)))
	case "naca5_surface":
		return flat[T](pick[T](cgo, aerobasic.Naca5Surface[T], Naca5Surface, Naca5SurfaceF32)(x(0), x(1), x(2), x(3), te))
	case "thin_naca4":
		return flat[T](pick[T](cgo, aerobasic.ThinNaca4[T], ThinNaca4, ThinNaca4F32)(x(0), x(1), x(2)))
	case "thin_naca4_fourier":
		return flat[T](pick[T](cgo, aerobasic.ThinNaca4Fourier[T], ThinNaca4Fourier, ThinNaca4FourierF32)(x(0), x(1), uint32(n&math.MaxInt32)))
	}
	return flat[T](pick[T](cgo, aerobasic.Vlm[T], Vlm, VlmF32)(x(0), x(1), x(2), x(3), n, work))
}

// callNodes runs the naca4_nodes row r with n+1 nodes.
func callNodes[T float](r *row, cgo bool, te edgeKind, n int) ([]T, error) {
	x := func(i int) T { return T(r.args[i]) }
	nodes := make([][2]T, n+1)
	e := pick[T](cgo, aerobasic.Naca4Nodes[T], Naca4Nodes, Naca4NodesF32)(x(0), x(1), x(2), te, nodes)
	flatNodes := make([]T, 0, 2*len(nodes))
	for _, p := range nodes {
		flatNodes = append(flatNodes, p[0], p[1])
	}
	return flatNodes, e
}

// callHess runs the hess_smith row r.
func callHess[T float](r *row, cgo bool) ([]T, error) {
	x := func(i int) T { return T(r.args[i]) }
	nodes := make([][2]T, (len(r.args)-1)/2)
	for i := range nodes {
		nodes[i] = [2]T{x(1 + 2*i), x(2 + 2*i)}
	}
	m := len(nodes) - 1
	cp := make([]T, m)
	a, e := pick[T](cgo, aerobasic.HessSmith[T], HessSmith, HessSmithF32)(nodes, x(0), make([]T, (m+1)*(m+2)), cp)
	return append(a[:], cp...), e
}

// callSolve runs the solve_dense row r.
func callSolve[T float](r *row, cgo bool) ([]T, error) {
	x := func(i int) T { return T(r.args[i]) }
	m := int(math.Sqrt(float64(len(r.args)))) // solve_dense: the row has the n by n+1 augmented matrix
	if m*(m+1) != len(r.args) {
		m = 0
	}
	mat, sol := make([]T, len(r.args)), make([]T, m)
	for i := range mat {
		mat[i] = x(i)
	}
	e := pick[T](cgo, aerobasic.SolveDense[T], SolveDense, SolveDenseF32)(mat, m)
	for i := range sol {
		sol[i] = mat[i*(m+1)+m]
	}
	return sol, e
}

func sameError(a, b error) bool {
	var ia, ib *aerobasic.InvalidInputError
	if errors.As(a, &ia) {
		return errors.As(b, &ib) && ia.Name == ib.Name
	}
	return fmt.Sprintf("%T", a) == fmt.Sprintf("%T", b)
}

func agree[T float](t *testing.T, file string, eps float64) {
	t.Helper()
	rows, equal, values := loadRows(t, file), 0, 0
	for i := range rows {
		r := &rows[i]
		at := fmt.Sprintf("%s %s %v", r.fn, r.method, r.args)
		gv, gerr := call[T](r, false)
		cv, cerr := call[T](r, true)
		if (r.want != "-") != (cerr != nil) || (gerr == nil) != (cerr == nil) || gerr != nil && !sameError(gerr, cerr) {
			t.Errorf("%s: want %s, go %v, cgo %v", at, r.want, gerr, cerr)
			continue
		}
		if cerr != nil {
			continue
		}
		yg, yc, bound := float64(gv[r.idx]), float64(cv[r.idx]), r.k*eps*r.scale
		values++
		if yg == yc {
			equal++
		}
		if math.Abs(yg-r.o) > bound || math.Abs(yc-r.o) > bound || !(math.Abs(yg-yc) <= 2*bound) {
			t.Errorf("%s: go %g, cgo %g, oracle %g, bound %g", at, yg, yc, r.o, bound)
		}
	}
	t.Logf("%s: %d rows, %d values, %d with equal bits", file, len(rows), values, equal)
}

func TestCgoAgreesWithPureGoFloat64(t *testing.T) { agree[float64](t, "cases.tsv", 0x1p-52) }
func TestCgoAgreesWithPureGoFloat32(t *testing.T) { agree[float32](t, "cases_f32.tsv", 0x1p-23) }

func TestCgoCallsFromEightGoroutinesKeepTheirOwnResult(t *testing.T) {
	args := [8][3]float64{{0.02, 0.4, 0.3}, {-1, 0.4, 0.3}, {0.04, 0.5, 0.2}, {0.02, -1, 0.3}, {0.06, 0.3, 0.7}, {0.02, 0.4, -1}, {0.01, 0.2, 0.9}, {2, 0.4, 0.3}}
	var wg sync.WaitGroup
	for _, a := range args {
		wantV, wantE := aerobasic.Naca4Camber(a[0], a[1], a[2])
		wg.Add(1)
		go func() {
			defer wg.Done()
			for range 500 {
				v, err := Naca4Camber(a[0], a[1], a[2])
				if (wantE == nil) != (err == nil) || err != nil && !sameError(wantE, err) || err == nil && v != wantV {
					t.Errorf("args %v: got %v, %v; want %v, %v", a, v, err, wantV, wantE)
					return
				}
			}
		}()
	}
	wg.Wait()
}

func benchmark(b *testing.B, fn string, cgo bool) {
	r := row{}
	for _, c := range loadRows(b, "cases.tsv") {
		if r.fn == "" && c.fn == fn && c.want == "-" {
			r = c
		}
	}
	for range b.N {
		if _, err := call[float64](&r, cgo); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkSolveDenseGo(b *testing.B)  { benchmark(b, "solve_dense", false) }
func BenchmarkSolveDenseCgo(b *testing.B) { benchmark(b, "solve_dense", true) }
func BenchmarkVlmGo(b *testing.B)         { benchmark(b, "vlm", false) }
func BenchmarkVlmCgo(b *testing.B)        { benchmark(b, "vlm", true) }
