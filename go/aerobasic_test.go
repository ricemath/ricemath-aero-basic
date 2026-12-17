package aerobasic

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"

	"github.com/ricemath/ricemath-aero-basic/go/internal/fixture"
)

func TestVersionMatchesCargo(t *testing.T) {
	b, err := os.ReadFile("../Cargo.toml")
	if err != nil {
		t.Fatal(err)
	}
	m := regexp.MustCompile(`(?m)^version\s*=\s*"([^"]+)"`).FindSubmatch(b)
	if len(m) < 2 || string(m[1]) != Version {
		t.Fatalf("Version %q does not match Cargo.toml", Version)
	}
}

func TestErrors(t *testing.T) {
	sentinels := []error{ErrInvalidInput, ErrNotFinite, ErrNotConverged, ErrSingular}
	cases := []struct {
		err  error
		want int
		text string
	}{
		{&InvalidInputError{Name: "t", Reason: "bad"}, 0, "invalid input t: bad"},
		{&NotFiniteError{}, 1, "the result is not finite in the type"},
		{&NotConvergedError{Steps: 7}, 2, "no convergence after 7 steps"},
		{&SingularError{}, 3, "the linear system is singular"},
	}
	for _, c := range cases {
		wrapped := fmt.Errorf("wrap: %w", c.err)
		for i, s := range sentinels {
			if got := errors.Is(wrapped, s); got != (i == c.want) {
				t.Errorf("%v Is %v = %v", c.err, s, got)
			}
		}
		if c.err.Error() != c.text {
			t.Errorf("text %q, want %q", c.err.Error(), c.text)
		}
	}
	var ii *InvalidInputError
	if !errors.As(fmt.Errorf("w: %w", cases[0].err), &ii) || ii.Name != "t" || ii.Reason != "bad" {
		t.Error("As InvalidInputError")
	}
	var nf *NotFiniteError
	if !errors.As(cases[1].err, &nf) {
		t.Error("As NotFiniteError")
	}
	var nc *NotConvergedError
	if !errors.As(cases[2].err, &nc) || nc.Steps != 7 {
		t.Error("As NotConvergedError")
	}
	var sg *SingularError
	if !errors.As(cases[3].err, &sg) {
		t.Error("As SingularError")
	}
}

func TestFixtureReader(t *testing.T) {
	for _, name := range []string{"cases.tsv", "cases_f32.tsv"} {
		tb, err := fixture.Read(filepath.Join("..", "tests", "fixtures", name))
		if err != nil {
			t.Fatal(err)
		}
		if len(tb.Rows) != 1448 {
			t.Errorf("%s: %d rows", name, len(tb.Rows))
		}
		want := "function method case args index error o scale k x"
		if got := strings.Join(tb.Columns, " "); got != want {
			t.Errorf("%s columns %q", name, got)
		}
		if tb.Col("o") != 6 || tb.Col("zz") != -1 {
			t.Errorf("%s Col", name)
		}
	}
}

func TestFixtureBadRowAndValues(t *testing.T) {
	p := filepath.Join(t.TempDir(), "bad.tsv")
	if err := os.WriteFile(p, []byte("# c\na\tb\n1\t2\n3\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	if _, err := fixture.Read(p); err == nil {
		t.Error("a row with a missing field must fail")
	}
	if _, ok, err := fixture.Float("-"); ok || err != nil {
		t.Error("dash")
	}
	for _, s := range []string{"nan", "inf", "-inf", "1.5"} {
		if _, ok, err := fixture.Float(s); !ok || err != nil {
			t.Errorf("Float %s", s)
		}
	}
	if v, err := fixture.Floats("1,2,3", ","); err != nil || len(v) != 3 {
		t.Error("Floats")
	}
	if v, err := fixture.Floats("-", ","); err != nil || len(v) != 0 {
		t.Error("Floats dash")
	}
}
