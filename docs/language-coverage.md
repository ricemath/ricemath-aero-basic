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
| cobol | naca5_reflex_camber_u | the call takes each measured input as a 16-byte record by value and returns a record, and a COBOL CALL cannot pass a record BY VALUE; use `rm_aerobasic_naca5_reflex_camber_propagate` |
| cobol | naca5_reflex_surface_u | the call takes each measured input as a 16-byte record by value and returns a record, and a COBOL CALL cannot pass a record BY VALUE; use `rm_aerobasic_naca5_reflex_surface_propagate` |
| cobol | naca6_mean_line_g_h_u | the call takes the measured input as a 16-byte record by value and returns a record, and a COBOL CALL cannot pass a record BY VALUE; use `rm_aerobasic_naca6_mean_line_g_h_propagate` |
