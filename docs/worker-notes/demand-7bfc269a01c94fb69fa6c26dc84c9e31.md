# Notes demand-7bfc269a01c94fb69fa6c26dc84c9e31
Plan: copy LICENSE-MIT, LICENSE-APACHE, NOTICE from root to go/; add Go test comparing copies and checking presence; add go/CHANGELOG.md if missing; run tools/gate.sh.
- Copied licence files LICENSE-MIT, LICENSE-APACHE and NOTICE into go/ and added a Go test that checks them.
- Last: gate.sh needs approval in this run, not run. go vet and gofmt clean in go/; go test -run Licence passes. Stopping PARTIAL.
