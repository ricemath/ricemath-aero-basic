Plan: inspect capi from C-ABI-1, add _u/_f32_u exports for all in-scope fns, tests.
Built _u exports in capi/src/uncertain/measured.rs (generated from exports.rs). Next: gen_capi.py header, tests, docs.
Header generator done (gen_capi.py). Writing capi/tests/uncertain_measured.rs and measured.c next.
Tests pass (capi/tests/uncertain_measured.rs, measured.c). Docs/changelog updated. Running gate next.
