package aerobasic

import "math"

func circleD(mux, muy, theta dual) (point [2]dual, radius dual) {
	// point is the point of the circle at angle theta and radius is the circle radius.
	r := dhypot(mux.add(dc(1)), muy)
	return [2]dual{r.mul(theta.cos()).sub(mux), muy.add(r.mul(theta.sin()))}, r
}

func mapD(xi, eta dual) [2]dual {
	d := xi.mul(xi).add(eta.mul(eta))
	return [2]dual{xi.add(xi.div(d)), eta.sub(eta.div(d))}
}

func joukowskiRanges() []Range {
	return []Range{rg(0, 0.5, false), rg(0, 0.5, false), rg(negInf, posInf, false)}
}

// JoukowskiPointFields are the outputs of JoukowskiPointU.
type JoukowskiPointFields[T Float] struct{ X, Y Field[T] }

func joukowskiPointParts[T Float](values, stdDevs []T, corr [][]float64, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"mux", "muy", "theta"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := JoukowskiPoint(values[0], values[1], values[2])
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	z, _ := circleD(dvar(3, 0, v[0]), dvar(3, 1, v[1]), dvar(3, 2, v[2]))
	m := mapD(z[0], z[1])
	side := Side{Grads: gradsOf(3, m[0], m[1]), AtSeam: []float64{0, 0}}
	in := &Inputs{Names: names, Values: v, StdDevs: toF64s(stdDevs), Ranges: joukowskiRanges()}
	p, e := partsOf(y[:], side, nil, in, c, strict)
	return p, e, nil
}

