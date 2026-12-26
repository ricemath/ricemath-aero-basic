package aerobasic

import "math"

// Constants of the 1976 standard atmosphere that the Rust module `atmosphere` holds.
// The speed functions use them for sea level air: R = 8.31432/0.0289644, gamma = 1.4.
const (
	airGamma = 1.4
	airT0    = 288.15
	airP0    = 101325.0
	airMach  = 10.0
	airR     = 8.31432 / 0.0289644
)

func airA0() float64   { return math.Sqrt(airGamma * airR * airT0) }
func airRho0() float64 { return airP0 / (airR * airT0) }
func airSound(t float64) float64 {
	return math.Sqrt(airGamma * airR * t)
}

// qcRatio gives qc/P for the Mach number m: the isentropic form up to Mach 1, then the Rayleigh pitot form.
func qcRatio(m, g float64) float64 {
	e := g / (g - 1)
	if m <= 1 {
		return math.Expm1(e * math.Log1p((g-1)/2*m*m))
	}
	m2 := m * m
	a := (g + 1) * (g + 1) * m2 / (4*g*m2 - 2*(g-1))
	return math.Pow(a, e)*(2*g*m2+1-g)/(g+1) - 1
}

// machOfRatio inverts qcRatio: closed form below Mach 1, bisection on [1, 10] above.
func machOfRatio(x, g float64, name string) (float64, error) {
	e := g / (g - 1)
	limit := math.Pow((g+1)/2, e) - 1
	if x <= limit {
		return math.Sqrt(2 / (g - 1) * math.Expm1(math.Log1p(x)/e)), nil
	}
	if qcRatio(airMach, g) < x {
		return 0, &InvalidInputError{Name: name, Reason: "gives a Mach number above 10"}
	}
	return bisect(func(m float64) float64 { return qcRatio(m, g) - x }, 1, airMach)
}

func checkMach[T Float](v T) error {
	return checkNonneg("mach", v)
}

func checkNonneg[T Float](name string, v T) error {
	if err := checkFinite(name, v); err != nil {
		return err
	}
	if v < 0 {
		return &InvalidInputError{Name: name, Reason: "must be 0 or more"}
	}
	return nil
}

func checkGamma[T Float](g T) error {
	if err := checkFinite("gamma", g); err != nil {
		return err
	}
	if g <= 1 {
		return &InvalidInputError{Name: "gamma", Reason: "must be greater than 1"}
	}
	return nil
}

func checkRecovery[T Float](r T) error {
	if err := checkFinite("recovery_factor", r); err != nil {
		return err
	}
	if r < 0 || r > 1 {
		return &InvalidInputError{Name: "recovery_factor", Reason: "must be from 0 to 1"}
	}
	return nil
}

func machFromCas64(cas, p float64) (float64, error) {
	if cas/airA0() > airMach {
		return 0, &InvalidInputError{Name: "cas", Reason: "gives a Mach number above 10"}
	}
	return machOfRatio(qcRatio(cas/airA0(), airGamma)*airP0/p, airGamma, "cas")
}

func casFromMach64(m, p float64) (float64, error) {
	r, err := machOfRatio(qcRatio(m, airGamma)*p/airP0, airGamma, "mach")
	return airA0() * r, err
}

// out64 turns a float64 result into T, or gives the error. It checks that the result is finite in T.
func out64[T Float](v float64, err error) (T, error) {
	if err != nil {
		return 0, err
	}
	return finite(fromF64[T](v))
}

// check runs checks in order and gives the first error.
func check(errs ...error) error {
	for _, e := range errs {
		if e != nil {
			return e
		}
	}
	return nil
}

// ImpactPressureGamma gives the impact pressure qc in Pa for a Mach number, a static pressure in Pa and gamma.
// Errors: InvalidInputError for mach < 0, static pressure <= 0 or gamma <= 1.
func ImpactPressureGamma[T Float](mach, staticPressure, gamma T) (T, error) {
	if err := check(checkMach(mach), checkPositive("static_pressure", staticPressure), checkGamma(gamma)); err != nil {
		return 0, err
	}
	return out64[T](toF64(staticPressure)*qcRatio(toF64(mach), toF64(gamma)), nil)
}

