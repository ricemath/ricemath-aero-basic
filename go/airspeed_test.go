package aerobasic

import (
	"errors"
	"math"
	"os"
	"strconv"
	"strings"
	"testing"
)

// airspeedRows reads the reference file of the Rust tests in place.
func airspeedRows(t *testing.T) (fn []string, args [][]float64, want []float64) {
	t.Helper()
	raw, err := os.ReadFile("../tests/fixtures/airspeed.tsv")
	if err != nil {
		t.Fatal(err)
	}
	for _, l := range strings.Split(string(raw), "\n") {
		if l == "" || strings.HasPrefix(l, "#") || strings.HasPrefix(l, "function") {
			continue
		}
		f := strings.Split(l, "\t")
		var a []float64
		for _, s := range strings.Split(f[2], ",") {
			v, err := strconv.ParseFloat(s, 64)
			if err != nil {
				t.Fatal(err)
			}
			a = append(a, v)
		}
		w, err := strconv.ParseFloat(f[3], 64)
		if err != nil {
			t.Fatal(err)
		}
		fn, args, want = append(fn, f[0]), append(args, a), append(want, w)
	}
	return
}

func airspeedCall(name string, a []float64) (float64, error) {
	switch name {
	case "impact_pressure":
		return ImpactPressure(a[0], a[1])
	case "mach_from_impact_pressure":
		return MachFromImpactPressure(a[0], a[1])
	case "cas_from_mach":
		return CasFromMach(a[0], a[1])
	case "mach_from_cas":
		return MachFromCas(a[0], a[1])
	case "tas_from_mach":
		return TasFromMach(a[0], a[1])
	case "mach_from_tas":
		return MachFromTas(a[0], a[1])
	case "cas_from_tas":
		return CasFromTas(a[0], a[1], a[2])
	case "tas_from_cas":
		return TasFromCas(a[0], a[1], a[2])
	case "eas_from_mach":
		return EasFromMach(a[0], a[1])
	case "eas_from_tas":
		return EasFromTas(a[0], a[1])
	case "tas_from_eas":
		return TasFromEas(a[0], a[1])
	case "eas_from_cas":
		return EasFromCas(a[0], a[1])
	case "dynamic_pressure":
		return DynamicPressure(a[0], a[1])
	case "dynamic_pressure_from_tas":
		return DynamicPressureFromTas(a[0], a[1])
	case "compressibility_ratio":
		return CompressibilityRatio(a[0])
	case "total_temperature":
		return TotalTemperature(a[0], a[1], a[2])
	case "static_temperature":
		return StaticTemperature(a[0], a[1], a[2])
	case "sutherland_viscosity":
		return SutherlandViscosity(a[0], a[1], a[2], a[3])
	case "kinematic_viscosity":
		return KinematicViscosity(a[0], a[1])
	case "reynolds_number":
		return ReynoldsNumber(a[0], a[1], a[2], a[3])
	case "reynolds_per_length":
		return ReynoldsPerLength(a[0], a[1], a[2], a[3])
	}
	return math.NaN(), errors.New("unknown function " + name)
}

func TestAirspeedReplaysTheReferenceFile(t *testing.T) {
	fn, args, want := airspeedRows(t)
	if len(fn) < 1000 {
		t.Fatalf("only %d rows", len(fn))
	}
	seen := map[string]bool{}
	for i := range fn {
		got, err := airspeedCall(fn[i], args[i])
		if err != nil {
			t.Fatalf("%s %v: %v", fn[i], args[i], err)
		}
		seen[fn[i]] = true
		// The tolerance of the Rust test: relative 1e-12.
		if math.Abs(got-want[i]) > 1e-12*math.Abs(want[i])+1e-300 {
			t.Errorf("%s %v: got %v want %v", fn[i], args[i], got, want[i])
		}
	}
	if len(seen) < 15 {
		t.Errorf("only %d functions in the file", len(seen))
	}
}

func TestAirspeedOtherFunctions(t *testing.T) {
	if v, _ := KnotsToMs(3600.0); math.Abs(v-1852) > 1e-9 {
		t.Errorf("knots %v", v)
	}
	if v, _ := FeetToM(1.0); math.Abs(v-0.3048) > 1e-15 {
		t.Errorf("feet %v", v)
	}
	// Round trip through CAS above and below Mach 1.
	for _, m := range []float64{0.3, 0.9, 1.5, 3} {
		c, _ := CasFromMach(m, 50000.0)
		back, err := MachFromCas(c, 50000.0)
		if err != nil || math.Abs(back-m) > 1e-12*m {
			t.Errorf("round trip %v: %v %v", m, back, err)
		}
	}
	q, _ := ImpactPressureGamma(0.5, 101325.0, 1.4)
	q2, _ := ImpactPressure(0.5, 101325.0)
	m, _ := MachFromImpactPressureGamma(q, 101325.0, 1.4)
	if q != q2 || math.Abs(m-0.5) > 1e-12 {
		t.Errorf("gamma forms %v %v %v", q, q2, m)
	}
	if v, _ := DynamicPressureGamma(2.0, 1000.0, 1.4); math.Abs(v-2800) > 1e-9 {
		t.Errorf("q %v", v)
	}
	if v, _ := StaticTemperature(TotalOf(), 0.0, 1.0); v != 300 {
		t.Errorf("static %v", v)
	}
	f32, err := ImpactPressure(float32(0.5), float32(101325))
	if err != nil || math.Abs(float64(f32)-q) > 1e-5*q {
		t.Errorf("f32 %v %v", f32, err)
	}
}

// TotalOf gives a total temperature for a check.
func TotalOf() float64 { return 300 }

func TestAirspeedInvalidInput(t *testing.T) {
	_, err := CasFromMach(-1.0, 101325.0)
	var in *InvalidInputError
	if !errors.As(err, &in) || in.Name != "mach" || !errors.Is(err, ErrInvalidInput) {
		t.Errorf("mach: %v", err)
	}
	_, err = MachFromImpactPressure(1e9, 101325.0)
	if !errors.As(err, &in) || in.Name != "qc" {
		t.Errorf("qc above Mach 10: %v", err)
	}
	if _, err = ImpactPressureGamma(1.0, 101325.0, 1.0); !errors.As(err, &in) || in.Name != "gamma" {
		t.Errorf("gamma: %v", err)
	}
	if _, err = TotalTemperature(288.15, 1.0, 1.5); !errors.As(err, &in) || in.Name != "recovery_factor" {
		t.Errorf("recovery: %v", err)
	}
	if _, err = SutherlandViscosity(-1.0, 1.7e-5, 273.15, 110.4); !errors.As(err, &in) || in.Name != "t" {
		t.Errorf("t: %v", err)
	}
	if _, err = ReynoldsNumber(1.2, -1.0, 1.0, 1.8e-5); !errors.As(err, &in) || in.Name != "speed" {
		t.Errorf("speed: %v", err)
	}
}
