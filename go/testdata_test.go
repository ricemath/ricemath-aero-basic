package aerobasic

import (
	"bytes"
	"os"
	"path/filepath"
	"testing"
)

// readRepoFile reads a file of the repository. In the module alone there is no
// ../Cargo.toml, and then the test is skipped: this is the only allowed skip.
func readRepoFile(t *testing.T, path string) ([]byte, error) {
	t.Helper()
	if _, err := os.Stat("../Cargo.toml"); err != nil {
		t.Skip("module alone: ../Cargo.toml does not exist, so the repository file " + path + " is not there")
	}
	return os.ReadFile(filepath.Clean(path))
}

// TestTestdataCopiesMatchOriginals compares each copy in testdata with its original.
func TestTestdataCopiesMatchOriginals(t *testing.T) {
	if _, err := os.Stat("../Cargo.toml"); err != nil {
		t.Skip("module alone: the originals in ../tests are not there")
	}
	for sub, orig := range map[string]string{"fixtures": "../tests/fixtures", "data": "../tests/data"} {
		copies, err := filepath.Glob(filepath.Join("testdata", sub, "*"))
		if err != nil || len(copies) == 0 {
			t.Fatalf("no copies in testdata/%s", sub)
		}
		for _, c := range copies {
			o := filepath.Join(orig, filepath.Base(c))
			want, err := os.ReadFile(filepath.Clean(o))
			if err != nil {
				t.Errorf("%s: original %s is not readable: %v", c, o, err)
				continue
			}
			got, err := os.ReadFile(filepath.Clean(c))
			if err != nil || !bytes.Equal(got, want) {
				t.Errorf("%s differs from %s", c, o)
			}
		}
	}
}