// ImpactPressure gives the impact pressure in Pa for gamma 1.4 (both branches, below and above Mach 1).
func ImpactPressure[T Float](mach, staticPressure T) (T, error) {
	return ImpactPressureGamma(mach, staticPressure, fromF64[T](airGamma))
}

// MachFromImpactPressureGamma gives the Mach number from qc and the static pressure, both in Pa.
// Errors: InvalidInputError for qc < 0, pressure <= 0, gamma <= 1 or a Mach number above 10 (name qc).
func MachFromImpactPressureGamma[T Float](qc, staticPressure, gamma T) (T, error) {
	if err := check(checkNonneg("qc", qc), checkPositive("static_pressure", staticPressure), checkGamma(gamma)); err != nil {
		return 0, err
	}
	return out64[T](machOfRatio(toF64(qc)/toF64(staticPressure), toF64(gamma), "qc"))
}

// MachFromImpactPressure gives the Mach number from qc and the static pressure for gamma 1.4.
func MachFromImpactPressure[T Float](qc, staticPressure T) (T, error) {
	return MachFromImpactPressureGamma(qc, staticPressure, fromF64[T](airGamma))
}

// CasFromMach gives the calibrated airspeed in m/s from a Mach number and the static pressure in Pa.
func CasFromMach[T Float](mach, staticPressure T) (T, error) {
	if err := check(checkMach(mach), checkPositive("static_pressure", staticPressure)); err != nil {
		return 0, err
	}
	return out64[T](casFromMach64(toF64(mach), toF64(staticPressure)))
}

// MachFromCas gives the Mach number from the calibrated airspeed in m/s and the static pressure in Pa.
func MachFromCas[T Float](cas, staticPressure T) (T, error) {
	if err := check(checkNonneg("cas", cas), checkPositive("static_pressure", staticPressure)); err != nil {
		return 0, err
	}
	return out64[T](machFromCas64(toF64(cas), toF64(staticPressure)))
}

// TasFromMach gives the true airspeed in m/s from a Mach number and the temperature in K.
func TasFromMach[T Float](mach, temperature T) (T, error) {
	if err := check(checkMach(mach), checkPositive("temperature", temperature)); err != nil {
		return 0, err
	}
	return out64[T](toF64(mach)*airSound(toF64(temperature)), nil)
}

// MachFromTas gives the Mach number from the true airspeed in m/s and the temperature in K.
func MachFromTas[T Float](tas, temperature T) (T, error) {
	if err := check(checkNonneg("tas", tas), checkPositive("temperature", temperature)); err != nil {
		return 0, err
	}
	return out64[T](toF64(tas)/airSound(toF64(temperature)), nil)
}

// CasFromTas gives the calibrated airspeed in m/s from the true airspeed (m/s), the static pressure (Pa) and the temperature (K).
func CasFromTas[T Float](tas, staticPressure, temperature T) (T, error) {
	if err := check(checkNonneg("tas", tas), checkPositive("static_pressure", staticPressure), checkPositive("temperature", temperature)); err != nil {
		return 0, err
	}
	return out64[T](casFromMach64(toF64(tas)/airSound(toF64(temperature)), toF64(staticPressure)))
}

// TasFromCas gives the true airspeed in m/s from the calibrated airspeed (m/s), the static pressure (Pa) and the temperature (K).
func TasFromCas[T Float](cas, staticPressure, temperature T) (T, error) {
	if err := check(checkNonneg("cas", cas), checkPositive("static_pressure", staticPressure), checkPositive("temperature", temperature)); err != nil {
		return 0, err
	}
	m, err := machFromCas64(toF64(cas), toF64(staticPressure))
	return out64[T](m*airSound(toF64(temperature)), err)
}

// EasFromMach gives the equivalent airspeed in m/s from a Mach number and the static pressure in Pa.
func EasFromMach[T Float](mach, staticPressure T) (T, error) {
	if err := check(checkMach(mach), checkPositive("static_pressure", staticPressure)); err != nil {
		return 0, err
	}
	return out64[T](airA0()*toF64(mach)*math.Sqrt(toF64(staticPressure)/airP0), nil)
}

// EasFromTas gives the equivalent airspeed in m/s from the true airspeed (m/s) and the density (kg/m^3).
func EasFromTas[T Float](tas, density T) (T, error) {
	if err := check(checkNonneg("tas", tas), checkPositive("density", density)); err != nil {
		return 0, err
	}
	return out64[T](toF64(tas)*math.Sqrt(toF64(density)/airRho0()), nil)
}

