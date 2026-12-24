package aerobasic

import "math"

// checkLens gives an error when the slices do not have n entries.
func checkLens[T Float](n int, values, stdDevs []T) error {
	if len(values) != n || len(stdDevs) != n {
		return &InvalidInputError{Name: "values", Reason: "must have one entry per input"}
	}
	return nil
}

func toF64s[T Float](v []T) []float64 {
	out := make([]float64, len(v))
	for i, x := range v {
		out[i] = float64(x)
	}
	return out
}

// seam1 is a formula seam of a one-input function: the seam position, the gradient of the
// other side, the output value of the nominal and the other side at the seam, and the reason
// given when the seam is a jump.
type seam1 struct {
	at, otherGrad, nomAt, otherAt float64
	reason                        string
}

// finish1 gives the result of a function with one input and one output.
func finish1[T Float](y T, name string, x, sd T, corr [][]float64, rng Range, grad float64, s *seam1) (Propagated[T], error) {
	in := &Inputs{Names: []string{name}, Values: []float64{float64(x)}, StdDevs: []float64{float64(sd)}, Ranges: []Range{rng}}
	if s == nil {
		return Propagate(y, []float64{grad}, in, corr)
	}
	sides := []Side{
		{Grads: [][]float64{{grad}}, AtSeam: []float64{s.nomAt}},
		{Grads: [][]float64{{s.otherGrad}}, AtSeam: []float64{s.otherAt}},
	}
	seams := []Seam{{Input: name, Dist: in.Values[0] - s.at, Grad: []float64{1}, Reason: s.reason}}
	res, errs, err := PropagateParts([]T{y}, sides, seams, in, corr)
	if err != nil {
		return Propagated[T]{}, err
	}
	return res[0], errs[0]
}

func one1[T Float](plain func(T) (T, error), name string, values, stdDevs []T, corr [][]float64, rng Range,
	grad func(float64) float64, seam func(float64) *seam1,
) (Propagated[T], error) {
	if err := checkLens(1, values, stdDevs); err != nil {
		return Propagated[T]{}, err
	}
	y, err := plain(values[0])
	if err != nil {
		return Propagated[T]{}, err
	}
	x := float64(values[0])
	var s *seam1
	if seam != nil {
		s = seam(x)
	}
	return finish1(y, name, values[0], stdDevs[0], corr, rng, grad(x), s)
}

func uOf[T Float](p Propagated[T], err error) (Uncertain[T], error) {
	if err != nil {
		return Uncertain[T]{}, err
	}
	return p.Output, nil
}

var (
	lambdaCbRange = Range{Lo: -0.09, Hi: 0.1}
	kpRange       = Range{Lo: -12, Hi: 12}
)

func lcbLo(l float64) float64  { return 0.22 + 1.57*l - 1.8*l*l }
func lcbHi(l float64) float64  { return 0.22 + 1.402*l + 0.018*l/(l+0.107) }
func lcbGLo(l float64) float64 { return 1.57 - 3.6*l }
func lcbGHi(l float64) float64 {
	return 1.402 + 0.018*0.107/((l+0.107)*(l+0.107))
}

func lcbGrad(l float64) float64 {
	if l >= 0 {
		return lcbGHi(l)
	}
	return lcbGLo(l)
}

func lcbSeam(l float64) *seam1 {
	s := &seam1{at: 0, reason: "jump in the output near lambda = 0"}
	if l >= 0 {
		s.otherGrad, s.nomAt, s.otherAt = lcbGLo(l), lcbHi(0), lcbLo(0)
	} else {
		s.otherGrad, s.nomAt, s.otherAt = lcbGHi(l), lcbLo(0), lcbHi(0)
	}
	return s
}

func hcbGrad(l float64) float64 {
	z := 0.25 - l
	v, d := 0.0, 0.0
	for _, k := range [...]float64{4576.0, -3337.0, 854.0, -83.5, 4.14, 2.0} {
		d = d*z + v
		v = v*z + k
	}
	return -d
}

func h1LoGrad(h float64) float64 { return -1.287 * 0.8234 * math.Pow(h-1.1, -2.287) }
func h1HiGrad(h float64) float64 { return -3.064 * 1.5501 * math.Pow(h-0.6778, -4.064) }

func h1Grad(h float64) float64 {
	if h <= 1.6 {
		return h1LoGrad(h)
	}
	return h1HiGrad(h)
}

