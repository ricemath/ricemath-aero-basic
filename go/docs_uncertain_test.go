package aerobasic

import (
	"fmt"
	"math"
	"os"
	"regexp"
	"strings"
	"testing"
)

// uncertainSection returns the text of docs/go.md from the uncertainty heading on.
func uncertainSection(t *testing.T) (before, after string) {
	t.Helper()
	raw, err := readRepoFile(t, "../docs/go.md")
	if err != nil {
		t.Fatal(err)
	}
	before, after, ok := strings.Cut(string(raw), "## Calls with uncertainty")
	if !ok {
		t.Fatal("docs/go.md has no uncertainty section")
	}
	return before, after
}

func TestDocsGoPlainFirst(t *testing.T) {
	before, after := uncertainSection(t)
	if strings.Contains(strings.ToLower(before), "uncertain") {
		t.Error("text before the uncertainty section mentions uncertainty")
	}
	if !strings.Contains(after, "Plain calls do not change") {
		t.Error("the section does not say that plain calls do not change")
	}
	for _, want := range []string{
		"aero.ThwaitesLambda(0.002, 1.5e-5, 2.0)",
		"aero.ThwaitesLambdaU(",
	} {
		if !strings.Contains(after, want) {
			t.Errorf("the section lacks %q", want)
		}
	}
}

func TestDocsGoUncertainExampleRuns(t *testing.T) {
	_, after := uncertainSection(t)
	plain, err := ThwaitesLambda(0.002, 1.5e-5, 2.0)
	if err != nil {
		t.Fatal(err)
	}
	u, err := ThwaitesLambdaU(
		Measured[float64]{Value: 0.002, StdDev: 0.0001},
		Measured[float64]{Value: 1.5e-5},
		Measured[float64]{Value: 2.0, StdDev: 0.1})
	if err != nil {
		t.Fatal(err)
	}
	if math.Float64bits(u.Value) != math.Float64bits(plain) {
		t.Errorf("nominal bits differ: %v vs %v", u.Value, plain)
	}
	line := regexp.MustCompile("(?s)```text\n(.*?)```").FindStringSubmatch(after)
	if line == nil {
		t.Fatal("no output block")
	}
	out := strings.Split(strings.TrimSpace(line[1]), "\n")
	if len(out) != 2 {
		t.Fatalf("%d output lines, want 2", len(out))
	}
	if want := fmt.Sprintf("%.6f", plain); out[0] != want {
		t.Errorf("plain line %q, want %q", out[0], want)
	}
	if want := fmt.Sprintf("%.6f %.6f", u.Value, u.StdDev); out[1] != want {
		t.Errorf("uncertain line %q, want %q", out[1], want)
	}
}
