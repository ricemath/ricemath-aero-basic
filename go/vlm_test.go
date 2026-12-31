package aerobasic

import (
	"errors"
	"io/fs"
	"math"
	"os"
	"reflect"
	"regexp"
	"sort"
	"strings"
	"testing"
)

func replayVlm[T Float](t *testing.T) replayReport {
	return replay(t, t, "vlm", func(c replayCase) ([]T, error) {
		n := c.count()
		v, err := Vlm(arg[T](c, 0), arg[T](c, 1), arg[T](c, 2), arg[T](c, 3), n, make([]T, max(n*(n+1), 1)))
		return v[:], err
	})
}

func TestVlmRowsF64AndF32(t *testing.T) {
	a, b := replayVlm[float64](t), replayVlm[float32](t)
	t.Logf("float64: %+v; float32: %+v", a, b)
	require(t, a.rows == 17 && b.rows == 17 && a.errorRows == 5 && b.errorRows == 5, a)
}

func runVlm(ar, taper, sweep, alpha float64, n int) [2]float64 {
	v, err := Vlm(ar, taper, sweep, alpha, n, make([]float64, n*(n+1)))
	if err != nil {
		panic(err)
	}
	return v
}

func TestVlmClIsLinearInSinAlpha(t *testing.T) {
	a := runVlm(6, 0.5, 0.3, 0.05, 10)[0] / math.Sin(0.05)
	b := runVlm(6, 0.5, 0.3, 0.1, 10)[0] / math.Sin(0.1)
	require(t, math.Abs((a-b)/a) < 1e-13, []float64{a, b})
}

func TestVlmCdiIsProportionalToClSquared(t *testing.T) {
	p, q := runVlm(6, 0.5, 0.3, 0.05, 10), runVlm(6, 0.5, 0.3, 0.1, 10)
	r1, r2 := p[1]/(p[0]*p[0]), q[1]/(q[0]*q[0])
	require(t, math.Abs((r1-r2)/r1) < 1e-12, []float64{r1, r2})
}

func TestVlmRectangularWingNearLiftingLineSlope(t *testing.T) {
	alpha := 0.05
	want := 2 * math.Pi * 20 / 22
	got := runVlm(20, 1, 0, alpha, 40)[0] / math.Sin(alpha)
	require(t, math.Abs((got-want)/want) < 0.1, got)
}

func TestVlmSweepReducesLift(t *testing.T) {
	require(t, runVlm(6, 0.5, 0.5, 0.05, 10)[0] < runVlm(6, 0.5, 0, 0.05, 10)[0], "sweep")
}

func TestVlmInputErrors(t *testing.T) {
	w := make([]float64, 110)
	inf := math.Inf(1)
	wantInvalid(t, errOf(Vlm(0.0, 0.5, 0.1, 0.1, 10, w)), "aspect_ratio")
	wantInvalid(t, errOf(Vlm(6.0, -1.0, 0.1, 0.1, 10, w)), "taper")
	wantInvalid(t, errOf(Vlm(6.0, 0.5, 1.5, 0.1, 10, w)), "sweep")
	wantInvalid(t, errOf(Vlm(6.0, 0.5, 0.1, inf, 10, w)), "alpha")
	wantInvalid(t, errOf(Vlm(6.0, 0.5, 0.1, 0.1, 7, w)), "n")
	wantInvalid(t, errOf(Vlm(6.0, 0.5, 0.1, 0.1, 502, w)), "n")
	wantInvalid(t, errOf(Vlm(6.0, 0.5, 0.1, 0.1, 10, w[:109])), "work")
	var bad *InvalidInputError
	require(t, errors.As(errOf(Vlm(6.0, 0.5, 0.1, 0.1, 0, w)), &bad) && bad.Name == "n", "n=0")
}

func TestVlmWorkspaceValidationAtTheExactLimit(t *testing.T) {
	var bad *InvalidInputError
	require(t, errors.As(vlmCheck(6.0, 1, 0, 0.1, 2, 5), &bad) && bad.Name == "work", "5 slots")
	require(t, vlmCheck(6.0, 1, 0, 0.1, 2, 6) == nil && vlmCheck(6.0, 1, 0, 0.1, 2, 7) == nil, "6 and 7")
}

// Generated forms share the coverage of their plain Rust function.
func generatedRustForms(t *testing.T) map[string]bool {
	t.Helper()
	dir := os.DirFS("../src/generated")
	files, err := fs.ReadDir(dir, ".")
	require(t, err == nil, err)
	names := make(map[string]bool)
	pattern := regexp.MustCompile(`(?m)^pub fn (\w+)`)
	for _, file := range files {
		if file.IsDir() || !strings.HasSuffix(file.Name(), ".rs") {
			continue
		}
		text, err := fs.ReadFile(dir, file.Name())
		require(t, err == nil, err)
		for _, match := range pattern.FindAllStringSubmatch(string(text), -1) {
			names[match[1]] = true
		}
	}
	return names
}

func rustPublicFunctions(t *testing.T) []string {
	generated := generatedRustForms(t)
	src, err := readRepoFile(t, "../src/lib.rs")
	require(t, err == nil, err)
	var names []string
	for _, line := range strings.Split(string(src), "\n") {
		if !strings.HasPrefix(line, "pub use ") || !strings.HasSuffix(line, ";") {
			continue
		}
		_, list, _ := strings.Cut(line, "::")
		for _, name := range strings.Split(strings.Trim(strings.TrimSuffix(list, ";"), "{} "), ",") {
			if name = strings.TrimSpace(name); name != "" && name != "Error" && name != "Float" && name != "TrailingEdge" && name != "ExactNumber" && name != "Fraction" && !generated[name] {
				names = append(names, name)
			}
		}
	}
	sort.Strings(names)
	return names
}

func TestEveryRustFunctionHasAGoFunction(t *testing.T) {
	ports := map[string]any{
		"solve_dense": SolveDense[float64], "naca4_thickness": Naca4Thickness[float64],
		"naca4_camber": Naca4Camber[float64], "naca4_surface": Naca4Surface[float64],
		"naca4_thickness_max": Naca4ThicknessMax[float64], "naca5_constants": Naca5Constants[float64],
		"naca5_camber": Naca5Camber[float64], "naca5_surface": Naca5Surface[float64],
		"thin_naca4": ThinNaca4[float64], "thin_naca4_fourier": ThinNaca4Fourier[float64],
		"joukowski_point": JoukowskiPoint[float64], "joukowski_lift": JoukowskiLift[float64],
		"joukowski_cp": JoukowskiCp[float64], "naca4_nodes": Naca4Nodes[float64],
		"hess_smith": HessSmith[float64], "lifting_line": LiftingLine[float64],
		"elliptic_wing": EllipticWing[float64], "vlm": Vlm[float64],
	}
	keys := make([]string, 0, len(ports))
	for name, f := range ports {
		require(t, reflect.TypeOf(f).Kind() == reflect.Func, name)
		keys = append(keys, name)
	}
	sort.Strings(keys)
	rust := rustPublicFunctions(t)
	require(t, len(rust) == 18 && reflect.DeepEqual(rust, keys), [][]string{rust, keys})
}
