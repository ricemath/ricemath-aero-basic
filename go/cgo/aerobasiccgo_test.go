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

// api holds the 18 functions of one package for one float type.
type api[T float] struct {
	thick    func(T, T, edge) (T, error)
	camber4  func(T, T, T) ([2]T, error)
	surf4    func(T, T, T, T, edge) ([4]T, error)
	thickMax func(T, edge) ([2]T, error)
	jPoint   func(T, T, T) ([2]T, error)
	jLift    func(T, T, T) ([3]T, error)
	jCp      func(T, T, T, T) (T, error)
	ll       func(T, T, T, T, T, int, []T) ([3]T, error)
	ell      func(T, T, T) ([2]T, error)
	n5c      func(T, T) ([2]T, error)
	n5cam    func(T, T, T) ([2]T, error)
	n5s      func(T, T, T, T, edge) ([4]T, error)
	nodes    func(T, T, T, edge, [][2]T) error
	hs       func(nodes [][2]T, alpha T, work, cp []T) ([3]T, error)
	thin     func(T, T, T) ([4]T, error)
	fourier  func(T, T, uint32) (T, error)
	vlm      func(T, T, T, T, int, []T) ([2]T, error)
	solve    func([]T, int) error
}

func goAPI[T float]() api[T] {
	return api[T]{
		aerobasic.Naca4Thickness[T], aerobasic.Naca4Camber[T], aerobasic.Naca4Surface[T], aerobasic.Naca4ThicknessMax[T],
		aerobasic.JoukowskiPoint[T], aerobasic.JoukowskiLift[T], aerobasic.JoukowskiCp[T], aerobasic.LiftingLine[T], aerobasic.EllipticWing[T],
		aerobasic.Naca5Constants[T], aerobasic.Naca5Camber[T], aerobasic.Naca5Surface[T], aerobasic.Naca4Nodes[T], aerobasic.HessSmith[T],
		aerobasic.ThinNaca4[T], aerobasic.ThinNaca4Fourier[T], aerobasic.Vlm[T], aerobasic.SolveDense[T],
	}
}

var (
	cgo64 = api[float64]{
		Naca4Thickness, Naca4Camber, Naca4Surface, Naca4ThicknessMax, JoukowskiPoint, JoukowskiLift, JoukowskiCp,
		LiftingLine, EllipticWing, Naca5Constants, Naca5Camber, Naca5Surface, Naca4Nodes, HessSmith, ThinNaca4, ThinNaca4Fourier, Vlm, SolveDense,
	}
	cgo32 = api[float32]{
		Naca4ThicknessF32, Naca4CamberF32, Naca4SurfaceF32, Naca4ThicknessMaxF32, JoukowskiPointF32, JoukowskiLiftF32,
		JoukowskiCpF32, LiftingLineF32, EllipticWingF32, Naca5ConstantsF32, Naca5CamberF32, Naca5SurfaceF32, Naca4NodesF32, HessSmithF32,
		ThinNaca4F32, ThinNaca4FourierF32, VlmF32, SolveDenseF32,
	}
)

type row struct {
	fn, method, want string
	args             []float64
	idx              int
	o, scale, k      float64
}

func (r row) count() int {
	_, s, _ := strings.Cut(r.method, ":")
	n, _ := strconv.Atoi(s)
	return n
}

func loadRows(tb testing.TB, file string) []row {
	tb.Helper()
	table, err := fixture.Read("../../tests/fixtures/" + file)
	if err != nil {
		tb.Fatal(err)
	}
	rows := make([]row, 0, len(table.Rows))
	for _, f := range table.Rows {
		args, err1 := fixture.Floats(f[3], ",")
		idx, err2 := strconv.Atoi(f[4])
		o, _, err3 := fixture.Float(f[6])
		scale, _, err4 := fixture.Float(f[7])
		k, _, err5 := fixture.Float(f[8])
		if err := errors.Join(err1, err2, err3, err4, err5); err != nil {
			tb.Fatal(err)
		}
		rows = append(rows, row{f[0], f[1], f[5], args, idx, o, scale, k})
	}
	return rows
}

// call runs the function of row r in the package a and gives all result values.
func call[T float](r row, a api[T]) ([]T, error) {
	x := func(i int) T {
		if i < len(r.args) {
			return T(r.args[i])
		}
		return T(math.NaN())
	}
	te, n := aerobasic.TrailingEdgeOpen, r.count()
	if strings.HasPrefix(r.method, "closed") {
		te = aerobasic.TrailingEdgeClosed
	}
	switch r.fn {
	case "naca4_thickness":
		v, err := a.thick(x(0), x(1), te)
		return []T{v}, err
	case "naca4_camber":
		v, err := a.camber4(x(0), x(1), x(2))
		return v[:], err
	case "naca4_surface":
		v, err := a.surf4(x(0), x(1), x(2), x(3), te)
		return v[:], err
	case "naca4_thickness_max":
		v, err := a.thickMax(x(0), te)
		return v[:], err
	case "joukowski_point":
		v, err := a.jPoint(x(0), x(1), x(2))
		return v[:], err
	case "joukowski_lift":
		v, err := a.jLift(x(0), x(1), x(2))
		return v[:], err
	case "joukowski_cp":
		v, err := a.jCp(x(0), x(1), x(2), x(3))
		return []T{v}, err
	case "lifting_line":
		v, err := a.ll(x(0), x(1), x(2), x(3), x(4), n, make([]T, n*(n+1)))
		return v[:], err
	case "elliptic_wing":
		v, err := a.ell(x(0), x(1), x(2))
		return v[:], err
	}
	return callMore(r, a, x, te, n)
}

