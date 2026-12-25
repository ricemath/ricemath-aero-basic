package aerobasic

import "math"

// qcRatioSlope is the slope of qc/P with respect to the Mach number (gamma 1.4).
func qcRatioSlope(m float64) float64 {
	g := airGamma
	if m <= 1 {
		return g * m * math.Pow(1+(g-1)/2*m*m, 1/(g-1))
	}
	m2 := m * m
	d := 4*g*m2 - 2*(g-1)
	b := (2*g*m2 + 1 - g) / (g + 1)
	dlnA := 2/m - 8*g*m/d
	db := 4 * g * m / (g + 1)
	return (qcRatio(m, g) + 1) * (g/(g-1)*dlnA + db/b)
}

func airRanges(n int, openFrom int) []Range {
	r := make([]Range, n)
	for i := range r {
		r[i] = rg(0, math.Inf(1), i >= openFrom)
	}
	return r
}

func airFinish[T Float](y T, names []string, v []float64, sd []T, g []float64, rng []Range) (Uncertain[T], error) {
	c, err := Correlation(len(names), nil)
	if err != nil {
		return Uncertain[T]{}, err
	}
	in := &Inputs{Names: names, Values: v, StdDevs: toF64s(sd), Ranges: rng}
	return uOf(assemble(y, g, in, c, false))
}

// MachFromImpactPressureU gives the Mach number for a measured qc and static pressure (Pa).
// At Mach 0 the slope is not finite and the result is an UnavailableError.
func MachFromImpactPressureU[T Float](qc, staticPressure Measured[T]) (Uncertain[T], error) {
	names := []string{"qc", "static_pressure"}
	sd := []T{qc.StdDev, staticPressure.StdDev}
	if _, err := prelude(names, []T{qc.Value, staticPressure.Value}, sd, nil); err != nil {
		return Uncertain[T]{}, err
	}
	y, err := MachFromImpactPressure(qc.Value, staticPressure.Value)
	if err != nil {
		return Uncertain[T]{}, err
	}
	q, p, m := float64(qc.Value), float64(staticPressure.Value), float64(y)
	s := qcRatioSlope(m)
	g := []float64{1 / (p * s), -(q / p) / (p * s)}
	return airFinish(y, names, []float64{q, p}, sd, g, airRanges(2, 1))
}

// CasFromMachU gives the calibrated airspeed (m/s) for a measured Mach number and static pressure (Pa).
func CasFromMachU[T Float](mach, staticPressure Measured[T]) (Uncertain[T], error) {
	names := []string{"mach", "static_pressure"}
	sd := []T{mach.StdDev, staticPressure.StdDev}
	if _, err := prelude(names, []T{mach.Value, staticPressure.Value}, sd, nil); err != nil {
		return Uncertain[T]{}, err
	}
	y, err := CasFromMach(mach.Value, staticPressure.Value)
	if err != nil {
		return Uncertain[T]{}, err
	}
	m, p := float64(mach.Value), float64(staticPressure.Value)
	sc := qcRatioSlope(float64(y) / airA0())
	g := []float64{
		airA0() * (p / airP0) * qcRatioSlope(m) / sc,
		airA0() * (qcRatio(m, airGamma) / airP0) / sc,
	}
	return airFinish(y, names, []float64{m, p}, sd, g, airRanges(2, 1))
}

// TasFromCasU gives the true airspeed (m/s) for a measured CAS (m/s), static pressure (Pa) and temperature (K).
func TasFromCasU[T Float](cas, staticPressure, temperature Measured[T]) (Uncertain[T], error) {
	names := []string{"cas", "static_pressure", "temperature"}
	sd := []T{cas.StdDev, staticPressure.StdDev, temperature.StdDev}
	if _, err := prelude(names, []T{cas.Value, staticPressure.Value, temperature.Value}, sd, nil); err != nil {
		return Uncertain[T]{}, err
	}
	y, err := TasFromCas(cas.Value, staticPressure.Value, temperature.Value)
	if err != nil {
		return Uncertain[T]{}, err
	}
	c, p, t := float64(cas.Value), float64(staticPressure.Value), float64(temperature.Value)
	a := airSound(t)
	m := float64(y) / a
	mc := c / airA0()
	x := qcRatio(mc, airGamma) * airP0 / p
	sm := qcRatioSlope(m)
	dmDcas := (airP0 / p) * qcRatioSlope(mc) / (airA0() * sm)
	dmDp := -(x / p) / sm
	g := []float64{a * dmDcas, a * dmDp, m * a / (2 * t)}
	return airFinish(y, names, []float64{c, p, t}, sd, g, airRanges(3, 1))
}

// TotalTemperatureU gives the total temperature (K) for a measured static temperature (K), Mach number and recovery factor.
func TotalTemperatureU[T Float](staticTemperature, mach, recoveryFactor Measured[T]) (Uncertain[T], error) {
	names := []string{"static_temperature", "mach", "recovery_factor"}
	sd := []T{staticTemperature.StdDev, mach.StdDev, recoveryFactor.StdDev}
	if _, err := prelude(names, []T{staticTemperature.Value, mach.Value, recoveryFactor.Value}, sd, nil); err != nil {
		return Uncertain[T]{}, err
	}
	y, err := TotalTemperature(staticTemperature.Value, mach.Value, recoveryFactor.Value)
	if err != nil {
		return Uncertain[T]{}, err
	}
	t, m, r := float64(staticTemperature.Value), float64(mach.Value), float64(recoveryFactor.Value)
	k := airGamma - 1
	g := []float64{airHeat(1, m, r), t * r * k * m, t * k / 2 * m * m}
	rng := []Range{rg(0, math.Inf(1), true), rg(0, math.Inf(1), false), rg(0, 1, false)}
	return airFinish(y, names, []float64{t, m, r}, sd, g, rng)
}
