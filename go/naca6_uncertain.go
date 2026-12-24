package aerobasic

import "math"

func naca6TLnT(t float64) float64 {
	if t == 0 {
		return 0
	}
	return t * math.Log(t)
}

func naca6TLnAbs(t float64) float64 {
	if t == 0 {
		return 0
	}
	return t * math.Log(math.Abs(t))
}

func naca6LnAbs(t float64) float64 {
	if t == 0 {
		return negInf
	}
	return math.Log(math.Abs(t))
}

// naca6GHWithSlopes gives [g, h] and their derivatives in a.
func naca6GHWithSlopes(a float64) (gh, slopes [2]float64) {
	oma := 1.0 - a
	lnA := 0.0
	if a != 0 {
		lnA = math.Log(a)
	}
	t := a * a * (0.5*lnA - 0.25)
	dt := a * lnA
	g := -(t + 0.25) / oma
	dg := -dt/oma - (t+0.25)/(oma*oma)
	lnOma := math.Log(oma)
	h := 0.5*oma*lnOma - 0.25*oma + g
	dh := -0.5*lnOma - 0.25 + dg
	return [2]float64{g, h}, [2]float64{dg, dh}
}

func finiteOrInf(g []float64) []float64 {
	for i, e := range g {
		if math.IsNaN(e) || math.IsInf(e, 0) {
			g[i] = posInf
		}
	}
	return g
}

// Naca6GHFields are the outputs of Naca6MeanLineGHU.
type Naca6GHFields[T Float] struct{ G, H Field[T] }

// Naca6MeanLineGHPropagate gives [g, h] with standard deviations and gradients [d/da].
func Naca6MeanLineGHPropagate[T Float](values, stdDevs []T, corr [][]float64) ([]Propagated[T], error) {
	names := []string{"a"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, err
	}
	y, err := Naca6MeanLineGH(values[0])
	if err != nil {
		return nil, err
	}
	_, d := naca6GHWithSlopes(float64(values[0]))
	in := &Inputs{Names: names, Values: toF64s(values), StdDevs: toF64s(stdDevs), Ranges: []Range{rg(0, 1, false)}}
	g, err := assemble(y[0], []float64{d[0]}, in, c, true)
	if err != nil {
		return nil, err
	}
	h, err := assemble(y[1], []float64{d[1]}, in, c, true)
	if err != nil {
		return nil, err
	}
	return []Propagated[T]{g, h}, nil
}

// Naca6MeanLineGHU gives [g, h] for a measured a.
func Naca6MeanLineGHU[T Float](a Measured[T]) (Naca6GHFields[T], error) {
	p, err := Naca6MeanLineGHPropagate([]T{a.Value}, []T{a.StdDev}, nil)
	if err != nil {
		return Naca6GHFields[T]{}, err
	}
	return Naca6GHFields[T]{Field[T]{Uncertain: p[0].Output}, Field[T]{Uncertain: p[1].Output}}, nil
}

func naca6Gradients(a, cl, x float64) (gradY, gradSlope []float64) {
	gh, dgh := naca6GHWithSlopes(a)
	g, h, dg, dh := gh[0], gh[1], dgh[0], dgh[1]
	oma, omx, ax := 1.0-a, 1.0-x, a-x
	s := cl / (2.0 * math.Pi * (a + 1.0))
	ds := -s / (a + 1.0)
	aln := naca6TLnAbs(ax)
	oln := naca6TLnT(omx)
	n := 0.5*ax*aln - 0.5*omx*oln + 0.25*omx*omx - 0.25*ax*ax
	y := n/oma - naca6TLnT(x) + g - h*x
	b := (oln-aln)/oma - math.Log(x) - 1.0 - h
	slope := s * b
	yc := s * y
	dycDa := ds*y + s*(aln/oma+n/(oma*oma)+dg-dh*x)
	lnOmx := negInf
	if omx != 0 {
		lnOmx = math.Log(omx)
	}
	dslWrtX := s * ((naca6LnAbs(ax)-lnOmx)/oma - 1.0/x)
	dbDa := -(naca6LnAbs(ax)+1.0)/oma + (oln-aln)/(oma*oma) - dh
	dslWrtA := ds*b + s*dbDa
	return finiteOrInf([]float64{dycDa, yc / cl, slope}), finiteOrInf([]float64{dslWrtA, slope / cl, dslWrtX})
}

// Naca6MeanLineFields are the outputs of Naca6MeanLineU.
type Naca6MeanLineFields[T Float] struct{ Yc, Slope Field[T] }

func naca6MeanLineParts[T Float](values, stdDevs []T, corr [][]float64, strict bool) ([]Propagated[T], []error, error) {
	names := []string{"a", "design_cl", "x"}
	c, err := prelude(names, values, stdDevs, corr)
	if err != nil {
		return nil, nil, err
	}
	y, err := Naca6MeanLine(values[0], values[1], values[2])
	if err != nil {
		return nil, nil, err
	}
	v := toF64s(values)
	u := toF64s(stdDevs)
	gYc, gSlope := naca6Gradients(v[0], v[1], v[2])
	in := &Inputs{
		Names: names, Values: v, StdDevs: u,
		Ranges: []Range{rg(0, 1, false), rg(0, 2, true), rg(0, 1, true)},
	}
	// The slope has an infinite derivative at x = a: near that place no correct standard
	// deviation exists.
	nearSeam := (u[0] > 0 || u[2] > 0) && math.Abs(v[2]-v[0]) <= 2.0*(u[0]+u[2])
	parts := make([]Propagated[T], 2)
	errs := make([]error, 2)
	parts[0], errs[0] = assemble(y[0], gYc, in, c, strict)
	if nearSeam {
		errs[1] = unavailableOut("no finite slope for input x near x = a")
	} else {
		parts[1], errs[1] = assemble(y[1], gSlope, in, c, strict)
	}
	return parts, errs, nil
}

// Naca6MeanLinePropagate gives [yc, slope] with standard deviations and gradients
// [d/da, d/d design_cl, d/dx].
func Naca6MeanLinePropagate[T Float](values, stdDevs []T, corr [][]float64) ([]Propagated[T], error) {
	p, e, err := naca6MeanLineParts(values, stdDevs, corr, true)
	if err != nil {
		return nil, err
	}
	return allOf(p, e)
}

// Naca6MeanLineU gives [yc, slope] for a measured a, design_cl and x. The slope is unavailable
// near x = a.
func Naca6MeanLineU[T Float](a, designCl, x Measured[T]) (Naca6MeanLineFields[T], error) {
	parts, e, err := naca6MeanLineParts([]T{a.Value, designCl.Value, x.Value}, []T{a.StdDev, designCl.StdDev, x.StdDev}, nil, false)
	if err != nil {
		return Naca6MeanLineFields[T]{}, err
	}
	f, err := Fields(parts, e)
	if err != nil {
		return Naca6MeanLineFields[T]{}, err
	}
	return Naca6MeanLineFields[T]{f[0], f[1]}, nil
}