// callMore runs the functions of call that are not in its first switch.
func callMore[T float](r row, a api[T], x func(int) T, te aerobasic.TrailingEdge, n int) ([]T, error) {
	switch r.fn {
	case "naca5_constants":
		v, err := a.n5c(x(0), x(1))
		return v[:], err
	case "naca5_camber":
		v, err := a.n5cam(x(0), x(1), x(2))
		return v[:], err
	case "naca5_surface":
		v, err := a.n5s(x(0), x(1), x(2), x(3), te)
		return v[:], err
	case "naca4_nodes":
		out := make([][2]T, n+1)
		err := a.nodes(x(0), x(1), x(2), te, out)
		flat := make([]T, 0, 2*len(out))
		for _, p := range out {
			flat = append(flat, p[0], p[1])
		}
		return flat, err
	case "hess_smith":
		nodes := make([][2]T, (len(r.args)-1)/2)
		for i := range nodes {
			nodes[i] = [2]T{x(1 + 2*i), x(2 + 2*i)}
		}
		m := len(nodes) - 1
		cp := make([]T, m)
		v, err := a.hs(nodes, x(0), make([]T, (m+1)*(m+2)), cp)
		return append(v[:], cp...), err
	case "thin_naca4":
		v, err := a.thin(x(0), x(1), x(2))
		return v[:], err
	case "thin_naca4_fourier":
		v, err := a.fourier(x(0), x(1), uint32(n&math.MaxInt32))
		return []T{v}, err
	case "vlm":
		v, err := a.vlm(x(0), x(1), x(2), x(3), n, make([]T, max(n*(n+1), 1)))
		return v[:], err
	}
	return callSolve(r, a, x)
}

// callSolve runs solve_dense: the row has the n by n+1 augmented matrix.
func callSolve[T float](r row, a api[T], x func(int) T) ([]T, error) {
	m := int(math.Sqrt(float64(len(r.args))))
	if m*(m+1) != len(r.args) {
		m = 0
	}
	mat := make([]T, len(r.args))
	for i := range mat {
		mat[i] = x(i)
	}
	if err := a.solve(mat, m); err != nil {
		return nil, err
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

func agree[T float](t *testing.T, file string, c api[T]) {
	t.Helper()
	eps := math.Ldexp(1, -52)
	if unsafe.Sizeof(T(0)) == 4 {
		eps = math.Ldexp(1, -23)
	}
	rows, equal, values := loadRows(t, file), 0, 0
	for _, r := range rows {
		at := fmt.Sprintf("%s %s %v", r.fn, r.method, r.args)
		gv, gerr := call(r, goAPI[T]())
		cv, cerr := call(r, c)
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

func TestCgoAgreesWithPureGoFloat64(t *testing.T) { agree(t, "cases.tsv", cgo64) }

func TestCgoAgreesWithPureGoFloat32(t *testing.T) { agree(t, "cases_f32.tsv", cgo32) }

func TestCgoNullPointerNamesTheStatus(t *testing.T) {
	err := Naca4Nodes(0, 0, 0.12, aerobasic.TrailingEdgeOpen, nil)
	if err == nil || !strings.Contains(err.Error(), "status") {
		t.Fatalf("want an error that names the status, got %v", err)
	}
	t.Log(err)
}

func TestCgoCallsFromEightGoroutinesKeepTheirOwnResult(t *testing.T) {
	args := [8][3]float64{{0.02, 0.4, 0.3}, {-1, 0.4, 0.3}, {0.04, 0.5, 0.2}, {0.02, -1, 0.3}, {0.06, 0.3, 0.7}, {0.02, 0.4, -1}, {0.01, 0.2, 0.9}, {2, 0.4, 0.3}}
	var wantV [8][2]float64
	var wantE [8]error
	for g, a := range args {
		_, wantE[g] = aerobasic.Naca4Camber(a[0], a[1], a[2])
		wantV[g], _ = Naca4Camber(a[0], a[1], a[2])
	}
	var wg sync.WaitGroup
	for g := range args {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for range 500 {
				v, err := Naca4Camber(args[g][0], args[g][1], args[g][2])
				if wantE[g] != nil && (err == nil || !sameError(wantE[g], err)) || wantE[g] == nil && (err != nil || v != wantV[g]) {
					t.Errorf("goroutine %d: got %v, %v; want %v, %v", g, v, err, wantV[g], wantE[g])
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
	a := cgo64
	if !cgo {
		a = goAPI[float64]()
	}
	b.ResetTimer()
	for range b.N {
		if _, err := call(r, a); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkSolveDenseGo(b *testing.B)  { benchmark(b, "solve_dense", false) }
func BenchmarkSolveDenseCgo(b *testing.B) { benchmark(b, "solve_dense", true) }
func BenchmarkVlmGo(b *testing.B)         { benchmark(b, "vlm", false) }
func BenchmarkVlmCgo(b *testing.B)        { benchmark(b, "vlm", true) }
