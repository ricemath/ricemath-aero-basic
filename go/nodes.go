package aerobasic

import "math"

// Naca4Nodes writes chord coordinates at x=sin²(pi*k/n), lower surface then upper.
// m in [0,.5], p in [0,1) (positive if m>0), and t in (0,1] are chord fractions.
// InvalidInputError checks m, p, t, then out (even n=len(out)-1 in 4..100000)
// before writing. NotFiniteError reports a nonfinite surface coordinate.
func Naca4Nodes[T Float](m T, p T, t T, te TrailingEdge, out [][2]T) error {
	if err := firstErr(checkMP(m, p), checkT(t)); err != nil {
		return err
	}
	n := len(out) - 1
	if n < 4 || n > 100000 || n%2 != 0 {
		return &InvalidInputError{Name: "out", Reason: "panel count must be even and in 4..=100000"}
	}
	for i := range out {
		k := i - n/2
		if k < 0 {
			k = -k
		}
		s := sin(T(T(math.Pi)*fromU32[T](uint32(k))) / fromU32[T](uint32(n)))
		v, err := Naca4Surface(m, p, t, T(s*s), te)
		if err != nil {
			return err
		}
		out[i] = [2]T{v[0], v[1]}
		if i <= n/2 {
			out[i] = [2]T{v[2], v[3]}
		}
	}
	return nil
}
