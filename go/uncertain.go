package aerobasic

import (
	"errors"
	"math"
	"strconv"
)

// Measured is a number with a standard deviation (in the unit of the value).
type Measured[T Float] struct {
	Value  T
	StdDev T
}

// NewMeasured gives a measured number; it fails when stdDev is negative, infinite or NaN.
func NewMeasured[T Float](value, stdDev T) (Measured[T], error) {
	if !validStdDev(float64(stdDev)) {
		return Measured[T]{}, &BadStdDevError{}
	}
	return Measured[T]{Value: value, StdDev: stdDev}, nil
}

// Exact gives a number with no uncertainty.
func Exact[T Float](value T) Measured[T] { return Measured[T]{Value: value} }

func validStdDev(s float64) bool { return !math.IsNaN(s) && !math.IsInf(s, 0) && s >= 0 }

// Sentinels of the uncertain errors, for errors.Is.
var (
	ErrBadStdDev      = errors.New("bad standard deviation")
	ErrBadCorrelation = errors.New("bad correlation matrix")
	ErrUnavailable    = errors.New("unavailable")
)

// BadStdDevError says that a standard deviation is negative, infinite or NaN; Input names it.
type BadStdDevError struct{ Input string }

// Error gives the text.
func (e *BadStdDevError) Error() string {
	if e.Input == "" {
		return "std_dev is negative, infinite or NaN"
	}
	return "std_dev of input `" + e.Input + "` is negative, infinite or NaN"
}

// Is reports whether target is ErrBadStdDev.
func (e *BadStdDevError) Is(target error) bool { return target == ErrBadStdDev }

// BadCorrelationError says that the correlation matrix is not valid.
type BadCorrelationError struct{ Reason string }

// Error gives the text.
func (e *BadCorrelationError) Error() string { return "correlation matrix " + e.Reason }

// Is reports whether target is ErrBadCorrelation.
func (e *BadCorrelationError) Is(target error) bool { return target == ErrBadCorrelation }

// UnavailableError says that an output has no correct standard deviation.
type UnavailableError struct{ Reason string }

// Error gives the text.
func (e *UnavailableError) Error() string { return "unavailable: " + e.Reason }

// Is reports whether target is ErrUnavailable.
func (e *UnavailableError) Is(target error) bool { return target == ErrUnavailable }

// Warning names the input that causes a near_limit warning.
type Warning struct{ Input string }

// String gives "near_limit: <input>".
func (w Warning) String() string { return "near_limit: " + w.Input }

// Uncertain is a result with its standard deviation and an optional warning.
type Uncertain[T Float] struct {
	Value   T
	StdDev  T
	Warning *Warning
}

// String gives "v +/- s" and the warning when there is one.
func (u Uncertain[T]) String() string {
	s := strconv.FormatFloat(float64(u.Value), 'g', -1, 64) + " +/- " +
		strconv.FormatFloat(float64(u.StdDev), 'g', -1, 64)
	if u.Warning != nil {
		s += " (warning: " + u.Warning.String() + ")"
	}
	return s
}

// Field is one output of a function with more outputs. When Err is not nil the output is
// unavailable: Value and StdDev are NaN.
type Field[T Float] struct {
	Uncertain[T]
	Err error
}

// Propagated is one output with its full gradient (also for an exact input).
type Propagated[T Float] struct {
	Output   Uncertain[T]
	Gradient []T
}

// Range is the range of an input.
type Range struct {
	Lo, Hi float64
	LoOpen bool
}

// Inputs are the inputs of one call: names, values, standard deviations and ranges.
type Inputs struct {
	Names   []string
	Values  []float64
	StdDevs []float64
	Ranges  []Range
}

// Side holds, for one branch of the formula, the gradient of each output and the output values
// at the seam point.
type Side struct {
	Grads  [][]float64
	AtSeam []float64
}

// Seam is a formula seam: the warned input, the signed distance of the nominal point to the
// seam, the gradient of that distance and the reason given when the seam is a jump.
type Seam struct {
	Input  string
	Dist   float64
	Grad   []float64
	Reason string
}

// CheckInputs validates the standard deviations and the ranges of the nominal values.
// A standard deviation error names the input; a value outside its range gives the plain error.
func (in *Inputs) CheckInputs() error {
	for i, s := range in.StdDevs {
		if !validStdDev(s) {
			return &BadStdDevError{Input: in.Names[i]}
		}
	}
	for i, v := range in.Values {
		r := in.Ranges[i]
		if err := checkFinite(in.Names[i], v); err != nil {
			return err
		}
		if v < r.Lo || (r.LoOpen && v <= r.Lo) || v > r.Hi {
			return &InvalidInputError{Name: in.Names[i], Reason: "is outside its stated range"}
		}
	}
	return nil
}

