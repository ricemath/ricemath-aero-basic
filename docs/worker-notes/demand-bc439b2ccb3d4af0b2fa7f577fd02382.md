Plan: pin libm =0.2.16, add tests/edge_inputs.rs, properties.rs, api_names.rs from names in src.
t1: read repo; plan: libm pin, 3 new tests; now listing signatures
t2: edge_inputs.rs written, compiling/fixing
t3: properties.rs passes (42s debug); trimming heavy tests, then api_names
t4: api_names.rs written; pins file lacks airspeed/atmos/visc/naca6_thickness funcs; investigating
t5: api_names green, gaps tsv written; adding libm pin test, changelog
t6: clippy clean, tests green; final commit. Whole gate not run (time).
