package aerobasic

import "math"

// dual is a value with its partial derivatives (forward mode). A nil gradient is a constant.
type dual struct {
	v float64
	g []float64
}

const bigSlope = 1e300

func dc(v float64) dual { return dual{v: v} }

func dvar(n, k int, v float64) dual {
	g := make([]float64, n)
	g[k] = 1
	return dual{v: v, g: g}
}

func gAt(a dual, i int) float64 {
	if i < len(a.g) {
		return a.g[i]
	}
	return 0
}

func glen(a, b dual) int { return max(len(a.g), len(b.g)) }

func (a dual) chain(f0, f1 float64) dual {
	g := make([]float64, len(a.g))
	for i, e := range a.g {
		g[i] = e * f1
	}
	return dual{v: f0, g: g}
}

func (a dual) add(b dual) dual {
	g := make([]float64, glen(a, b))
	for i := range g {
		g[i] = gAt(a, i) + gAt(b, i)
	}
	return dual{v: a.v + b.v, g: g}
}

func (a dual) sub(b dual) dual {
	g := make([]float64, glen(a, b))
	for i := range g {
		g[i] = gAt(a, i) - gAt(b, i)
	}
	return dual{v: a.v - b.v, g: g}
}

func (a dual) neg() dual { return dc(0).sub(a) }

func (a dual) mul(b dual) dual {
	g := make([]float64, glen(a, b))
	for i := range g {
		g[i] = gAt(a, i)*b.v + a.v*gAt(b, i)
	}
	return dual{v: a.v * b.v, g: g}
}

func (a dual) div(b dual) dual {
	g := make([]float64, glen(a, b))
	for i := range g {
		g[i] = (gAt(a, i)*b.v - a.v*gAt(b, i)) / (b.v * b.v)
	}
	return dual{v: a.v / b.v, g: g}
}

func (a dual) k(c float64) dual { return a.mul(dc(c)) }

func (a dual) sqrt() dual {
	r := math.Sqrt(a.v)
	return a.chain(r, 0.5/r)
}

func (a dual) sin() dual { return a.chain(math.Sin(a.v), math.Cos(a.v)) }
func (a dual) cos() dual { return a.chain(math.Cos(a.v), -math.Sin(a.v)) }

func (a dual) atan2(x dual) dual {
	d := a.v*a.v + x.v*x.v
	g := make([]float64, glen(a, x))
	for i := range g {
		g[i] = (x.v*gAt(a, i) - a.v*gAt(x, i)) / d
	}
	return dual{v: math.Atan2(a.v, x.v), g: g}
}

func dhypot(a, b dual) dual { return a.mul(a).add(b.mul(b)).sqrt() }

// gradsOf gives the gradients of n inputs for each dual; a huge slope is infinite.
func gradsOf(n int, ds ...dual) [][]float64 {
	out := make([][]float64, len(ds))
	for k, d := range ds {
		row := make([]float64, n)
		for i := range row {
			g := gAt(d, i)
			switch {
			case math.Abs(g) >= 1e150:
				row[i] = math.Copysign(math.Inf(1), g)
			case g == 0:
				row[i] = 0
			default:
				row[i] = g
			}
		}
		out[k] = row
	}
	return out
}

func valsOf(ds ...dual) []float64 {
	out := make([]float64, len(ds))
	for i, d := range ds {
		out[i] = d.v
	}
	return out
}

// seamX is one formula seam with the other side of it.
type seamX struct {
	input  string
	dist   float64
	grad   []float64
	reason string
	other  Side
}

// prelude checks the standard deviations and the correlation matrix before the plain call.
func prelude[T Float](names []string, values, stdDevs []T, corr [][]float64) ([][]float64, error) {
	if err := checkLens(len(names), values, stdDevs); err != nil {
		return nil, err
	}
	for i, s := range stdDevs {
		if !validStdDev(float64(s)) {
			return nil, &BadStdDevError{Input: names[i]}
		}
	}
	return Correlation(len(names), corr)
}

func unavailableOut(reason string) error { return &UnavailableError{Reason: reason} }

// partsOf gives each output with its error. It follows the rule of the Rust module: one seam, the
// nominal side and the other side.
func partsOf[T Float](values []T, nominal Side, sm *seamX, in *Inputs, corr [][]float64, strict bool) ([]Propagated[T], []error) {
	near := false
	if sm != nil {
		if sd, e := StdDevOfOutput(sm.grad, in, corr, false); e == nil && sd > 0 && math.Abs(sm.dist) <= 2*sd {
			near = true
		}
	}
	res := make([]Propagated[T], len(values))
	errs := make([]error, len(values))
	for k, val := range values {
		res[k], errs[k] = onePart(k, val, nominal, sm, near, in, corr, strict)
	}
	return res, errs
}

func onePart[T Float](k int, val T, nominal Side, sm *seamX, near bool, in *Inputs, corr [][]float64, strict bool) (Propagated[T], error) {
	if k >= len(nominal.Grads) || k >= len(nominal.AtSeam) {
		return Propagated[T]{}, unavailableOut("no output")
	}
	g, at := nominal.Grads[k], nominal.AtSeam[k]
	var warn *Warning
	if near {
		if k >= len(sm.other.Grads) || k >= len(sm.other.AtSeam) {
			return Propagated[T]{}, unavailableOut("no output")
		}
		go2, ao := sm.other.Grads[k], sm.other.AtSeam[k]
		ua, err := StdDevOfOutput(g, in, corr, false)
		if err != nil {
			return Propagated[T]{}, err
		}
		ub, err := StdDevOfOutput(go2, in, corr, false)
		if err != nil {
			return Propagated[T]{}, err
		}
		u := math.Max(ua, ub)
		step := math.Abs(at - ao)
		if step > 0.01*u+1e-12*math.Max(math.Abs(at), math.Abs(ao)) {
			return Propagated[T]{}, unavailableOut(sm.reason)
		}
		if u > 0 {
			pick := g
			if ub > ua {
				pick = go2
			}
			sc := make([]float64, len(pick))
			for i, v := range pick {
				sc[i] = v * ((u + step) / u)
			}
			g = sc
		}
		warn = &Warning{Input: sm.input}
	}
	p, err := assemble(val, g, in, corr, strict)
	if err != nil {
		return p, err
	}
	if p.Output.Warning == nil {
		p.Output.Warning = warn
	}
	return p, nil
}

// allOf gives every output of a Propagate call, or the first error.
func allOf[T Float](parts []Propagated[T], errs []error) ([]Propagated[T], error) {
	for _, e := range errs {
		if e != nil {
			return nil, e
		}
	}
	return parts, nil
}

// onlyOf gives the one output of a Propagate call.
func onlyOf[T Float](parts []Propagated[T], errs []error) (Propagated[T], error) {
	all, err := allOf(parts, errs)
	if err != nil {
		return Propagated[T]{}, err
	}
	return all[0], nil
}

func rg(lo, hi float64, loOpen bool) Range { return Range{Lo: lo, Hi: hi, LoOpen: loOpen} }

var (
	negInf = math.Inf(-1)
	posInf = math.Inf(1)
)

// fieldsOf turns Fields into a fixed number of outputs.
func fieldsOf[T Float](values []T, nominal Side, sm *seamX, in *Inputs, corr [][]float64) ([]Field[T], error) {
	parts, errs := partsOf(values, nominal, sm, in, corr, false)
	return Fields(parts, errs)
}
