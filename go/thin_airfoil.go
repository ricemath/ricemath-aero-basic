package aerobasic

import "math"

const maxThinOrder = 100000

// thinFactors holds the slope factors of the two mean-line branches and the break angle.
type thinFactors[T Float] struct {
	fore, aft, sinB, cosB, theta T
}

func checkThinOrder(n uint32) error {
	if n == 0 || n > maxThinOrder {
		return &InvalidInputError{Name: "n", Reason: "must be in 1..=100000"}
	}
	return nil
}

func newThinFactors[T Float](m, p T) thinFactors[T] {
	q := 1 - p
	s := 2 * sqrt(T(p*q))
	c := 1 - (p + p)
	th := atan2(s, c)
	if is64[T]() {
		th = T(atan2Rounded(toF64(s), toF64(c)))
	}
	return thinFactors[T]{T(m+m) / T(p*p), T(m+m) / T(q*q), s, c, th}
}

func (s thinFactors[T]) forePart0() T {
	return T(s.sinB-T(s.cosB*s.theta)) * T(0.5)
}

func (s thinFactors[T]) aftPart0() T {
	return -(T(T(s.cosB*T(T(math.Pi)-s.theta))+s.sinB) * T(0.5))
}

func (s thinFactors[T]) shared() T {
	return T(s.theta-T(s.sinB*s.cosB)) * T(0.25)
}

func (s thinFactors[T]) integral0() T {
	return T(s.fore*s.forePart0()) + T(s.aft*s.aftPart0())
}

func (s thinFactors[T]) integral1() T {
	return T(T(s.fore-s.aft)*s.shared()) + T(s.aft*T(math.Pi/4))
}

func (s thinFactors[T]) integralN(n uint32) T {
	f := fromU32[T](n)
	nt := f * s.theta
	sn, cs := sincosRounded(toF64(nt))
	numer := T(T(s.cosB*T(sn))/f) - T(s.sinB*T(cs))
	denom := 2 * T(T(f*f)-1)
	return T(s.fore-s.aft) * T(numer/denom)
}

func thinIntegral[T Float](m, p T, n uint32) T {
	if m <= 0 {
		return 0
	}
	s := newThinFactors(m, p)
	switch n {
	case 0:
		return s.integral0()
	case 1:
		return s.integral1()
	}
	return s.integralN(n)
}

// foreGapSeries is (sin t (2+cos t) - t (1+2 cos t))/4 by Taylor series.
func foreGapSeries[T Float](t T) T {
	t2 := T(t * t)
	power := T(T(t*t2) * t2)
	even, four, sign, sum := fromU32[T](24), fromU32[T](16), T(1), T(0)
	for k := uint32(2); k < 16; k++ {
		odd := T(even * fromU32[T](2*k+1))
		coef := T((2+four)/odd) - T(2/even)
		sum += T(T(sign*coef) * power)
		power = T(power * t2)
		even = T(odd * fromU32[T](2*k+2))
		four = T(four * fromU32[T](4))
		sign = -sign
	}
	return T(T(sum*T(0.5)) * T(0.5))
}

func (s thinFactors[T]) integralGap() T {
	shared := s.shared()
	foreGap := T(s.forePart0() - shared)
	if s.theta < 1 {
		foreGap = foreGapSeries(s.theta)
	}
	return T(s.fore*foreGap) + T(s.aft*T(T(s.aftPart0()+shared)-T(math.Pi/4)))
}

func thinLoading[T Float](alpha, mean, first, second, gap T) [4]T {
	pi := T(math.Pi)
	al0 := gap / pi
	mode0 := alpha - T(mean/pi)
	mode1 := T(first+first) / pi
	mode2 := T(second+second) / pi
	cl := T(pi+pi) * T(alpha-al0)
	cmLe := -(T(T(math.Pi/2) * T(T(mode0+mode1)-T(mode2*T(0.5)))))
	cmC4 := T(T(math.Pi/4) * T(mode2-mode1))
	return [4]T{al0, cl, cmLe, cmC4}
}

// ThinNaca4 returns [alpha_l0, cl, cm_le, cm_c4] of the NACA 4-digit mean line:
// alpha_l0=(I0-I1)/pi, cl=2pi(alpha-alpha_l0), cm_le=-(pi/2)(A0+A1-A2/2),
// cm_c4=(pi/4)(A2-A1), A0=alpha-I0/pi, An=2In/pi. Angles are in radians; the rest
// is dimensionless. InvalidInputError "m" in [0,0.5], "p" in [0,1) and above 0 when m>0,
// then "alpha" finite; NotFiniteError when a coefficient is not finite in T.
func ThinNaca4[T Float](m T, p T, alpha T) ([4]T, error) {
	if err := firstErr(checkMP(m, p), checkFinite("alpha", alpha)); err != nil {
		return [4]T{}, err
	}
	gap := T(0)
	if m > 0 {
		gap = newThinFactors(m, p).integralGap()
	}
	v := thinLoading(alpha, thinIntegral(m, p, 0), thinIntegral(m, p, 1), thinIntegral(m, p, 2), gap)
	return v, allFinite(v[:])
}

// ThinNaca4Fourier returns A_n=2 I_n/pi, the Fourier coefficient of the camber slope,
// with I_n=int_0^pi (dyc/dx) cos(n th) dth, x=(1-cos th)/2; the sum runs in float64
// and rounds once to T. A flat plate (m=0) gives 0; the value is dimensionless.
// InvalidInputError "m" or "p" as in ThinNaca4, then "n" in 1..=100000;
// NotFiniteError when A_n is not finite in T.
func ThinNaca4Fourier[T Float](m T, p T, n uint32) (T, error) {
	if err := firstErr(checkMP(m, p), checkThinOrder(n)); err != nil {
		return 0, err
	}
	in := thinIntegral(toF64(m), toF64(p), n)
	return finite(fromF64[T](float64(in+in) / math.Pi))
}

func is64[T Float]() bool {
	return !is32[T]()
}
