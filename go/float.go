// Package aerobasic uses exact or correctly rounded arithmetic and conversions,
// including float32, matching Rust libm. Sqrt is correctly rounded; the other
// math wrappers use different algorithms from libm, evaluating float32 inputs
// in float64 before rounding. Agreement is checked within fixture tolerances.
package aerobasic

import "math"

func is32[T Float]() bool { return T(1)+T(0x1p-24) == T(1) }
func epsilon[T Float]() T {
	if is32[T]() {
		return T(0x1p-23)
	}
	return T(0x1p-52)
}
func fromF64[T Float](v float64) T { return T(v) }
func fromU32[T Float](v uint32) T  { return fromF64[T](float64(v)) }
func toF64[T Float](v T) float64   { return float64(v) }
func abs[T Float](x T) T           { return T(math.Abs(float64(x))) }
func sqrt[T Float](x T) T          { return T(math.Sqrt(float64(x))) }
func hypot[T Float](x, y T) T      { return T(math.Hypot(float64(x), float64(y))) }
func sin[T Float](x T) T           { return T(math.Sin(float64(x))) }
func cos[T Float](x T) T           { return T(math.Cos(float64(x))) }
func tan[T Float](x T) T           { return T(math.Tan(float64(x))) }
func atan2[T Float](y, x T) T      { return T(math.Atan2(float64(y), float64(x))) }
func ln[T Float](x T) T            { return T(math.Log(float64(x))) }
func isNaN[T Float](x T) bool      { return math.IsNaN(float64(x)) }
func isFinite[T Float](x T) bool   { return !isNaN(x) && !math.IsInf(float64(x), 0) }
func fmin[T Float](x, y T) T {
	if x < y {
		return x
	}
	return y
}

func fmax[T Float](x, y T) T {
	if x > y {
		return x
	}
	return y
}

func checkFinite[T Float](name string, v T) error {
	if !isFinite(v) {
		return &InvalidInputError{Name: name, Reason: "must be finite"}
	}
	return nil
}

func checkPositive[T Float](name string, v T) error {
	if err := checkFinite(name, v); err != nil {
		return err
	}
	if v <= 0 {
		return &InvalidInputError{Name: name, Reason: "must be finite and greater than 0"}
	}
	return nil
}

func checkIn[T Float](name string, v, lo, hi T) error {
	if err := checkFinite(name, v); err != nil {
		return err
	}
	if v < lo || v > hi {
		return &InvalidInputError{Name: name, Reason: "is outside its stated range"}
	}
	return nil
}
