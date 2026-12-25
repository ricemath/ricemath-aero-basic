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
	"LiftingLine", "EllipticWing", "SolveDense", "LiftingLineGeneral", "LiftingLineNonlinear", "VlmGeneral",
}

var pageFields = []string{
	"In plain words", "Call", "Inputs", "Result", "Errors", "Example", "Method",
}

var pageBanned = []string{
	"factory-progress", "dev-0", "PLAN.md", "mutants", "lint standard", "fixture",
	"route O", "route X", "not yet published", "names no overlap",
	"## Status", "## Why this route", "## Lint and tests",
}

// allGoFunctions are the 18 public functions: the page list and Vlm.
var allGoFunctions = append(append([]string{}, goFunctions...), "Vlm")

func TestDocsGoNamesEveryFunction(t *testing.T) {
	raw, err := readRepoFile(t, "../docs/go.md")
	if err != nil {
		t.Fatal(err)
	}
	if len(allGoFunctions) != 21 {
		t.Fatalf("%d functions, want 21", len(allGoFunctions))
	}
	for _, name := range allGoFunctions {
		if !strings.Contains(string(raw), "`"+name+"`") {
			t.Errorf("docs/go.md does not name %s", name)
		}
	}
}

func TestDocsGoHoldsTheExample(t *testing.T) {
	doc, err := readRepoFile(t, "../docs/go.md")
	if err != nil {
		t.Fatal(err)
	}
	src, err := os.ReadFile("example_test.go")
	if err != nil {
		t.Fatal(err)
	}
	found := regexp.MustCompile("(?s)```go\n(.*?)```").FindAllStringSubmatch(string(doc), -1)
	blocks := make([]string, 0, len(found))
	for _, m := range found {
		blocks = append(blocks, m[1])
	}
	goText := strings.Join(blocks, "\n")
	marked := regexp.MustCompile(`(?s)// docs:start\n(.*?)\n\s*// docs:end`).FindAllStringSubmatch(string(src), -1)
	if len(marked) != 2 {
		t.Fatalf("%d marked parts, want 2", len(marked))
	}
	for _, m := range marked {
		var lines []string
		for _, l := range strings.Split(m[1], "\n") {
			lines = append(lines, strings.TrimPrefix(l, "\t"))
		}
		code := strings.Join(lines, "\n")
		if !strings.Contains(goText, code) {
			t.Errorf("no go block of docs/go.md holds the code:\n%s", code)
		}
	}
	checkDocsOutput(t, string(doc), string(src))
}

func checkDocsOutput(t *testing.T, doc, src string) {
	t.Helper()
	var want []string
	for _, fn := range []string{"ExampleSolveDense", "Example_errors"} {
		_, body, _ := strings.Cut(src, "func "+fn+"()")
		out := regexp.MustCompile(`(?s)// Output:\n(.*?)\n}`).FindStringSubmatch(body)
		if out == nil {
			t.Fatalf("%s has no output block", fn)
		}
		for _, l := range strings.Split(out[1], "\n") {
			want = append(want, strings.TrimPrefix(strings.TrimSpace(l), "// "))
		}
	}
	_, after, ok := strings.Cut(doc, "<!-- expected output of go/example_test.go -->\n")
	if !ok {
		t.Fatal("marker line missing")
	}
	text := regexp.MustCompile("(?s)```text\n(.*?)```").FindStringSubmatch(after)
	if text == nil {
		t.Fatal("no text block after the marker")
	}
	got := strings.Split(strings.TrimRight(text[1], "\n"), "\n")
	for i, w := range want {
		if i >= len(got) || got[i] != w {
			t.Errorf("output line %d of docs/go.md differs: want %q", i+1, w)
		}
	}
	if len(got) != len(want) {
		t.Errorf("docs/go.md has %d output lines, want %d", len(got), len(want))
	}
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
	strict := map[string]bool{}
	for _, name := range goFunctions {
		strict[name] = true
	}
	for _, part := range parts {
		head := regexp.MustCompile("^### `([A-Za-z0-9]+)`").FindStringSubmatch(part)
		if head == nil {
			continue
		}
		seen[head[1]] = true
		fields := pageFields
		if !strict[head[1]] {
			// Sections of the other functions share the example of their group.
			fields = pageFields[:5]
		}
		for _, field := range fields {
			if !strings.Contains(part, "**"+field+":**") {
				t.Errorf("%s has no **%s:** field", head[1], field)
			}
		}
		if !strict[head[1]] {
			continue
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
	if len(seen) < len(goFunctions) {
		t.Errorf("the page has %d function sections, want at least %d", len(seen), len(goFunctions))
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
