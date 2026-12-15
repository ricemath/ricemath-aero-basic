package aerobasic

import (
	"math"
	"math/big"
	"sync"
)

const sincosPrec = 256

var (
	halfPiOnce sync.Once
	halfPiBig  *big.Float
)

// atanInv returns atan(1/q) by its Taylor series.
func atanInv(q int64) *big.Float {
	fq := new(big.Float).SetPrec(sincosPrec).SetInt64(q)
	x := new(big.Float).SetPrec(sincosPrec).Quo(big.NewFloat(1).SetPrec(sincosPrec), fq)
	q2 := new(big.Float).SetPrec(sincosPrec).Mul(fq, fq)
	sum := new(big.Float).SetPrec(sincosPrec)
	term := new(big.Float).SetPrec(sincosPrec).Set(x)
	for k := int64(0); k < 120; k++ {
		part := new(big.Float).SetPrec(sincosPrec).Quo(term, new(big.Float).SetInt64(2*k+1))
		if k%2 == 0 {
			sum.Add(sum, part)
		} else {
			sum.Sub(sum, part)
		}
		term.Quo(term, q2)
	}
	return sum
}

// halfPi returns pi/2 from Machin's formula pi = 16 atan(1/5) - 4 atan(1/239).
func halfPi() *big.Float {
	halfPiOnce.Do(func() {
		a := new(big.Float).SetPrec(sincosPrec).Mul(atanInv(5), big.NewFloat(8))
		b := new(big.Float).SetPrec(sincosPrec).Mul(atanInv(239), big.NewFloat(2))
		halfPiBig = a.Sub(a, b)
	})
	return halfPiBig
}

// taylorSinCos returns sin r and cos r for |r| <= pi/4 at 256 bits.
func taylorSinCos(r *big.Float) (*big.Float, *big.Float) {
	s := new(big.Float).SetPrec(sincosPrec)
	c := new(big.Float).SetPrec(sincosPrec).SetInt64(1)
	term := new(big.Float).SetPrec(sincosPrec).SetInt64(1)
	r2 := new(big.Float).SetPrec(sincosPrec).Mul(r, r)
	for k := int64(1); k < 60; k++ {
		term.Mul(term, r2)
		term.Quo(term, new(big.Float).SetInt64((2*k-1)*(2*k)))
		term.Neg(term)
		c.Add(c, term)
	}
	term.Set(r)
	s.Set(r)
	for k := int64(1); k < 60; k++ {
		term.Mul(term, r2)
		term.Quo(term, new(big.Float).SetInt64((2*k)*(2*k+1)))
		term.Neg(term)
		s.Add(s, term)
	}
	return s, c
}

// sincosRounded returns sin x and cos x for 0 <= x < 2^30, each rounded once to float64.
func sincosRounded(x float64) (float64, float64) {
	s, c := sincosBig(new(big.Float).SetPrec(sincosPrec).SetFloat64(x))
	sf, _ := s.Float64()
	cf, _ := c.Float64()
	return sf, cf
}

// atan2Rounded returns the angle in [0, pi] of (x, y) for y >= 0, rounded once to float64:
// one Newton step at 256 bits from the standard library value.
func atan2Rounded(y, x float64) float64 {
	t0 := math.Atan2(y, x)
	s, c := sincosBig(new(big.Float).SetPrec(sincosPrec).SetFloat64(t0))
	by := new(big.Float).SetPrec(sincosPrec).SetFloat64(y)
	bx := new(big.Float).SetPrec(sincosPrec).SetFloat64(x)
	num := new(big.Float).SetPrec(sincosPrec).Sub(new(big.Float).Mul(by, c), new(big.Float).Mul(bx, s))
	den := new(big.Float).SetPrec(sincosPrec).Add(new(big.Float).Mul(bx, c), new(big.Float).Mul(by, s))
	d := new(big.Float).SetPrec(sincosPrec).Quo(num, den)
	d.Add(d, new(big.Float).SetPrec(sincosPrec).SetFloat64(t0))
	r, _ := d.Float64()
	return r
}

func sincosBig(bx *big.Float) (*big.Float, *big.Float) {
	hp := halfPi()
	q := new(big.Float).SetPrec(sincosPrec).Quo(bx, hp)
	k, _ := new(big.Float).Add(q, big.NewFloat(0.5)).Int64()
	if q.Sign() < 0 {
		k--
	}
	r := new(big.Float).SetPrec(sincosPrec).Sub(bx, new(big.Float).SetPrec(sincosPrec).Mul(hp, new(big.Float).SetInt64(k)))
	s, c := taylorSinCos(r)
	switch ((k % 4) + 4) % 4 {
	case 1:
		s, c = c, new(big.Float).Neg(s)
	case 2:
		s, c = new(big.Float).Neg(s), new(big.Float).Neg(c)
	case 3:
		s, c = new(big.Float).Neg(c), s
	}
	return s, c
}
