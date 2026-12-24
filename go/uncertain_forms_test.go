package aerobasic

import (
	"errors"
	"go/ast"
	"go/parser"
	"go/token"
	"math"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"testing"
)

// formCase is one function with an uncertain form: the plain call, the propagate call and a point.
type formCase struct {
	name  string
	at    []float64
	plain func(v []float64) ([]float64, error)
	prop  func(v, s []float64) ([]Propagated[float64], error)
}

func arr[A ~[2]float64 | ~[3]float64 | ~[4]float64](a A, err error) ([]float64, error) {
	switch x := any(a).(type) {
	case [2]float64:
		return x[:], err
	case [3]float64:
		return x[:], err
	case [4]float64:
		return x[:], err
	}
	return nil, err
}

func one(v float64, err error) ([]float64, error) { return []float64{v}, err }

func single(p Propagated[float64], err error) ([]Propagated[float64], error) {
	return []Propagated[float64]{p}, err
}

func formCases() []formCase {
	var all []formCase
	for _, part := range [][]formCase{formCasesA(), formCasesJ(), formCasesB(), formCasesC()} {
		all = append(all, part...)
	}
	return all
}

func formCasesA() []formCase {
	te := TrailingEdgeOpen
	return []formCase{
		{
			"naca4_thickness",
			[]float64{0.12, 0.3},
			func(v []float64) ([]float64, error) { return one(Naca4Thickness(v[0], v[1], te)) },
			func(v, s []float64) ([]Propagated[float64], error) {
				return single(Naca4ThicknessPropagate(v, s, nil, te))
			},
		},
		{
			"naca4_camber",
			[]float64{0.04, 0.4, 0.2},
			func(v []float64) ([]float64, error) { return arr(Naca4Camber(v[0], v[1], v[2])) },
			func(v, s []float64) ([]Propagated[float64], error) { return Naca4CamberPropagate(v, s, nil) },
		},
		{
			"naca4_surface",
			[]float64{0.04, 0.4, 0.12, 0.2},
			func(v []float64) ([]float64, error) { return arr(Naca4Surface(v[0], v[1], v[2], v[3], te)) },
			func(v, s []float64) ([]Propagated[float64], error) { return Naca4SurfacePropagate(v, s, nil, te) },
		},
		{
			"elliptic_wing",
			[]float64{8, 6.3, 0.1},
			func(v []float64) ([]float64, error) { return arr(EllipticWing(v[0], v[1], v[2])) },
			func(v, s []float64) ([]Propagated[float64], error) { return EllipticWingPropagate(v, s, nil) },
		},
	}
}

func formCasesJ() []formCase {
	return []formCase{
		{
			"joukowski_point",
			[]float64{0.1, 0.05, 1.0},
			func(v []float64) ([]float64, error) { return arr(JoukowskiPoint(v[0], v[1], v[2])) },
			func(v, s []float64) ([]Propagated[float64], error) { return JoukowskiPointPropagate(v, s, nil) },
		},
		{
			"joukowski_lift",
			[]float64{0.1, 0.05, 0.1},
			func(v []float64) ([]float64, error) { return arr(JoukowskiLift(v[0], v[1], v[2])) },
			func(v, s []float64) ([]Propagated[float64], error) { return JoukowskiLiftPropagate(v, s, nil) },
		},
		{
			"joukowski_cp",
			[]float64{0.1, 0.05, 0.1, 1.0},
			func(v []float64) ([]float64, error) { return one(JoukowskiCp(v[0], v[1], v[2], v[3])) },
			func(v, s []float64) ([]Propagated[float64], error) { return single(JoukowskiCpPropagate(v, s, nil)) },
		},
	}
}

