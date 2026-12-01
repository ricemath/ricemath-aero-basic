# Guidance for Claude in this repository

Read [AGENTS.md](AGENTS.md) first. It holds the source denylist, the no-data-table rule, the fixture
rule, the one-file-set-per-row rule, the lint standard and the citation rule. They apply to every task
here and override convenience.

Short form: never type a fixture value; never read Numerical Recipes, GSL or other GPL/LGPL code (XFOIL
and AVL are GPL); do not write the code of AeroSandbox or another aerodynamics program from memory; put
no airfoil database, measured section data or atmosphere table in this crate; a function row edits only
its own module, test and spec files; put a new file in a folder, never in the repository root; no
`allow` and no new `expect` of a lint; never write a citation locator you did not read; do not publish
or push; keep `tools/gate.sh` green (`GATE GREEN`).
