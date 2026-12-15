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
	var rows []row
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
		return c64.(F)
	}
	return c32.(F)
}

// call runs the function of row r, with cgo or pure Go, and gives all result values.
func call[T float](r row, cgo bool) ([]T, error) {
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
	if _, s, ok := strings.Cut(r.method, ":"); ok {
		n, _ = strconv.Atoi(s)
	}
	work := make([]T, max(n*(n+1), 1))
	switch r.fn {
	case "naca4_thickness":
		s, e := pick[T](cgo, aerobasic.Naca4Thickness[T], Naca4Thickness, Naca4ThicknessF32)(x(0), x(1), te)
		return []T{s}, e
	case "naca4_camber":
		a, e := pick[T](cgo, aerobasic.Naca4Camber[T], Naca4Camber, Naca4CamberF32)(x(0), x(1), x(2))
		return a[:], e
	case "naca4_surface":
		a, e := pick[T](cgo, aerobasic.Naca4Surface[T], Naca4Surface, Naca4SurfaceF32)(x(0), x(1), x(2), x(3), te)
		return a[:], e
	case "naca4_thickness_max":
		a, e := pick[T](cgo, aerobasic.Naca4ThicknessMax[T], Naca4ThicknessMax, Naca4ThicknessMaxF32)(x(0), te)
		return a[:], e
	case "joukowski_point":
		a, e := pick[T](cgo, aerobasic.JoukowskiPoint[T], JoukowskiPoint, JoukowskiPointF32)(x(0), x(1), x(2))
		return a[:], e
	case "joukowski_lift":
		a, e := pick[T](cgo, aerobasic.JoukowskiLift[T], JoukowskiLift, JoukowskiLiftF32)(x(0), x(1), x(2))
		return a[:], e
	case "joukowski_cp":
		s, e := pick[T](cgo, aerobasic.JoukowskiCp[T], JoukowskiCp, JoukowskiCpF32)(x(0), x(1), x(2), x(3))
		return []T{s}, e
	case "lifting_line":
		a, e := pick[T](cgo, aerobasic.LiftingLine[T], LiftingLine, LiftingLineF32)(x(0), x(1), x(2), x(3), x(4), n, work)
		return a[:], e
	case "elliptic_wing":
		a, e := pick[T](cgo, aerobasic.EllipticWing[T], EllipticWing, EllipticWingF32)(x(0), x(1), x(2))
		return a[:], e
	}
	return callMore(r, cgo, x, te, n, work)
}

// callMore runs the other functions of call.
func callMore[T float](r row, cgo bool, x func(int) T, te aerobasic.TrailingEdge, n int, work []T) ([]T, error) {
	switch r.fn {
	case "naca5_constants":
		a, e := pick[T](cgo, aerobasic.Naca5Constants[T], Naca5Constants, Naca5ConstantsF32)(x(0), x(1))
		return a[:], e
	case "naca5_camber":
		a, e := pick[T](cgo, aerobasic.Naca5Camber[T], Naca5Camber, Naca5CamberF32)(x(0), x(1), x(2))
		return a[:], e
	case "naca5_surface":
		a, e := pick[T](cgo, aerobasic.Naca5Surface[T], Naca5Surface, Naca5SurfaceF32)(x(0), x(1), x(2), x(3), te)
		return a[:], e
	case "naca4_nodes":
		nodes := make([][2]T, n+1)
		e := pick[T](cgo, aerobasic.Naca4Nodes[T], Naca4Nodes, Naca4NodesF32)(x(0), x(1), x(2), te, nodes)
		return unsafe.Slice(&nodes[0][0], 2*len(nodes)), e
	case "hess_smith":
		nodes := make([][2]T, (len(r.args)-1)/2)
		for i := range nodes {
			nodes[i] = [2]T{x(1 + 2*i), x(2 + 2*i)}
		}
		m := len(nodes) - 1
		cp := make([]T, m)
		a, e := pick[T](cgo, aerobasic.HessSmith[T], HessSmith, HessSmithF32)(nodes, x(0), make([]T, (m+1)*(m+2)), cp)
		return append(a[:], cp...), e
	case "thin_naca4":
		a, e := pick[T](cgo, aerobasic.ThinNaca4[T], ThinNaca4, ThinNaca4F32)(x(0), x(1), x(2))
		return a[:], e
	case "thin_naca4_fourier":
		s, e := pick[T](cgo, aerobasic.ThinNaca4Fourier[T], ThinNaca4Fourier, ThinNaca4FourierF32)(x(0), x(1), uint32(n&math.MaxInt32))
		return []T{s}, e
	case "vlm":
		a, e := pick[T](cgo, aerobasic.Vlm[T], Vlm, VlmF32)(x(0), x(1), x(2), x(3), n, work)
		return a[:], e
	}
	m := int(math.Sqrt(float64(len(r.args)))) // solve_dense: the row has the n by n+1 augmented matrix
	if m*(m+1) != len(r.args) {
		m = 0
	}
	mat := make([]T, len(r.args))
	for i := range mat {
		mat[i] = x(i)
	}
	if e := pick[T](cgo, aerobasic.SolveDense[T], SolveDense, SolveDenseF32)(mat, m); e != nil {
		return nil, e
	}
	sol := make([]T, m)
	for i := range sol {
		sol[i] = mat[i*(m+1)+m]
	}
	return sol, nil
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
	for _, r := range rows {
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

func TestCgoAgreesWithPureGoFloat64(t *testing.T) { agree[float64](t, "cases.tsv", math.Ldexp(1, -52)) }
func TestCgoAgreesWithPureGoFloat32(t *testing.T) {
	agree[float32](t, "cases_f32.tsv", math.Ldexp(1, -23))
}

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
	var r row
	for _, c := range loadRows(b, "cases.tsv") {
		if c.fn == fn && c.want == "-" {
			r = c
			break
		}
	}
	b.ResetTimer()
	for range b.N {
		if _, err := call[float64](r, cgo); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkSolveDenseGo(b *testing.B)  { benchmark(b, "solve_dense", false) }
func BenchmarkSolveDenseCgo(b *testing.B) { benchmark(b, "solve_dense", true) }
func BenchmarkVlmGo(b *testing.B)         { benchmark(b, "vlm", false) }
func BenchmarkVlmCgo(b *testing.B)        { benchmark(b, "vlm", true) }
