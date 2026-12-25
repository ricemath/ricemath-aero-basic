package aerobasic

import (
	"fmt"
	"strings"
	"testing"
)

// The example of each airspeed and viscosity function of docs/go.md gives the value of the page.
func TestDocsAirspeedExamples(t *testing.T) {
	doc, err := readRepoFile(t, "../docs/go.md")
	if err != nil {
		t.Fatal(err)
	}
	for _, c := range []struct {
		name, args string
		run        func() (float64, error)
	}{
		{"ImpactPressure", "0.8, 95000", func() (float64, error) { return ImpactPressure(0.8, 95000) }},
		{"ImpactPressureGamma", "0.8, 95000, 1.3", func() (float64, error) { return ImpactPressureGamma(0.8, 95000, 1.3) }},
		{"MachFromImpactPressure", "12000, 95000", func() (float64, error) { return MachFromImpactPressure(12000, 95000) }},
		{"MachFromImpactPressureGamma", "12000, 95000, 1.3", func() (float64, error) { return MachFromImpactPressureGamma(12000, 95000, 1.3) }},
		{"CasFromMach", "0.8, 95000", func() (float64, error) { return CasFromMach(0.8, 95000) }},
		{"MachFromCas", "200, 95000", func() (float64, error) { return MachFromCas(200, 95000) }},
		{"TasFromMach", "0.8, 260", func() (float64, error) { return TasFromMach(0.8, 260) }},
		{"MachFromTas", "250, 260", func() (float64, error) { return MachFromTas(250, 260) }},
		{"CasFromTas", "250, 95000, 260", func() (float64, error) { return CasFromTas(250, 95000, 260) }},
		{"TasFromCas", "200, 95000, 260", func() (float64, error) { return TasFromCas(200, 95000, 260) }},
		{"EasFromMach", "0.8, 95000", func() (float64, error) { return EasFromMach(0.8, 95000) }},
		{"EasFromTas", "250, 1", func() (float64, error) { return EasFromTas(250, 1) }},
		{"TasFromEas", "200, 1", func() (float64, error) { return TasFromEas(200, 1) }},
		{"EasFromCas", "200, 95000", func() (float64, error) { return EasFromCas(200, 95000) }},
		{"DynamicPressure", "0.8, 95000", func() (float64, error) { return DynamicPressure(0.8, 95000) }},
		{"DynamicPressureGamma", "0.8, 95000, 1.3", func() (float64, error) { return DynamicPressureGamma(0.8, 95000, 1.3) }},
		{"DynamicPressureFromTas", "250, 1", func() (float64, error) { return DynamicPressureFromTas(250, 1) }},
		{"CompressibilityRatio", "0.8", func() (float64, error) { return CompressibilityRatio(0.8) }},
		{"TotalTemperature", "260, 0.8, 0.9", func() (float64, error) { return TotalTemperature(260, 0.8, 0.9) }},
		{"StaticTemperature", "280, 0.8, 0.9", func() (float64, error) { return StaticTemperature(280, 0.8, 0.9) }},
		{"KnotsToMs", "250", func() (float64, error) { return KnotsToMs(250) }},
		{"FeetToM", "30000", func() (float64, error) { return FeetToM(30000) }},
		{"SutherlandViscosity", "288.15, 1.716e-05, 273.15, 110.4", func() (float64, error) { return SutherlandViscosity(288.15, 1.716e-05, 273.15, 110.4) }},
		{"KinematicViscosity", "1.8e-05, 1.2", func() (float64, error) { return KinematicViscosity(1.8e-05, 1.2) }},
		{"ReynoldsNumber", "1.2, 50, 2, 1.8e-05", func() (float64, error) { return ReynoldsNumber(1.2, 50, 2, 1.8e-05) }},
		{"ReynoldsPerLength", "0.8, 95000, 260, 1.8e-05", func() (float64, error) { return ReynoldsPerLength(0.8, 95000, 260, 1.8e-05) }},
	} {
		v, err := c.run()
		if err != nil {
			t.Fatalf("%s: %v", c.name, err)
		}
		want := fmt.Sprintf("`%s(%s)` gives %.12g.", c.name, c.args, v)
		if !strings.Contains(string(doc), want) {
			t.Errorf("docs/go.md has no line %q", want)
		}
	}
}
