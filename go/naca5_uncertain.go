package aerobasic

import "math"

func naca5ConstsD(cl, p dual, mv float64) [2]dual {
	slope := 1.0 / (1.0 - 1.5*math.Sqrt(mv/3.0))
	m := p.chain(mv, slope)
	s1 := m.mul(dc(1).sub(m)).sqrt().k(2.0)
	cm := dc(1).sub(m.add(m))
	tm := s1.atan2(cm)
	s2 := tm.k(0.5).add(s1.mul(cm).k(0.5))
	s3 := s1.sub(s1.mul(s1).mul(s1).k(1.0 / 3.0))
	t1 := dc(0.75).sub(m.k(3.0)).add(m.mul(m).mul(dc(3).sub(m))).mul(s1)
	t2 := m.k(3.0).sub(dc(1.5)).mul(s2)
	i1 := t1.add(t2).add(s3.k(0.75)).k(1.0 / 6.0).add(m.mul(m).mul(m).mul(s1).k(1.0 / 6.0))
	return [2]dual{m, cl.div(i1.add(i1))}
}

func naca5LineSide(a bool, m, k1, x dual) []dual {
	if a {
		cc := k1.k(1.0 / 6.0)
		d := m.mul(m).mul(dc(3).sub(m))
		return []dual{
			cc.mul(x.mul(x.mul(x.sub(m.k(3.0))).add(d))),
			cc.mul(x.k(3.0).mul(x.sub(m.add(m))).add(d)),
		}
	}
	e := k1.mul(m).mul(m).mul(m).k(1.0 / 6.0)
	return []dual{e.mul(dc(1).sub(x)), e.neg()}
}

var naca5Ranges = []Range{rg(0, 2, true), rg(0.05, 0.4, false)}

// Naca5ConstantsFields are the outputs of Naca5ConstantsU.
type Naca5ConstantsFields[T Float] struct{ M, K1 Field[T] }

func naca5ConstantsParts[T Float](values, stdDevs []T, corr [][]float64, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"design_cl", "p"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := Naca5Constants(values[0], values[1])
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	d := naca5ConstsD(dvar(2, 0, v[0]), dvar(2, 1, v[1]), float64(y[0]))
	side := Side{Grads: gradsOf(2, d[0], d[1]), AtSeam: []float64{0, 0}}
	in := &Inputs{Names: names, Values: v, StdDevs: toF64s(stdDevs), Ranges: naca5Ranges}
	p, e := partsOf(y[:], side, nil, in, c, strict)
	return p, e, nil
}

