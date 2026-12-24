package aerobasic

import (
	"errors"
	"math"
	"os"
	"strconv"
	"strings"
	"testing"
)

func floatList(t *testing.T, s string) []float64 {
	t.Helper()
	parts := strings.Split(s, ",")
	out := make([]float64, 0, len(parts))
	for _, p := range parts {
		v, err := strconv.ParseFloat(p, 64)
		if err != nil {
			t.Fatal(err)
		}
		out = append(out, v)
	}
	return out
}

func agreeRel(t *testing.T, got, want float64, what string) {
	t.Helper()
	if math.Abs(got-want) > 1e-9*math.Max(math.Abs(want), 1e-12) {
		t.Errorf("%s: %v vs %v", what, got, want)
	}
}

func propagateByName(name string, v, s []float64) (Propagated[float64], error) {
	switch name {
	case "thwaites_l_cb":
		return ThwaitesLCbPropagate(v, s, nil)
	case "thwaites_h_cb":
		return ThwaitesHCbPropagate(v, s, nil)
	case "kp_delta_star_ratio":
		return KpDeltaStarRatioPropagate(v, s, nil)
	case "kp_theta_ratio":
		return KpThetaRatioPropagate(v, s, nil)
	case "kp_wall_shear_parameter":
		return KpWallShearParameterPropagate(v, s, nil)
	case "head_h1_cb":
		return HeadH1CbPropagate(v, s, nil)
	case "head_entrainment_f_cb":
		return HeadEntrainmentFCbPropagate(v, s, nil)
	case "ludwieg_tillmann_cf":
		return LudwiegTillmannCfPropagate(v, s, nil)
	case "thwaites_lambda":
		return ThwaitesLambdaPropagate(v, s, nil)
	}
	return Propagated[float64]{}, errors.New("not in this file")
}

func TestReferenceReplayThwaitesFamily(t *testing.T) {
	raw, err := os.ReadFile("testdata/data/uncertain_reference.tsv")
	if err != nil {
		t.Fatal(err)
	}
	rows := 0
	for _, line := range strings.Split(strings.TrimSpace(string(raw)), "\n") {
		c := strings.Split(line, "\t")
		v, s, wantG := floatList(t, c[2]), floatList(t, c[3]), floatList(t, c[4])
		wantSD, err := strconv.ParseFloat(c[5], 64)
		if err != nil {
			t.Fatal(err)
		}
		p, err := propagateByName(c[0], v, s)
		if err != nil {
			if err.Error() == "not in this file" {
				continue
			}
			t.Fatalf("%s: %v", c[0], err)
		}
		for k := range wantG {
			agreeRel(t, p.Gradient[k], wantG[k], c[0]+" gradient")
		}
		agreeRel(t, p.Output.StdDev, wantSD, c[0]+" std_dev")
		rows++
	}
	if rows < 20 {
		t.Fatalf("only %d rows replayed", rows)
	}
}

func TestThwaitesFamilyDiagnostics(t *testing.T) {
	// Plain errors come through unchanged.
	if _, err := ThwaitesLCbPropagate([]float64{0.5}, []float64{0.01}, nil); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("range: %v", err)
	}
	// A bad standard deviation names the input and supports errors.As.
	_, err := HeadH1CbU(Measured[float64]{Value: 2, StdDev: -1})
	var bad *BadStdDevError
	if !errors.As(err, &bad) || bad.Input != "h" {
		t.Fatalf("std_dev: %v", err)
	}
	// A jump seam near h = 1.6 is unavailable.
	if _, jumpErr := HeadH1CbU(Measured[float64]{Value: 1.6, StdDev: 0.01}); !errors.Is(jumpErr, ErrUnavailable) {
		t.Fatalf("jump: %v", jumpErr)
	}
	// A corner seam near lambda = 0 gives a warning.
	u, err := ThwaitesLCbU(Measured[float64]{Value: 0.001, StdDev: 0.002})
	if err != nil || u.Warning == nil || u.Warning.Input != "lambda" {
		t.Fatalf("corner: %+v %v", u, err)
	}
	// Bad correlation.
	_, err = LudwiegTillmannCfPropagate([]float64{1.5, 1000}, []float64{0.01, 10}, [][]float64{{1, 2}, {2, 1}})
	if !errors.Is(err, ErrBadCorrelation) {
		t.Fatalf("corr: %v", err)
	}
}

func TestThwaitesFamilyUMatchesPropagateAndPlain(t *testing.T) {
	th, nu, du := Measured[float64]{0.001, 1e-5}, Measured[float64]{1.5e-5, 1e-7}, Exact(3.0)
	u, err := ThwaitesLambdaU(th, nu, du)
	if err != nil {
		t.Fatal(err)
	}
	p, err := ThwaitesLambdaPropagate([]float64{0.001, 1.5e-5, 3}, []float64{1e-5, 1e-7, 0}, [][]float64{{1, 0, 0}, {0, 1, 0}, {0, 0, 1}})
	if err != nil {
		t.Fatal(err)
	}
	plain, err := ThwaitesLambda(0.001, 1.5e-5, 3.0)
	if err != nil {
		t.Fatal(err)
	}
	if u.StdDev != p.Output.StdDev || u.Value != plain || math.Float64bits(p.Output.Value) != math.Float64bits(plain) {
		t.Fatalf("U %+v propagate %+v plain %v", u, p.Output, plain)
	}
	if p.Gradient[2] == 0 || u.StdDev <= 0 {
		t.Fatalf("exact input must keep its gradient: %v", p.Gradient)
	}
}
