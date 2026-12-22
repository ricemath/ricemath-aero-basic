package aerobasic

import "math"

// Spacing chooses equal or cosine spanwise strip widths.
type Spacing uint8

const (
	// Equal uses equal strip widths (the default).
	Equal Spacing = iota
	// Cosine clusters strip edges towards the tips.
	Cosine
)

// VlmOptions holds optional lattice geometry. The zero value is a plain wing.
// Dihedral is radians; CamberSlope is empty or strips*rows slopes in [-1,1].
// MomentRef is [x,z] in span-half units, relative to the root leading edge.
type VlmOptions[T Float] struct {
	Spacing     Spacing
	Dihedral    T
	CamberSlope []T
	MomentRef   [2]T
}

type generalLattice[T Float] struct {
	ar, taper, sweep T
	n, rows          int
	o                VlmOptions[T]
}

func (l generalLattice[T]) edge(k int) T {
	if l.o.Spacing == Cosine {
		return -cos(T(T(math.Pi)*T(k)) / T(l.n))
	}
	return -1 + T(T(2)*T(k))/T(l.n)
}
func (l generalLattice[T]) centre(k int) T { return T(l.edge(k)+l.edge(k+1)) / 2 }
func (l generalLattice[T]) point(y, f T) [3]T {
	cr := T(4) / l.ar / T(1+l.taper)
	chord := cr * T(1-T(T(1-l.taper)*abs(y)))
	return [3]T{T(abs(y)*tan(l.sweep)) + T(chord*f), y, abs(y) * tan(l.o.Dihedral)}
}

func (l generalLattice[T]) bound(k, r int) ([3]T, [3]T) {
	f := T(T(r)+T(0.25)) / T(l.rows)
	return l.point(l.edge(k), f), l.point(l.edge(k+1), f)
}

func (l generalLattice[T]) gamma(sys []T, k int) T {
	g := T(0)
	for r := 0; r < l.rows; r++ {
		g += sys[(k*l.rows+r)*(l.n*l.rows+1)+l.n*l.rows]
	}
	return g
}
func generalSub[T Float](a, b [3]T) [3]T { return [3]T{a[0] - b[0], a[1] - b[1], a[2] - b[2]} }
func generalCross[T Float](a, b [3]T) [3]T {
	return [3]T{T(a[1]*b[2]) - T(a[2]*b[1]), T(a[2]*b[0]) - T(a[0]*b[2]), T(a[0]*b[1]) - T(a[1]*b[0])}
}
func generalDot[T Float](a, b [3]T) T { return T(T(a[0]*b[0])+T(a[1]*b[1])) + T(a[2]*b[2]) }
func generalUnit[T Float](a [3]T) [3]T {
	n := sqrt(generalDot(a, a))
	return [3]T{a[0] / n, a[1] / n, a[2] / n}
}

func generalLeg[T Float](r [3]T, fp T) [3]T {
	e := [3]T{1, 0, 0}
	c := generalCross(e, r)
	k := T(1+generalDot(generalUnit(r), e)) / T(fp*generalDot(c, c))
	return [3]T{c[0] * k, c[1] * k, c[2] * k}
}

func generalHorseshoe[T Float](p, a, b [3]T) [3]T {
	fp := T(4) * T(math.Pi)
	r1, r2 := generalSub(p, a), generalSub(p, b)
	c := generalCross(r1, r2)
	d := generalDot(generalSub(b, a), generalSub(generalUnit(r1), generalUnit(r2)))
	k := d / T(fp*generalDot(c, c))
	la, lb := generalLeg(r1, fp), generalLeg(r2, fp)
	return [3]T{T(T(c[0]*k)-la[0]) + lb[0], T(T(c[1]*k)-la[1]) + lb[1], T(T(c[2]*k)-la[2]) + lb[2]}
}

