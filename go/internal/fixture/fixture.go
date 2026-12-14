// Package fixture reads the shared tab-separated reference tables.
package fixture

import (
	"bufio"
	"bytes"
	"fmt"
	"os"
	"slices"
	"strconv"
	"strings"
)

// Table holds the header and the unparsed row fields.
type Table struct {
	Columns []string
	Rows    [][]string
}

// Read loads a table, ignoring comment lines and rejecting uneven rows.
func Read(path string) (*Table, error) {
	data, err := os.ReadFile(path) //nolint:gosec // The caller selects the reference table path.
	if err != nil {
		return nil, fmt.Errorf("open fixture: %w", err)
	}
	table := &Table{}
	scanner := bufio.NewScanner(bytes.NewReader(data))
	for scanner.Scan() {
		line := scanner.Text()
		if strings.HasPrefix(line, "#") {
			continue
		}
		fields := strings.Split(line, "\t")
		if table.Columns == nil {
			table.Columns = fields
			continue
		}
		if len(fields) != len(table.Columns) {
			return nil, fmt.Errorf("fixture row has %d fields, want %d", len(fields), len(table.Columns))
		}
		table.Rows = append(table.Rows, fields)
	}
	if err := scanner.Err(); err != nil {
		return nil, fmt.Errorf("read fixture: %w", err)
	}
	if table.Columns == nil {
		return nil, fmt.Errorf("fixture has no header")
	}
	return table, nil
}

// Col returns a column index, or -1 when the column is absent.
func (t *Table) Col(name string) int { return slices.Index(t.Columns, name) }

// Float parses a reference number; a dash denotes an absent value.
func Float(field string) (v float64, ok bool, err error) {
	if field == "-" {
		return 0, false, nil
	}
	v, err = strconv.ParseFloat(field, 64)
	return v, err == nil, err
}

// Floats parses a list of numbers; a dash denotes an absent list.
func Floats(field, sep string) ([]float64, error) {
	if field == "-" {
		return nil, nil
	}
	parts := strings.Split(field, sep)
	values := make([]float64, len(parts))
	for i, part := range parts {
		v, err := strconv.ParseFloat(part, 64)
		if err != nil {
			return nil, fmt.Errorf("fixture list: %w", err)
		}
		values[i] = v
	}
	return values, nil
}
