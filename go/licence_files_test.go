package aerobasic

import (
	"bytes"
	"os"
	"path/filepath"
	"testing"
)

// licenceFiles are the licence files that the module folder must hold for pkg.go.dev.
var licenceFiles = []string{"LICENSE-MIT", "LICENSE-APACHE", "NOTICE"}

// TestLicenceFilesInModuleFolder fails when one of the licence files is missing from go/.
func TestLicenceFilesInModuleFolder(t *testing.T) {
	for _, name := range licenceFiles {
		info, err := os.Stat(name)
		if err != nil {
			t.Fatalf("go/%s is missing: %v", name, err)
		}
		if info.IsDir() || info.Size() == 0 {
			t.Fatalf("go/%s is not a non-empty file", name)
		}
	}
}

// TestLicenceFilesEqualRoot compares the copies in go/ with the root files when the root files are there.
// A module zip made from go/ alone has no root, so the test then passes without a comparison.
func TestLicenceFilesEqualRoot(t *testing.T) {
	for _, name := range licenceFiles {
		root := filepath.Join("..", name)
		want, err := os.ReadFile(root)
		if os.IsNotExist(err) {
			continue
		}
		if err != nil {
			t.Fatalf("cannot read %s: %v", root, err)
		}
		got, err := os.ReadFile(name)
		if err != nil {
			t.Fatalf("go/%s is missing: %v", name, err)
		}
		if !bytes.Equal(got, want) {
			t.Fatalf("go/%s differs from %s", name, root)
		}
	}
}
