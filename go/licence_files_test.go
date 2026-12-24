package aerobasic

import (
	"bytes"
	"errors"
	"io/fs"
	"os"
	"testing"
)

// licenceFiles are the license files that the module folder must hold for pkg.go.dev.
var licenceFiles = []string{"LICENSE-MIT", "LICENSE-APACHE", "NOTICE"}

// TestLicenceFilesInModuleFolder fails when one of the license files is missing from go/.
// It reads through an fs.FS rooted at the module folder, so the file name is never a raw path.
func TestLicenceFilesInModuleFolder(t *testing.T) {
	module := os.DirFS(".")
	for _, name := range licenceFiles {
		info, err := fs.Stat(module, name)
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
	module := os.DirFS(".")
	root := os.DirFS("..")
	for _, name := range licenceFiles {
		want, err := fs.ReadFile(root, name)
		if errors.Is(err, fs.ErrNotExist) {
			continue
		}
		if err != nil {
			t.Fatalf("cannot read root %s: %v", name, err)
		}
		got, err := fs.ReadFile(module, name)
		if err != nil {
			t.Fatalf("go/%s is missing: %v", name, err)
		}
		if !bytes.Equal(got, want) {
			t.Fatalf("go/%s differs from the root file %s", name, name)
		}
	}
}
