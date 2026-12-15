Prior work found: go/solve.go, naca4.go, joukowski.go and their tests exist and pass.
Removed the mutant ports (narrowing, chord and leading-edge search) from go/joukowski_test.go: they go to the continuation row.
go vet and go test -race ./... pass in go/. tools/gate.sh could not be run here (the command needed approval).
