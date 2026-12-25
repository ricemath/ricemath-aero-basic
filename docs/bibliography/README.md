# Bibliography register

This folder says where the method of each public function comes from. The statement must be true, so a gap
stays visible until it is closed. Owner decision of 2026-12-25 on sources: use only public academic papers,
government publications and open source works whose licence fits MIT OR Apache-2.0; a free paper gives the
formula, not the right to copy its text, tables or figures. Write "the formula is published in ...".

## Files

- `works.toml`: one table for each work, `[brent1973]` (first author and year). Keys: `kind` (paper, book,
  standard, report, dataset, web, code), `authors` (list), `title`, `year`; when they exist `container`,
  `volume`, `issue`, `pages`, `publisher`, `edition`, `doi`, `url`; `checked` = where the data were checked
  and the date, or "no".
- `functions.toml`: one table for each public function, `["name"]` or `["Type::method"]`; `["Type::*"]`
  covers the plain accessors of a type. Keys: `kind`; `method` = "docs/methods/<module>.md#<heading>";
  `refs` = list of `{work, locator, read, via, role}`; `uses` (optional) = functions that this one calls and
  whose completeness it needs; `note`. `read` is `direct`, `via` (then `via` is the key of the work that was
  read) or `none`. `role` is formula, algorithm, constants, range or see-also.
- `kind` is published, textbook, derived (this repository derives it), definition (a definition or simple
  helper), algorithm, constants, or same-as (a bulk, `_u`, `_into`, `_gamma`, `_at_altitude` or typed form;
  `of` = the plain function; no refs).
- `../methods/<module>.md`: one section for each function that is not same-as: what it calculates, the
  equation with symbols and units, the steps that the code does, the valid range and errors, and the
  derivation or the source. A definition has a line that starts `**Definition.**`; a derived function has a
  line that starts `**Derivation.**` with the full derivation from stated equations.
- `../missing-citations.txt`: `name<TAB>reason`, one line for each function that is not complete.
  `first-gaps.txt` holds the names at the start; it only gets shorter.
- `works.bib`, `../pages/bibliography.md`, the `# References` part of each function's rustdoc, the Sources line
  of each function in `../pages/functions.md` and one line of `README.md` are made by `--write`.

## Complete

A function is complete when it is: definition or derived, with the definition or a full derivation in its
section (and every function in `uses` complete); or another kind whose formula, algorithm and constants refs
are all `direct` or `via` with a locator other than "missing"; or same-as a complete function. Fitted
coefficients cannot be derived. A work that nobody read has `read: none` and `locator: "missing"`.

## Commands

- `python3 -I tools/bibliography.py --check` (run by `tools/gate.sh`) fails with the name and what to write when:
  a public function has no entry and is not in the gap list; a complete function is in the gap list; an
  incomplete function is not in the gap list; a gap name is not in `first-gaps.txt`; a name does not exist in
  `src/`; a ref names no work; `via` or a heading is missing; a direct or via ref has no locator; a spec
  citation with `work:` says more `read` than the register; a written file differs from what `--write` gives.
- `python3 -I tools/bibliography.py --write` makes the generated files.
- `python3 -I tests/bibliography/test_bibliography.py` proves each failure on a small sample tree.
