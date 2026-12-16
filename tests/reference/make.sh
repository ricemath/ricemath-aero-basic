#!/usr/bin/env bash
# Write lifting_line_x37.tsv from its mpmath generator.
set -euo pipefail
here="${BASH_SOURCE[0]%/*}"
python3 -I "$here/lifting_line_x37.py" >"$here/lifting_line_x37.tsv"
