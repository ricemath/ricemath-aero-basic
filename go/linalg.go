package aerobasic

// SolveDense solves A*x=b by Gaussian elimination with partial pivoting.
// Units belong to the caller's equations. The row-major augmented matrix a
// has n rows of n+1 entries; on success its last column holds x, and its other
// entries are overwritten. Arithmetic is in T, with the first largest pivot.
// InvalidInputError names n for n<1 or n+1 overflow, then a for product
// overflow, wrong length or nonfinite entries. SingularError means a zero
// pivot; NotFiniteError means a nonfinite solution. Errors can overwrite a.
func SolveDense[T Float](a []T, n int) error {
	if n < 1 {
		return &InvalidInputError{Name: "n", Reason: "must be at least 1"}
	}
	maxInt := int(^uint(0) >> 1)
	if n == maxInt {
		return &InvalidInputError{Name: "n", Reason: "n + 1 must fit in usize"}
	}
	w := n + 1
	if n > maxInt/w || len(a) != n*w {
		return &InvalidInputError{Name: "a", Reason: "length must be n * (n + 1)"}
	}
	for _, v := range a {
		if err := checkFinite("a", v); err != nil {
			return err
		}
	}
	for k := 0; k < n; k++ {
		if err := eliminate(a, w, k); err != nil {
			return err
		}
	}
	for k := n - 1; k >= 0; k-- {
		s := a[k*w+n]
		for j := k + 1; j < n; j++ {
			s = s - T(a[k*w+j]*a[j*w+n])
		}
		x := s / a[k*w+k]
		if !isFinite(x) {
			return &NotFiniteError{}
		}
		a[k*w+n] = x
	}
	return nil
}

func eliminate[T Float](a []T, w, k int) error {
	piv, best := k, T(0)
	for r := k; r < len(a)/w; r++ {
		if v := abs(a[r*w+k]); v > best {
			best, piv = v, r
		}
	}
	if best <= 0 || isNaN(best) {
		return &SingularError{}
	}
	if piv != k {
		for j := 0; j < w; j++ {
			a[k*w+j], a[piv*w+j] = a[piv*w+j], a[k*w+j]
		}
	}
	for r := k + 1; r < len(a)/w; r++ {
		f := a[r*w+k] / a[k*w+k]
		for j := k; j < w; j++ {
			a[r*w+j] = a[r*w+j] - T(f*a[k*w+j])
		}
	}
	return nil
}