func formCasesB() []formCase {
	te := TrailingEdgeOpen
	return []formCase{
		{
			"naca5_constants",
			[]float64{0.3, 0.15},
			func(v []float64) ([]float64, error) { return arr(Naca5Constants(v[0], v[1])) },
			func(v, s []float64) ([]Propagated[float64], error) { return Naca5ConstantsPropagate(v, s, nil) },
		},
		{
			"naca5_camber",
			[]float64{0.3, 0.15, 0.1},
			func(v []float64) ([]float64, error) { return arr(Naca5Camber(v[0], v[1], v[2])) },
			func(v, s []float64) ([]Propagated[float64], error) { return Naca5CamberPropagate(v, s, nil) },
		},
		{
			"naca5_surface",
			[]float64{0.3, 0.15, 0.12, 0.1},
			func(v []float64) ([]float64, error) { return arr(Naca5Surface(v[0], v[1], v[2], v[3], te)) },
			func(v, s []float64) ([]Propagated[float64], error) { return Naca5SurfacePropagate(v, s, nil, te) },
		},
		{
			"naca5_reflex_camber",
			[]float64{0.3, 0.1},
			func(v []float64) ([]float64, error) { return arr(Naca5ReflexCamber(231, v[0], v[1])) },
			func(v, s []float64) ([]Propagated[float64], error) { return Naca5ReflexCamberPropagate(231, v, s, nil) },
		},
		{
			"naca5_reflex_surface",
			[]float64{0.3, 0.12, 0.1},
			func(v []float64) ([]float64, error) { return arr(Naca5ReflexSurface(231, v[0], v[1], v[2], te)) },
			func(v, s []float64) ([]Propagated[float64], error) {
				return Naca5ReflexSurfacePropagate(231, v, s, nil, te)
			},
		},
	}
}

func formCasesC() []formCase {
	return []formCase{
		{
			"naca6_mean_line",
			[]float64{0.8, 0.4, 0.3},
			func(v []float64) ([]float64, error) { return arr(Naca6MeanLine(v[0], v[1], v[2])) },
			func(v, s []float64) ([]Propagated[float64], error) { return Naca6MeanLinePropagate(v, s, nil) },
		},
		{
			"naca6_mean_line_g_h",
			[]float64{0.2},
			func(v []float64) ([]float64, error) { return arr(Naca6MeanLineGH(v[0])) },
			func(v, s []float64) ([]Propagated[float64], error) { return Naca6MeanLineGHPropagate(v, s, nil) },
		},
		{
			"thin_naca4",
			[]float64{0.02, 0.4, 0.05},
			func(v []float64) ([]float64, error) { return arr(ThinNaca4(v[0], v[1], v[2])) },
			func(v, s []float64) ([]Propagated[float64], error) { return ThinNaca4Propagate(v, s, nil) },
		},
		{
			"thin_naca4_fourier",
			[]float64{0.03, 0.4},
			func(v []float64) ([]float64, error) { return one(ThinNaca4Fourier(v[0], v[1], 3)) },
			func(v, s []float64) ([]Propagated[float64], error) {
				return single(ThinNaca4FourierPropagate(v, s, nil, 3))
			},
		},
	}
}

func TestRestGradientsMatchFiniteDifferences(t *testing.T) {
	for _, c := range formCases() {
		sds := make([]float64, len(c.at))
		for i := range sds {
			sds[i] = 0.0001
		}
		got, err := c.prop(c.at, sds)
		if err != nil {
			t.Fatalf("%s: %v", c.name, err)
		}
		want, err := c.plain(c.at)
		if err != nil || len(want) != len(got) {
			t.Fatalf("%s: plain %v %v", c.name, want, err)
		}
		for k := range got {
			if got[k].Output.Value != want[k] {
				t.Errorf("%s output %d: value differs from the plain call", c.name, k)
			}
			if got[k].Output.StdDev <= 0 {
				t.Errorf("%s output %d: no standard deviation", c.name, k)
			}
		}
		for i := range c.at {
			h := 1e-6
			lo, hi := append([]float64{}, c.at...), append([]float64{}, c.at...)
			lo[i] -= h
			hi[i] += h
			yl, e1 := c.plain(lo)
			yh, e2 := c.plain(hi)
			if e1 != nil || e2 != nil {
				t.Fatalf("%s: %v %v", c.name, e1, e2)
			}
			for k := range got {
				fd := (yh[k] - yl[k]) / (2 * h)
				g := float64(got[k].Gradient[i])
				if math.Abs(g-fd) > 1e-4*math.Max(1, math.Abs(fd)) {
					t.Errorf("%s output %d input %d: gradient %v, finite difference %v", c.name, k, i, g, fd)
				}
			}
		}
	}
}

