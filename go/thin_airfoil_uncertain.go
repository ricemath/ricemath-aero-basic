package aerobasic

import "math"

type thinF struct{ fore, aft, sinB, cosB, theta dual }

func thinFactorsD(m, p dual) thinF {
	one, two := dc(1), dc(2)
	fore := m.k(2.0).div(p.mul(p))
	aft := m.k(2.0).div(one.sub(p).mul(one.sub(p)))
	sinB := two.mul(p.mul(one.sub(p)).sqrt())
	cosB := one.sub(p.k(2.0))
	return thinF{fore: fore, aft: aft, sinB: sinB, cosB: cosB, theta: sinB.atan2(cosB)}
}

func thinI0D(s *thinF) dual {
	forePart := s.sinB.sub(s.cosB.mul(s.theta)).k(0.5)
	aftPart := s.cosB.mul(dc(math.Pi).sub(s.theta)).add(s.sinB).k(0.5).neg()
	return s.fore.mul(forePart).add(s.aft.mul(aftPart))
}

func thinI1D(s *thinF) dual {
	forePart := s.theta.sub(s.sinB.mul(s.cosB)).k(0.25)
	return s.fore.sub(s.aft).mul(forePart).add(s.aft.k(math.Pi / 4))
}

func thinInD(s *thinF, n uint32) dual {
	f := float64(n)
	nt := s.theta.k(f)
	numer := s.cosB.mul(nt.sin()).k(1.0 / f).sub(s.sinB.mul(nt.cos()))
	return s.fore.sub(s.aft).mul(numer.k(1.0 / (2.0 * (f*f - 1.0))))
}

func thinForeGapSeries(t dual) dual {
	t2 := t.mul(t)
	power := t.mul(t2).mul(t2)
	even, four, sign := 24.0, 16.0, 1.0
	sum := dc(0)
	for k := uint32(2); k < 16; k++ {
		odd := even * float64(2*k+1)
		coef := (2.0+four)/odd - 2.0/even
		sum = sum.add(power.k(sign * coef))
		power = power.mul(t2)
		even = odd * float64(2*k+2)
		four *= 4.0
		sign = -sign
	}
	return sum.k(0.25)
}

func thinGapD(s *thinF) dual {
	forePart := s.sinB.sub(s.cosB.mul(s.theta)).k(0.5)
	shared := s.theta.sub(s.sinB.mul(s.cosB)).k(0.25)
	aftPart := s.cosB.mul(dc(math.Pi).sub(s.theta)).add(s.sinB).k(0.5).neg()
	var foreGap dual
	if s.theta.v < 1.0 {
		foreGap = thinForeGapSeries(s.theta)
	} else {
		foreGap = forePart.sub(shared)
	}
	return s.fore.mul(foreGap).add(s.aft.mul(aftPart.add(shared).sub(dc(math.Pi / 4))))
}

func rangesMP() []Range { return []Range{rg(0, 0.5, false), rg(0, 1, true)} }

func cleanG(d dual, n int) []float64 {
	g := make([]float64, n)
	for i := range g {
		g[i] = gAt(d, i)
	}
	return finiteOrInf(g)
}

// ThinNaca4Fields are the outputs of ThinNaca4U.
type ThinNaca4Fields[T Float] struct{ AlphaL0, Cl, CmLe, CmC4 Field[T] }

func thinNaca4Parts[T Float](values, stdDevs []T, corr [][]float64, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"m", "p", "alpha"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	out, err := ThinNaca4(values[0], values[1], values[2])
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	factors := thinFactorsD(dvar(3, 0, v[0]), dvar(3, 1, v[1]))
	s := &factors
	pi := math.Pi
	aL0 := thinGapD(s).k(1.0 / pi)
	i0, i1, i2 := thinI0D(s), thinI1D(s), thinInD(s, 2)
	alphaD := dvar(3, 2, v[2])
	mode0 := alphaD.sub(i0.k(1.0 / pi))
	mode1 := i1.k(2.0 / pi)
	mode2 := i2.k(2.0 / pi)
	cl := alphaD.sub(aL0).k(2.0 * pi)
	cmLe := mode0.add(mode1).sub(mode2.k(0.5)).k(pi / 2.0).neg()
	cmC4 := mode2.sub(mode1).k(pi / 4.0)
	in := &Inputs{
		Names: names, Values: v, StdDevs: toF64s(stdDevs),
		Ranges: []Range{rg(0, 0.5, false), rg(0, 1, true), rg(negInf, posInf, false)},
	}
	parts := make([]Propagated[T], 4)
	errs := make([]error, 4)
	for i, d := range []dual{aL0, cl, cmLe, cmC4} {
		parts[i], errs[i] = assemble(out[i], cleanG(d, 3), in, c, strict)
	}
	return parts, errs, nil
}

// ThinNaca4Propagate gives [alpha_l0, cl, cm_le, cm_c4] with standard deviations and gradients
// [d/dm, d/dp, d/dalpha].
func ThinNaca4Propagate[T Float](values, stdDevs []T, corr [][]float64) ([]Propagated[T], error) {
	p, e, err := thinNaca4Parts(values, stdDevs, corr, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// ThinNaca4U gives [alpha_l0, cl, cm_le, cm_c4] for a measured m, p and alpha.
func ThinNaca4U[T Float](m, p, alpha Measured[T]) (ThinNaca4Fields[T], error) {
	parts, e, err := thinNaca4Parts([]T{m.Value, p.Value, alpha.Value}, []T{m.StdDev, p.StdDev, alpha.StdDev}, nil, false)
	if err != nil {
		return ThinNaca4Fields[T]{}, err
	}
	f, err := Fields(parts, e)
	if err != nil {
		return ThinNaca4Fields[T]{}, err
	}
	return ThinNaca4Fields[T]{f[0], f[1], f[2], f[3]}, nil
}

func thinNaca4FourierCore[T Float](values, stdDevs []T, corr [][]float64, n uint32, strict bool) (Propagated[T], error) {
	names := []string{"m", "p"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return Propagated[T]{}, err
	}
	y, err := ThinNaca4Fourier(values[0], values[1], n)
	if err != nil {
		return Propagated[T]{}, err
	}
	v := toF64s(values)
	factors := thinFactorsD(dvar(2, 0, v[0]), dvar(2, 1, v[1]))
	s := &factors
	var i dual
	if n == 1 {
		i = thinI1D(s)
	} else {
		i = thinInD(s, n)
	}
	an := i.add(i).k(1.0 / math.Pi)
	in := &Inputs{Names: names, Values: v, StdDevs: toF64s(stdDevs), Ranges: rangesMP()}
	return assemble(y, cleanG(an, 2), in, c, strict)
}

// ThinNaca4FourierPropagate gives A_n with its standard deviation and gradient [d/dm, d/dp].
// The order n stays exact.
func ThinNaca4FourierPropagate[T Float](values, stdDevs []T, corr [][]float64, n uint32) (Propagated[T], error) {
	return thinNaca4FourierCore(values, stdDevs, corr, n, true)
}

// ThinNaca4FourierU gives A_n for a measured m and p. The order n stays exact.
func ThinNaca4FourierU[T Float](m, p Measured[T], n uint32) (Uncertain[T], error) {
	return uOf(thinNaca4FourierCore([]T{m.Value, p.Value}, []T{m.StdDev, p.StdDev}, nil, n, false))
}