func h1Seam(h float64) *seam1 {
	lo := 3.3 + 0.8234*math.Pow(1.6-1.1, -1.287)
	hi := 3.3 + 1.5501*math.Pow(1.6-0.6778, -3.064)
	s := &seam1{at: 1.6, reason: "jump in the output near h = 1.6"}
	if h <= 1.6 {
		s.otherGrad, s.nomAt, s.otherAt = h1HiGrad(h), lo, hi
	} else {
		s.otherGrad, s.nomAt, s.otherAt = h1LoGrad(h), hi, lo
	}
	return s
}

// ThwaitesLCbPropagate gives l(lambda) with its standard deviation and gradient [d/dlambda].
// corr is the correlation matrix (nil means identity).
func ThwaitesLCbPropagate[T Float](values, stdDevs []T, corr [][]float64) (Propagated[T], error) {
	return one1(ThwaitesLCb[T], "lambda", values, stdDevs, corr, lambdaCbRange, lcbGrad, lcbSeam)
}

// ThwaitesLCbU gives l(lambda) for a measured lambda.
func ThwaitesLCbU[T Float](lambda Measured[T]) (Uncertain[T], error) {
	return uOf(ThwaitesLCbPropagate([]T{lambda.Value}, []T{lambda.StdDev}, nil))
}

// ThwaitesHCbPropagate gives H(lambda) with its standard deviation and gradient.
func ThwaitesHCbPropagate[T Float](values, stdDevs []T, corr [][]float64) (Propagated[T], error) {
	return one1(ThwaitesHCb[T], "lambda", values, stdDevs, corr, lambdaCbRange, hcbGrad, nil)
}

// ThwaitesHCbU gives H(lambda) for a measured lambda.
func ThwaitesHCbU[T Float](lambda Measured[T]) (Uncertain[T], error) {
	return uOf(ThwaitesHCbPropagate([]T{lambda.Value}, []T{lambda.StdDev}, nil))
}

// KpDeltaStarRatioPropagate gives delta*/delta with its standard deviation and gradient.
func KpDeltaStarRatioPropagate[T Float](values, stdDevs []T, corr [][]float64) (Propagated[T], error) {
	return one1(KpDeltaStarRatio[T], "lambda", values, stdDevs, corr, kpRange,
		func(float64) float64 { return -1.0 / 120.0 }, nil)
}

// KpDeltaStarRatioU gives delta*/delta for a measured Lambda.
func KpDeltaStarRatioU[T Float](lambda Measured[T]) (Uncertain[T], error) {
	return uOf(KpDeltaStarRatioPropagate([]T{lambda.Value}, []T{lambda.StdDev}, nil))
}

// KpThetaRatioPropagate gives theta/delta with its standard deviation and gradient.
func KpThetaRatioPropagate[T Float](values, stdDevs []T, corr [][]float64) (Propagated[T], error) {
	return one1(KpThetaRatio[T], "lambda", values, stdDevs, corr, kpRange,
		func(l float64) float64 { return -1.0/945.0 - 2.0*l/9072.0 }, nil)
}

// KpThetaRatioU gives theta/delta for a measured Lambda.
func KpThetaRatioU[T Float](lambda Measured[T]) (Uncertain[T], error) {
	return uOf(KpThetaRatioPropagate([]T{lambda.Value}, []T{lambda.StdDev}, nil))
}

// KpWallShearParameterPropagate gives the wall shear parameter with its standard deviation and gradient.
func KpWallShearParameterPropagate[T Float](values, stdDevs []T, corr [][]float64) (Propagated[T], error) {
	return one1(KpWallShearParameter[T], "lambda", values, stdDevs, corr, kpRange,
		func(float64) float64 { return 1.0 / 6.0 }, nil)
}

// KpWallShearParameterU gives the wall shear parameter for a measured Lambda.
func KpWallShearParameterU[T Float](lambda Measured[T]) (Uncertain[T], error) {
	return uOf(KpWallShearParameterPropagate([]T{lambda.Value}, []T{lambda.StdDev}, nil))
}

