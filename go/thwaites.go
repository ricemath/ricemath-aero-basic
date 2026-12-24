package aerobasic

import "math"

const (
	thwaitesLambdaMin = -0.09
	thwaitesLambdaMax = 0.1
	kpLambdaMax       = 12.0
)

// ThwaitesTheta gives the momentum thickness at the last station of an edge-velocity
// distribution, theta^2 = 0.45 nu / U^6 * integral(U^5 dx) (Thwaites 1949), by the trapezoid rule.
// x must start at 0 and increase strictly, u must be finite and above 0, nu above 0.
func ThwaitesTheta[T Float](x, u []T, nu T) (T, error) {
	if err := checkPositive("nu", nu); err != nil {
		return 0, err
	}
	if len(x) != len(u) || len(x) < 2 {
		return 0, &InvalidInputError{Name: "x", Reason: "x and u need the same length, at least 2"}
	}
	var integral, xp, fp T
	for i, xi := range x {
		ui := u[i]
		if err := checkFinite("x", xi); err != nil {
			return 0, err
		}
		if err := checkPositive("u", ui); err != nil {
			return 0, err
		}
		u2 := T(ui * ui)
		f := T(T(u2*u2) * ui)
		if i == 0 {
			if xi != 0 {
				return 0, &InvalidInputError{Name: "x", Reason: "the first station must be 0"}
			}
		} else {
			if xi <= xp {
				return 0, &InvalidInputError{Name: "x", Reason: "must be strictly increasing"}
			}
			integral = T(integral + T(T(T(xi-xp)*T(f+fp))*T(0.5)))
		}
		xp, fp = xi, f
	}
	uEnd := u[len(u)-1]
	u3 := T(T(uEnd*uEnd) * uEnd)
	theta2 := T(T(T(fromF64[T](0.45)*nu)*integral) / T(u3*u3))
	return finite(sqrt(theta2))
}

// ThwaitesLambda gives the Thwaites parameter lambda = theta^2 / nu * dU/dx.
func ThwaitesLambda[T Float](theta, nu, dudx T) (T, error) {
	if err := checkFinite("theta", theta); err != nil {
		return 0, err
	}
	if theta < 0 {
		return 0, &InvalidInputError{Name: "theta", Reason: "must not be negative"}
	}
	if err := checkPositive("nu", nu); err != nil {
		return 0, err
	}
	if err := checkFinite("dudx", dudx); err != nil {
		return 0, err
	}
	return finite(T(T(T(theta*theta)/nu) * dudx))
}

func thwaitesCheck[T Float](lambda T) error {
	return checkIn("lambda", lambda, fromF64[T](thwaitesLambdaMin), fromF64[T](thwaitesLambdaMax))
}

// ThwaitesLCb gives the shear correlation l(lambda), the Cebeci and Bradshaw (1977) fit.
// lambda must be in [-0.09, 0.1].
func ThwaitesLCb[T Float](lambda T) (T, error) {
	if err := thwaitesCheck(lambda); err != nil {
		return 0, err
	}
	l := fromF64[T](0.22)
	var v T
	if lambda >= 0 {
		v = T(T(l+T(fromF64[T](1.402)*lambda)) + T(T(fromF64[T](0.018)*lambda)/T(lambda+fromF64[T](0.107))))
	} else {
		v = T(T(l+T(fromF64[T](1.57)*lambda)) - T(T(fromF64[T](1.8)*lambda)*lambda))
	}
	return finite(v)
}

// ThwaitesHCb gives the shape factor H(lambda), the Cebeci and Bradshaw (1977) fit.
// lambda must be in [-0.09, 0.1].
func ThwaitesHCb[T Float](lambda T) (T, error) {
	if err := thwaitesCheck(lambda); err != nil {
		return 0, err
	}
	z := T(fromF64[T](0.25) - lambda)
	var v T
	for _, k := range [...]float64{4576.0, -3337.0, 854.0, -83.5, 4.14, 2.0} {
		v = T(T(v*z) + fromF64[T](k))
	}
	return finite(v)
}

