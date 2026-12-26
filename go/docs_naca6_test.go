package aerobasic

import (
	"regexp"
	"strings"
	"testing"
)

// The example of the 6-series thickness forms in docs/go.md is the code and output of naca6_example_test.go.
func TestDocsNaca6Example(t *testing.T) {
	doc, err := readRepoFile(t, "../docs/go.md")
	require(t, err == nil, err)
	src, err := readRepoFile(t, "naca6_example_test.go")
	require(t, err == nil, err)
	m := regexp.MustCompile(`(?s)func ExampleNaca6Thickness\(\) \{\n(.*?)\t// Output:\n(.*?)\n}`).FindStringSubmatch(string(src))
	require(t, m != nil, "example")
	for _, l := range strings.Split(strings.TrimSpace(m[1]), "\n") {
		require(t, strings.Contains(string(doc), strings.TrimSpace(l)), l)
	}
	for _, l := range strings.Split(m[2], "\n") {
		require(t, strings.Contains(string(doc), strings.TrimPrefix(strings.TrimSpace(l), "// ")), l)
	}
}
