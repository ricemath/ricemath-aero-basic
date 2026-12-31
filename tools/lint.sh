#!/bin/sh
# Lint of the languages other than Rust and Python: tools/lint.sh [--all | --list | LANGUAGE ...]
# With no argument it takes the languages whose folder has a change that no shared branch has. It builds nothing.
# A missing tool is an error. The gate runs it with --all.
set -u
cd "$(dirname "$0")/.." || exit 1
for place in "$HOME/.local/bin" "$HOME/.local/opt/gnatcheck/gate-bin" "$HOME/.local/rlang/bin" "$HOME/perl5/bin" "$HOME/.local/go/bin" "$HOME/go/bin"; do
    PATH="$PATH:$place"
done
JS_TOOLS=${RICEMATH_JS_TOOLS:-$HOME/.local/share/ricemath-js-tools}
PATH="$JS_TOOLS/node_modules/.bin:$PATH"
export PATH LC_ALL=C.UTF-8
export PERL5LIB="$HOME/perl5/lib/perl5${PERL5LIB:+:$PERL5LIB}"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1
export GOTOOLCHAIN=local GOPROXY=off GOWORK=off GOFLAGS=-p=2 GOMAXPROCS=2
OUT=$(mktemp -d) || exit 1
trap 'rm -rf "$OUT"' EXIT
COBOL_FORM=-free
LANGUAGES="capi wasm go ada r java csharp fortran cobol perl matlab excel excel-xll kotlin php swift vb"

require_tool() { command -v "$1" >/dev/null 2>&1 || { echo "lint: required tool $1 is not installed"; exit 1; }; }
need_tool() { require_tool "$1"; }
fail() { echo "lint: $*"; exit 1; }

# Commits unique to this branch, plus staged, unstaged and untracked files.
changed() {
    git log --format= --name-only HEAD --not --exclude='origin/task/*' --remotes=origin || return 1
    git diff --name-only HEAD || return 1
    git ls-files --others --exclude-standard
}

files() { # files FOLDER PATTERN...: tracked and untracked sources below the folder
    folder=$1; shift
    for pattern in "$@"; do git ls-files --cached --others --exclude-standard -- "$folder/$pattern" || return 1; done | sort -u
}

lint_capi() {
    for tool in gcc g++ clang-tidy cppcheck; do require_tool "$tool"; done
C_INC="-I capi/include"; C_HEADERS="capi/include/*.h"; C_FILES=$(find capi -name '*.c' 2>/dev/null | sort || true)
if [ -z "$C_FILES" ]; then echo "SKIPPED: no C files"
else
  W="-Wall -Wextra -Wpedantic -Werror"
  for f in $C_FILES; do gcc -std=c99 $W -Wconversion -Wsign-conversion -Wshadow -Wstrict-prototypes -Wmissing-prototypes -Wcast-qual -Wcast-align -Wformat=2 -Wundef -Wnull-dereference -Wdouble-promotion -Wvla -fanalyzer $C_INC -c "$f" -o /dev/null; done
  printf '#include "ricemath_aerobasic.h"\n' | gcc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include -fsyntax-only -x c -
  printf '#include "ricemath_aerobasic.h"\n' | g++ -std=c++11 -Wall -Wextra -Werror -pedantic -I capi/include -fsyntax-only -x c++ -
  for h in $C_HEADERS; do echo "#include \"$h\"" | gcc -std=c11 $W -fsyntax-only -I . -x c -; echo "#include \"$h\"" | g++ -std=c++11 $W -fsyntax-only -I . -x c++ -; done
  clang-tidy --config-file=tools/lint/clang-tidy.yaml --quiet $C_FILES -- -std=c99 $C_INC
  cppcheck --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --suppress=constVariable:capi/tests/smoke.c --std=c99 --quiet $C_INC $C_FILES
fi
}

lint_wasm() {
    for tool in node tsc; do require_tool "$tool"; done
for f in $(find wasm js tools \( -name '*.js' -o -name '*.mjs' \) 2>/dev/null | sort || true); do node --check "$f"; done
if [ -n "$(find wasm/js -name '*.js' 2>/dev/null)" ]; then tsc -p tools/lint/tsconfig.lint.json; fi

}

lint_go() {
    for tool in go gofumpt goimports staticcheck golangci-lint; do require_tool "$tool"; done
for GO_FMT in gofumpt goimports; do
    GO_OUT=$("$GO_FMT" -l go) || return 1
    [ -z "$GO_OUT" ] || { printf '%s\n' "$GO_OUT"; return 1; }
done
(cd go && go vet ./... && staticcheck ./... && golangci-lint run ./...)
}

