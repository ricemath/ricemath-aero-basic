package aerobasic

import (
	"errors"
	"math"
	"testing"
)

func replayPanel[T Float](t *testing.T) replayReport {
	return replay(t, t, "hess_smith", func(c replayCase) ([]T, error) {
		nodes := make([][2]T, (len(c.args)-1)/2)
		for i := range nodes {
			nodes[i] = [2]T{arg[T](c, 1+2*i), arg[T](c, 2+2*i)}
		}
		n := len(nodes) - 1
		cp := make([]T, n)
		v, err := HessSmith(nodes, arg[T](c, 0), make([]T, (n+1)*(n+2)), cp)
		return append(v[:], cp...), err
	})
}

func TestHessSmithRows(t *testing.T) {
	a, b := replayPanel[float64](t), replayPanel[float32](t)
	t.Logf("float64: %+v; float32: %+v", a, b)
	require(t, a.rows == 56 && b.rows == 56 && a.errorRows == 4 && b.errorRows == 4, a)
}

func panelTestNodes(t *testing.T, m float64, n int) [][2]float64 {
	out := make([][2]float64, n+1)
	require(t, Naca4Nodes(m, .4, .12, TrailingEdgeClosed, out) == nil, "nodes")
	return out
}

func panelSolution(t *testing.T, nodes [][2]float64, alpha float64) (v [3]float64, cp []float64) {
	n := len(nodes) - 1
	cp = make([]float64, n)
	v, err := HessSmith(nodes, alpha, make([]float64, (n+1)*(n+2)), cp)
	require(t, err == nil, err)
	return v, cp
}

func TestHessSmithSymmetricLiftAndStagnationPressure(t *testing.T) {
	nodes := panelTestNodes(t, 0, 40)
	zero, cp := panelSolution(t, nodes, 0)
	require(t, math.Abs(zero[0]) < 1e-12 && math.Abs(zero[1]) < 1e-12, zero)
	maximum := math.Inf(-1)
	for _, v := range cp {
		maximum = math.Max(maximum, v)
	}
	require(t, maximum > .5 && maximum < 1, maximum)
	middle, _ := panelSolution(t, nodes, .05)
	high, _ := panelSolution(t, nodes, .1)
	require(t, zero[0] < middle[0] && middle[0] < high[0], high)
}

func TestHessSmithPressureAndCirculationLiftAgree(t *testing.T) {
	v, _ := panelSolution(t, panelTestNodes(t, .02, 80), .07)
	require(t, math.Abs(v[0]-v[1]) < .03*math.Abs(v[0]), v)
}

func TestHessSmithInvalidArgumentOrder(t *testing.T) {
	nodes := panelTestNodes(t, 0, 40)
	work, cp := make([]float64, 41*42), make([]float64, 40)
	for _, c := range []struct {
		nodes    [][2]float64
		alpha    float64
		work, cp []float64
		name     string
	}{
		{nodes[:3], math.NaN(), nil, nil, "nodes"},
		{make([][2]float64, 4), 0, work, cp, "nodes"},
		{nodes, math.NaN(), nil, nil, "alpha"},
		{nodes, 0, nil, nil, "work"},
		{nodes, 0, work, nil, "cp"},
	} {
		wantInvalid(t, errOf(HessSmith(c.nodes, c.alpha, c.work, c.cp)), c.name)
	}
	nodes[1][0] = math.Inf(1)
	wantInvalid(t, errOf(HessSmith(nodes, 0, work, cp)), "nodes")
}

func TestHessSmithAssemblyOverflowIsNotFinite(t *testing.T) {
	nodes := [][2]float64{{1e308, 0}, {1e308, 1e292}, {1e308 - 1e292, 0}, {1e308, 0}}
	var nf *NotFiniteError
	require(t, errors.As(errOf(HessSmith(nodes, 0, make([]float64, 20), make([]float64, 3))), &nf), "overflow")
}

func TestHessSmithSurplusWorkIsUntouched(t *testing.T) {
	nodes := panelTestNodes(t, 0, 40)
	work := make([]float64, 41*42+1)
	work[41*42] = math.NaN()
	_, err := HessSmith(nodes, 0, work, make([]float64, 40))
	require(t, err == nil && math.IsNaN(work[41*42]), err)
}
