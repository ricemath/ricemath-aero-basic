package aerobasic

func checkNaca5[T Float](designCl, p T) error {
	if err := checkPositive("design_cl", designCl); err != nil {
		return err
	}
	if designCl > 2 {
		return &InvalidInputError{Name: "design_cl", Reason: "must be in (0, 2]"}
	}
	return checkIn("p", p, T(0.05), T(0.4))
}

func naca5I1[T Float](m T) T {
	s1 := T(2) * sqrt(T(m*T(1-m)))
	cm := 1 - (m + m)
	tm := atan2(s1, cm)
	s2 := T(tm*T(0.5)) + T(T(s1*cm)*T(0.5))
	s3 := s1 - T(T(T(s1*s1)*s1)/3)
	a := T(T(T(T(0.75)-T(3*m))+T(T(m*m)*T(3-m))) * s1)
	b := T(T(T(3*m)-T(1.5)) * s2)
	return T(T(T(a+b)+T(T(0.75)*s3))/6) + T(T(T(T(m*m)*m)*s1)/6)
}

func naca5ConstantsOf[T Float](designCl, p T) ([2]T, error) {
	m, err := bisect(func(mm T) T { return T(mm*T(1-sqrt(mm/3))) - p }, p, T(4)/3)
	if err != nil {
		return [2]T{}, err
	}
	i1 := naca5I1(m)
	return [2]T{m, designCl / (i1 + i1)}, nil
}

func naca5MeanLine[T Float](m, k1, x T) [2]T {
	if x < m {
		c, d := k1/6, T(T(m*m)*T(3-m))
		return [2]T{c * T(x*T(T(x*T(x-T(3*m)))+d)), c * T(T(T(3*x)*T(x-(m+m)))+d)}
	}
	e := T(T(T(k1*m)*m)*m) / 6
	return [2]T{e * T(1-x), -e}
}

// Naca5Constants returns [m, k1] for the standard mean line: m(1-sqrt(m/3))=p,
// k1=designCl/(2 I1). Lengths use chord units; lift and k1 are dimensionless.
// InvalidInputError checks design_cl in (0,2], then p in [0.05,0.4], both finite.
// Root failure returns NotConvergedError; nonfinite output returns NotFiniteError.
func Naca5Constants[T Float](designCl T, p T) ([2]T, error) {
	if err := checkNaca5(designCl, p); err != nil {
		return [2]T{}, err
	}
	v, err := naca5ConstantsOf(designCl, p)
	if err != nil {
		return [2]T{}, err
	}
	return v, allFinite(v[:])
}

// Naca5Camber returns [yc, slope]: yc=k1/6*(x³-3mx²+m²(3-m)x) for x<m,
// else yc=k1*m³/6*(1-x). Coordinates use chord units; slope is dimensionless.
// InvalidInputError checks design_cl, p as in Naca5Constants, then x in [0,1].
// Root failure returns NotConvergedError; nonfinite output returns NotFiniteError.
func Naca5Camber[T Float](designCl T, p T, x T) ([2]T, error) {
	if err := firstErr(checkNaca5(designCl, p), checkIn("x", x, 0, 1)); err != nil {
		return [2]T{}, err
	}
	c, err := naca5ConstantsOf(designCl, p)
	if err != nil {
		return [2]T{}, err
	}
	v := naca5MeanLine(c[0], c[1], x)
	return v, allFinite(v[:])
}

// Naca5Surface returns [xu,yu,xl,yl] in chord units, offset by NACA4 thickness
// normal to the mean line: x ∓ yt*slope/h, yc ± yt/h, h=hypot(1,slope).
// InvalidInputError checks design_cl, p, thickness t in (0,1], then x in [0,1].
// Root failure returns NotConvergedError; nonfinite output returns NotFiniteError.
func Naca5Surface[T Float](designCl T, p T, t T, x T, te TrailingEdge) ([4]T, error) {
	if err := checkNaca5(designCl, p); err != nil {
		return [4]T{}, err
	}
	yt, err := Naca4Thickness(t, x, te)
	if err != nil {
		return [4]T{}, err
	}
	c, err := naca5ConstantsOf(designCl, p)
	if err != nil {
		return [4]T{}, err
	}
	mean := naca5MeanLine(c[0], c[1], x)
	h := hypot(T(1), mean[1])
	v := [4]T{x - T(yt*mean[1])/h, mean[0] + yt/h, x + T(yt*mean[1])/h, mean[0] - yt/h}
	return v, allFinite(v[:])
}
