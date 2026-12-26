package aerobasic

import "math"

// Naca6Family is the NACA 6-series family of a thickness form.
type Naca6Family int

// The families 63, 64, 65 and 66.
const (
	Naca6S63 Naca6Family = iota
	Naca6S64
	Naca6S65
	Naca6S66
)

const naca6N = 32

func naca6CoeffsOf(f Naca6Family) (*[naca6N]float64, error) {
	if f < Naca6S63 || f > Naca6S66 {
		return nil, &InvalidInputError{Name: "family", Reason: "must be 63, 64, 65 or 66"}
	}
	return &naca6Coeffs[f], nil
}

// naca6MapPoint gives [X, Y, dX/dphi, dY/dphi] of the conformal map at phi.
func naca6MapPoint(a *[naca6N]float64, r, phi float64) [4]float64 {
	var psi, eps, dpsi, deps float64
	for i, an := range a {
		nf := float64(i)
		s, c := math.Sincos(nf * phi)
		psi += an * c
		eps += an * s
		dpsi -= an * nf * s
		deps += an * nf * c
	}
	psi, eps, dpsi, deps = r*psi, r*eps, r*dpsi, r*deps
	sp, cp := math.Sincos(phi - eps)
	sh, ch := math.Sinh(psi), math.Cosh(psi)
	dang := 1 - deps
	return [4]float64{
		2 * ch * cp,
		2 * sh * sp,
		2 * (sh*dpsi*cp - ch*sp*dang),
		2 * (ch*dpsi*sp + sh*cp*dang),
	}
}

func naca6Chord(a *[naca6N]float64, r float64) [2]float64 {
	x0 := naca6MapPoint(a, r, 0)[0]
	x1 := naca6MapPoint(a, r, math.Pi)[0]
	return [2]float64{x0, x0 - x1}
}

// naca6SectionAt gives [x, y, slope] in chord units at phi.
func naca6SectionAt(a *[naca6N]float64, r, phi float64) [3]float64 {
	c := naca6Chord(a, r)
	p := naca6MapPoint(a, r, phi)
	return [3]float64{(c[0] - p[0]) / c[1], p[1] / c[1], p[3] / -p[2]}
}

// naca6MaxY gives [phi, y] of the largest y (golden section).
func naca6MaxY(a *[naca6N]float64, r float64) [2]float64 {
	const g = 0.6180339887498949
	lo, hi := 0.0, math.Pi
	c := hi - g*(hi-lo)
	d := lo + g*(hi-lo)
	ys := func(p float64) float64 { return naca6MapPoint(a, r, p)[1] / naca6Chord(a, r)[1] }
	fc, fd := ys(c), ys(d)
	for range 90 {
		if fc > fd {
			hi, d, fd = d, c, fc
			c = hi - g*(hi-lo)
			fc = ys(c)
		} else {
			lo, c, fc = c, d, fd
			d = lo + g*(hi-lo)
			fd = ys(d)
		}
	}
	p := (lo + hi) / 2
	return [2]float64{p, ys(p)}
}

// naca6SolveR finds r for the full thickness t (Illinois regula falsi).
func naca6SolveR(a *[naca6N]float64, t float64) (float64, error) {
	f := func(r float64) float64 { return 2*naca6MaxY(a, r)[1] - t }
	lo, hi := 0.0, 1e-3
	for k := 0; f(hi) < 0; k++ {
		lo = hi
		hi *= 2
		if k+1 > 40 {
			return 0, &NotConvergedError{Steps: 40}
		}
	}
	flo, fhi := f(lo), f(hi)
	side := 0
	r := hi
	for range 200 {
		r = (lo*fhi - hi*flo) / (fhi - flo)
		fr := f(r)
		if math.Abs(fr) < 1e-16 {
			break
		}
		if fr*fhi > 0 {
			hi, fhi = r, fr
			if side == -1 {
				flo *= 0.5
			}
			side = -1
		} else {
			lo, flo = r, fr
			if side == 1 {
				fhi *= 0.5
			}
			side = 1
		}
		if math.Abs(hi-lo) < 1e-16*hi {
			break
		}
	}
	return r, nil
}

func checkNaca6T[T Float](t T) error {
	return checkIn("t", t, fromF64[T](0.06), fromF64[T](0.21))
}

