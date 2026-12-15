package aerobasic

import "math"

// TrailingEdge is the form of the trailing edge of the NACA 4-digit thickness.
type TrailingEdge int

const (
	// TrailingEdgeOpen has the x^4 coefficient -0.1015: the half thickness at x=1 is 0.0105 t.
	TrailingEdgeOpen TrailingEdge = iota
	// TrailingEdgeClosed has the x^4 coefficient -0.1036: the half thickness at x=1 is 0.
	TrailingEdgeClosed
)

// edgeCoef holds the x^4 coefficient of yt and the x^3 coefficient of its slope, per edge.
var edgeCoef = [2][2]float64{{-0.1015, -0.406}, {-0.1036, -0.4144}}

func (te TrailingEdge) idx() int {
	if te == TrailingEdgeClosed {
		return 1
	}
	return 0
}

// String gives "Open" or "Closed".
func (te TrailingEdge) String() string { return [2]string{"Open", "Closed"}[te.idx()] }

func checkT[T Float](t T) error {
	if err := checkPositive("t", t); err != nil {
		return err
	}
	if t > 1 {
		return &InvalidInputError{Name: "t", Reason: "must be at most 1"}
	}
	return nil
}

func checkMP[T Float](m, p T) error {
	if err := checkIn("m", m, 0, 0.5); err != nil {
		return err
	}
	if err := checkIn("p", p, 0, 1); err != nil {
		return err
	}
	if p >= 1 || (m > 0 && p <= 0) {
		return &InvalidInputError{Name: "p", Reason: "must be in (0, 1) when m > 0, and below 1"}
	}
	return nil
}

// thickness evaluates the half thickness in float64 and rounds once to T.
func thickness[T Float](t, x T, te TrailingEdge) T {
	tf, xf := toF64(t), toF64(x)
	p := 0.2843 + float64(xf*edgeCoef[te.idx()][0])
	p = -0.3516 + float64(xf*p)
	p = -0.1260 + float64(xf*p)
	s := float64(0.2969*math.Sqrt(xf)) + float64(xf*p)
	return fromF64[T](float64(5.0*tf) * s)
}

func allFinite[T Float](v []T) error {
	for _, e := range v {
		if _, err := finite(e); err != nil {
			return err
		}
	}
	return nil
}

// Naca4Thickness gives the half thickness yt of the NACA 4-digit section at x, in chord units:
// yt = 5 t (0.2969 sqrt(x) - 0.1260 x - 0.3516 x^2 + 0.2843 x^3 + a4 x^4), a4 = -0.1015 (open)
// or -0.1036 (closed). t is in (0, 1], x in [0, 1]. It evaluates in float64, rounds once to T.
// It returns InvalidInputError "t", then "x".
func Naca4Thickness[T Float](t T, x T, te TrailingEdge) (T, error) {
	if err := checkT(t); err != nil {
		return 0, err
	}
	if err := checkIn("x", x, 0, 1); err != nil {
		return 0, err
	}
	return thickness(t, x, te), nil
}

// Naca4Camber gives the mean line [yc, dyc/dx] at x, in chord units (the slope has no unit):
// for x < p, yc = m/p^2 (2 p x - x^2), slope 2 m/p^2 (p - x); else yc = m/(1-p)^2 (1 - 2 p + 2 p x
// - x^2), slope 2 m/(1-p)^2 (p - x). m is in [0, 0.5], p in [0, 1), x in [0, 1].
// It returns InvalidInputError "m", "p", then "x", and NotFiniteError for an overflow.
func Naca4Camber[T Float](m T, p T, x T) ([2]T, error) {
	if err := checkMP(m, p); err != nil {
		return [2]T{}, err
	}
	if err := checkIn("x", x, 0, 1); err != nil {
		return [2]T{}, err
	}
	c := [2]T{0, 0}
	if m > 0 && x < p {
		k := m / T(p*p)
		c = [2]T{k * T(x*T((p+p)-x)), T(k+k) * (p - x)}
	} else if m > 0 {
		q := 1 - p
		k := m / T(q*q)
		c = [2]T{k * T(T(1-x)*(q+(x-p))), T(k+k) * (p - x)}
	}
	if err := allFinite(c[:]); err != nil {
		return [2]T{}, err
	}
	return c, nil
}

// Naca4Surface gives the surface points [xu, yu, xl, yl] at the mean-line position x, in chord
// units: xu = x - yt sin(theta), yu = yc + yt cos(theta), xl = x + yt sin(theta),
// yl = yc - yt cos(theta), with theta = atan(dyc/dx).
// It returns InvalidInputError "m", "p", "t", then "x", and NotFiniteError for an overflow.
func Naca4Surface[T Float](m T, p T, t T, x T, te TrailingEdge) ([4]T, error) {
	if err := checkMP(m, p); err != nil {
		return [4]T{}, err
	}
	if err := checkT(t); err != nil {
		return [4]T{}, err
	}
	c, err := Naca4Camber(m, p, x)
	if err != nil {
		return [4]T{}, err
	}
	yt, h := thickness(t, x, te), hypot(1, c[1])
	a, b := T(yt*c[1])/h, yt/h
	pts := [4]T{x - a, c[0] + b, x + a, c[0] - b}
	if err := allFinite(pts[:]); err != nil {
		return [4]T{}, err
	}
	return pts, nil
}

// Naca4ThicknessMax gives the point of largest thickness [xMax, ytMax] in chord units, at about
// x = 0.2998, yt = 0.5001 t; xMax is the root of the slope of yt, found by bisection on [0.1, 0.5].
// It returns InvalidInputError "t" and NotConvergedError (not for a valid t).
func Naca4ThicknessMax[T Float](t T, te TrailingEdge) ([2]T, error) {
	if err := checkT(t); err != nil {
		return [2]T{}, err
	}
	d4 := fromF64[T](edgeCoef[te.idx()][1])
	g := func(x T) T {
		p := fromF64[T](0.8529) + T(x*d4)
		p = fromF64[T](-0.7032) + T(x*p)
		p = fromF64[T](-0.1260) + T(x*p)
		return -(fromF64[T](0.14845) + T(sqrt(x)*p))
	}
	x, err := bisect(g, fromF64[T](0.1), fromF64[T](0.5))
	if err != nil {
		return [2]T{}, err
	}
	return [2]T{x, thickness(t, x, te)}, nil
}
