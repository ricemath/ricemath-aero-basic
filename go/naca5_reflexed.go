package aerobasic

// naca5ReflexTable returns (p, m, k1) of Report 537, Table I for k1 at design_cl 0.3.
func naca5ReflexTable(designation int) (p, m, k1 float64, err error) {
	switch designation {
	case 221:
		return 0.10, 0.1300, 51.99, nil
	case 231:
		return 0.15, 0.2170, 15.793, nil
	case 241:
		return 0.20, 318.0 / 1000.0, 6.520, nil
	case 251:
		return 0.25, 0.4410, 3.191, nil
	}
	return 0, 0, 0, &InvalidInputError{Name: "designation", Reason: "must be one of 221, 231, 241, 251"}
}

func naca5ReflexConstantsOf[T Float](designation int) ([3]T, error) {
	p, m, k1, err := naca5ReflexTable(designation)
	if err != nil {
		return [3]T{}, err
	}
	ratio := (3.0*(m-p)*(m-p) - m*m*m) / ((1.0 - m) * (1.0 - m) * (1.0 - m))
	return [3]T{fromF64[T](m), fromF64[T](k1), fromF64[T](ratio)}, nil
}

// Naca5ReflexConstants returns [m, k1, k2/k1] of a reflexed 5-digit mean line.
// designation is 221, 231, 241 or 251; k1 is for design_cl 0.3 (dimensionless).
// InvalidInputError names "designation" for any other value.
func Naca5ReflexConstants[T Float](designation int) ([3]T, error) {
	return naca5ReflexConstantsOf[T](designation)
}

// Naca5ReflexCamber returns [yc, slope] at x in chord units; slope is dyc/dx.
// InvalidInputError checks designation, design_cl in (0,2], then x in [0,1].
// A nonfinite result returns NotFiniteError.
func Naca5ReflexCamber[T Float](designation int, designCl, x T) ([2]T, error) {
	c, err := naca5ReflexConstantsOf[T](designation)
	if err != nil {
		return [2]T{}, err
	}
	if err := checkPositive("design_cl", designCl); err != nil {
		return [2]T{}, err
	}
	if designCl > 2 {
		return [2]T{}, &InvalidInputError{Name: "design_cl", Reason: "must be in (0, 2]"}
	}
	if err := checkIn("x", x, 0, 1); err != nil {
		return [2]T{}, err
	}
	m, ratio := c[0], c[2]
	k1 := T(c[1] * T(designCl/T(0.3)))
	a := x - m
	om := 1 - m
	common := T(T(T(T(ratio*om)*om)*om) + T(T(m*m)*m))
	cube, sq := T(T(T(a*a)*a)), T(a*a)
	if x >= m {
		cube, sq = T(ratio*cube), T(ratio*sq)
	}
	yc := T(k1/6) * T(T(cube-T(common*x))+T(T(T(m*m)*m)))
	slope := T(k1/6) * T(T(3*sq)-common)
	v := [2]T{yc, slope}
	return v, allFinite(v[:])
}

// Naca5ReflexSurface returns [xu,yu,xl,yl] in chord units: the NACA4 thickness
// is laid off normal to the reflexed mean line. t is in (0,1].
// Errors are those of Naca5ReflexCamber, then of Naca4Thickness.
func Naca5ReflexSurface[T Float](designation int, designCl, t, x T, te TrailingEdge) ([4]T, error) {
	mean, err := Naca5ReflexCamber(designation, designCl, x)
	if err != nil {
		return [4]T{}, err
	}
	yt, err := Naca4Thickness(t, x, te)
	if err != nil {
		return [4]T{}, err
	}
	h := hypot(T(1), mean[1])
	v := [4]T{x - T(yt*mean[1])/h, mean[0] + yt/h, x + T(yt*mean[1])/h, mean[0] - yt/h}
	return v, allFinite(v[:])
}
