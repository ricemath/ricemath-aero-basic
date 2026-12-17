package aerobasic

import "math"

type hsPanel[T Float] struct {
	start, end, tangent, normal, mid [2]T
	length                           T
}

func newHSPanel[T Float](a, b [2]T) hsPanel[T] {
	dx, dy := b[0]-a[0], b[1]-a[1]
	length := hypot(dx, dy)
	tx, ty := dx/length, dy/length
	return hsPanel[T]{a, b, [2]T{tx, ty}, [2]T{-ty, tx}, [2]T{T(a[0]+b[0]) * .5, T(a[1]+b[1]) * .5}, length}
}
func hsDot[T Float](a, b [2]T) T { return T(a[0]*b[0]) + T(a[1]*b[1]) }
func (p hsPanel[T]) influence(q hsPanel[T], same bool, d [2]T) (along, across T) {
	ax, ay, bx, by := p.mid[0]-q.start[0], p.mid[1]-q.start[1], p.mid[0]-q.end[0], p.mid[1]-q.end[1]
	lr, beta := T(0), T(math.Pi)
	if !same {
		lr = ln(hypot(ax, ay) / hypot(bx, by))
		beta = atan2(T(ax*by)-T(ay*bx), T(ax*bx)+T(ay*by))
	}
	us, vs := lr/T(T(math.Pi)+T(math.Pi)), beta/T(T(math.Pi)+T(math.Pi))
	tx, ty, nx, ny := q.tangent[0], q.tangent[1], q.normal[0], q.normal[1]
	return hsDot([2]T{T(us*tx) + T(vs*nx), T(us*ty) + T(vs*ny)}, d), hsDot([2]T{T(vs*tx) - T(us*nx), T(vs*ty) - T(us*ny)}, d)
}

func checkHSNodes[T Float](nodes [][2]T) error {
	if len(nodes) < 4 {
		return &InvalidInputError{Name: "nodes", Reason: "must contain at least four points"}
	}
	for _, p := range nodes {
		for _, v := range p {
			if err := checkFinite("nodes", v); err != nil {
				return err
			}
		}
	}
	for i := 0; i < len(nodes)-1; i++ {
		if err := checkPositive("nodes", newHSPanel(nodes[i], nodes[i+1]).length); err != nil {
			return err
		}
	}
	return nil
}

func assembleHS[T Float](nodes [][2]T, u [2]T, work []T) {
	n, w := len(nodes)-1, len(nodes)+1
	for i := 0; i < n; i++ {
		p := newHSPanel(nodes[i], nodes[i+1])
		g := T(0)
		for j := 0; j < n; j++ {
			s, v := p.influence(newHSPanel(nodes[j], nodes[j+1]), i == j, p.normal)
			work[i*w+j] = s
			g += v
		}
		work[i*w+n], work[i*w+n+1] = g, -hsDot(u, p.normal)
	}
	first, last := newHSPanel(nodes[0], nodes[1]), newHSPanel(nodes[n-1], nodes[n])
	g := T(0)
	for j := 0; j < n; j++ {
		q := newHSPanel(nodes[j], nodes[j+1])
		s0, v0 := first.influence(q, j == 0, first.tangent)
		s1, v1 := last.influence(q, j == n-1, last.tangent)
		work[n*w+j] = s0 + s1
		g += T(v0 + v1)
	}
	work[n*w+n], work[n*w+n+1] = g, -(hsDot(u, first.tangent) + hsDot(u, last.tangent))
}

func pressuresHS[T Float](nodes [][2]T, u [2]T, work, cp []T) (T, error) {
	n, w := len(nodes)-1, len(nodes)+1
	g := work[len(work)-1]
	for i := range cp {
		p := newHSPanel(nodes[i], nodes[i+1])
		vt := hsDot(u, p.tangent)
		for j := 0; j < n; j++ {
			s, v := p.influence(newHSPanel(nodes[j], nodes[j+1]), i == j, p.tangent)
			vt += T(T(work[j*w+n+1]*s) + T(g*v))
		}
		value, err := finite(T(1) - T(vt*vt))
		if err != nil {
			return 0, err
		}
		cp[i] = value
	}
	return g, nil
}

func coefficientsHS[T Float](nodes [][2]T, u [2]T, g T, cp []T) ([3]T, error) {
	chord, total, fx, fy, mz := T(0), T(0), T(0), T(0), T(0)
	for _, p := range nodes {
		chord = fmax(chord, hypot(p[0]-nodes[0][0], p[1]-nodes[0][1]))
	}
	for i, value := range cp {
		p := newHSPanel(nodes[i], nodes[i+1])
		total += p.length
		px, py := T(-value*p.normal[0])*p.length, T(-value*p.normal[1])*p.length
		fx += px
		fy += py
		mz += T(T(p.mid[0]*py) - T(p.mid[1]*px))
	}
	v := [3]T{T(g+g) * total / chord, (T(u[0]*fy) - T(u[1]*fx)) / chord, -mz / T(chord*chord)}
	return v, allFinite(v[:])
}

// HessSmith solves constant source panels and a uniform vortex with the Kutta condition.
// Nodes run from the trailing edge along the lower surface and back along the upper;
// lengths share units, alpha is radians, and free-stream speed is 1. Returns dimensionless
// [2*g*perimeter/chord, pressure lift/chord, -moment/chord²] and cp=1-vt².
// InvalidInputError checks nodes (>=4, finite, positive panel lengths), alpha (finite),
// work (at least len(nodes)*(len(nodes)+1)), then cp (len(nodes)-1). Extra work is untouched.
// SingularError reports a zero pivot; NotFiniteError reports nonfinite assembly or results.
func HessSmith[T Float](nodes [][2]T, alpha T, work, cp []T) ([3]T, error) {
	if err := firstErr(checkHSNodes(nodes), checkFinite("alpha", alpha)); err != nil {
		return [3]T{}, err
	}
	count, maxInt := len(nodes), int(^uint(0)>>1)
	if count == maxInt || count > maxInt/(count+1) {
		return [3]T{}, &InvalidInputError{Name: "work", Reason: "length overflow"}
	}
	length := count * (count + 1)
	if len(work) < length {
		return [3]T{}, &InvalidInputError{Name: "work", Reason: "buffer too short"}
	}
	work = work[:length]
	if len(cp) != count-1 {
		return [3]T{}, &InvalidInputError{Name: "cp", Reason: "length must equal the panel count"}
	}
	u := [2]T{cos(alpha), sin(alpha)}
	assembleHS(nodes, u, work)
	if err := allFinite(work); err != nil {
		return [3]T{}, err
	}
	if err := SolveDense(work, count); err != nil {
		return [3]T{}, err
	}
	g, err := pressuresHS(nodes, u, work, cp)
	if err != nil {
		return [3]T{}, err
	}
	return coefficientsHS(nodes, u, g, cp)
}