func TestRestExactInputsGiveZeroStdDev(t *testing.T) {
	for _, c := range formCases() {
		got, err := c.prop(c.at, make([]float64, len(c.at)))
		if err != nil {
			t.Fatalf("%s: %v", c.name, err)
		}
		for _, p := range got {
			if p.Output.StdDev != 0 {
				t.Errorf("%s: std_dev %v for exact inputs", c.name, p.Output.StdDev)
			}
		}
	}
}

func TestRestBadStdDevNamesTheInput(t *testing.T) {
	_, err := EllipticWingU(Measured[float64]{Value: 8}, Measured[float64]{Value: 6.3, StdDev: -1}, Measured[float64]{Value: 0.1})
	var bad *BadStdDevError
	if !errors.As(err, &bad) || bad.Input != "a0" {
		t.Fatalf("got %v", err)
	}
	_, err = Naca4CamberU(Measured[float64]{Value: 0.04}, Measured[float64]{Value: 0.4, StdDev: math.NaN()}, Measured[float64]{Value: 0.2})
	if !errors.As(err, &bad) || bad.Input != "p" {
		t.Fatalf("got %v", err)
	}
}

func TestRestUFormsMatchPlainCalls(t *testing.T) {
	m := func(v, s float64) Measured[float64] { return Measured[float64]{Value: v, StdDev: s} }
	r, err := EllipticWingU(m(8, 0), m(6.3, 0), m(0.1, 0.01))
	want, werr := EllipticWing(8.0, 6.3, 0.1)
	if werr != nil {
		t.Fatal(werr)
	}
	if err != nil || r.Cl.Value != want[0] || r.Cdi.Value != want[1] || r.Cl.StdDev <= 0 {
		t.Fatalf("%v %v", r, err)
	}
	pt, err := Naca4ThicknessU(m(0.12, 0.001), m(0.3, 0.01), TrailingEdgeOpen)
	y, yerr := Naca4Thickness(0.12, 0.3, TrailingEdgeOpen)
	if yerr != nil {
		t.Fatal(yerr)
	}
	if err != nil || pt.Value != y || pt.StdDev <= 0 || pt.Warning != nil {
		t.Fatalf("%v %v", pt, err)
	}
	cp, err := JoukowskiCpU(m(0.1, 0.001), m(0.05, 0.001), m(0.1, 0.01), m(1, 0.01))
	y2, y2err := JoukowskiCp(0.1, 0.05, 0.1, 1.0)
	if y2err != nil {
		t.Fatal(y2err)
	}
	if err != nil || cp.Value != y2 {
		t.Fatalf("%v %v", cp, err)
	}
}

func TestRestWarningsAndUnavailableOutputs(t *testing.T) {
	m := func(v, s float64) Measured[float64] { return Measured[float64]{Value: v, StdDev: s} }
	// x within 2 standard deviations of the seam x = p: the camber is continuous, so a corner.
	r, err := Naca4CamberU(m(0.04, 0.001), m(0.4, 0.01), m(0.405, 0.01))
	if err != nil || r.Yc.Err != nil || r.Yc.Warning == nil || r.Yc.Warning.Input != "x" ||
		!strings.Contains(r.Yc.String(), "near_limit: x") {
		t.Fatalf("%v %v", r, err)
	}
	// Thickness at x = 0 has an infinite slope: error with a std_dev above 0.
	_, err = Naca4ThicknessU(m(0.12, 0.001), m(0, 0.01), TrailingEdgeOpen)
	if !errors.Is(err, ErrUnavailable) {
		t.Fatalf("thickness at x=0: %v", err)
	}
	// With an exact x the call works.
	if _, err = Naca4ThicknessU(m(0.12, 0.001), m(0, 0), TrailingEdgeOpen); err != nil {
		t.Fatalf("exact x=0: %v", err)
	}
	// A 6-series slope near x = a is unavailable; the yc output is normal.
	f, err := Naca6MeanLineU(m(0.8, 0.01), m(0.4, 0.01), m(0.8, 0.01))
	if err != nil || f.Slope.Err == nil || !math.IsNaN(f.Slope.Value) || f.Yc.Err != nil {
		t.Fatalf("%v %v", f, err)
	}
	var ue *UnavailableError
	if !errors.As(f.Slope.Err, &ue) {
		t.Fatalf("not an UnavailableError: %v", f.Slope.Err)
	}
	// An input range limit within 2 standard deviations gives the near_limit warning.
	w, err := EllipticWingU(m(0.01, 0.01), m(6.3, 0), m(0.1, 0))
	if err != nil || w.Cl.Warning == nil || w.Cl.Warning.Input != "aspect_ratio" {
		t.Fatalf("%v %v", w, err)
	}
}

