# Language coverage

Each language folder offers the functions of the C header. A function can be missing for a
technical reason, and then this page names the reason. A function that is only not written yet is
in `tools/language_gaps/LANGUAGE.txt`, one file per language. Each list only becomes shorter. The check
`tools/check_language_functions.py` reads this table.

`tools/language_gaps/LANGUAGE.txt`: change only the file of your language, with
`python3 -I tools/check_language_functions.py --write`. After a merge conflict in
`tools/language_gaps.txt` or in this folder: take the version of the base (when the base does not
have the file, `git rm` it), then run the same command. Never join both sides: this brings back
lines of finished functions.

| language | function | reason |
| --- | --- | --- |
| excel | lifting_line_nonlinear | it takes a section callback, and a worksheet function has no callback channel |
