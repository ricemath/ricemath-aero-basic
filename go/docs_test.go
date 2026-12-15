package aerobasic

import (
	"os"
	"regexp"
	"strings"
	"testing"
)

// goFunctions are the public functions of the package, in the order of the page.
var goFunctions = []string{
	"Naca4Thickness", "Naca4Camber", "Naca4Surface", "Naca4ThicknessMax",
	"Naca5Constants", "Naca5Camber", "Naca5Surface", "ThinNaca4", "ThinNaca4Fourier",
	"JoukowskiPoint", "JoukowskiLift", "JoukowskiCp", "Naca4Nodes", "HessSmith",
	"LiftingLine", "EllipticWing", "SolveDense",
}

var pageFields = []string{
	"In plain words", "Call", "Inputs", "Result", "Errors", "Example", "Method",
}

var pageBanned = []string{
	"factory-progress", "dev-0", "PLAN.md", "mutants", "lint standard", "fixture",
	"route O", "route X", "not yet published", "names no overlap",
	"## Status", "## Why this route", "## Lint and tests",
}

func readPage(t *testing.T) string {
	t.Helper()
	raw, err := os.ReadFile("README.md")
	if err != nil {
		t.Fatal(err)
	}
	return string(raw)
}

func TestUserPageFunctionSections(t *testing.T) {
	text := readPage(t)
	starts := regexp.MustCompile("(?m)^#{1,6} ").FindAllStringIndex(text, -1)
	parts := make([]string, 0, len(starts))
	for i, s := range starts {
		end := len(text)
		if i+1 < len(starts) {
			end = starts[i+1][0]
		}
		parts = append(parts, text[s[0]:end])
	}
	seen := map[string]bool{}
	for _, part := range parts {
		head := regexp.MustCompile("^### `([A-Za-z0-9]+)`").FindStringSubmatch(part)
		if head == nil {
			continue
		}
		seen[head[1]] = true
		for _, field := range pageFields {
			if !strings.Contains(part, "**"+field+":**") {
				t.Errorf("%s has no **%s:** field", head[1], field)
			}
		}
		if !strings.Contains(part, "| Name | Type | Unit | Meaning | Limits |") {
			t.Errorf("%s has no inputs table", head[1])
		}
		if !strings.Contains(part, "```go") || !strings.Contains(part, "It prints:") {
			t.Errorf("%s has no example with output", head[1])
		}
	}
	for _, name := range goFunctions {
		if !seen[name] {
			t.Errorf("no ### section for %s", name)
		}
	}
	if len(seen) != len(goFunctions) {
		t.Errorf("the page has %d function sections, want %d", len(seen), len(goFunctions))
	}
}

func TestUserPageShapeAndBannedTerms(t *testing.T) {
	text := readPage(t)
	if !strings.HasSuffix(strings.TrimSpace(text), "<!-- user-page -->") {
		t.Error("the page does not end with the user-page mark")
	}
	if !strings.Contains(text, "https://justanyone.com") {
		t.Error("the footer is missing")
	}
	order := []string{
		"# ", "**Languages:**", "## Install", "## Quick start", "## Functions",
		"## Errors", "## Number types", "## Accuracy", "## Release notes", "## Help",
		"## Technical notes",
	}
	at := -1
	for _, mark := range order {
		i := strings.Index(text, "\n"+mark)
		if mark == "# " || mark == "**Languages:**" {
			i = strings.Index(text, mark)
		}
		if i < 0 || i < at {
			t.Errorf("section %q is missing or out of order", mark)
		}
		at = max(at, i)
	}
	body := text
	if cut := strings.LastIndex(text, "\n## Technical notes"); cut >= 0 {
		body = text[:cut]
	}
	for _, word := range pageBanned {
		if strings.Contains(strings.ToLower(body), strings.ToLower(word)) {
			t.Errorf("banned text %q", word)
		}
	}
}
