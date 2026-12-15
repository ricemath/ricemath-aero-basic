package aerobasic

import "math"

// vlmWing holds the root chord, the taper and the tangent of the leading-edge sweep.
type vlmWing[T Float] struct{ cr, taper, tl T }

func (w vlmWing[T]) chord(y T) T { return w.cr * T(1-T(T(1-w.taper)*abs(y))) }

// point is the point at span position y and chord fraction f.
func (w vlmWing[T]) point(y, f T) [2]T { return [2]T{T(abs(y)*w.tl) + T(w.chord(y)*f), y} }

func vlmEdgeY[T Float](k, n int) T { return -1 + T(T(2)*T(k))/T(n) }
func vlmCtrlY[T Float](i, n int) T { return -1 + T(2*i+1)/T(n) }

// vlmLeg is the velocity factor of one trailing leg seen from p, leg start a.
func vlmLeg[T Float](p, a [2]T, fp T) T {
	rx, ry := p[0]-a[0], p[1]-a[1]
	return T(rx/hypot(rx, ry)+1) / T(fp*ry)
}

// vlmHorseshoe is the velocity w at p of the horseshoe with bound segment a to b.
func vlmHorseshoe[T Float](p, a, b [2]T) T {
	fp := T(4) * T(math.Pi)
	r0x, r0y := b[0]-a[0], b[1]-a[1]
	r1x, r1y := p[0]-a[0], p[1]-a[1]
	r2x, r2y := p[0]-b[0], p[1]-b[1]
	n1, n2 := hypot(r1x, r1y), hypot(r2x, r2y)
	cz := T(r1x*r2y) - T(r1y*r2x)
	d := T(r0x*T(r1x/n1-r2x/n2)) + T(r0y*T(r1y/n1-r2y/n2))
	return T(T(d/T(fp*cz))-vlmLeg(p, a, fp)) + vlmLeg(p, b, fp)
}

// vlmFill writes the influence rows and the right side into sys.
func vlmFill[T Float](w vlmWing[T], alpha T, n int, sys []T) {
	for i := 0; i < n; i++ {
		p := w.point(vlmCtrlY[T](i, n), fromF64[T](0.75))
		for k := 0; k < n; k++ {
			a := w.point(vlmEdgeY[T](k, n), fromF64[T](0.25))
			b := w.point(vlmEdgeY[T](k+1, n), fromF64[T](0.25))
			sys[i*(n+1)+k] = vlmHorseshoe(p, a, b)
		}
		sys[i*(n+1)+n] = -sin(alpha)
	}
}

// vlmTrefftz is the Trefftz-plane sum of Gamma_i w_i dy of the solved system.
func vlmTrefftz[T Float](sys []T, n int, dy T) T {
	di := T(0)
	for i := 0; i < n; i++ {
		yi, w := vlmCtrlY[T](i, n), T(0)
		for k := 0; k < n; k++ {
			g := sys[k*(n+1)+n]
			y0, y1 := vlmEdgeY[T](k, n), vlmEdgeY[T](k+1, n)
			w += T(T(g*T(T(1)/T(yi-y1)-T(1)/T(yi-y0))) / T(T(math.Pi)+T(math.Pi)))
		}
		di += T(T(sys[i*(n+1)+n]*w) * dy)
	}
	return di
}

func vlmCheck[T Float](ar, taper, sweep, alpha T, n, work int) error {
	if err := firstErr(checkPositive("aspect_ratio", ar), checkIn("taper", taper, 0, 10), checkIn("sweep", sweep, -1.4, 1.4), checkFinite("alpha", alpha)); err != nil {
		return err
	}
	if n%2 != 0 || n < 2 || n > 500 {
		return &InvalidInputError{Name: "n", Reason: "must be even and in 2..=500"}
	}
	if work < n*(n+1) {
		return &InvalidInputError{Name: "work", Reason: "is shorter than n * (n + 1)"}
	}
	return nil
}

// Vlm returns dimensionless [CL, CDi] of a flat swept tapered wing (span 2,
// area S = 4/AR) from one chordwise row of horseshoe vortices:
// CL = 2 sum(Gamma_k) (2/n) / S, CDi = -sum(Gamma_i w_i) (2/n) / S (Trefftz plane).
// Sweep is the leading-edge angle and alpha the angle of attack, both in radians;
// taper is the tip to root chord ratio in [0,10]; n is even in 2..=500.
// InvalidInputError names aspect_ratio (> 0), taper, sweep (|sweep| <= 1.4),
// alpha, n, then work (at least n*(n+1) entries, overwritten; extra entries are
// untouched). SolveDense may return InvalidInputError "a" or SingularError;
// a nonfinite result returns NotFiniteError.
func Vlm[T Float](aspectRatio T, taper T, sweep T, alpha T, n int, work []T) ([2]T, error) {
	if err := vlmCheck(aspectRatio, taper, sweep, alpha, n, len(work)); err != nil {
		return [2]T{}, err
	}
	area := T(4) / aspectRatio
	wing := vlmWing[T]{cr: area / T(1+taper), taper: taper, tl: tan(sweep)}
	sys := work[:n*(n+1)]
	vlmFill(wing, alpha, n, sys)
	if err := SolveDense(sys, n); err != nil {
		return [2]T{}, err
	}
	dy, tot := T(2)/T(n), T(0)
	for i := 0; i < n; i++ {
		tot += sys[i*(n+1)+n]
	}
	v := [2]T{T(T(2*tot)*dy) / area, -vlmTrefftz(sys, n, dy) / area}
	return v, allFinite(v[:])
}
