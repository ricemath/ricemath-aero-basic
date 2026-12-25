package aerobasic

import (
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
)

// headerExceptions lists C functions that the Go package does not export under the name of the C function.
// Each one has a reason.
var headerExceptions = map[string]string{
	"error_kind":      "the C error code is a C detail; Go returns *InvalidInputError and tests it with errors.Is(err, ErrInvalidInput)",
	"error_kind_name": "the C error code is a C detail; Go errors carry their own text",
	"version":         "the C library version is not the Go module version; the module version is the module tag",
}

// goPascal turns a C name such as cas_from_mach into the Go name CasFromMach.
func goPascal(c string) string {
	var b strings.Builder
	for _, p := range strings.Split(c, "_") {
		b.WriteString(strings.ToUpper(p[:1]) + p[1:])
	}
	return b.String()
}

// TestEveryHeaderFunctionIsInGo reads the C header and fails with the name of each function that go/ does not have.
func TestEveryHeaderFunctionIsInGo(t *testing.T) {
	header, err := readRepoFile(t, "../capi/include/ricemath_aerobasic.h")
	if err != nil {
		t.Fatal(err)
	}
	files, err := os.ReadDir(".")
	if err != nil {
		t.Fatal(err)
	}
	var src strings.Builder
	for _, f := range files {
		if n := f.Name(); strings.HasSuffix(n, ".go") && !strings.HasSuffix(n, "_test.go") {
			b, err := os.ReadFile(filepath.Clean(n))
			if err != nil {
				t.Fatal(err)
			}
			src.Write(b)
		}
	}
	have := src.String()
	seen := map[string]bool{}
	for _, m := range regexp.MustCompile(`rm_aerobasic_([a-z0-9_]+)\(`).FindAllStringSubmatch(string(header), -1) {
		name := m[1]
		if strings.HasSuffix(name, "_f32") || strings.HasSuffix(name, "_u") || seen[name] {
			continue // the f32 form is the type parameter; the uncertain forms are in the *_uncertain files
		}
		seen[name] = true
		if _, ok := headerExceptions[name]; ok {
			continue
		}
		if !strings.Contains(have, "func "+goPascal(name)+"[") {
			t.Errorf("go/ has no function %s for the C function %s", goPascal(name), name)
		}
	}
	if len(seen) < 70 {
		t.Errorf("only %d functions read from the header", len(seen))
	}
}
