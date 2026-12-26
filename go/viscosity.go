package aerobasic

import "math"

// SutherlandViscosity gives the dynamic viscosity in Pa s from Sutherland's law
// mu = muRef (t/tRef)^(3/2) (tRef+s)/(t+s). Units: K and Pa s. The constants are arguments.
// Errors: InvalidInputError for t, muRef or tRef <= 0 or s < 0.
func SutherlandViscosity[T Float](t, muRef, tRef, s T) (T, error) {
	if err := check(checkPositive("t", t), checkPositive("mu_ref", muRef), checkPositive("t_ref", tRef), checkFinite("s", s)); err != nil {
		return 0, err
	}
	if s < 0 {
		return 0, &InvalidInputError{Name: "s", Reason: "must be 0 or more"}
	}
	r := toF64(t) / toF64(tRef)
	return out64[T](toF64(muRef)*r*math.Sqrt(r)*(toF64(tRef)+toF64(s))/(toF64(t)+toF64(s)), nil)
}

// KinematicViscosity gives nu = mu / rho in m^2/s from mu in Pa s and the density in kg/m^3.
func KinematicViscosity[T Float](mu, density T) (T, error) {
	if err := check(checkPositive("mu", mu), checkPositive("density", density)); err != nil {
		return 0, err
	}
	return finite(mu / density)
}

// ReynoldsNumber gives rho V L / mu (no unit) from density (kg/m^3), speed (m/s), length (m) and mu (Pa s).
func ReynoldsNumber[T Float](density, speed, length, mu T) (T, error) {
	if err := check(checkPositive("density", density), checkNonneg("speed", speed), checkPositive("length", length), checkPositive("mu", mu)); err != nil {
		return 0, err
	}
	return finite(density * speed * length / mu)
}

// ReynoldsPerLength gives the Reynolds number per meter for air from a Mach number, the static pressure (Pa),
// the temperature (K) and mu (Pa s); the density is P/(R T).
func ReynoldsPerLength[T Float](mach, staticPressure, temperature, mu T) (T, error) {
	if err := check(checkNonneg("mach", mach), checkPositive("static_pressure", staticPressure), checkPositive("temperature", temperature), checkPositive("mu", mu)); err != nil {
		return 0, err
	}
	t, p := toF64(temperature), toF64(staticPressure)
	return out64[T](p/(airR*t)*toF64(mach)*airSound(t)/toF64(mu), nil)
}
