Will add the crate-root exports and a deterministic validation report test within the assigned file set.
Will reuse the existing replay closures and generate the committed report from fixture replay results.
Will verify the report comparison, deliberately test a changed number, restore it, and run the project gate.
No plan, fixture, shared helper, or lint-rule changes are planned; launcher handles commits.
The new test failed before implementation on missing root imports; added all 13 exports and generated the report from all 18 function replays for both types. Next verify deliberate report mismatch and the gate.
Commit-message evidence: deliberately changed the first report rows count from 114 to 115; validation_report_matches_committed_output failed with exit 101 and "validation report changed". Restored the generated report byte for byte. Focused replay passed in under one second.
The first gate stopped on clippy type_complexity for the replay-function array; factored its signature into a type alias without adding any lint exception. Running the full gate again.
All standard and no_std tests passed, including the root-import doctest. Documentation rejected ambiguous lifting_line and vlm links; qualified them as function links and reran the full gate.
