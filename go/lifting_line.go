package aerobasic

import "math"

// LiftingLine returns dimensionless [CL, CDi, e] from odd sine collocation:
// CL = pi AR A1, CDi = pi AR sum(k Ak²), e = A1²/sum(k Ak²).
// Angles are radians, a0 is per radian, AR > 0, taper in [0,10], a0 > 0.
// InvalidInputError names aspect_ratio, taper, alpha_root, washout, a0, n
// (1..500), then work (at least n*(n+1) entries). SolveDense may return
// InvalidInputError "a" or SingularError; nonfinite results, including zero
// loading efficiency, return NotFiniteError. Extra workspace is untouched.
func LiftingLine[T Float](aspectRatio T, taper T, alphaRoot T, washout T, a0 T, n int, work []T) ([3]T, error) {
	if err := firstErr(checkPositive("aspect_ratio", aspectRatio), checkIn("taper", taper, 0, 10), checkFinite("alpha_root", alphaRoot), checkFinite("washout", washout), checkPositive("a0", a0)); err != nil {
		return [3]T{}, err
	}
	if n < 1 || n > 500 {
		return [3]T{}, &InvalidInputError{Name: "n", Reason: "must be in 1..=500"}
	}
	if len(work) < n*(n+1) {
		return [3]T{}, &InvalidInputError{Name: "work", Reason: "length must be at least n * (n + 1)"}
	}
	matrix := work[:n*(n+1)]
	fillLiftingMatrix(aspectRatio, taper, alphaRoot, washout, a0, n, matrix)
	if err := SolveDense(matrix, n); err != nil {
		return [3]T{}, err
	}
	first, total := matrix[n], T(0)
	for k := 1; k <= n; k++ {
		coefficient := matrix[(k-1)*(n+1)+n]
		total += T(T(T(2*k-1)*coefficient) * coefficient)
	}
	pa := T(math.Pi) * aspectRatio
	v := [3]T{pa * first, pa * total, T(first*first) / total}
	return v, allFinite(v[:])
}

func fillLiftingMatrix[T Float](ar, taper, alphaRoot, washout, a0 T, n int, matrix []T) {
	cr := T(2) / T(ar*(1+taper))
	for j := 1; j <= n; j++ {
		theta := T(T(math.Pi)*T(j)) / T(2*n)
		cosine, sine := cos(theta), sin(theta)
		mu := T(T(T(a0*T(0.25))*cr) * T(1-T(T(1-taper)*cosine)))
		alpha := alphaRoot - T(washout*cosine)
		for k := 1; k <= n; k++ {
			odd := T(2*k - 1)
			matrix[(j-1)*(n+1)+k-1] = sin(T(odd*theta)) * T(sine+T(odd*mu))
		}
		matrix[(j-1)*(n+1)+n] = T(mu*alpha) * sine
	}
}

// EllipticWing returns dimensionless [CL, CDi], CL = a0 alpha/(1+a0/(pi AR)),
// CDi = CL²/(pi AR). Alpha is radians; a0 is per radian.
// InvalidInputError checks positive aspect_ratio, positive a0, then finite alpha.
// NotFiniteError indicates a nonfinite result.
func EllipticWing[T Float](aspectRatio T, a0 T, alpha T) ([2]T, error) {
	if err := firstErr(checkPositive("aspect_ratio", aspectRatio), checkPositive("a0", a0), checkFinite("alpha", alpha)); err != nil {
		return [2]T{}, err
	}
	pa := T(math.Pi) * aspectRatio
	cl := T(a0*alpha) / (1 + a0/pa)
	v := [2]T{cl, T(cl*cl) / pa}
	return v, allFinite(v[:])
}
