Plan: add 17 `export!` lines (f64 + f32) to capi/src/lib.rs, using closure bodies and the helpers `edge`, `ret`, `view`, `view_mut`.
New kinds for `abi!`: real, code, count, size, input, buffer, output. The ABI rules go in the doc comment of `abi`.
Tests read their inputs from tests/fixtures/cases.tsv rows (no typed fixture values) and compare `to_bits` with the core.
Each module has one error case from a fixture row. Null `out` and null `detail` are tested too.
Then run tools/gate.sh.