func checkGeneralLattice[T Float](l generalLattice[T], alpha T, work int) error {
	if err := firstErr(checkPositive("aspect_ratio", l.ar), checkIn("taper", l.taper, 0, 10), checkIn("sweep", l.sweep, -1.4, 1.4), checkFinite("alpha", alpha)); err != nil {
		return err
	}
	if l.n%2 != 0 || l.n < 2 || l.n > 100 {
		return &InvalidInputError{Name: "strips", Reason: "must be even and in 2..=100"}
	}
	nn := l.n * l.rows
	if l.rows < 1 || l.rows > 8 || nn > 200 {
		return &InvalidInputError{Name: "rows", Reason: "must be in 1..=8 with strips*rows <= 200"}
	}
	if l.o.Spacing != Equal && l.o.Spacing != Cosine {
		return &InvalidInputError{Name: "spacing", Reason: "must be Equal or Cosine"}
	}
	if err := checkIn("dihedral", l.o.Dihedral, -1.2, 1.2); err != nil {
		return err
	}
	if len(l.o.CamberSlope) != 0 && len(l.o.CamberSlope) != nn {
		return &InvalidInputError{Name: "camber_slope", Reason: "must be empty or strips*rows long"}
	}
	for _, s := range l.o.CamberSlope {
		if err := checkIn("camber_slope", s, -1, 1); err != nil {
			return err
		}
	}
	for _, r := range l.o.MomentRef {
		if err := checkFinite("moment_ref", r); err != nil {
			return err
		}
	}
	if work < nn*(nn+1) {
		return &InvalidInputError{Name: "work", Reason: "must hold N*(N+1) values"}
	}
	return nil
}

func (l generalLattice[T]) fill(alpha T, sys []T) {
	nn := l.n * l.rows
	v := [3]T{cos(alpha), 0, sin(alpha)}
	for i := 0; i < nn; i++ {
		yc := l.centre(i / l.rows)
		p := l.point(yc, T(T(i%l.rows)+T(0.75))/T(l.rows))
		s := T(0)
		if len(l.o.CamberSlope) > 0 {
			s = l.o.CamberSlope[i]
		}
		d := tan(l.o.Dihedral)
		if yc < 0 {
			d = -d
		}
		normal := [3]T{-s, -d, 1}
		for j := 0; j < nn; j++ {
			a, b := l.bound(j/l.rows, j%l.rows)
			sys[i*(nn+1)+j] = generalDot(normal, generalHorseshoe(p, a, b))
		}
		sys[i*(nn+1)+nn] = -generalDot(normal, v)
	}
}

func generalLine[T Float](y, z, ya, za T) [2]T {
	dy, dz := y-ya, z-za
	f := T(T(2)*T(math.Pi)) * T(T(dy*dy)+T(dz*dz))
	return [2]T{-dz / f, dy / f}
}

func (l generalLattice[T]) drag(sys []T) T {
	cdi := T(0)
	for i := 0; i < l.n; i++ {
		p := l.point(l.centre(i), 0)
		a, b := l.bound(i, 0)
		u := [2]T{}
		for m := 0; m < l.n; m++ {
			gm := l.gamma(sys, m)
			ma, mb := l.bound(m, 0)
			la, lb := generalLine(p[1], p[2], ma[1], ma[2]), generalLine(p[1], p[2], mb[1], mb[2])
			u = [2]T{T(u[0] + T(gm*T(lb[0]-la[0]))), T(u[1] + T(gm*T(lb[1]-la[1])))}
		}
		cdi = T(cdi + T(l.gamma(sys, i)*T(T(u[0]*T(b[2]-a[2]))-T(u[1]*T(b[1]-a[1])))))
	}
	return cdi
}

// VlmGeneral returns [CL, CDi, CM] for a lattice with optional geometry.
// AR>0, taper in [0,10], |sweep|<=1.4, alpha in radians; strips is even
// in 2..100, rows in 1..8, strips*rows<=200. Work needs N*(N+1) values.
// Errors identify invalid inputs, a singular solve or nonfinite results.
func VlmGeneral[T Float](ar, taper, sweep, alpha T, strips, rows int, options VlmOptions[T], work []T) ([3]T, error) {
	l := generalLattice[T]{ar, taper, sweep, strips, rows, options}
	if err := checkGeneralLattice(l, alpha, len(work)); err != nil {
		return [3]T{}, err
	}
	nn := strips * rows
	sys := work[:nn*(nn+1)]
	l.fill(alpha, sys)
	if err := SolveDense(sys, nn); err != nil {
		return [3]T{}, err
	}
	lift, my := T(0), T(0)
	for j := 0; j < nn; j++ {
		g := sys[j*(nn+1)+nn]
		a, b := l.bound(j/rows, j%rows)
		length := generalSub(b, a)
		fv := generalCross([3]T{cos(alpha), 0, sin(alpha)}, length)
		rx := T(a[0]+b[0])/2 - options.MomentRef[0]
		rz := T(a[2]+b[2])/2 - options.MomentRef[1]
		lift = T(lift + T(g*length[1]))
		my = T(my + T(g*T(T(rz*fv[0])-T(rx*fv[2]))))
	}
	area := T(4) / ar
	cref := area / 2
	v := [3]T{T(2*lift) / area, l.drag(sys) / area, T(2*my) / T(area*cref)}
	return v, allFinite(v[:])
}