// HeadH1CbPropagate gives H1(H) with its standard deviation and gradient [d/dh].
func HeadH1CbPropagate[T Float](values, stdDevs []T, corr [][]float64) (Propagated[T], error) {
	return one1(HeadH1Cb[T], "h", values, stdDevs, corr, Range{Lo: 1.1, Hi: math.Inf(1), LoOpen: true}, h1Grad, h1Seam)
}

// HeadH1CbU gives H1(H) for a measured H.
func HeadH1CbU[T Float](h Measured[T]) (Uncertain[T], error) {
	return uOf(HeadH1CbPropagate([]T{h.Value}, []T{h.StdDev}, nil))
}

// HeadEntrainmentFCbPropagate gives F(H1) with its standard deviation and gradient [d/dh1].
func HeadEntrainmentFCbPropagate[T Float](values, stdDevs []T, corr [][]float64) (Propagated[T], error) {
	return one1(HeadEntrainmentFCb[T], "h1", values, stdDevs, corr, Range{Lo: 3, Hi: math.Inf(1), LoOpen: true},
		func(h1 float64) float64 { return 0.0306 * -0.6169 * math.Pow(h1-3.0, -1.6169) }, nil)
}

// HeadEntrainmentFCbU gives F(H1) for a measured H1.
func HeadEntrainmentFCbU[T Float](h1 Measured[T]) (Uncertain[T], error) {
	return uOf(HeadEntrainmentFCbPropagate([]T{h1.Value}, []T{h1.StdDev}, nil))
}

// ThwaitesLambdaPropagate gives lambda with its standard deviation and gradient
// [d/dtheta, d/dnu, d/ddudx]; values are theta, nu, dudx.
func ThwaitesLambdaPropagate[T Float](values, stdDevs []T, corr [][]float64) (Propagated[T], error) {
	if err := checkLens(3, values, stdDevs); err != nil {
		return Propagated[T]{}, err
	}
	y, err := ThwaitesLambda(values[0], values[1], values[2])
	if err != nil {
		return Propagated[T]{}, err
	}
	v := toF64s(values)
	in := &Inputs{
		Names: []string{"theta", "nu", "dudx"}, Values: v, StdDevs: toF64s(stdDevs),
		Ranges: []Range{{Lo: 0, Hi: math.Inf(1)}, {Lo: 0, Hi: math.Inf(1), LoOpen: true}, {Lo: math.Inf(-1), Hi: math.Inf(1)}},
	}
	g := []float64{2 * v[0] * v[2] / v[1], -v[0] * v[0] * v[2] / (v[1] * v[1]), v[0] * v[0] / v[1]}
	return Propagate(y, g, in, corr)
}

// ThwaitesLambdaU gives lambda for measured theta, nu and dudx.
func ThwaitesLambdaU[T Float](theta, nu, dudx Measured[T]) (Uncertain[T], error) {
	return uOf(ThwaitesLambdaPropagate([]T{theta.Value, nu.Value, dudx.Value}, []T{theta.StdDev, nu.StdDev, dudx.StdDev}, nil))
}

// LudwiegTillmannCfPropagate gives cf with its standard deviation and gradient
// [d/dh, d/dre_theta]; values are h, re_theta.
func LudwiegTillmannCfPropagate[T Float](values, stdDevs []T, corr [][]float64) (Propagated[T], error) {
	if err := checkLens(2, values, stdDevs); err != nil {
		return Propagated[T]{}, err
	}
	y, err := LudwiegTillmannCf(values[0], values[1])
	if err != nil {
		return Propagated[T]{}, err
	}
	v := toF64s(values)
	in := &Inputs{
		Names: []string{"h", "re_theta"}, Values: v, StdDevs: toF64s(stdDevs),
		Ranges: []Range{{Lo: 1, Hi: math.Inf(1), LoOpen: true}, {Lo: 0, Hi: math.Inf(1), LoOpen: true}},
	}
	cf := 0.246 * math.Pow(10, -0.678*v[0]) * math.Pow(v[1], -0.268)
	g := []float64{cf * -0.678 * math.Ln10, cf * -0.268 / v[1]}
	return Propagate(y, g, in, corr)
}

// LudwiegTillmannCfU gives cf for a measured h and re_theta.
func LudwiegTillmannCfU[T Float](h, reTheta Measured[T]) (Uncertain[T], error) {
	return uOf(LudwiegTillmannCfPropagate([]T{h.Value, reTheta.Value}, []T{h.StdDev, reTheta.StdDev}, nil))
}
