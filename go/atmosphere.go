package aerobasic

import "math"

// The 1976 standard atmosphere to 84852 m (geopotential), the altitude maps, the pressure and
// density altitudes and the Prandtl-Glauert correction. Units: m, K, Pa, kg/m^3, m/s.
// The work is done in float64; a float32 result is the rounded float64 result.

const (
	atmG0        = 9.80665
	atmMolarMass = 0.0289644
	atmGasR      = 8.31432
	atmGamma     = 1.4
	atmT0        = 288.15
	atmP0        = 101325.0
	atmHMin      = -5000.0
	atmHMax      = 84852.0
	// atmRangeSlack is the relative slack at the two ends of the pressure and density range.
	atmRangeSlack = 1e-13
)

// atmLayers holds the base altitude (m) and the temperature gradient (K/m) of each layer.
var atmLayers = [7][2]float64{
	{0, -0.0065},
	{11000, 0},
	{20000, 0.001},
	{32000, 0.0028},
	{47000, 0},
	{51000, -0.0028},
	{71000, -0.002},
}

// Atmosphere is the result of StandardAtmosphere.
type Atmosphere[T Float] struct {
	Temperature  T // K
	Pressure     T // Pa
	Density      T // kg/m^3
	SpeedOfSound T // m/s
}

func atmAdvance(t, p, l, dh float64) (tNext, pNext float64) {
	t1 := t + l*dh
	if math.Abs(l) <= 0 {
		return t1, p * math.Exp(-atmG0*atmMolarMass*dh/(atmGasR*t))
	}
	return t1, p * math.Pow(t/t1, atmG0*atmMolarMass/(atmGasR*l))
}

// atmBase gives the base state (H_b, L_b, T_b, P_b) of layer i.
func atmBase(i int) (hb, l, t, p float64) {
	t, p = atmT0, atmP0
	cur := atmLayers[0]
	for k := 0; k < len(atmLayers)-1 && k < i; k++ {
		t, p = atmAdvance(t, p, atmLayers[k][1], atmLayers[k+1][0]-atmLayers[k][0])
		cur = atmLayers[k+1]
	}
	return cur[0], cur[1], t, p
}

func atmStateAt(h float64) (temperature, pressure float64) {
	idx := 0
	for i, ly := range atmLayers {
		if ly[0] <= h {
			idx = i
		}
	}
	hb, l, tb, pb := atmBase(idx)
	return atmAdvance(tb, pb, l, h-hb)
}

func atmDensityOf(t, p float64) float64 { return p * atmMolarMass / (atmGasR * t) }

func atmPressureKey(_, p float64) float64 { return p }

func atmInvert(target float64, key func(t, p float64) float64, density bool) float64 {
	idx := 0
	for i := 1; i < len(atmLayers); i++ {
		_, _, t, p := atmBase(i)
		if key(t, p) >= target {
			idx = i
		}
	}
	hb, l, tb, pb := atmBase(idx)
	ratio := target / key(tb, pb)
	if math.Abs(l) <= 0 {
		return hb - atmGasR*tb*math.Log(ratio)/(atmG0*atmMolarMass)
	}
	n := atmG0 * atmMolarMass / (atmGasR * l)
	e := n
	if density {
		e = n + 1
	}
	t := tb * math.Pow(ratio, -1/e)
	return hb + (t-tb)/l
}

// StandardAtmosphere gives the temperature (K), pressure (Pa), density (kg/m^3) and speed of
// sound (m/s) of the 1976 standard air at the geopotential altitude h in m, -5000 to 84852.
// It returns an InvalidInputError for h that is NaN, infinite or outside the range.
func StandardAtmosphere[T Float](h T) (Atmosphere[T], error) {
	if err := checkIn("h", h, fromF64[T](atmHMin), fromF64[T](atmHMax)); err != nil {
		return Atmosphere[T]{}, err
	}
	t, p := atmStateAt(toF64(h))
	rho := atmDensityOf(t, p)
	a := math.Sqrt(atmGamma * atmGasR * t / atmMolarMass)
	var out Atmosphere[T]
	var err error
	if out.Temperature, err = finite(fromF64[T](t)); err != nil {
		return Atmosphere[T]{}, err
	}
	if out.Pressure, err = finite(fromF64[T](p)); err != nil {
		return Atmosphere[T]{}, err
	}
	if out.Density, err = finite(fromF64[T](rho)); err != nil {
		return Atmosphere[T]{}, err
	}
	if out.SpeedOfSound, err = finite(fromF64[T](a)); err != nil {
		return Atmosphere[T]{}, err
	}
	return out, nil
}