lint_ada() {
    for tool in gnatformat gnatcheck; do require_tool "$tool"; done
export ADA_OBJ_DIR="$OUT/ada"
gnatformat --check -P ada/ricemath_aero_basic.gpr
gnatcheck -P ada/ricemath_aero_basic.gpr -rules -from="$PWD/ada/gnatcheck.rules"
}

lint_r() {
    for tool in Rscript; do require_tool "$tool"; done
Rscript -e 'for (f in list.files("r", "[.]R$", recursive = TRUE, full.names = TRUE)) parse(f)' >/dev/null
Rscript -e 'e <- new.env(); for (f in list.files("r/R", full.names = TRUE)) sys.source(f, e)
    x <- character(); codetools::checkUsageEnv(e, report = function(m) x <<- c(x, m), suppressLocalUnused = FALSE)
    x <- grep("no visible|C_", x, value = TRUE, invert = TRUE); cat(x, sep = ""); quit(status = length(x) > 0)'
}

lint_java() {
    for tool in javac; do require_tool "$tool"; done
javac --release 22 -Xlint:all -Werror -d "$OUT/java" $(files java 'src/*.java')
}

lint_csharp() {
    for tool in dotnet; do require_tool "$tool"; done
dotnet format whitespace csharp --folder --verify-no-changes
}

lint_fortran() {
    for tool in gfortran; do require_tool "$tool"; done
todo=$(files fortran 'src/*.f90')
while [ -n "$todo" ]; do
    pending=
    progress=0
    for f in $todo; do
        if gfortran -std=f2018 -ffree-line-length-none -Wall -Wextra -Werror -fsyntax-only -J "$OUT" -I "$OUT" "$f" 2>"$OUT/diagnostics"; then
            progress=1
        else
            pending="$pending $f"
        fi
    done
    [ "$progress" = 1 ] || { cat "$OUT/diagnostics" >&2; return 1; }
    todo=$pending
done
}

lint_cobol() {
    for tool in cobc; do require_tool "$tool"; done
books=$(files cobol '*.cpy' | sed 's|/[^/]*$||; s|^|-I |' | sort -u)
for f in $(files cobol '*.cbl' '*.cob'); do
    cobc -fsyntax-only -Wall $COBOL_FORM $books "$f" || return 1
done
}

lint_perl() {
    for tool in perl podchecker perlcritic perltidy diff; do require_tool "$tool"; done
perl_files=$(files perl '*.pm' '*.t' '*.pl' 'Makefile.PL')
perl_pm=$(files perl '*.pm')
need_tool perl; need_tool podchecker
for f in $perl_files; do perl -Iperl/lib -c "$f"; done
for f in $perl_pm; do
  pod_out=$(podchecker -warnings -warnings "$f" 2>&1) || { echo "$pod_out"; exit 1; }
  if printf '%s\n' "$pod_out" | grep -q '^\*\*\* \(ERROR\|WARNING\)'; then echo "$pod_out"; exit 1; fi
done

need_tool perlcritic
perlcritic --profile perl/.perlcriticrc $perl_files
if grep -nE '##[[:space:]]*no[[:space:]]+critic' $perl_files \
  | grep -vE '##[[:space:]]*no[[:space:]]+critic[[:space:]]*\([A-Za-z:]+\)[[:space:]]+--[[:space:]]+[^[:space:]]'; then
  echo "FAILED: ## no critic needs a policy and a reason"; exit 1
fi

need_tool perltidy
for f in $perl_files; do perltidy --profile=perl/.perltidyrc -st "$f" | diff -u "$f" -; done

}

lint_matlab() {
    for tool in mh_style mh_lint mh_metric mkoctfile gcc clang-tidy cppcheck; do require_tool "$tool"; done
for t in mh_style mh_lint mh_metric; do
  need_tool "$t"
  if [ "$t" = mh_metric ]; then "$t" --ci matlab; else "$t" matlab; fi
done
if grep -rnE 'mh:ignore_style' matlab --include='*.m' | grep -vE 'mh:ignore_style[[:space:]]+--[[:space:]]+[^[:space:]]'; then
  echo "FAILED: mh:ignore_style needs a reason after --"; exit 1
fi
if grep -rnE 'pragma[[:space:]]+Justify' matlab --include='*.m' | grep -vE 'Justify\([^,]+,[^,]+,[[:space:]]*"[^"]+"\)'; then
  echo "FAILED: pragma Justify needs a reason"; exit 1
fi
need_tool mkoctfile
M_OCT="$(mkoctfile -p OCTINCLUDEDIR)"
M_FLAGS="-Icapi/include -Imatlab/src -Imatlab/generated -isystem $M_OCT"
gcc -std=c99 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow -Wstrict-prototypes -Wmissing-prototypes -Wcast-qual -Wcast-align -Wformat=2 -Wundef -Wnull-dereference -Wdouble-promotion -Wvla -fanalyzer $M_FLAGS -c matlab/src/mex_core.c -o /dev/null
if command -v clang-tidy >/dev/null 2>&1; then clang-tidy --config-file=tools/lint/clang-tidy.yaml --quiet matlab/src/mex_core.c -- -std=c99 $M_FLAGS; else echo "FAILED: missing tool clang-tidy"; exit 1; fi
if command -v cppcheck >/dev/null 2>&1; then cppcheck --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --std=c99 --quiet -Icapi/include -Imatlab/src -Imatlab/generated matlab/src/mex_core.c; else echo "FAILED: missing tool cppcheck"; exit 1; fi
}

