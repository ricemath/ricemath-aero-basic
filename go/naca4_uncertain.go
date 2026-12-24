package aerobasic

import "math"

func a4Of(te TrailingEdge) float64 { return edgeCoef[te][0] }

// thickD is the half thickness of the NACA 4-digit section as a dual number.
func thickD(t, x dual, a4 float64) dual {
	var root dual
	if x.v == 0 {
		g := make([]float64, len(x.g))
		for i, e := range x.g {
			g[i] = e * bigSlope
		}
		root = dual{v: 0, g: g}
	} else {
		root = x.sqrt()
	}
	poly := x.mul(dc(-0.1260).add(x.mul(dc(-0.3516).add(x.mul(dc(0.2843).add(x.k(a4)))))))
	return t.mul(root.k(0.2969).add(poly)).k(5.0)
}

func surfaceD(yt, yc, slope, x dual) [4]dual {
	h := dc(1).add(slope.mul(slope)).sqrt()
	aa, bb := yt.mul(slope).div(h), yt.div(h)
	return [4]dual{x.sub(aa), yc.add(bb), x.add(aa), yc.sub(bb)}
}

func camSide(a bool, m, p, x dual) [2]dual {
	one := dc(1)
	if a {
		c := m.div(p.mul(p))
		return [2]dual{c.mul(x.mul(p.add(p).sub(x))), c.add(c).mul(p.sub(x))}
	}
	q := one.sub(p)
	c := m.div(q.mul(q))
	return [2]dual{c.mul(one.sub(x).mul(q.add(x.sub(p)))), c.add(c).mul(p.sub(x))}
}

func camSideSlice(a bool, m, p, x dual) []dual {
	r := camSide(a, m, p, x)
	return r[:]
}

func naca4ThicknessCore[T Float](values, stdDevs []T, corr [][]float64, te TrailingEdge, strict bool) (Propagated[T], error) {
	names := []string{"t", "x"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return Propagated[T]{}, err
	}
	y, err := Naca4Thickness(values[0], values[1], te)
	if err != nil {
		return Propagated[T]{}, err
	}
	t, x := float64(values[0]), float64(values[1])
	a4 := a4Of(te)
	poly := x * (-0.1260 + x*(-0.3516+x*(0.2843+x*a4)))
	dpoly := -0.1260 + x*(-0.7032+x*(0.8529+x*4.0*a4))
	root := math.Sqrt(x)
	dx := math.Inf(1)
	if x > 0 {
		dx = 5.0 * t * (0.2969/(2.0*root) + dpoly)
	}
	in := &Inputs{
		Names: names, Values: toF64s(values), StdDevs: toF64s(stdDevs),
		Ranges: []Range{rg(0, 1, true), rg(0, 1, false)},
	}
	return assemble(y, []float64{5.0 * (0.2969*root + poly), dx}, in, c, strict)
}

// Naca4ThicknessPropagate gives the half thickness with its standard deviation and the gradient
// [d/dt, d/dx]. At x = 0 the slope in x is infinite and the result is an UnavailableError.
func Naca4ThicknessPropagate[T Float](values, stdDevs []T, corr [][]float64, te TrailingEdge) (Propagated[T], error) {
	return naca4ThicknessCore(values, stdDevs, corr, te, true)
}

// Naca4ThicknessU gives the half thickness for a measured t and x.
func Naca4ThicknessU[T Float](t, x Measured[T], te TrailingEdge) (Uncertain[T], error) {
	return uOf(naca4ThicknessCore([]T{t.Value, x.Value}, []T{t.StdDev, x.StdDev}, nil, te, false))
}

// Naca4CamberFields are the outputs of Naca4CamberU.
type Naca4CamberFields[T Float] struct{ Yc, Slope Field[T] }

func naca4CamberParts[T Float](values, stdDevs []T, corr [][]float64, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"m", "p", "x"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := Naca4Camber(values[0], values[1], values[2])
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	dm, dp, dx := dvar(3, 0, v[0]), dvar(3, 1, v[1]), dvar(3, 2, v[2])
	a := v[2] < v[1]
	at := dvar(3, 1, v[1])
	side := func(s bool) Side {
		return Side{Grads: gradsOf(3, camSideSlice(s, dm, dp, dx)...), AtSeam: valsOf(camSideSlice(s, dm, dp, at)...)}
	}
	sm := &seamX{input: "x", dist: v[2] - v[1], grad: []float64{0, -1, 1}, reason: "jump at the seam x = p", other: side(!a)}
	in := &Inputs{
		Names: names, Values: v, StdDevs: toF64s(stdDevs),
		Ranges: []Range{rg(0, 0.5, false), rg(0, 1, false), rg(0, 1, false)},
	}
	p, e := partsOf(y[:], side(a), sm, in, c, strict)
	return p, e, nil
}