// Correlation checks a correlation matrix (nil means identity): unit diagonal, symmetric,
// positive semidefinite.
func Correlation(n int, r [][]float64) ([][]float64, error) {
	m := make([][]float64, n)
	for i := range m {
		m[i] = make([]float64, n)
		m[i][i] = 1
	}
	if r == nil {
		return m, nil
	}
	if len(r) != n {
		return nil, &BadCorrelationError{Reason: "has the wrong size"}
	}
	for i := range r {
		if len(r[i]) != n {
			return nil, &BadCorrelationError{Reason: "has the wrong size"}
		}
		copy(m[i], r[i])
	}
	for i := 0; i < n; i++ {
		if math.Abs(m[i][i]-1) > 1e-12 {
			return nil, &BadCorrelationError{Reason: "has a diagonal other than 1"}
		}
		for j := 0; j < i; j++ {
			a, b := m[i][j], m[j][i]
			if math.IsNaN(a) || math.IsNaN(b) || math.Abs(a-b) > 1e-12 || math.Abs(a) > 1+1e-12 {
				return nil, &BadCorrelationError{Reason: "is not symmetric"}
			}
		}
	}
	if !semidefinite(m) {
		return nil, &BadCorrelationError{Reason: "is not positive semidefinite"}
	}
	return m, nil
}

// semidefinite runs a Cholesky factorisation with a small tolerance.
func semidefinite(m [][]float64) bool {
	n := len(m)
	l := make([][]float64, n)
	for i := range l {
		l[i] = make([]float64, n)
	}
	for i := 0; i < n; i++ {
		for j := 0; j <= i; j++ {
			s := m[i][j]
			for k := 0; k < j; k++ {
				s -= l[i][k] * l[j][k]
			}
			if i == j {
				if s < -1e-10 {
					return false
				}
				if s > 0 {
					l[i][j] = math.Sqrt(s)
				}
			} else if d := l[j][j]; d > 1e-12 {
				l[i][j] = s / d
			} else if math.Abs(s) > 1e-10 {
				return false
			}
		}
	}
	return true
}

// StdDevOfOutput gives sqrt(sum g[i] g[j] u[i] u[j] r[i][j]). An exact input adds nothing.
// strict gives an error for any gradient entry that is not finite; otherwise only an input
// with a standard deviation above 0 does.
func StdDevOfOutput(g []float64, in *Inputs, corr [][]float64, strict bool) (float64, error) {
	for i, gi := range g {
		if (math.IsNaN(gi) || math.IsInf(gi, 0)) && (strict || in.StdDevs[i] > 0) {
			return 0, &UnavailableError{Reason: "no finite slope for input " + in.Names[i]}
		}
	}
	v := 0.0
	for i, gi := range g {
		for j, gj := range g {
			if in.StdDevs[i] > 0 && in.StdDevs[j] > 0 {
				v += gi * gj * in.StdDevs[i] * in.StdDevs[j] * corr[i][j]
			}
		}
	}
	sd := 0.0
	if v > 0 {
		sd = math.Sqrt(v)
	}
	if math.IsNaN(sd) || math.IsInf(sd, 0) {
		return 0, &UnavailableError{Reason: "standard deviation is not finite"}
	}
	return sd, nil
}

// NearLimit gives the warning of the first input whose 2-standard-deviation interval leaves
// its range, or nil.
func NearLimit(in *Inputs) *Warning {
	for i, v := range in.Values {
		u, r := in.StdDevs[i], in.Ranges[i]
		a, b := v-2*u, v+2*u
		if u > 0 && (a < r.Lo || (r.LoOpen && a <= r.Lo) || b > r.Hi) {
			return &Warning{Input: in.Names[i]}
		}
	}
	return nil
}

func assemble[T Float](value T, g []float64, in *Inputs, corr [][]float64, strict bool) (Propagated[T], error) {
	sd, err := StdDevOfOutput(g, in, corr, strict)
	if err != nil {
		return Propagated[T]{}, err
	}
	out := make([]T, len(g))
	for i, v := range g {
		out[i] = T(v)
	}
	return Propagated[T]{Output: Uncertain[T]{Value: value, StdDev: T(sd), Warning: NearLimit(in)}, Gradient: out}, nil
}