// Naca5ConstantsPropagate gives [m, k1] with standard deviations and gradients [d/d design_cl, d/dp].
func Naca5ConstantsPropagate[T Float](values, stdDevs []T, corr [][]float64) ([]Propagated[T], error) {
	p, e, err := naca5ConstantsParts(values, stdDevs, corr, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// Naca5ConstantsU gives [m, k1] for a measured design_cl and p.
func Naca5ConstantsU[T Float](designCl, p Measured[T]) (Naca5ConstantsFields[T], error) {
	parts, e, err := naca5ConstantsParts([]T{designCl.Value, p.Value}, []T{designCl.StdDev, p.StdDev}, nil, false)
	if err != nil {
		return Naca5ConstantsFields[T]{}, err
	}
	f, err := Fields(parts, e)
	if err != nil {
		return Naca5ConstantsFields[T]{}, err
	}
	return Naca5ConstantsFields[T]{f[0], f[1]}, nil
}

// Naca5CamberFields are the outputs of Naca5CamberU.
type Naca5CamberFields[T Float] struct{ Yc, Slope Field[T] }

func naca5CamberParts[T Float](values, stdDevs []T, corr [][]float64, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"design_cl", "p", "x"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := Naca5Camber(values[0], values[1], values[2])
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	k, err := Naca5Constants(values[0], values[1])
	if err != nil {
		return nil, nil, err
	}
	mv := float64(k[0])
	d := naca5ConstsD(dvar(3, 0, v[0]), dvar(3, 1, v[1]), mv)
	m, k1 := d[0], d[1]
	dx := dvar(3, 2, v[2])
	a := v[2] < mv
	side := func(s bool) Side {
		return Side{Grads: gradsOf(3, naca5LineSide(s, m, k1, dx)...), AtSeam: valsOf(naca5LineSide(s, m, k1, m)...)}
	}
	sm := &seamX{input: "x", dist: v[2] - mv, grad: []float64{-gAt(m, 0), -gAt(m, 1), 1}, reason: "jump at the seam x = m", other: side(!a)}
	in := &Inputs{Names: names, Values: v, StdDevs: toF64s(stdDevs), Ranges: append(append([]Range{}, naca5Ranges...), rg(0, 1, false))}
	p, e := partsOf(y[:], side(a), sm, in, c, strict)
	return p, e, nil
}

// Naca5CamberPropagate gives [yc, slope] with standard deviations and gradients
// [d/d design_cl, d/dp, d/dx].
func Naca5CamberPropagate[T Float](values, stdDevs []T, corr [][]float64) ([]Propagated[T], error) {
	p, e, err := naca5CamberParts(values, stdDevs, corr, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// Naca5CamberU gives [yc, slope] for a measured design_cl, p and x.
func Naca5CamberU[T Float](designCl, p, x Measured[T]) (Naca5CamberFields[T], error) {
	parts, e, err := naca5CamberParts([]T{designCl.Value, p.Value, x.Value}, []T{designCl.StdDev, p.StdDev, x.StdDev}, nil, false)
	if err != nil {
		return Naca5CamberFields[T]{}, err
	}
	f, err := Fields(parts, e)
	if err != nil {
		return Naca5CamberFields[T]{}, err
	}
	return Naca5CamberFields[T]{f[0], f[1]}, nil
}

// Naca5SurfaceFields are the outputs of Naca5SurfaceU.
type Naca5SurfaceFields[T Float] struct{ Xu, Yu, Xl, Yl Field[T] }

func naca5SurfaceParts[T Float](values, stdDevs []T, corr [][]float64, te TrailingEdge, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"design_cl", "p", "t", "x"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := Naca5Surface(values[0], values[1], values[2], values[3], te)
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	k, err := Naca5Constants(values[0], values[1])
	if err != nil {
		return nil, nil, err
	}
	mv := float64(k[0])
	d := naca5ConstsD(dvar(4, 0, v[0]), dvar(4, 1, v[1]), mv)
	m, k1 := d[0], d[1]
	dt, dx := dvar(4, 2, v[2]), dvar(4, 3, v[3])
	a4 := a4Of(te)
	yt := thickD(dt, dx, a4)
	ytAt := thickD(dt, m, a4)
	a := v[3] < mv
	side := func(s bool) Side {
		l := naca5LineSide(s, m, k1, dx)
		la := naca5LineSide(s, m, k1, m)
		sd := surfaceD(yt, l[0], l[1], dx)
		sa := surfaceD(ytAt, la[0], la[1], m)
		return Side{Grads: gradsOf(4, sd[:]...), AtSeam: valsOf(sa[:]...)}
	}
	sm := &seamX{input: "x", dist: v[3] - mv, grad: []float64{-gAt(m, 0), -gAt(m, 1), 0, 1}, reason: "jump at the seam x = m", other: side(!a)}
	in := &Inputs{
		Names: names, Values: v, StdDevs: toF64s(stdDevs),
		Ranges: append(append([]Range{}, naca5Ranges...), rg(0, 1, true), rg(0, 1, false)),
	}
	p, e := partsOf(y[:], side(a), sm, in, c, strict)
	return p, e, nil
}

// Naca5SurfacePropagate gives [xu, yu, xl, yl] with standard deviations and gradients
// [d/d design_cl, d/dp, d/dt, d/dx].
func Naca5SurfacePropagate[T Float](values, stdDevs []T, corr [][]float64, te TrailingEdge) ([]Propagated[T], error) {
	p, e, err := naca5SurfaceParts(values, stdDevs, corr, te, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// Naca5SurfaceU gives the surface point for a measured design_cl, p, t and x.
func Naca5SurfaceU[T Float](designCl, p, t, x Measured[T], te TrailingEdge) (Naca5SurfaceFields[T], error) {
	parts, e, err := naca5SurfaceParts([]T{designCl.Value, p.Value, t.Value, x.Value},
		[]T{designCl.StdDev, p.StdDev, t.StdDev, x.StdDev}, nil, te, false)
	if err != nil {
		return Naca5SurfaceFields[T]{}, err
	}
	f, err := Fields(parts, e)
	if err != nil {
		return Naca5SurfaceFields[T]{}, err
	}
	return Naca5SurfaceFields[T]{f[0], f[1], f[2], f[3]}, nil
}

func reflexSideD(a bool, k1s, x dual, m, ratio float64) []dual {
	om := 1.0 - m
	common := ratio*om*om*om + m*m*m
	aa := x.sub(dc(m))
	cube, sq := aa.mul(aa).mul(aa), aa.mul(aa)
	if !a {
		cube, sq = cube.k(ratio), sq.k(ratio)
	}
	k := k1s.k(1.0 / 6.0)
	return []dual{
		k.mul(cube.sub(x.k(common)).add(dc(m * m * m))),
		k.mul(sq.k(3.0).sub(dc(common))),
	}
}

// Naca5ReflexSurfaceFields are the outputs of Naca5ReflexSurfaceU.
type Naca5ReflexSurfaceFields[T Float] struct{ Xu, Yu, Xl, Yl Field[T] }

func naca5ReflexSurfaceParts[T Float](designation int, values, stdDevs []T, corr [][]float64, te TrailingEdge, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"design_cl", "t", "x"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := Naca5ReflexSurface(designation, values[0], values[1], values[2], te)
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	k, err := naca5ReflexConstantsOf[float64](designation)
	if err != nil {
		return nil, nil, err
	}
	m, ratio := k[0], k[2]
	k1s := dvar(3, 0, v[0]).k(k[1] / 0.3)
	dt, dx := dvar(3, 1, v[1]), dvar(3, 2, v[2])
	a4 := a4Of(te)
	yt, ytAt := thickD(dt, dx, a4), thickD(dt, dc(m), a4)
	a := v[2] < m
	side := func(s bool) Side {
		l := reflexSideD(s, k1s, dx, m, ratio)
		la := reflexSideD(s, k1s, dc(m), m, ratio)
		sd := surfaceD(yt, l[0], l[1], dx)
		sa := surfaceD(ytAt, la[0], la[1], dc(m))
		return Side{Grads: gradsOf(3, sd[:]...), AtSeam: valsOf(sa[:]...)}
	}
	sm := &seamX{input: "x", dist: v[2] - m, grad: []float64{0, 0, 1}, reason: "jump at the seam x = m", other: side(!a)}
	in := &Inputs{
		Names: names, Values: v, StdDevs: toF64s(stdDevs),
		Ranges: []Range{rg(0, 2, true), rg(0, 1, true), rg(0, 1, false)},
	}
	p, e := partsOf(y[:], side(a), sm, in, c, strict)
	return p, e, nil
}

// Naca5ReflexSurfacePropagate gives [xu, yu, xl, yl] with standard deviations and gradients
// [d/d design_cl, d/dt, d/dx]. The designation stays exact.
func Naca5ReflexSurfacePropagate[T Float](designation int, values, stdDevs []T, corr [][]float64, te TrailingEdge) ([]Propagated[T], error) {
	p, e, err := naca5ReflexSurfaceParts(designation, values, stdDevs, corr, te, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// Naca5ReflexSurfaceU gives the surface point for a measured design_cl, t and x.
func Naca5ReflexSurfaceU[T Float](designation int, designCl, t, x Measured[T], te TrailingEdge) (Naca5ReflexSurfaceFields[T], error) {
	parts, e, err := naca5ReflexSurfaceParts(designation, []T{designCl.Value, t.Value, x.Value},
		[]T{designCl.StdDev, t.StdDev, x.StdDev}, nil, te, false)
	if err != nil {
		return Naca5ReflexSurfaceFields[T]{}, err
	}
	f, err := Fields(parts, e)
	if err != nil {
		return Naca5ReflexSurfaceFields[T]{}, err
	}
	return Naca5ReflexSurfaceFields[T]{f[0], f[1], f[2], f[3]}, nil
}

// Naca5ReflexCamberFields are the outputs of Naca5ReflexCamberU.
type Naca5ReflexCamberFields[T Float] struct{ Yc, Slope Field[T] }

func naca5ReflexCamberParts[T Float](designation int, values, stdDevs []T, corr [][]float64, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"design_cl", "x"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := Naca5ReflexCamber(designation, values[0], values[1])
	if err != nil {
		return nil, nil, err
	}
	k, err := naca5ReflexConstantsOf[float64](designation)
	if err != nil {
		return nil, nil, err
	}
	m, ratio := k[0], k[2]
	v := toF64s(values)
	k1s := dvar(2, 0, v[0]).k(k[1] / 0.3)
	dx := dvar(2, 1, v[1])
	a := v[1] < m
	side := func(s bool) Side {
		return Side{Grads: gradsOf(2, reflexSideD(s, k1s, dx, m, ratio)...), AtSeam: valsOf(reflexSideD(s, k1s, dc(m), m, ratio)...)}
	}
	sm := &seamX{input: "x", dist: v[1] - m, grad: []float64{0, 1}, reason: "jump at the seam x = m", other: side(!a)}
	in := &Inputs{Names: names, Values: v, StdDevs: toF64s(stdDevs), Ranges: []Range{rg(0, 2, true), rg(0, 1, false)}}
	p, e := partsOf(y[:], side(a), sm, in, c, strict)
	return p, e, nil
}

// Naca5ReflexCamberPropagate gives [yc, slope] with standard deviations and gradients
// [d/d design_cl, d/dx]. The designation stays exact.
func Naca5ReflexCamberPropagate[T Float](designation int, values, stdDevs []T, corr [][]float64) ([]Propagated[T], error) {
	p, e, err := naca5ReflexCamberParts(designation, values, stdDevs, corr, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// Naca5ReflexCamberU gives [yc, slope] for a measured design_cl and x.
func Naca5ReflexCamberU[T Float](designation int, designCl, x Measured[T]) (Naca5ReflexCamberFields[T], error) {
	parts, e, err := naca5ReflexCamberParts(designation, []T{designCl.Value, x.Value}, []T{designCl.StdDev, x.StdDev}, nil, false)
	if err != nil {
		return Naca5ReflexCamberFields[T]{}, err
	}
	f, err := Fields(parts, e)
	if err != nil {
		return Naca5ReflexCamberFields[T]{}, err
	}
	return Naca5ReflexCamberFields[T]{f[0], f[1]}, nil
}