// Naca4CamberPropagate gives [yc, slope] with standard deviations and gradients [d/dm, d/dp, d/dx].
func Naca4CamberPropagate[T Float](values, stdDevs []T, corr [][]float64) ([]Propagated[T], error) {
	p, e, err := naca4CamberParts(values, stdDevs, corr, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// Naca4CamberU gives yc and the slope for a measured m, p and x.
func Naca4CamberU[T Float](m, p, x Measured[T]) (Naca4CamberFields[T], error) {
	parts, errs, err := naca4CamberParts([]T{m.Value, p.Value, x.Value}, []T{m.StdDev, p.StdDev, x.StdDev}, nil, false)
	if err != nil {
		return Naca4CamberFields[T]{}, err
	}
	f, err := Fields(parts, errs)
	if err != nil {
		return Naca4CamberFields[T]{}, err
	}
	return Naca4CamberFields[T]{f[0], f[1]}, nil
}

// Naca4SurfaceFields are the outputs of Naca4SurfaceU.
type Naca4SurfaceFields[T Float] struct{ Xu, Yu, Xl, Yl Field[T] }

func surfSideSlice(a bool, d []dual, a4 float64) []dual {
	cs := camSide(a, d[0], d[1], d[3])
	r := surfaceD(thickD(d[2], d[3], a4), cs[0], cs[1], d[3])
	return r[:]
}

func naca4SurfaceParts[T Float](values, stdDevs []T, corr [][]float64, te TrailingEdge, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"m", "p", "t", "x"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := Naca4Surface(values[0], values[1], values[2], values[3], te)
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	d := []dual{dvar(4, 0, v[0]), dvar(4, 1, v[1]), dvar(4, 2, v[2]), dvar(4, 3, v[3])}
	at := []dual{d[0], d[1], d[2], dvar(4, 1, v[1])}
	a4 := a4Of(te)
	a := v[3] < v[1]
	side := func(s bool) Side {
		return Side{Grads: gradsOf(4, surfSideSlice(s, d, a4)...), AtSeam: valsOf(surfSideSlice(s, at, a4)...)}
	}
	sm := &seamX{input: "x", dist: v[3] - v[1], grad: []float64{0, -1, 0, 1}, reason: "jump at the seam x = p", other: side(!a)}
	in := &Inputs{
		Names: names, Values: v, StdDevs: toF64s(stdDevs),
		Ranges: []Range{rg(0, 0.5, false), rg(0, 1, false), rg(0, 1, true), rg(0, 1, false)},
	}
	p, e := partsOf(y[:], side(a), sm, in, c, strict)
	return p, e, nil
}

// Naca4SurfacePropagate gives [xu, yu, xl, yl] with standard deviations and gradients
// [d/dm, d/dp, d/dt, d/dx].
func Naca4SurfacePropagate[T Float](values, stdDevs []T, corr [][]float64, te TrailingEdge) ([]Propagated[T], error) {
	p, e, err := naca4SurfaceParts(values, stdDevs, corr, te, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// Naca4SurfaceU gives the surface point for a measured m, p, t and x.
func Naca4SurfaceU[T Float](m, p, t, x Measured[T], te TrailingEdge) (Naca4SurfaceFields[T], error) {
	parts, errs, err := naca4SurfaceParts([]T{m.Value, p.Value, t.Value, x.Value},
		[]T{m.StdDev, p.StdDev, t.StdDev, x.StdDev}, nil, te, false)
	if err != nil {
		return Naca4SurfaceFields[T]{}, err
	}
	f, err := Fields(parts, errs)
	if err != nil {
		return Naca4SurfaceFields[T]{}, err
	}
	return Naca4SurfaceFields[T]{f[0], f[1], f[2], f[3]}, nil
}

// Naca4ThicknessMaxFields are the outputs of Naca4ThicknessMaxU.
type Naca4ThicknessMaxFields[T Float] struct{ X, Y Field[T] }

func naca4MaxParts[T Float](values, stdDevs []T, te TrailingEdge, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"t"}
	if _, err := prelude(names, values, stdDevs, nil); err != nil {
		return nil, nil, err
	}
	y, err := Naca4ThicknessMax(values[0], te)
	if err != nil {
		return nil, nil, err
	}
	tv := float64(values[0])
	xs := float64(y[0])
	// The place is the root of an equation without t, so only the explicit slope in t is left.
	dy := thickD(dvar(1, 0, tv), dc(xs), a4Of(te))
	side := Side{Grads: [][]float64{{0}, gradsOf(1, dy)[0]}, AtSeam: []float64{0, 0}}
	in := &Inputs{Names: names, Values: []float64{tv}, StdDevs: toF64s(stdDevs), Ranges: []Range{rg(0, 1, true)}}
	p, e := partsOf(y[:], side, nil, in, [][]float64{{1}}, strict)
	return p, e, nil
}

// Naca4ThicknessMaxPropagate gives [x, y] of the thickness maximum with standard deviations and
// gradients [d/dt].
func Naca4ThicknessMaxPropagate[T Float](values, stdDevs []T, te TrailingEdge) ([]Propagated[T], error) {
	p, e, err := naca4MaxParts(values, stdDevs, te, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// Naca4ThicknessMaxU gives the place and the half thickness of the maximum for a measured t.
func Naca4ThicknessMaxU[T Float](t Measured[T], te TrailingEdge) (Naca4ThicknessMaxFields[T], error) {
	parts, errs, err := naca4MaxParts([]T{t.Value}, []T{t.StdDev}, te, false)
	if err != nil {
		return Naca4ThicknessMaxFields[T]{}, err
	}
	f, err := Fields(parts, errs)
	if err != nil {
		return Naca4ThicknessMaxFields[T]{}, err
	}
	return Naca4ThicknessMaxFields[T]{f[0], f[1]}, nil
}

// EllipticWingFields are the outputs of EllipticWingU.
type EllipticWingFields[T Float] struct{ Cl, Cdi Field[T] }

// EllipticWingPropagate gives [CL, CDi] with standard deviations and gradients
// [d/d aspect_ratio, d/d a0, d/d alpha].
func EllipticWingPropagate[T Float](values, stdDevs []T, corr [][]float64) ([]Propagated[T], error) {
	names := []string{"aspect_ratio", "a0", "alpha"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, err
	}
	y, err := EllipticWing(values[0], values[1], values[2])
	if err != nil {
		return nil, err
	}
	v := toF64s(values)
	ar, a0, alpha := v[0], v[1], v[2]
	pa := math.Pi * ar
	d := 1.0 + a0/pa
	cl := a0 * alpha / d
	clR := a0 * a0 * alpha / (math.Pi * ar * ar * d * d)
	clA := alpha / (d * d)
	clAl := a0 / d
	cdiOf := func(dcl float64) float64 { return 2.0 * cl * dcl / pa }
	in := &Inputs{
		Names: names, Values: v, StdDevs: toF64s(stdDevs),
		Ranges: []Range{rg(0, posInf, true), rg(0, posInf, true), rg(negInf, posInf, false)},
	}
	g1, err := assemble(y[0], []float64{clR, clA, clAl}, in, c, true)
	if err != nil {
		return nil, err
	}
	g2, err := assemble(y[1], []float64{cdiOf(clR) - cl*cl/(pa*ar), cdiOf(clA), cdiOf(clAl)}, in, c, true)
	if err != nil {
		return nil, err
	}
	return []Propagated[T]{g1, g2}, nil
}

// EllipticWingU gives [CL, CDi] for a measured aspect ratio, a0 and alpha.
func EllipticWingU[T Float](aspectRatio, a0, alpha Measured[T]) (EllipticWingFields[T], error) {
	p, err := EllipticWingPropagate([]T{aspectRatio.Value, a0.Value, alpha.Value},
		[]T{aspectRatio.StdDev, a0.StdDev, alpha.StdDev}, nil)
	if err != nil {
		return EllipticWingFields[T]{}, err
	}
	return EllipticWingFields[T]{Field[T]{Uncertain: p[0].Output}, Field[T]{Uncertain: p[1].Output}}, nil
}