// Propagate gives one output with its full gradient and no seam (every gradient entry must be
// finite). corr nil means identity.
func Propagate[T Float](value T, grad []float64, in *Inputs, corr [][]float64) (Propagated[T], error) {
	if err := in.CheckInputs(); err != nil {
		return Propagated[T]{}, err
	}
	c, err := Correlation(len(in.Values), corr)
	if err != nil {
		return Propagated[T]{}, err
	}
	return assemble(value, grad, in, c, true)
}

// PropagateParts gives the outputs of a call with seams. sides[0] is the nominal side; every
// other entry is one complete combination of the other sides of the near seams (all 2^m - 1 of
// them for m seams). A seam is near when its distance is within 2 standard deviations of its
// own gradient. When a seam is near, the side with the largest standard deviation u gives the
// gradient, scaled by (u+s)/u (u > 0), s being the largest output step between the nominal
// side and any other side; a step above 0.01 u makes the output unavailable (its error is an
// UnavailableError in the second result).
func PropagateParts[T Float](values []T, sides []Side, seams []Seam, in *Inputs, corr [][]float64) ([]Propagated[T], []error, error) {
	if err := in.CheckInputs(); err != nil {
		return nil, nil, err
	}
	c, err := Correlation(len(in.Values), corr)
	if err != nil {
		return nil, nil, err
	}
	var near []Seam
	for _, s := range seams {
		if sd, e := StdDevOfOutput(s.Grad, in, c, false); e == nil && sd > 0 && math.Abs(s.Dist) <= 2*sd {
			near = append(near, s)
		}
	}
	res := make([]Propagated[T], len(values))
	errs := make([]error, len(values))
	for k, val := range values {
		res[k], errs[k] = oneOutput(k, val, sides, near, in, c)
	}
	return res, errs, nil
}

func oneOutput[T Float](k int, val T, sides []Side, near []Seam, in *Inputs, c [][]float64) (Propagated[T], error) {
	if len(sides) == 0 || k >= len(sides[0].Grads) || k >= len(sides[0].AtSeam) {
		return Propagated[T]{}, &UnavailableError{Reason: "no output"}
	}
	g := sides[0].Grads[k]
	var warn *Warning
	if len(near) > 0 {
		u, pick := -1.0, g
		step, big := 0.0, 0.0
		at := sides[0].AtSeam[k]
		for si, s := range sides {
			if k >= len(s.Grads) || k >= len(s.AtSeam) {
				return Propagated[T]{}, &UnavailableError{Reason: "no output"}
			}
			us, err := StdDevOfOutput(s.Grads[k], in, c, false)
			if err != nil {
				return Propagated[T]{}, err
			}
			if us > u {
				u, pick = us, s.Grads[k]
			}
			if si > 0 {
				step = math.Max(step, math.Abs(at-s.AtSeam[k]))
			}
			big = math.Max(big, math.Abs(s.AtSeam[k]))
		}
		if step > 0.01*u+1e-12*big {
			return Propagated[T]{}, &UnavailableError{Reason: near[0].Reason}
		}
		g = pick
		if u > 0 {
			sc := make([]float64, len(pick))
			for i, v := range pick {
				sc[i] = v * ((u + step) / u)
			}
			g = sc
		}
		warn = &Warning{Input: near[0].Input}
	}
	p, err := assemble(val, g, in, c, false)
	if err != nil {
		return p, err
	}
	if p.Output.Warning == nil {
		p.Output.Warning = warn
	}
	return p, nil
}

// Fields turns the parts into fields: an unavailable output has NaN and its Err. A single
// unavailable output, or no usable output, gives an error; any other error is returned as is.
func Fields[T Float](parts []Propagated[T], errs []error) ([]Field[T], error) {
	out := make([]Field[T], len(parts))
	left := 0
	var first error
	for i, e := range errs {
		switch {
		case e == nil:
			out[i] = Field[T]{Uncertain: parts[i].Output}
			left++
		case errors.Is(e, ErrUnavailable):
			if first == nil {
				first = e
			}
			nan := T(math.NaN())
			out[i] = Field[T]{Uncertain: Uncertain[T]{Value: nan, StdDev: nan}, Err: e}
		default:
			return nil, e
		}
	}
	if left == 0 || (len(parts) == 1 && first != nil) {
		if first == nil {
			first = &UnavailableError{Reason: "no output"}
		}
		return nil, first
	}
	return out, nil
}
