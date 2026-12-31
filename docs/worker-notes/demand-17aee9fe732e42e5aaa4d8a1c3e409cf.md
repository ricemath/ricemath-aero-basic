Read the repository plan and task scope before changing number forms.
Inspect existing generated forms and module lists, complete missing examples and reasons from the source.
Keep plain function implementations and fixtures unchanged; adjust only relevant generated-form readers.
Run focused generation, bibliography, Rust, and lint checks; leave the full gate to the factory.
Generated initial lists for all 18 assigned modules; examples with local variables need complete literal arguments. Inspected scalar formulas and caller-buffer signatures before filling lists.
First Rust compile exposed generator omissions: TrailingEdge imports in two surface wrappers and unused f32 test buffers in five solver wrappers. Disabled those ratio forms with explicit reasons as required, without editing the generator. Bibliography regression now passes and handwritten functions remain checked.
Added root exports and scoped documentation/compatibility readers to exclude names declared in generated sources. Go uses fs.ReadFile with os.DirFS. Running generated tests, clippy, page checks and fixture integrity checks.
All 69 generated form tests passed. Added integration coverage for mixed integer widths, exact ratios, invalid denominators, domain errors, and bitwise node output equality. Fixture MANIFEST and bibliography checks passed; focused module and reader tests are running.
Go root API coverage passed. Fixed a helper visibility lint and a long Python line; no lint exceptions added. Corrected focused Cargo target names to the repository's thwaites_kph target (viscosity is covered by airspeed and generated unit tests).
Number-form generation is reproducible for all 18 lists, with no question-mark cells. Clarified that solve_dense uses native generic buffers and that the generator cannot convert mutable input buffers. PHP and Kotlin generated pages were already current; no page regeneration needed.
The new integration replay initially missed the optional trailing-edge unwrap and explicit f32/f64 type parameters; corrected both. Full Python lint and its standard/self-test now pass. Kept Go standalone-package skip behavior by checking the original source before generated forms.
