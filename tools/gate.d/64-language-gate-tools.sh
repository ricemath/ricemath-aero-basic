# Language gate scripts: a missing tool stops the script and is named; no script prints a skipped check.
# Each script runs with a PATH that has only bash, dirname and readlink. Its own tool must be named.
lang_bin="$PWD/target/language-gate-tools/bin"
mkdir -p "$lang_bin"
for lang_name in bash dirname readlink; do
  ln -sf "$(command -v "$lang_name")" "$lang_bin/$lang_name"
done
lang_red=0
lang_check() {
  local script="$1" tool="$2" out status=0
  if out="$(PATH="$lang_bin" "$lang_bin/bash" "$script" 2>&1)"; then
    status=0
  else
    status=$?
  fi
  if [[ "$status" -ne 1 ]]; then
    printf 'language gate tools: %s ends with status %s, not 1\n' "$script" "$status" >&2
    lang_red=1
  fi
  if ! grep -Fq "MISSING TOOL: $tool" <<<"$out"; then
    printf 'language gate tools: %s does not print MISSING TOOL: %s\n' "$script" "$tool" >&2
    lang_red=1
  fi
}
lang_check kotlin/gate.sh kotlinc
lang_check php/gate.sh php
lang_check swift/gate.sh swift
lang_check vb/gate.sh dotnet
if grep -n "S[K]IPPED" kotlin/gate.sh php/gate.sh swift/gate.sh vb/gate.sh >&2; then
  printf 'language gate tools: a gate script has the word of a skipped check\n' >&2
  lang_red=1
fi
if [[ "$lang_red" -ne 0 ]]; then
  printf 'language gate tools: RED\n' >&2
  exit 1
fi
echo "language gate tools: the four gate scripts stop on a missing tool"
