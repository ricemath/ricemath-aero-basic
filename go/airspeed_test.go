package aerobasic

import (
	"errors"
	"math"
	"strconv"
	"strings"
	"testing"
)

// airspeedRows reads the reference file of the Rust tests in place.
func airspeedRows(t *testing.T) (fn []string, args [][]float64, want []float64) {
	t.Helper()
	raw, err := readRepoFile(t, "../tests/fixtures/airspeed.tsv")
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

type airspeedFn func(a []float64) (float64, error)

var airspeedFns = map[string]airspeedFn{
	"impact_pressure":           func(a []float64) (float64, error) { return ImpactPressure(a[0], a[1]) },
	"mach_from_impact_pressure": func(a []float64) (float64, error) { return MachFromImpactPressure(a[0], a[1]) },
	"cas_from_mach":             func(a []float64) (float64, error) { return CasFromMach(a[0], a[1]) },
	"mach_from_cas":             func(a []float64) (float64, error) { return MachFromCas(a[0], a[1]) },
	"tas_from_mach":             func(a []float64) (float64, error) { return TasFromMach(a[0], a[1]) },
	"mach_from_tas":             func(a []float64) (float64, error) { return MachFromTas(a[0], a[1]) },
	"cas_from_tas":              func(a []float64) (float64, error) { return CasFromTas(a[0], a[1], a[2]) },
	"tas_from_cas":              func(a []float64) (float64, error) { return TasFromCas(a[0], a[1], a[2]) },
	"eas_from_mach":             func(a []float64) (float64, error) { return EasFromMach(a[0], a[1]) },
	"eas_from_tas":              func(a []float64) (float64, error) { return EasFromTas(a[0], a[1]) },
	"tas_from_eas":              func(a []float64) (float64, error) { return TasFromEas(a[0], a[1]) },
	"eas_from_cas":              func(a []float64) (float64, error) { return EasFromCas(a[0], a[1]) },
	"dynamic_pressure":          func(a []float64) (float64, error) { return DynamicPressure(a[0], a[1]) },
	"dynamic_pressure_from_tas": func(a []float64) (float64, error) { return DynamicPressureFromTas(a[0], a[1]) },
	"compressibility_ratio":     func(a []float64) (float64, error) { return CompressibilityRatio(a[0]) },
	"total_temperature":         func(a []float64) (float64, error) { return TotalTemperature(a[0], a[1], a[2]) },
	"static_temperature":        func(a []float64) (float64, error) { return StaticTemperature(a[0], a[1], a[2]) },
	"sutherland_viscosity":      func(a []float64) (float64, error) { return SutherlandViscosity(a[0], a[1], a[2], a[3]) },
	"kinematic_viscosity":       func(a []float64) (float64, error) { return KinematicViscosity(a[0], a[1]) },
	"reynolds_number":           func(a []float64) (float64, error) { return ReynoldsNumber(a[0], a[1], a[2], a[3]) },
	"reynolds_per_length":       func(a []float64) (float64, error) { return ReynoldsPerLength(a[0], a[1], a[2], a[3]) },
}

func airspeedCall(name string, a []float64) (float64, error) {
	if f, ok := airspeedFns[name]; ok {
		return f(a)
	}
	return math.NaN(), errors.New("unknown function " + name)
}

func TestAirspeedMatchesTheReferenceFile(t *testing.T) {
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

// mustF returns a function that fails the test on an error and gives the value otherwise.
func mustF(t *testing.T) func(float64, error) float64 {
	t.Helper()
	return func(v float64, err error) float64 {
		t.Helper()
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		return v
	}
}

func TestAirspeedOtherFunctions(t *testing.T) {
	if v := mustF(t)(KnotsToMs(3600.0)); math.Abs(v-1852) > 1e-9 {
		t.Errorf("knots %v", v)
	}
	if v := mustF(t)(FeetToM(1.0)); math.Abs(v-0.3048) > 1e-15 {
		t.Errorf("feet %v", v)
	}
	// Round trip through CAS above and below Mach 1.
	for _, m := range []float64{0.3, 0.9, 1.5, 3} {
		c := mustF(t)(CasFromMach(m, 50000.0))
		back, err := MachFromCas(c, 50000.0)
		if err != nil || math.Abs(back-m) > 1e-12*m {
			t.Errorf("round trip %v: %v %v", m, back, err)
		}
	}
	q := mustF(t)(ImpactPressureGamma(0.5, 101325.0, 1.4))
	q2 := mustF(t)(ImpactPressure(0.5, 101325.0))
	m := mustF(t)(MachFromImpactPressureGamma(q, 101325.0, 1.4))
	if q != q2 || math.Abs(m-0.5) > 1e-12 {
		t.Errorf("gamma forms %v %v %v", q, q2, m)
	}
	if v := mustF(t)(DynamicPressureGamma(2.0, 1000.0, 1.4)); math.Abs(v-2800) > 1e-9 {
		t.Errorf("q %v", v)
	}
	if v := mustF(t)(StaticTemperature(300.0, 0.0, 1.0)); v != 300 {
		t.Errorf("static %v", v)
	}
	f32, err := ImpactPressure(float32(0.5), float32(101325))
	if err != nil || math.Abs(float64(f32)-q) > 1e-5*q {
		t.Errorf("f32 %v %v", f32, err)
	}
}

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

// TestAirspeedAtAltitudeUsesTheAtmosphere replays the Rust test `at_altitude_forms_use_the_atmosphere`:
// the reference pressure and temperature at 11000 m come from the atmosphere reference file.
func TestAirspeedAtAltitudeUsesTheAtmosphere(t *testing.T) {
	a, err := StandardAtmosphere(11000.0)
	if err != nil {
		t.Fatal(err)
	}
	p, tk := a.Pressure, a.Temperature
	ok := func(e error) {
		t.Helper()
		if e != nil {
			t.Fatal(e)
		}
	}
	okErr := func(e error) {
		t.Helper()
		if e != nil {
			t.Fatal(e)
		}
	}
	near := func(name string, got, want float64, e error) {
		t.Helper()
		if e != nil || math.Abs(got-want) > 1e-12*math.Abs(want)+1e-300 {
			t.Errorf("%s: got %v want %v (%v)", name, got, want, e)
		}
	}
	g, e := CasFromMachAtAltitude(0.8, 11000.0)
	w, we := CasFromMach(0.8, p)
	okErr(we)
	near("cas_from_mach", g, w, e)
	g, e = ImpactPressureAtAltitude(0.8, 11000.0)
	w, we = ImpactPressure(0.8, p)
	okErr(we)
	near("impact_pressure", g, w, e)
	g, e = DynamicPressureAtAltitude(0.8, 11000.0)
	w, we = DynamicPressure(0.8, p)
	okErr(we)
	near("dynamic_pressure", g, w, e)
	g, e = TasFromMachAtAltitude(0.8, 11000.0)
	near("tas_from_mach", g, 0.8*a.SpeedOfSound, e)
	cas, we := CasFromMach(0.8, p)
	okErr(we)
	g, e = MachFromCasAtAltitude(cas, 11000.0)
	w, we = MachFromCas(cas, p)
	okErr(we)
	near("mach_from_cas", g, w, e)
	tas, e := TasFromCasAtAltitude(cas, 11000.0)
	w, we = TasFromCas(cas, p, tk)
	okErr(we)
	near("tas_from_cas", tas, w, e)
	g, e = CasFromTasAtAltitude(tas, 11000.0)
	near("cas_from_tas", g, cas, e)
	g, e = EasFromCasAtAltitude(cas, 11000.0)
	w, we = EasFromCas(cas, p)
	okErr(we)
	near("eas_from_cas", g, w, e)
	f32, e := CasFromMachAtAltitude(float32(0.8), float32(11000))
	if e != nil || math.Abs(float64(f32)-cas) > 1e-5*cas {
		t.Errorf("f32 %v %v", f32, e)
	}
}

func TestAirspeedAtAltitudeInvalidInput(t *testing.T) {
	var in *InvalidInputError
	if _, err := CasFromMachAtAltitude(0.8, 90000.0); !errors.As(err, &in) || in.Name != "h" {
		t.Errorf("altitude: %v", err)
	}
	if _, err := TasFromMachAtAltitude(-1.0, 0.0); !errors.As(err, &in) || in.Name != "mach" {
		t.Errorf("mach: %v", err)
	}
	if _, err := MachFromCasAtAltitude(-1.0, 0.0); !errors.As(err, &in) || in.Name != "cas" {
		t.Errorf("cas: %v", err)
	}
	if _, err := CasFromTasAtAltitude(-1.0, 0.0); !errors.As(err, &in) || in.Name != "tas" {
		t.Errorf("tas: %v", err)
	}
}