// GeopotentialAltitude turns the geometric altitude z (m) into the geopotential altitude
// H = r0 z / (r0 + z) in m. r0 (m) must be above 0 and z above -r0.
func GeopotentialAltitude[T Float](z, r0 T) (T, error) {
	if err := checkPositive("r0", r0); err != nil {
		return 0, err
	}
	if err := checkFinite("z", z); err != nil {
		return 0, err
	}
	if z <= -r0 {
		return 0, &InvalidInputError{Name: "z", Reason: "must be greater than -r0"}
	}
	return finite(T(T(r0*z) / T(r0+z)))
}

// GeometricAltitude turns the geopotential altitude h (m) into the geometric altitude
// z = r0 h / (r0 - h) in m. r0 (m) must be above 0 and h below r0.
func GeometricAltitude[T Float](h, r0 T) (T, error) {
	if err := checkPositive("r0", r0); err != nil {
		return 0, err
	}
	if err := checkFinite("h", h); err != nil {
		return 0, err
	}
	if h >= r0 {
		return 0, &InvalidInputError{Name: "h", Reason: "must be less than r0"}
	}
	return finite(T(T(r0*h) / T(r0-h)))
}

// PressureAltitude gives the geopotential altitude (m) at which the standard pressure is p (Pa).
// It returns an InvalidInputError for p that is not above 0 or outside the range of the model.
func PressureAltitude[T Float](p T) (T, error) {
	if err := checkPositive("p", p); err != nil {
		return 0, err
	}
	pv := toF64(p)
	_, lo := atmStateAt(atmHMin)
	_, hi := atmStateAt(atmHMax)
	// math.Pow and libm pow differ in the last bit; atmRangeSlack keeps the end points valid.
	if pv > lo*(1+atmRangeSlack) || pv < hi*(1-atmRangeSlack) {
		return 0, &InvalidInputError{Name: "p", Reason: "is outside its stated range"}
	}
	return finite(fromF64[T](atmInvert(pv, atmPressureKey, false)))
}

// DensityAltitude gives the geopotential altitude (m) at which the standard density is rho
// (kg/m^3). It returns an InvalidInputError for rho that is not above 0 or outside the range.
func DensityAltitude[T Float](rho T) (T, error) {
	if err := checkPositive("rho", rho); err != nil {
		return 0, err
	}
	rv := toF64(rho)
	tLo, pLo := atmStateAt(atmHMin)
	tHi, pHi := atmStateAt(atmHMax)
	if rv > atmDensityOf(tLo, pLo)*(1+atmRangeSlack) || rv < atmDensityOf(tHi, pHi)*(1-atmRangeSlack) {
		return 0, &InvalidInputError{Name: "rho", Reason: "is outside its stated range"}
	}
	return finite(fromF64[T](atmInvert(rv, atmDensityOf, true)))
}

// PrandtlGlauert corrects an incompressible pressure coefficient or lift slope for
// compressibility, value / sqrt(1 - M^2). mach must be in [0, 1).
func PrandtlGlauert[T Float](value, mach T) (T, error) {
	if err := checkFinite("value", value); err != nil {
		return 0, err
	}
	if err := checkIn("mach", mach, 0, 1); err != nil {
		return 0, err
	}
	if mach >= 1 {
		return 0, &InvalidInputError{Name: "mach", Reason: "must be less than 1"}
	}
	return finite(T(value / sqrt(T(1-T(mach*mach)))))
}