// JoukowskiPointPropagate gives [x, y] with standard deviations and gradients [d/dmux, d/dmuy, d/dtheta].
func JoukowskiPointPropagate[T Float](values, stdDevs []T, corr [][]float64) ([]Propagated[T], error) {
	p, e, err := joukowskiPointParts(values, stdDevs, corr, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// JoukowskiPointU gives the surface point for a measured mux, muy and theta.
func JoukowskiPointU[T Float](mux, muy, theta Measured[T]) (JoukowskiPointFields[T], error) {
	p, e, err := joukowskiPointParts([]T{mux.Value, muy.Value, theta.Value}, []T{mux.StdDev, muy.StdDev, theta.StdDev}, nil, false)
	if err != nil {
		return JoukowskiPointFields[T]{}, err
	}
	f, err := Fields(p, e)
	if err != nil {
		return JoukowskiPointFields[T]{}, err
	}
	return JoukowskiPointFields[T]{f[0], f[1]}, nil
}

// JoukowskiLiftFields are the outputs of JoukowskiLiftU.
type JoukowskiLiftFields[T Float] struct{ Cl, Chord, Gamma Field[T] }

func joukowskiLiftParts[T Float](values, stdDevs []T, corr [][]float64, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"mux", "muy", "alpha"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := JoukowskiLift(values[0], values[1], values[2])
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	dmx, dmy, da := dvar(3, 0, v[0]), dvar(3, 1, v[1]), dvar(3, 2, v[2])
	_, radius := circleD(dmx, dmy, dc(0))
	beta := dmy.atan2(dmx.add(dc(1)))
	gamma := radius.mul(da.add(beta).sin()).k(4.0 * math.Pi)
	rv := radius.v
	th, err := bisect(func(t float64) float64 { return dxdTheta(v[0], v[1], rv, t) }, math.Pi/2, 3*(math.Pi/2))
	if err != nil {
		return nil, nil, err
	}
	z, _ := circleD(dmx, dmy, dc(th))
	chord := dc(2).sub(mapD(z[0], z[1])[0])
	cl := gamma.add(gamma).div(chord)
	d := []dual{cl, chord, gamma}
	side := Side{Grads: gradsOf(3, d...), AtSeam: valsOf(d...)}
	in := &Inputs{Names: names, Values: v, StdDevs: toF64s(stdDevs), Ranges: joukowskiRanges()}
	p, e := partsOf(y[:], side, nil, in, c, strict)
	return p, e, nil
}

// JoukowskiLiftPropagate gives [cl, chord, gamma] with standard deviations and gradients
// [d/dmux, d/dmuy, d/dalpha].
func JoukowskiLiftPropagate[T Float](values, stdDevs []T, corr [][]float64) ([]Propagated[T], error) {
	p, e, err := joukowskiLiftParts(values, stdDevs, corr, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// JoukowskiLiftU gives [cl, chord, gamma] for a measured mux, muy and alpha.
func JoukowskiLiftU[T Float](mux, muy, alpha Measured[T]) (JoukowskiLiftFields[T], error) {
	p, e, err := joukowskiLiftParts([]T{mux.Value, muy.Value, alpha.Value}, []T{mux.StdDev, muy.StdDev, alpha.StdDev}, nil, false)
	if err != nil {
		return JoukowskiLiftFields[T]{}, err
	}
	f, err := Fields(p, e)
	if err != nil {
		return JoukowskiLiftFields[T]{}, err
	}
	return JoukowskiLiftFields[T]{f[0], f[1], f[2]}, nil
}

func joukowskiCpParts[T Float](values, stdDevs []T, corr [][]float64, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"mux", "muy", "alpha", "theta"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := JoukowskiCp(values[0], values[1], values[2], values[3])
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	dmx, dmy := dvar(4, 0, v[0]), dvar(4, 1, v[1])
	da, dt := dvar(4, 2, v[2]), dvar(4, 3, v[3])
	z, _ := circleD(dmx, dmy, dt)
	xi, eta := z[0], z[1]
	beta := dmy.atan2(dmx.add(dc(1)))
	q := dt.sub(da).sin().add(da.add(beta).sin()).k(2.0)
	xx, ee := xi.mul(xi), eta.mul(eta)
	dd := dhypot(xx.sub(ee).sub(dc(1)), xi.mul(eta).k(2.0)).div(xx.add(ee))
	vel := q.div(dd)
	cp := dc(1).sub(vel.mul(vel))
	grads := gradsOf(4, cp)
	side := Side{Grads: grads, AtSeam: []float64{0}}
	// The trailing edge theta = -beta (modulo 2 pi): no single slope.
	twoPi := 2.0 * math.Pi
	raw := v[3] + beta.v
	dist := raw - twoPi*math.Round(raw/twoPi)
	sm := &seamX{
		input: "theta", dist: dist, grad: []float64{beta.g[0], beta.g[1], 0, 1},
		reason: "no single slope near the trailing edge theta = -beta",
		other:  Side{Grads: grads, AtSeam: []float64{posInf}},
	}
	in := &Inputs{
		Names: names, Values: v, StdDevs: toF64s(stdDevs),
		Ranges: []Range{rg(0, 0.5, false), rg(0, 0.5, false), rg(negInf, posInf, false), rg(negInf, posInf, false)},
	}
	p, e := partsOf([]T{y}, side, sm, in, c, strict)
	return p, e, nil
}

// JoukowskiCpPropagate gives cp with its standard deviation and gradient
// [d/dmux, d/dmuy, d/dalpha, d/dtheta].
func JoukowskiCpPropagate[T Float](values, stdDevs []T, corr [][]float64) (Propagated[T], error) {
	p, e, err := joukowskiCpParts(values, stdDevs, corr, true)
	if err != nil {
		return Propagated[T]{}, err
	}
	return onlyOf(p, e)
}

// JoukowskiCpU gives cp for a measured mux, muy, alpha and theta.
func JoukowskiCpU[T Float](mux, muy, alpha, theta Measured[T]) (Uncertain[T], error) {
	p, e, err := joukowskiCpParts([]T{mux.Value, muy.Value, alpha.Value, theta.Value},
		[]T{mux.StdDev, muy.StdDev, alpha.StdDev, theta.StdDev}, nil, false)
	if err != nil {
		return Uncertain[T]{}, err
	}
	if e[0] != nil {
		return Uncertain[T]{}, e[0]
	}
	return p[0].Output, nil
}