// TasFromEas gives the true airspeed in m/s from the equivalent airspeed (m/s) and the density (kg/m^3).
func TasFromEas[T Float](eas, density T) (T, error) {
	if err := check(checkNonneg("eas", eas), checkPositive("density", density)); err != nil {
		return 0, err
	}
	return out64[T](toF64(eas)*math.Sqrt(airRho0()/toF64(density)), nil)
}

// EasFromCas gives the equivalent airspeed in m/s from the calibrated airspeed (m/s) and the static pressure (Pa).
func EasFromCas[T Float](cas, staticPressure T) (T, error) {
	if err := check(checkNonneg("cas", cas), checkPositive("static_pressure", staticPressure)); err != nil {
		return 0, err
	}
	p := toF64(staticPressure)
	m, err := machFromCas64(toF64(cas), p)
	return out64[T](airA0()*m*math.Sqrt(p/airP0), err)
}

// DynamicPressureGamma gives q = gamma/2 P M^2 in Pa.
func DynamicPressureGamma[T Float](mach, staticPressure, gamma T) (T, error) {
	if err := check(checkMach(mach), checkPositive("static_pressure", staticPressure), checkGamma(gamma)); err != nil {
		return 0, err
	}
	m := toF64(mach)
	return out64[T](toF64(gamma)/2*toF64(staticPressure)*m*m, nil)
}

// DynamicPressure gives q = 0.7 P M^2 in Pa (gamma 1.4).
func DynamicPressure[T Float](mach, staticPressure T) (T, error) {
	return DynamicPressureGamma(mach, staticPressure, fromF64[T](airGamma))
}

// DynamicPressureFromTas gives q = rho V^2 / 2 in Pa from the true airspeed (m/s) and the density (kg/m^3).
func DynamicPressureFromTas[T Float](tas, density T) (T, error) {
	if err := check(checkNonneg("tas", tas), checkPositive("density", density)); err != nil {
		return 0, err
	}
	return finite(density * tas * tas * fromF64[T](0.5))
}

// CompressibilityRatio gives qc/q, which is 1 at Mach 0.
func CompressibilityRatio[T Float](mach T) (T, error) {
	if err := checkMach(mach); err != nil {
		return 0, err
	}
	m := toF64(mach)
	if m == 0 {
		return 1, nil
	}
	return out64[T](qcRatio(m, airGamma)/(airGamma/2*m*m), nil)
}

func airHeat(t, m, r float64) float64 { return t * (1 + r*(airGamma-1)/2*m*m) }

// TotalTemperature gives the total temperature in K from the static temperature (K), a Mach number and the recovery factor (0 to 1).
func TotalTemperature[T Float](staticTemperature, mach, recoveryFactor T) (T, error) {
	if err := check(checkPositive("static_temperature", staticTemperature), checkMach(mach), checkRecovery(recoveryFactor)); err != nil {
		return 0, err
	}
	return out64[T](airHeat(toF64(staticTemperature), toF64(mach), toF64(recoveryFactor)), nil)
}

// StaticTemperature gives the static temperature in K from the total temperature (K), a Mach number and the recovery factor (0 to 1).
func StaticTemperature[T Float](totalTemperature, mach, recoveryFactor T) (T, error) {
	if err := check(checkPositive("total_temperature", totalTemperature), checkMach(mach), checkRecovery(recoveryFactor)); err != nil {
		return 0, err
	}
	return out64[T](toF64(totalTemperature)/airHeat(1, toF64(mach), toF64(recoveryFactor)), nil)
}

// KnotsToMs converts knots to m/s (1852/3600).
func KnotsToMs[T Float](knots T) (T, error) {
	if err := checkFinite("knots", knots); err != nil {
		return 0, err
	}
	return out64[T](toF64(knots)*1852.0/3600.0, nil)
}

// FeetToM converts feet to meters (0.3048).
func FeetToM[T Float](feet T) (T, error) {
	if err := checkFinite("feet", feet); err != nil {
		return 0, err
	}
	return out64[T](toF64(feet)*0.3048, nil)
}

