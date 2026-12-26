package aerobasic

import (
	"math"
	"strconv"
	"strings"
	"testing"
)

func naca6FamilyOf(t *testing.T, s string) Naca6Family {
	t.Helper()
	switch s {
	case "63":
		return Naca6S63
	case "64":
		return Naca6S64
	case "65":
		return Naca6S65
	case "66":
		return Naca6S66
	}
	t.Fatalf("family %s", s)
	return 0
}

// TestNaca6ThicknessReferenceRows replays tests/data/naca6_thickness.tsv; the bound is k * 1e-5 chord.
func TestNaca6ThicknessReferenceRows(t *testing.T) {
	n := 0
	for _, r := range dataRows(t, "naca6_thickness.tsv") {
		f := strings.Split(r[1], ",")
		x, errx := strconv.ParseFloat(f[2], 64)
		require(t, errx == nil, errx)
		th, errth := strconv.ParseFloat(f[1], 64)
		require(t, errth == nil, errth)
		o, erro := strconv.ParseFloat(r[3], 64)
		require(t, erro == nil, erro)
		k, errk := strconv.ParseFloat(r[4], 64)
		require(t, errk == nil, errk)
		v, err := Naca6Thickness(naca6FamilyOf(t, f[0]), th/100, x/100)
		require(t, err == nil, err)
		if math.Abs(v[0]-o) > k*1e-5 {
			t.Errorf("%v: got %g", r, v[0])
		}
		n++
	}
	require(t, n == 650, n)
}

func TestNaca6ThicknessOtherFunctions(t *testing.T) {
	for fam := Naca6S63; fam <= Naca6S66; fam++ {
		xm, err := Naca6ThicknessMax[float64](fam)
		require(t, err == nil && xm > 0.3 && xm < 0.5, xm)
		r, err := Naca6LeadingEdgeRadius(fam, 0.12)
		require(t, err == nil && r > 0.001 && r < 0.02, r)
		s, err := Naca6Surface(fam, 0.12, 1.0, 0.4, 0.3)
		require(t, err == nil && s[1] > s[3] && s[0] < s[2], s)
		s32, err := Naca6Surface(fam, float32(0.12), 1, 0.4, 0.3)
		require(t, err == nil && math.Abs(float64(s32[1])-s[1]) < 1e-6, s32)
	}
}

func TestNaca6ThicknessInvalidInputs(t *testing.T) {
	wantInvalid(t, errOf(Naca6Thickness(Naca6S64, 0.30, 0.5)), "t")
	wantInvalid(t, errOf(Naca6Thickness(Naca6S64, 0.12, 1.5)), "x")
	wantInvalid(t, errOf(Naca6Thickness(Naca6Family(9), 0.12, 0.5)), "family")
	wantInvalid(t, errOf(Naca6LeadingEdgeRadius(Naca6S63, 0.01)), "t")
	wantInvalid(t, errOf(Naca6Surface(Naca6S63, 0.12, 1.5, 0.4, 0.3)), "a")
}
