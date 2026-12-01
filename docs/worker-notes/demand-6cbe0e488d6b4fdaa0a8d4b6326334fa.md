Implement the panel-node row from its module specification, preserving the seed and fixtures.
Write Rust replay and geometry/error tests first and record their initial failure.
Implement allocation-free node generation, then run focused tests and the project gate.
Only the assigned module, test, spec status, and this required worker record will change.
Initial focused tests fail because naca4_nodes is absent; corrected an integer type in the new test. Next: implement the documented operation order and validation.
Implemented allocation-free node generation and spec status. All five focused Rust tests pass, including both fixture precisions (52 rows and 3 error rows each); running the full gate.