// atAltitude gives the temperature (K) and pressure (Pa) of the standard atmosphere at the altitude h (m).
// It gives an InvalidInputError named h when h is out of range.
func atAltitude[T Float](h T) (tempK, pressPa float64, err error) {
	a, err := StandardAtmosphere(h)
	if err != nil {
		return 0, 0, err
	}
	return toF64(a.Temperature), toF64(a.Pressure), nil
}

// ImpactPressureAtAltitude gives qc in Pa from a Mach number and a geopotential altitude in m (-5000 to 84852).
func ImpactPressureAtAltitude[T Float](mach, altitude T) (T, error) {
	if err := checkMach(mach); err != nil {
		return 0, err
	}
	_, p, err := atAltitude(altitude)
	if err != nil {
		return 0, err
	}
	return ImpactPressure(mach, fromF64[T](p))
}

// CasFromMachAtAltitude gives the calibrated airspeed in m/s from a Mach number and a geopotential altitude in m (-5000 to 84852).
func CasFromMachAtAltitude[T Float](mach, altitude T) (T, error) {
	if err := checkMach(mach); err != nil {
		return 0, err
	}
	_, p, err := atAltitude(altitude)
	if err != nil {
		return 0, err
	}
	return out64[T](casFromMach64(toF64(mach), p))
}

// MachFromCasAtAltitude gives the Mach number from the calibrated airspeed (m/s) and a geopotential altitude in m (-5000 to 84852).
func MachFromCasAtAltitude[T Float](cas, altitude T) (T, error) {
	if err := checkNonneg("cas", cas); err != nil {
		return 0, err
	}
	_, p, err := atAltitude(altitude)
	if err != nil {
		return 0, err
	}
	return out64[T](machFromCas64(toF64(cas), p))
}

// TasFromMachAtAltitude gives the true airspeed in m/s from a Mach number and a geopotential altitude in m (-5000 to 84852).
func TasFromMachAtAltitude[T Float](mach, altitude T) (T, error) {
	if err := checkMach(mach); err != nil {
		return 0, err
	}
	t, _, err := atAltitude(altitude)
	if err != nil {
		return 0, err
	}
	return out64[T](toF64(mach)*airSound(t), nil)
}

// TasFromCasAtAltitude gives the true airspeed in m/s from the calibrated airspeed (m/s) and a geopotential altitude in m (-5000 to 84852).
func TasFromCasAtAltitude[T Float](cas, altitude T) (T, error) {
	if err := checkNonneg("cas", cas); err != nil {
		return 0, err
	}
	t, p, err := atAltitude(altitude)
	if err != nil {
		return 0, err
	}
	m, err := machFromCas64(toF64(cas), p)
	return out64[T](m*airSound(t), err)
}

// CasFromTasAtAltitude gives the calibrated airspeed in m/s from the true airspeed (m/s) and a geopotential altitude in m (-5000 to 84852).
func CasFromTasAtAltitude[T Float](tas, altitude T) (T, error) {
	if err := checkNonneg("tas", tas); err != nil {
		return 0, err
	}
	t, p, err := atAltitude(altitude)
	if err != nil {
		return 0, err
	}
	return out64[T](casFromMach64(toF64(tas)/airSound(t), p))
}

// EasFromCasAtAltitude gives the equivalent airspeed in m/s from the calibrated airspeed (m/s) and a geopotential altitude in m (-5000 to 84852).
func EasFromCasAtAltitude[T Float](cas, altitude T) (T, error) {
	if err := checkNonneg("cas", cas); err != nil {
		return 0, err
	}
	_, p, err := atAltitude(altitude)
	if err != nil {
		return 0, err
	}
	m, err := machFromCas64(toF64(cas), p)
	return out64[T](airA0()*m*math.Sqrt(p/airP0), err)
}

// DynamicPressureAtAltitude gives q = 0.7 P M^2 in Pa from a Mach number and a geopotential altitude in m (-5000 to 84852).
func DynamicPressureAtAltitude[T Float](mach, altitude T) (T, error) {
	if err := checkMach(mach); err != nil {
		return 0, err
	}
	_, p, err := atAltitude(altitude)
	if err != nil {
		return 0, err
	}
	m := toF64(mach)
	return out64[T](airGamma/2*p*m*m, nil)
}
