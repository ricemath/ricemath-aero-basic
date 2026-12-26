package aerobasic

import (
	"errors"
	"math"
	"os"
	"strconv"
	"strings"
	"testing"
)

// atmosphereRows reads the byte copy of the reference file of the Rust tests.
func atmosphereRows(t *testing.T) [][]string {
	t.Helper()
	data, err := os.ReadFile("testdata/fixtures/atmosphere.tsv")
	if err != nil {
		t.Fatal(err)
	}
	var rows [][]string
	for _, line := range strings.Split(string(data), "\n") {
		if line == "" || strings.HasPrefix(line, "#") || strings.HasPrefix(line, "function") {
			continue
		}
		rows = append(rows, strings.Split(line, "\t"))
	}
	return rows
}

func atmClose(got, want, rel float64) bool {
	return math.Abs(got-want) <= rel*math.Max(math.Abs(want), 1e-300)
}

func TestAtmosphereReplay(t *testing.T) {
	rows := atmosphereRows(t)
	if len(rows) <= 100 {
		t.Fatalf("only %d rows", len(rows))
	}
	for _, r := range rows {
		var a []float64
		for _, s := range strings.Split(r[2], ",") {
			v, err := strconv.ParseFloat(s, 64)
			if err != nil {
				t.Fatal(err)
			}
			a = append(a, v)
		}
		want, err := strconv.ParseFloat(r[3], 64)
		if err != nil {
			t.Fatal(err)
		}
		checkAtmosphereRow(t, r, a, want)
	}
}

func checkAtmosphereRow(t *testing.T, r []string, a []float64, want float64) {
	t.Helper()
	switch r[0] {
	case "standard_atmosphere":
		s, err := StandardAtmosphere(a[0])
		if err != nil {
			t.Fatal(err)
		}
		got := map[string]float64{"T": s.Temperature, "P": s.Pressure, "rho": s.Density, "a": s.SpeedOfSound}[r[1]]
		if !atmClose(got, want, 1e-12) {
			t.Errorf("%s %v: got %v want %v", r[1], a[0], got, want)
		}
	case "geopotential_altitude", "geometric_altitude":
		f := GeopotentialAltitude[float64]
		if r[0] == "geometric_altitude" {
			f = GeometricAltitude[float64]
		}
		got, err := f(a[0], a[1])
		if err != nil || !(atmClose(got, want, 1e-14) || math.Abs(got-want) < 1e-9) {
			t.Errorf("%s %v: got %v want %v (%v)", r[0], a, got, want, err)
		}
	case "pressure_altitude", "density_altitude":
		f := PressureAltitude[float64]
		if r[0] == "density_altitude" {
			f = DensityAltitude[float64]
		}
		got, err := f(a[0])
		if err != nil || math.Abs(got-want) >= 1e-7 {
			t.Errorf("%s %v: got %v want %v (%v)", r[0], a, got, want, err)
		}
	case "prandtl_glauert":
		got, err := PrandtlGlauert(a[0], a[1])
		if err != nil || !atmClose(got, want, 1e-14) {
			t.Errorf("%s %v: got %v want %v (%v)", r[0], a, got, want, err)
		}
	default:
		t.Fatalf("unknown function %s", r[0])
	}
}

func TestAtmosphereReplayFloat32(t *testing.T) {
	for _, r := range atmosphereRows(t) {
		if r[0] != "standard_atmosphere" {
			continue
		}
		h, errH := strconv.ParseFloat(r[2], 64)
		want, errW := strconv.ParseFloat(r[3], 64)
		if errH != nil || errW != nil {
			t.Fatalf("bad row %v: %v %v", r, errH, errW)
		}
		s, err := StandardAtmosphere(float32(h))
		if err != nil {
			t.Fatal(err)
		}
		got := map[string]float32{"T": s.Temperature, "P": s.Pressure, "rho": s.Density, "a": s.SpeedOfSound}[r[1]]
		if !atmClose(float64(got), want, 1e-5) {
			t.Errorf("%s %v: got %v want %v", r[1], h, got, want)
		}
	}
}

func TestAtmosphereInvalidInput(t *testing.T) {
	_, err := StandardAtmosphere(84852.1)
	var bad *InvalidInputError
	if !errors.As(err, &bad) || bad.Name != "h" || !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("got %v", err)
	}
	if _, err := StandardAtmosphere(math.NaN()); err == nil {
		t.Fatal("NaN accepted")
	}
	if _, err := PrandtlGlauert(1.0, 1.0); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("mach 1: %v", err)
	}
	if _, err := PressureAltitude(1e6); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("p: %v", err)
	}
}
