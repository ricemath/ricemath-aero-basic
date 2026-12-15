package aerobasic

// maxSteps is the largest number of halvings of bisect.
const maxSteps uint32 = 2200

// finite returns v, or NotFiniteError when v is NaN or infinite.
func finite[T Float](v T) (T, error) {
	if !isFinite(v) {
		return v, &NotFiniteError{}
	}
	return v, nil
}

// bisect finds the root of f in [lo, hi] for f(lo) < 0 < f(hi), to the last bit.
// A root at an end is returned at once. NotConvergedError has Steps 0 without a
// bracket; it also marks a NaN of f inside the bracket.
func bisect[T Float](f func(T) T, lo, hi T) (T, error) {
	a, b := lo, hi
	fa, fb := f(a), f(b)
	if fa == 0 {
		return a, nil
	}
	if fb == 0 {
		return b, nil
	}
	bracket := fa < 0 && fb > 0
	if !bracket {
		return 0, &NotConvergedError{Steps: 0}
	}
	for step := uint32(0); step < maxSteps; step++ {
		m := a + T((b-a)*fromF64[T](0.5))
		if m <= a || m >= b {
			if abs(fa) <= abs(fb) {
				return a, nil
			}
			return b, nil
		}
		fm := f(m)
		switch {
		case fm < 0:
			a, fa = m, fm
		case fm > 0:
			b, fb = m, fm
		case fm == 0:
			return m, nil
		default:
			return 0, &NotConvergedError{Steps: step}
		}
	}
	return 0, &NotConvergedError{Steps: maxSteps}
}
