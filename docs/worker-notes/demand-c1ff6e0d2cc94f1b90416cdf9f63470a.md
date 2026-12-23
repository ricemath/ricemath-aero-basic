Review finding: lint gate failed on two E501 lines in tools/matlab/gen_mex.py.
Fixed by wrapping both lines (C string whitespace and a Python f-string split). ruff passes.
Next: run tools/gate.sh and confirm GATE GREEN.
