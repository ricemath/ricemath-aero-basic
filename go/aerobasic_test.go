package aerobasic

import (
	"errors"
	"fmt"
	"math"
	"os"
	"path/filepath"
	"reflect"
	"strings"
	"testing"

	"github.com/ricemath/ricemath-aero-basic/go/internal/fixture"
)

func TestVersion(t *testing.T) {
	manifest, err := os.ReadFile("../Cargo.toml")
	if err != nil {
		t.Fatal(err)
	}
	for line := range strings.SplitSeq(string(manifest), "\n") {
		if strings.HasPrefix(line, "version = ") {
			if strings.TrimPrefix(line, "version = ") != fmt.Sprintf("%q", Version) {
				t.Fatal("version differs from Rust")
			}
			return
		}
	}
	t.Fatal("missing Rust version")
}

func TestErrors(t *testing.T) {
	var invalid *InvalidInputError
	var finite *NotFiniteError
	var convergence *NotConvergedError
	var singular *SingularError
	cases := []struct {
		err      error
		sentinel error
		target   any
		text     string
	}{
		{&InvalidInputError{Name: "t", Reason: "must be positive"}, ErrInvalidInput, &invalid, "invalid input t: must be positive"},
		{&NotFiniteError{}, ErrNotFinite, &finite, "the result is not finite in the type"},
		{&NotConvergedError{Steps: 9}, ErrNotConverged, &convergence, "no convergence after 9 steps"},
		{&SingularError{}, ErrSingular, &singular, "the linear system is singular"},
	}
	for _, c := range cases {
		t.Run(c.text, func(t *testing.T) {
			wrapped := fmt.Errorf("wrapped: %w", c.err)
			if c.err.Error() != c.text || !errors.As(wrapped, c.target) {
				t.Fatal("text or error type differs")
			}
			for _, other := range cases {
				if errors.Is(wrapped, other.sentinel) != errors.Is(c.sentinel, other.sentinel) {
					t.Fatal("sentinel match differs")
				}
			}
		})
	}
	if invalid.Name != "t" || invalid.Reason != "must be positive" || convergence.Steps != 9 {
		t.Fatal("error fields lost")
	}
}

func TestFixtureTables(t *testing.T) {
	want := strings.Fields("function method case args index error o scale k x")
	for _, name := range []string{"cases.tsv", "cases_f32.tsv"} {
		t.Run(name, func(t *testing.T) {
			table, err := fixture.Read(filepath.Join("../tests/fixtures", name))
			if err != nil {
				t.Fatal(err)
			}
			if len(table.Rows) != 1448 || !reflect.DeepEqual(table.Columns, want) {
				t.Fatal("fixture shape differs")
			}
			for i, column := range want {
				if table.Col(column) != i {
					t.Fatal("column index differs")
				}
			}
			if table.Col("missing") != -1 {
				t.Fatal("missing column found")
			}
		})
	}
}

func TestFixtureReaderErrors(t *testing.T) {
	path := filepath.Join(t.TempDir(), "table.tsv")
	for _, content := range []string{"a\tb\nonly-one\n", "a\tb\n1\t2\t3\n", "# no header\n"} {
		if err := os.WriteFile(path, []byte(content), 0o600); err != nil {
			t.Fatal(err)
		}
		if _, err := fixture.Read(path); err == nil {
			t.Fatal("accepted invalid table")
		}
	}
	if _, err := fixture.Read(path + ".missing"); err == nil {
		t.Fatal("accepted missing file")
	}
}

func TestFixtureNumbers(t *testing.T) {
	for _, field := range []string{"nan", "inf", "-inf", "1.25", "-"} {
		v, ok, err := fixture.Float(field)
		if err != nil || ok != (field != "-") {
			t.Fatalf("Float(%q): %v", field, err)
		}
		switch field {
		case "nan":
			if !math.IsNaN(v) {
				t.Fatal("expected NaN")
			}
		case "inf":
			if !math.IsInf(v, 1) {
				t.Fatal("expected positive infinity")
			}
		case "-inf":
			if !math.IsInf(v, -1) {
				t.Fatal("expected negative infinity")
			}
		case "1.25":
			if v != 1.25 {
				t.Fatal("wrong number")
			}
		}
	}
	if _, _, err := fixture.Float("bad"); err == nil {
		t.Fatal("accepted invalid number")
	}
	values, err := fixture.Floats("1;2", ";")
	if err != nil || !reflect.DeepEqual(values, []float64{1, 2}) {
		t.Fatal("list differs")
	}
	values, err = fixture.Floats("-", ",")
	if err != nil || len(values) != 0 {
		t.Fatal("expected absent list")
	}
	if _, err := fixture.Floats("1,bad", ","); err == nil {
		t.Fatal("accepted invalid list")
	}
}
