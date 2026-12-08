Plan: run cargo-mutants on float/solve/joukowski, add tests that kill the missed mutants, list equivalents.
- f32 bit mutants: `|` to `^` on disjoint bits is likely equivalent; the `<` to `<=` ones need boundary analysis.
