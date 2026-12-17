package aerobasic

import (
	"errors"
	"math"
	"testing"

	"ricemath.com/aero-basic/internal/fixture"
)

func thwaitesRel[T Float]() float64 {
	if is32[T]() {
		return 1e-3 // the fit has a pole at H = 1.1, so a rounded f32 input is amplified
	}
	return 1e-12
}

func replayThwaitesFixture[T Float](t *testing.T) int {
	t.Helper()
	table, err := fixture.Read("../tests/fixtures/x38_boundary_layer.tsv")
	require(t, err == nil, err)
	n := 0
	for _, r := range table.Rows {
		args, aerr := fixture.Floats(r[2], ",")
		require(t, aerr == nil, aerr)
		want := number(t, r[3])
		a := func(i int) T { return fromF64[T](args[i]) }
		var got T
		var gerr error
		switch r[0] {
		case "thwaites_l_cb":
			got, gerr = ThwaitesLCb(a(0))
		case "head_h1_cb":
			got, gerr = HeadH1Cb(a(0))
		case "head_entrainment_f_cb":
			got, gerr = HeadEntrainmentFCb(a(0))
		case "ludwieg_tillmann_cf":
			got, gerr = LudwiegTillmannCf(a(0), a(1))
		default:
			t.Fatalf("unknown function %s", r[0])
		}
		require(t, gerr == nil, r)
		bound := thwaitesRel[T]() * math.Abs(want)
		require(t, math.Abs(float64(got)-want) <= bound, r)
		n++
	}
	return n
}

func TestThwaitesFixtureRowsF64AndF32(t *testing.T) {
	a, b := replayThwaitesFixture[float64](t), replayThwaitesFixture[float32](t)
	require(t, a == 19 && b == 19, []int{a, b})
}

func thwaitesKnownPoints[T Float](t *testing.T) {
	t.Helper()
	tol := fromF64[T](1e-4)
	near := func(v T, err error, want float64) {
		t.Helper()
		require(t, err == nil && math.Abs(float64(v)-want) <= float64(tol)*math.Max(1, math.Abs(want)), v)
	}
	x := []T{0, 0.25, 0.5, 1}
	u := []T{5, 5, 5, 5}
	th, err := ThwaitesTheta(x, u, 1e-5)
	// Blasius: theta = 0.664 sqrt(nu x / U) within 2 percent, as the Rust test.
	require(t, err == nil && math.Abs(float64(th)/math.Sqrt(1e-5/5)/0.664-1) < 0.02, th)
	l, err := ThwaitesLambda(T(math.Sqrt(0.075*1e-5/2)), 1e-5, 2)
	near(l, err, 0.075)
	h, err := ThwaitesHCb(T(0))
	require(t, err == nil && math.Abs(float64(h)-2.59) < 0.02, h)
	v, err := KpDeltaStarRatio(T(0))
	near(v, err, 0.3)
	v, err = KpThetaRatio(T(0))
	near(v, err, 37.0/315.0)
	v, err = KpWallShearParameter(T(-12))
	near(v, err, 0)
	f, err := HeadEntrainmentFCb(T(4))
	near(f, err, 0.0306)
}

func TestThwaitesKnownPointsF64AndF32(t *testing.T) {
	thwaitesKnownPoints[float64](t)
	thwaitesKnownPoints[float32](t)
}

func thwaitesErrors[T Float](t *testing.T) {
	t.Helper()
	nan := fromF64[T](math.NaN())
	isInvalid := func(err error) bool { return errors.Is(err, ErrInvalidInput) }
	_, e1 := ThwaitesLCb(T(0.1001))
	_, e2 := ThwaitesLCb(T(-0.0901))
	_, e3 := ThwaitesHCb(nan)
	_, e4 := KpThetaRatio(T(12.5))
	_, e5 := KpDeltaStarRatio(T(-12.5))
	_, e6 := HeadH1Cb(T(1.1))
	_, e7 := HeadH1Cb(T(1))
	_, e8 := HeadEntrainmentFCb(T(3))
	_, e9 := LudwiegTillmannCf(T(1), T(1000))
	_, e10 := LudwiegTillmannCf(T(1.4), T(0))
	_, e11 := ThwaitesLambda(T(-1), T(1), T(1))
	_, e12 := ThwaitesLambda(T(1), T(0), T(1))
	_, e13 := ThwaitesTheta([]T{0}, []T{1}, 1)
	_, e14 := ThwaitesTheta([]T{1, 2}, []T{1, 1}, 1)
	_, e15 := ThwaitesTheta([]T{0, 1}, []T{1, -1}, 1)
	_, e16 := ThwaitesTheta([]T{0, 1}, []T{1, 1}, 0)
	_, e17 := ThwaitesTheta([]T{0, 0}, []T{1, 1}, 1)
	for i, e := range []error{e1, e2, e3, e4, e5, e6, e7, e8, e9, e10, e11, e12, e13, e14, e15, e16, e17} {
		require(t, isInvalid(e), i)
	}
	_, e := HeadH1Cb(T(2))
	require(t, e == nil, e)
	_, e = ThwaitesLCb(T(0.1))
	require(t, e == nil, e)
}

func TestThwaitesErrorsF64AndF32(t *testing.T) {
	thwaitesErrors[float64](t)
	thwaitesErrors[float32](t)
}
