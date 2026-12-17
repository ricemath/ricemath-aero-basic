# AERO-X38-BOUNDARY-LAYERS-THWAITES-INT-RS-3-3

Write docs/expansion/x38-boundary-layers-thwaites-int.md that lists every Thwaites and integral boundary-layer function from the large task as built, already present, or left out with a reason.

Each new public function gets a Rust signature, units, valid range, citation, and the PROVENANCE.md source of its test. Method abbreviations used in names are defined. Then run tools/gate.sh and fix only failures caused by earlier-task files.

Project rules say pytest-bdd does not apply; prove the Given/When/Then lines with a Rust test under tests/. Do not change the Petri net, do not read the whole board, and do not read logfiles.

2026-12-17: Public functions are the ten in src/thwaites.rs (RS-1 Thwaites, RS-2 KP/Head/Ludwieg-Tillmann). Oracle rows exist for four of them. Next: write the expansion doc and tests/x38_boundary_layer_doc.rs, then cargo test that file, then tools/gate.sh.

- 2026-12-17T21:41:05Z launcher: no commit for 60 s; 91 s elapsed. Files changed so far: docs/worker-notes/demand-bf8532f40ebd46aba3df2fd8743a2f3e.md.
- 2026-12-17T21:42:07Z launcher: no commit for 60 s; 152 s elapsed. Files changed so far: docs/worker-notes/demand-bf8532f40ebd46aba3df2fd8743a2f3e.md.
- 2026-12-17T21:43:08Z launcher: no commit for 60 s; 214 s elapsed. Files changed so far: docs/worker-notes/demand-bf8532f40ebd46aba3df2fd8743a2f3e.md.
- 2026-12-17T21:44:09Z launcher: no commit for 60 s; 275 s elapsed. Files changed so far: docs/worker-notes/demand-bf8532f40ebd46aba3df2fd8743a2f3e.md.
- 2026-12-17T21:45:11Z launcher: no commit for 60 s; 336 s elapsed. Files changed so far: docs/worker-notes/demand-bf8532f40ebd46aba3df2fd8743a2f3e.md.
- 2026-12-17T21:46:12Z launcher: no commit for 60 s; 397 s elapsed. Files changed so far: docs/worker-notes/demand-bf8532f40ebd46aba3df2fd8743a2f3e.md.
- 2026-12-17T21:47:12Z launcher: no commit for 60 s; 458 s elapsed. Files changed so far: docs/worker-notes/demand-bf8532f40ebd46aba3df2fd8743a2f3e.md.
- 2026-12-17T21:49:13Z launcher: no commit for 60 s; 579 s elapsed. Files changed so far: docs/worker-notes/demand-bf8532f40ebd46aba3df2fd8743a2f3e.md.
- 2026-12-17T21:50:13Z launcher: no commit for 60 s; 639 s elapsed. Files changed so far: docs/worker-notes/demand-bf8532f40ebd46aba3df2fd8743a2f3e.md.
