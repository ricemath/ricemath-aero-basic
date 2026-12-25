package aerobasic

import (
	"errors"
	"math"
	"testing"
)

func ms(v, s float64) Measured[float64] { return Measured[float64]{Value: v, StdDev: s} }

// finite-difference standard deviation of a plain function (the test of the Rust module).
func fdSD(plain func(x []float64) float64, x, sd []float64) float64 {
	var v float64
	for i := range x {
		h := 1e-6 * math.Abs(x[i])
		a, b := append([]float64{}, x...), append([]float64{}, x...)
		a[i] += h
		b[i] -= h
		g := (plain(a) - plain(b)) / (2 * h)
		v += g * g * sd[i] * sd[i]
	}
	return math.Sqrt(v)
}

func near(t *testing.T, got, want float64, what string) {
	t.Helper()
	if math.Abs(got-want) > 1e-6*got {
		t.Fatalf("%s: %v want %v", what, got, want)
	}
}

func TestAirspeedUncertainForms(t *testing.T) {
	must := func(v float64, e error) float64 {
		if e != nil {
			t.Fatal(e)
		}
		return v
	}
	for _, c := range [][2]float64{{5000, 26436}, {13861.45, 26436}, {60000, 30000}} {
		r, err := MachFromImpactPressureU(ms(c[0], 30), ms(c[1], 40))
		if err != nil {
			t.Fatal(err)
		}
		if r.Value != must(MachFromImpactPressure(c[0], c[1])) {
			t.Fatal("value")
		}
		near(t, r.StdDev, fdSD(func(x []float64) float64 { return must(MachFromImpactPressure(x[0], x[1])) }, c[:], []float64{30, 40}), "mach")
	}
	for _, c := range [][2]float64{{0.3, 90000}, {0.8, 26436}, {1.5, 30000}, {2.5, 20000}} {
		r, err := CasFromMachU(ms(c[0], 0.01), ms(c[1], 50))
		if err != nil {
			t.Fatal(err)
		}
		if r.Value != must(CasFromMach(c[0], c[1])) {
			t.Fatal("value")
		}
		near(t, r.StdDev, fdSD(func(x []float64) float64 { return must(CasFromMach(x[0], x[1])) }, c[:], []float64{0.01, 50}), "cas")
	}
	x := []float64{150, 26436, 223.15}
	r, err := TasFromCasU(ms(150, 1), ms(26436, 100), ms(223.15, 1))
	if err != nil {
		t.Fatal(err)
	}
	near(t, r.StdDev, fdSD(func(x []float64) float64 { return must(TasFromCas(x[0], x[1], x[2])) }, x, []float64{1, 100, 1}), "tas")
	y := []float64{223.15, 0.8, 0.9}
	r, err = TotalTemperatureU(ms(223.15, 0.5), ms(0.8, 0.01), ms(0.9, 0.02))
	if err != nil {
		t.Fatal(err)
	}
	if r.Value != must(TotalTemperature(223.15, 0.8, 0.9)) {
		t.Fatal("value")
	}
	near(t, r.StdDev, fdSD(func(x []float64) float64 { return must(TotalTemperature(x[0], x[1], x[2])) }, y, []float64{0.5, 0.01, 0.02}), "total")
}

func TestAirspeedUncertainInvalidInput(t *testing.T) {
	if _, err := MachFromImpactPressureU(ms(0, 1), ms(26436, 1)); !errors.Is(err, ErrUnavailable) {
		t.Fatalf("mach 0: %v", err)
	}
	if _, err := MachFromImpactPressureU(ms(-1, 1), ms(26436, 1)); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("negative: %v", err)
	}
	if _, err := CasFromMachU(ms(0.8, -1), ms(26436, 1)); !errors.Is(err, ErrBadStdDev) {
		t.Fatalf("sd: %v", err)
	}
	if _, err := TasFromCasU(ms(-1, 1), ms(26436, 1), ms(223, 1)); err == nil {
		t.Fatal("tas")
	}
	if _, err := TotalTemperatureU(ms(223, 1), ms(0.8, 0.1), ms(1.5, 0)); err == nil {
		t.Fatal("total")
	}
}
