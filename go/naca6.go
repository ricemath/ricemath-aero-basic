package aerobasic

import "math"

func checkNaca6A[T Float](a T) error {
	if err := checkFinite("a", a); err != nil {
		return err
	}
	if a < 0 || a >= 1 {
		return &InvalidInputError{Name: "a", Reason: "must be in [0, 1)"}
	}
	return nil
}

// naca6TLn is t ln t with the limit 0 at t = 0.
func naca6TLn[T Float](t T) T {
	if t == 0 {
		return 0
	}
	return T(t * ln(t))
}

// naca6T2Ln is t^2 ln|t| with the limit 0 at t = 0.
func naca6T2Ln[T Float](t T) T {
	if t == 0 {
		return 0
	}
	return T(T(t*t) * ln(abs(t)))
}

func naca6GHOf[T Float](a T) [2]T {
	q := T(0.25)
	oma := 1 - a
	var lnA T
	if a != 0 {
		lnA = ln(a)
	}
	g := -T(T(T(a*a)*T(T(0.5*lnA)-q))+q) / oma
	h := T(T(T(T(0.5*oma)*oma)*ln(oma))-T(T(q*oma)*oma))/oma + g
	return [2]T{g, h}
}

// Naca6MeanLineGH returns [g, h], the constants of the 6-series mean line for
// the loading extent a (dimensionless, in [0,1)). InvalidInputError names "a";
// a nonfinite result returns NotFiniteError.
func Naca6MeanLineGH[T Float](a T) ([2]T, error) {
	if err := checkNaca6A(a); err != nil {
		return [2]T{}, err
	}
	v := naca6GHOf(a)
	return v, allFinite(v[:])
}

// Naca6MeanLine returns [yc, slope] at x in (0,1] (chord units) for the loading
// extent a in [0,1) and design_cl in (0,2]; slope is dyc/dx.
// InvalidInputError checks a, design_cl, x in that order; nonfinite output
// returns NotFiniteError.
func Naca6MeanLine[T Float](a, designCl, x T) ([2]T, error) {
	if err := checkFinite("a", a); err != nil {
		return [2]T{}, err
	}
	if a < 0 || a > 1 {
		return [2]T{}, &InvalidInputError{Name: "a", Reason: "must be in [0, 1]"}
	}
	if err := checkPositive("design_cl", designCl); err != nil {
		return [2]T{}, err
	}
	if designCl > 2 {
		return [2]T{}, &InvalidInputError{Name: "design_cl", Reason: "must be in (0, 2]"}
	}
	if err := checkPositive("x", x); err != nil {
		return [2]T{}, err
	}
	if x > 1 {
		return [2]T{}, &InvalidInputError{Name: "x", Reason: "must be in (0, 1]"}
	}
	if a == 1 {
		// The limit a -> 1: yc = -(cl / 4 pi) [(1-x) ln(1-x) + x ln x].
		k := designCl / T(4*math.Pi)
		omx := 1 - x
		var lo T
		if omx != 0 {
			lo = ln(omx)
		}
		v := [2]T{-k * T(naca6TLn(omx)+naca6TLn(x)), k * (lo - ln(x))}
		return v, allFinite(v[:])
	}
	q := T(0.25)
	gh := naca6GHOf(a)
	g, h := gh[0], gh[1]
	oma, omx, ax := 1-a, 1-x, a-x
	scale := designCl / T(T(2*T(math.Pi))*T(a+1))
	bracket := T(T(T(T(0.5*naca6T2Ln(ax))-T(0.5*naca6T2Ln(omx)))+T(T(q*omx)*omx))-T(T(q*ax)*ax)) / oma
	yc := scale * T(T(T(bracket-naca6TLn(x))+g)-T(h*x))
	var aln, oln T
	if ax != 0 {
		aln = T(ax * ln(abs(ax)))
	}
	if omx != 0 {
		oln = T(omx * ln(omx))
	}
	slope := scale * T(T(T(T(oln-aln)/oma)-ln(x))-1-h)
	v := [2]T{yc, slope}
	return v, allFinite(v[:])
}