func kpCheck[T Float](lambda T) error {
	return checkIn("lambda", lambda, fromF64[T](-kpLambdaMax), fromF64[T](kpLambdaMax))
}

// KpDeltaStarRatio gives delta*/delta = 3/10 - Lambda/120 of the Pohlhausen quartic profile.
// Lambda must be in [-12, 12].
func KpDeltaStarRatio[T Float](lambda T) (T, error) {
	if err := kpCheck(lambda); err != nil {
		return 0, err
	}
	return finite(T(fromF64[T](0.3) - T(lambda/fromF64[T](120.0))))
}

// KpThetaRatio gives theta/delta = 37/315 - Lambda/945 - Lambda^2/9072.
// Lambda must be in [-12, 12].
func KpThetaRatio[T Float](lambda T) (T, error) {
	if err := kpCheck(lambda); err != nil {
		return 0, err
	}
	v := T(T(fromF64[T](37.0/315.0)-T(lambda/fromF64[T](945.0))) - T(T(lambda*lambda)/fromF64[T](9072.0)))
	return finite(v)
}

// KpWallShearParameter gives tau_w delta / (mu U) = 2 + Lambda/6.
// Lambda must be in [-12, 12].
func KpWallShearParameter[T Float](lambda T) (T, error) {
	if err := kpCheck(lambda); err != nil {
		return 0, err
	}
	return finite(T(2 + T(lambda/fromF64[T](6.0))))
}

func powF[T Float](x T, e float64) (T, error) {
	return finite(fromF64[T](math.Pow(toF64(x), e)))
}

// HeadH1Cb gives the Head entrainment shape H1(H), the Cebeci and Bradshaw (1977) fit.
// H must be finite and above 1.1.
func HeadH1Cb[T Float](h T) (T, error) {
	if err := checkFinite("h", h); err != nil {
		return 0, err
	}
	if h <= fromF64[T](1.1) {
		return 0, &InvalidInputError{Name: "h", Reason: "must be greater than 1.1 (and than 1)"}
	}
	var v T
	if h <= fromF64[T](1.6) {
		p, err := powF(T(h-fromF64[T](1.1)), -1.287)
		if err != nil {
			return 0, err
		}
		v = T(fromF64[T](3.3) + T(fromF64[T](0.8234)*p))
	} else {
		p, err := powF(T(h-fromF64[T](0.6778)), -3.064)
		if err != nil {
			return 0, err
		}
		v = T(fromF64[T](3.3) + T(fromF64[T](1.5501)*p))
	}
	return finite(v)
}

// HeadEntrainmentFCb gives the Head entrainment function F(H1) = 0.0306 (H1 - 3)^-0.6169.
// H1 must be finite and above 3.
func HeadEntrainmentFCb[T Float](h1 T) (T, error) {
	if err := checkFinite("h1", h1); err != nil {
		return 0, err
	}
	if h1 <= 3 {
		return 0, &InvalidInputError{Name: "h1", Reason: "must be greater than 3"}
	}
	p, err := powF(T(h1-3), -0.6169)
	if err != nil {
		return 0, err
	}
	return finite(T(fromF64[T](0.0306) * p))
}

// LudwiegTillmannCf gives cf = 0.246 * 10^(-0.678 H) * Re_theta^-0.268 (Ludwieg and Tillmann 1949).
// H must be finite and above 1, reTheta finite and above 0.
func LudwiegTillmannCf[T Float](h, reTheta T) (T, error) {
	if err := checkFinite("h", h); err != nil {
		return 0, err
	}
	if h <= 1 {
		return 0, &InvalidInputError{Name: "h", Reason: "must be greater than 1"}
	}
	if err := checkPositive("re_theta", reTheta); err != nil {
		return 0, err
	}
	p := math.Pow(10.0, -0.678*toF64(h))
	q, err := powF(reTheta, -0.268)
	if err != nil {
		return 0, err
	}
	return finite(T(fromF64[T](0.246*p) * q))
}
