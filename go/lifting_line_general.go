package aerobasic

import "math"

func checkGeneralWing[T Float](ar, taper T, alpha []T) error {
	if err := firstErr(checkPositive("aspect_ratio", ar), checkIn("taper", taper, 0, 10)); err != nil {
		return err
	}
	if len(alpha) < 1 || len(alpha) > 500 {
		return &InvalidInputError{Name: "alpha", Reason: "length must be in 1..=500"}
	}
	for _, a := range alpha {
		if err := checkFinite("alpha", a); err != nil {
			return err
		}
	}
	return nil
}

func generalChord[T Float](ar, taper, theta T) T {
	return T(2) / T(ar*T(1+taper)) * T(1-T(T(1-taper)*abs(cos(theta))))
}
func generalStation[T Float](j, n int) T { return T(T(math.Pi)*T(j+1)) / T(n+1) }
func generalResult[T Float](ar T, a []T, stride int) ([3]T, error) {
	first, second, total := T(0), T(0), T(0)
	for k := 0; k*stride < len(a); k++ {
		v := a[k*stride]
		if k == 0 {
			first = v
		}
		if k == 1 {
			second = v
		}
		total = T(total + T(T(T(k+1)*v)*v))
	}
	pa := T(math.Pi) * ar
	v := [3]T{pa * first, pa * total, -T(pa*second) / 4}
	return v, allFinite(v[:])
}

// LiftingLineGeneral returns [CL, CDi, Cl] for full-span station angles in radians.
// Stations are theta=pi*(j+1)/(n+1), y/b=-cos(theta)/2; n is 1..500.
// AR is positive, taper is in [0,10], a0 is positive per radian.
// Work needs n*(n+1) values. Errors identify invalid inputs, a singular solve,
// or nonfinite arithmetic. The unused workspace tail is preserved.
func LiftingLineGeneral[T Float](ar, taper T, alpha []T, a0 T, work []T) ([3]T, error) {
	if err := checkGeneralWing(ar, taper, alpha); err != nil {
		return [3]T{}, err
	}
	if err := checkPositive("a0", a0); err != nil {
		return [3]T{}, err
	}
	n := len(alpha)
	if len(work) < n*(n+1) {
		return [3]T{}, &InvalidInputError{Name: "work", Reason: "length must be at least n*(n+1)"}
	}
	matrix := work[:n*(n+1)]
	for j, angle := range alpha {
		theta := generalStation[T](j, n)
		sn := sin(theta)
		mu := T(a0*generalChord(ar, taper, theta)) / 4
		for k := 0; k < n; k++ {
			order := T(k + 1)
			matrix[j*(n+1)+k] = sin(T(order*theta)) * T(sn+T(order*mu))
		}
		matrix[j*(n+1)+n] = T(mu*angle) * sn
	}
	if err := SolveDense(matrix, n); err != nil {
		return [3]T{}, err
	}
	return generalResult(ar, matrix[n:], n+1)
}

// LiftingLineNonlinear returns [CL, CDi, Cl] using a caller section lift curve.
// Section receives a zero-based station and effective radians. Iteration holds
// damping in (0,1] and positive absolute residual tolerance; maxSteps is positive.
// Work needs 2*n values. Invalid inputs, nonfinite curve values and failure to
// converge return the corresponding errors. No foreign callback boundary is used.
func LiftingLineNonlinear[T Float](ar, taper T, alpha []T, section func(int, T) T, iteration [2]T, maxSteps uint32, work []T) ([3]T, error) {
	if err := checkGeneralWing(ar, taper, alpha); err != nil {
		return [3]T{}, err
	}
	if err := firstErr(checkPositive("damping", iteration[0]), checkIn("damping", iteration[0], 0, 1), checkPositive("tolerance", iteration[1])); err != nil {
		return [3]T{}, err
	}
	if maxSteps == 0 {
		return [3]T{}, &InvalidInputError{Name: "max_steps", Reason: "must be positive"}
	}
	n := len(alpha)
	if len(work) < 2*n {
		return [3]T{}, &InvalidInputError{Name: "work", Reason: "length must be at least 2*n"}
	}
	if section == nil {
		return [3]T{}, &InvalidInputError{Name: "section", Reason: "must not be nil"}
	}
	a, target := work[:n], work[n:2*n]
	clear(a)
	for step := uint32(0); step < maxSteps; step++ {
		residual, err := generalResidual(ar, taper, alpha, section, a, target)
		if err != nil {
			return [3]T{}, err
		}
		if residual <= iteration[1] {
			return generalResult(ar, a, 1)
		}
		factor := T(2) / T(n+1)
		for k := range a {
			a[k] = T(a[k] + T(iteration[0]*T(T(factor*target[k])-a[k])))
			if !isFinite(a[k]) {
				return [3]T{}, &NotFiniteError{}
			}
		}
	}
	return [3]T{}, &NotConvergedError{Steps: maxSteps}
}

func generalResidual[T Float](ar, taper T, alpha []T, section func(int, T) T, a, target []T) (T, error) {
	n := len(alpha)
	clear(target)
	residual := T(0)
	for j, angle := range alpha {
		theta := generalStation[T](j, n)
		induced, current := T(0), T(0)
		for k, v := range a {
			order := T(k + 1)
			term := v * sin(T(order*theta))
			current += term
			induced = T(induced + T(order*term))
		}
		effective := angle - induced/sin(theta)
		if !isFinite(effective) {
			return 0, &NotFiniteError{}
		}
		cl := section(j, effective)
		wanted := T(generalChord(ar, taper, theta)*cl) / 4
		if !isFinite(cl) || !isFinite(wanted) || !isFinite(wanted-current) {
			return 0, &NotFiniteError{}
		}
		residual = fmax(residual, abs(wanted-current))
		for k := range target {
			target[k] = T(target[k] + T(wanted*sin(T(T(k+1)*theta))))
			if !isFinite(target[k]) {
				return 0, &NotFiniteError{}
			}
		}
	}
	return residual, nil
}
