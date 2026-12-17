# AERO-X38-BOUNDARY-LAYERS-THWAITES-INT-RS-3-3

Write docs/expansion/x38-boundary-layers-thwaites-int.md that lists every Thwaites and integral boundary-layer function from the large task as built, already present, or left out with a reason.

Each new public function gets a Rust signature, units, valid range, citation, and the PROVENANCE.md source of its test. Method abbreviations used in names are defined. Then run tools/gate.sh and fix only failures caused by earlier-task files.

Project rules say pytest-bdd does not apply; prove the Given/When/Then lines with a Rust test under tests/. Do not change the Petri net, do not read the whole board, and do not read logfiles.