lint_excel() {
    for tool in python3 tsc eslint prettier; do require_tool "$tool"; done
require_tool tsc
tsc -p excel/tsconfig.json --noEmit
[ -d "$JS_TOOLS/node_modules/@types/node" ] || fail "required tool @types/node is not installed"
tsc --noEmit --strict --target ES2022 --module NodeNext --erasableSyntaxOnly \
  --rewriteRelativeImportExtensions --verbatimModuleSyntax --noUncheckedIndexedAccess \
  --types node --typeRoots "$JS_TOOLS/node_modules/@types" excel/tests/*.test.ts

python3 -I - <<'EXCEL_LINT'
import re
from pathlib import Path

for path in sorted(Path("excel").rglob("*")):
    if path.suffix not in (".ts", ".js", ".mjs"):
        continue
    for line, text in enumerate(path.read_text().splitlines(), 1):
        if re.search(r"(^|\s)(?://|/\*|\*)\s*eslint-disable\b", text) and not re.fullmatch(
            r"\s*// eslint-disable-next-line [@\w/-]+(?:,\s*[@\w/-]+)* -- \S.*", text
        ):
            raise SystemExit(f"{path}:{line}: eslint-disable needs a rule and -- <reason>")
EXCEL_LINT
require_tool eslint
[ -d "$JS_TOOLS/node_modules/typescript-eslint" ] || fail "required tool typescript-eslint is not installed"
eslint --config excel/eslint.config.mjs --max-warnings 0 excel/src excel/tests
require_tool prettier
prettier --config excel/package.json --check excel

}

lint_excel_xll() {
    for tool in clang-tidy cppcheck; do require_tool "$tool"; done
need_tool clang-tidy
need_tool cppcheck
XLL_INC=/usr/x86_64-w64-mingw32/include
clang-tidy --config-file=excel-xll/.clang-tidy --quiet excel-xll/src/xll.c excel-xll/tests/harness.c -- --target=x86_64-w64-mingw32 -isystem "$XLL_INC" -std=c11 -Icapi/include -Iexcel-xll/src
cppcheck --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --std=c11 --platform=win64 --quiet -Icapi/include -Iexcel-xll/src excel-xll/src/xll.c excel-xll/tests/harness.c
}

lint_kotlin() {
    for tool in javac kotlinc; do require_tool "$tool"; done
javac --release 22 -d "$OUT/kotlin-java" $(files java 'src/main/*.java')
kotlinc -Werror -jvm-target 22 -cp "$OUT/kotlin-java" -d "$OUT/kotlin" $(files kotlin '*.kt')
}

lint_php() {
    for tool in php; do require_tool "$tool"; done
for file in $(files php '*.php'); do php -l "$file" >/dev/null || return 1; done
}

lint_swift() {
    for tool in swiftc; do require_tool "$tool"; done
for file in $(files swift '*.swift'); do swiftc -frontend -parse -swift-version 6 "$file" || return 1; done
}

lint_vb() {
    for tool in dotnet; do require_tool "$tool"; done
dotnet format whitespace vb --folder --verify-no-changes
}

case "${1-}" in
    --all | --list) selected=$LANGUAGES ;;
    "") changes=$(changed) || exit 1; selected=$(printf '%s\n' "$changes" | cut -d/ -f1 | sort -u) ;;
    *) selected=$* ;;
esac
running=0
for language in $LANGUAGES; do
    [ -d "$language" ] && printf '%s\n' $selected | grep -qx "$language" || continue
    if [ "${1-}" = --list ]; then echo "$language"; continue; fi
    (
        function_name=$(printf '%s' "$language" | sed 's/-/_/g')
        # A separate shell with -e keeps a failed intermediate command from being hidden.
        (set -e; "lint_$function_name") >"$OUT/$language.txt" 2>&1
        result=$?
        if [ "$result" -ne 0 ]; then
            cat "$OUT/$language.txt"
            echo "lint: $language has findings"
            touch "$OUT/red"
        fi
        echo "lint: $language is done"
    ) &
    running=$((running + 1))
    if [ "$running" -eq 2 ]; then
        wait
        running=0
    fi
done
wait
test ! -e "$OUT/red"