func TestRestReferenceReplay(t *testing.T) {
	raw, err := os.ReadFile("testdata/data/uncertain_reference.tsv")
	if err != nil {
		t.Fatal(err)
	}
	rows := 0
	for _, line := range strings.Split(strings.TrimSpace(string(raw)), "\n") {
		c := strings.Split(line, "\t")
		name, order, _ := strings.Cut(c[0], ":")
		var prop func(v, s []float64) ([]Propagated[float64], error)
		for _, fc := range formCases() {
			if fc.name == name {
				prop = fc.prop
			}
		}
		if name == "thin_naca4_fourier" {
			n, ok := map[string]uint32{"1": 1, "2": 2, "3": 3, "7": 7}[order]
			if !ok {
				t.Fatalf("unknown order %q", order)
			}
			prop = func(v, s []float64) ([]Propagated[float64], error) {
				return single(ThinNaca4FourierPropagate(v, s, nil, n))
			}
		}
		if prop == nil {
			continue
		}
		k, kerr := strconv.Atoi(c[1])
		if kerr != nil {
			t.Fatal(kerr)
		}
		v, s, wantG := floatList(t, c[2]), floatList(t, c[3]), floatList(t, c[4])
		wantSD, perr := strconv.ParseFloat(c[5], 64)
		if perr != nil {
			t.Fatal(perr)
		}
		p, err := prop(v, s)
		if err != nil {
			t.Fatalf("%s: %v", c[0], err)
		}
		for i := range wantG {
			agreeRel(t, float64(p[k].Gradient[i]), wantG[i], c[0]+" gradient")
		}
		agreeRel(t, p[k].Output.StdDev, wantSD, c[0]+" std_dev")
		rows++
	}
	if rows < 20 {
		t.Fatalf("only %d rows replayed", rows)
	}
}

func pascal(s string) string {
	var b strings.Builder
	for _, p := range strings.Split(s, "_") {
		if p != "" {
			b.WriteString(strings.ToUpper(p[:1]) + p[1:])
		}
	}
	return b.String()
}

// TestEveryInScopeFunctionHasAnUncertainForm fails when a function that docs/uncertainty-scope.md
// marks as in scope has no U form or no Propagate form in Go.
func TestEveryInScopeFunctionHasAnUncertainForm(t *testing.T) {
	raw, err := readRepoFile(t, "../docs/uncertainty-scope.md")
	if err != nil {
		t.Fatal(err)
	}
	declared := map[string]bool{}
	files, gerr := filepath.Glob("*.go")
	if gerr != nil {
		t.Fatal(gerr)
	}
	fset := token.NewFileSet()
	for _, f := range files {
		if strings.HasSuffix(f, "_test.go") {
			continue
		}
		tree, err := parser.ParseFile(fset, f, nil, 0)
		if err != nil {
			t.Fatal(err)
		}
		for _, d := range tree.Decls {
			if fd, ok := d.(*ast.FuncDecl); ok && fd.Recv == nil {
				declared[fd.Name.Name] = true
			}
		}
	}
	n := 0
	for _, line := range strings.Split(string(raw), "\n") {
		c := strings.Split(line, "|")
		if len(c) < 3 || !strings.Contains(c[2], "In scope") {
			continue
		}
		full := strings.Trim(strings.TrimSpace(c[1]), "`")
		_, fn, _ := strings.Cut(full, "::")
		base := pascal(fn)
		for _, suffix := range []string{"U", "Propagate"} {
			if !declared[base+suffix] {
				t.Errorf("%s has no %s%s in Go", full, base, suffix)
			}
		}
		n++
	}
	if n < 20 {
		t.Fatalf("only %d functions in scope found", n)
	}
}
