package aerobasic

import "math"

// checkJ checks the offsets mux and muy, then each of vals as finite under the matching name.
func checkJ[T Float](mux, muy T, names []string, vals ...T) error {
	if err := checkIn("mux", mux, 0, 0.5); err != nil {
		return err
	}
	if err := checkIn("muy", muy, 0, 0.5); err != nil {
		return err
	}
	for i, v := range vals {
		if err := checkFinite(names[i], v); err != nil {
			return err
		}
	}
	return nil
}

func radius[T Float](mux, muy T) T { return hypot(1+mux, muy) }

// circle gives the circle point before the mapping, for the radius r.
func circle[T Float](mux, muy, r, theta T) [2]T {
	return [2]T{T(r*cos(theta)) - mux, muy + T(r*sin(theta))}
}

// mapZeta maps a circle point by z = zeta + 1/zeta.
func mapZeta[T Float](xi, eta T) [2]T {
	d := T(xi*xi) + T(eta*eta)
	return [2]T{xi + xi/d, eta - eta/d}
}

// dxdTheta is the derivative of the mapped x with respect to the circle angle.
func dxdTheta[T Float](mux, muy, r, theta T) T {
	c := circle(mux, muy, r, theta)
	dxi, deta := T(-r*sin(theta)), T(r*cos(theta))
	rho := T(c[0]*c[0]) + T(c[1]*c[1])
	drho := 2 * (T(c[0]*dxi) + T(c[1]*deta))
	return dxi + T(T(dxi*rho)-T(c[0]*drho))/T(rho*rho)
}

// JoukowskiPoint gives the surface point [x, y] of z = zeta + 1/zeta, where
// zeta = (-mux, muy) + hypot(1+mux, muy) exp(i theta). mux and muy are circle offsets in
// [0, 0.5] (mapping units), theta is the circle angle in radians; the trailing edge is x = 2.
// It returns InvalidInputError "mux", "muy", then "theta", and NotFiniteError for a nonfinite point.
func JoukowskiPoint[T Float](mux T, muy T, theta T) ([2]T, error) {
	if err := checkJ(mux, muy, []string{"theta"}, theta); err != nil {
		return [2]T{}, err
	}
	c := circle(mux, muy, radius(mux, muy), theta)
	z := mapZeta(c[0], c[1])
	if err := allFinite(z[:]); err != nil {
		return [2]T{}, err
	}
	return z, nil
}

// JoukowskiLift gives [cl, chord, gamma] at unit free-stream speed and angle alpha (radians):
// gamma = 4 pi R sin(alpha + beta) (clockwise), chord = 2 - x_le in mapping units, with x_le the
// smallest x of the surface, and cl = 2 gamma / chord (no unit).
// It returns InvalidInputError "mux", "muy", then "alpha"; NotConvergedError when the
// leading-edge search fails; NotFiniteError for a nonfinite result.
func JoukowskiLift[T Float](mux T, muy T, alpha T) ([3]T, error) {
	if err := checkJ(mux, muy, []string{"alpha"}, alpha); err != nil {
		return [3]T{}, err
	}
	r, beta := radius(mux, muy), atan2(muy, 1+mux)
	pi, halfPi := fromF64[T](math.Pi), fromF64[T](math.Pi/2)
	gamma := T(T(T(4)*pi)*r) * sin(alpha+beta)
	theta, err := bisect(func(th T) T { return dxdTheta(mux, muy, r, th) }, halfPi, T(T(3)*halfPi))
	if err != nil {
		return [3]T{}, err
	}
	c := circle(mux, muy, r, theta)
	chord := 2 - mapZeta(c[0], c[1])[0]
	out := [3]T{(gamma + gamma) / chord, chord, gamma}
	if err := allFinite(out[:]); err != nil {
		return [3]T{}, err
	}
	return out, nil
}

// JoukowskiCp gives the surface pressure coefficient cp = 1 - (q/d)^2 at the circle angle theta,
// with q = 2 (sin(theta - alpha) + sin(alpha + beta)); it has no unit and is singular at
// theta = -atan2(muy, 1+mux). alpha and theta are in radians.
// It returns InvalidInputError "mux", "muy", "alpha", then "theta", and NotFiniteError for a
// nonfinite result, including 0/0.
func JoukowskiCp[T Float](mux T, muy T, alpha T, theta T) (T, error) {
	if err := checkJ(mux, muy, []string{"alpha", "theta"}, alpha, theta); err != nil {
		return 0, err
	}
	c := circle(mux, muy, radius(mux, muy), theta)
	xi, eta := c[0], c[1]
	q := 2 * (sin(theta-alpha) + sin(alpha+atan2(muy, 1+mux)))
	d := hypot(T(xi*xi)-T(eta*eta)-1, T(T(2*xi)*eta)) / (T(xi*xi) + T(eta*eta))
	v := q / d
	return finite(1 - T(v*v))
}