func naca6ThicknessF64(a *[naca6N]float64, r, x float64) [2]float64 {
	if x <= 0 {
		return [2]float64{0, math.Inf(1)}
	}
	if x >= 1 {
		s := naca6SectionAt(a, r, math.Pi)
		return [2]float64{0 * s[1], s[2]}
	}
	lo, hi := 0.0, math.Pi
	for range 80 {
		mid := (lo + hi) / 2
		if naca6SectionAt(a, r, mid)[0] < x {
			lo = mid
		} else {
			hi = mid
		}
	}
	s := naca6SectionAt(a, r, (lo+hi)/2)
	return [2]float64{s[1], s[2]}
}

// Naca6Thickness returns [y, slope]: the half thickness y (chord units) of the 6-series
// family at x in [0, 1] (chord units) and its slope. t is the full thickness over chord
// in [0.06, 0.21]. At x = 0 the slope is +Inf. InvalidInputError names "family", "t" or "x";
// a nonfinite y returns NotFiniteError.
func Naca6Thickness[T Float](family Naca6Family, t, x T) ([2]T, error) {
	a, err := naca6CoeffsOf(family)
	if err != nil {
		return [2]T{}, err
	}
	if cerr := firstErr(checkNaca6T(t), checkIn("x", x, 0, 1)); cerr != nil {
		return [2]T{}, cerr
	}
	r, err := naca6SolveR(a, float64(t))
	if err != nil {
		return [2]T{}, err
	}
	v := naca6ThicknessF64(a, r, float64(x))
	y, err := finite(fromF64[T](v[0]))
	return [2]T{y, fromF64[T](v[1])}, err
}

// Naca6ThicknessMax returns the chord position x of the largest thickness of the family,
// evaluated at t = 0.12 (chord units). InvalidInputError names "family".
func Naca6ThicknessMax[T Float](family Naca6Family) (T, error) {
	a, err := naca6CoeffsOf(family)
	if err != nil {
		return 0, err
	}
	r, err := naca6SolveR(a, 0.12)
	if err != nil {
		return 0, err
	}
	p := naca6MaxY(a, r)[0]
	return fromF64[T](naca6SectionAt(a, r, p)[0]), nil
}

// Naca6LeadingEdgeRadius returns the leading edge radius (chord units) for t in [0.06, 0.21].
// InvalidInputError names "family" or "t"; a nonfinite result returns NotFiniteError.
func Naca6LeadingEdgeRadius[T Float](family Naca6Family, t T) (T, error) {
	a, err := naca6CoeffsOf(family)
	if err != nil {
		return 0, err
	}
	if cerr := checkNaca6T(t); cerr != nil {
		return 0, cerr
	}
	r, err := naca6SolveR(a, float64(t))
	if err != nil {
		return 0, err
	}
	var psi0, e1, s2 float64
	for i, an := range a {
		nf := float64(i)
		psi0 += an
		e1 += nf * an
		s2 += nf * nf * an
	}
	psi0, e1, s2 = r*psi0, r*e1, r*s2
	ch := 2*math.Cosh(psi0) + 2
	k := (1 - e1) * (1 - e1)
	sh := math.Sinh(psi0)
	rad := 2 * sh * sh * k / ((sh*s2 + math.Cosh(psi0)*k) * ch)
	return finite(fromF64[T](rad))
}

// Naca6Surface returns [xu, yu, xl, yl] in chord units of the 6-series section: the thickness
// at a right angle to the mean line of Naca6MeanLine. t is in [0.06, 0.21], a in [0, 1],
// designCl in (0, 2], x in (0, 1]. InvalidInputError names "t", "a", "design_cl", "x" in that order.
func Naca6Surface[T Float](family Naca6Family, t, a, designCl, x T) ([4]T, error) {
	if _, err := naca6CoeffsOf(family); err != nil {
		return [4]T{}, err
	}
	if err := checkNaca6T(t); err != nil {
		return [4]T{}, err
	}
	mean, err := Naca6MeanLine(a, designCl, x)
	if err != nil {
		return [4]T{}, err
	}
	th, err := Naca6Thickness(family, t, x)
	if err != nil {
		return [4]T{}, err
	}
	yt, slope := th[0], mean[1]
	h := hypot(1, slope)
	d := T(yt*slope) / h
	pts := [4]T{x - d, mean[0] + yt/h, x + d, mean[0] - yt/h}
	return pts, allFinite(pts[:])
}
