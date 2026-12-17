// Package fixture reads the tab separated fixture files of tests/fixtures/.
package fixture

import (
	"bufio"
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

// Table is a fixture file: the column names and the rows.
type Table struct {
	Columns []string
	Rows    [][]string
}

// Read reads a fixture file. Lines that start with # are skipped; the first
// other line holds the column names.
func Read(path string) (tbl *Table, rerr error) {
	f, err := os.Open(filepath.Clean(path))
	if err != nil {
		return nil, fmt.Errorf("fixture: %w", err)
	}
	defer func() {
		if cerr := f.Close(); cerr != nil && rerr == nil {
			tbl, rerr = nil, fmt.Errorf("fixture: %w", cerr)
		}
	}()
	t := &Table{}
	sc := bufio.NewScanner(f)
	sc.Buffer(make([]byte, 1<<20), 1<<24)
	for n := 1; sc.Scan(); n++ {
		line := sc.Text()
		if strings.HasPrefix(line, "#") {
			continue
		}
		fields := strings.Split(line, "\t")
		if t.Columns == nil {
			t.Columns = fields
			continue
		}
		if len(fields) != len(t.Columns) {
			return nil, fmt.Errorf("fixture: %s line %d: %d fields, want %d", path, n, len(fields), len(t.Columns))
		}
		t.Rows = append(t.Rows, fields)
	}
	if err := sc.Err(); err != nil {
		return nil, fmt.Errorf("fixture: %w", err)
	}
	return t, nil
}

// Col gives the index of a column, or -1.
func (t *Table) Col(name string) int {
	for i, c := range t.Columns {
		if c == name {
			return i
		}
	}
	return -1
}

// Float parses a field; "-" gives ok false.
func Float(field string) (v float64, ok bool, err error) {
	if field == "-" {
		return 0, false, nil
	}
	switch field {
	case "nan":
		field = "NaN"
	case "inf":
		field = "+Inf"
	case "-inf":
		field = "-Inf"
	}
	v, err = strconv.ParseFloat(field, 64)
	if err != nil {
		return 0, false, fmt.Errorf("fixture: %w", err)
	}
	return v, true, nil
}

// Floats parses a list field with separator sep; "-" gives none.
func Floats(field, sep string) ([]float64, error) {
	if field == "-" || field == "" {
		return nil, nil
	}
	parts := strings.Split(field, sep)
	out := make([]float64, 0, len(parts))
	for _, p := range parts {
		v, _, err := Float(p)
		if err != nil {
			return nil, err
		}
		out = append(out, v)
	}
	return out, nil
}
