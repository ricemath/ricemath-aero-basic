Plan: add excel-xll/ (xll_abi.h, xll.c, udf_list.h, harness.c, .clang-tidy), XLL steps in tools/gate.sh, AGENTS item, PROVENANCE row.
Tools mingw, wine, clang-tidy, cppcheck and the windows-gnu target are present, so the steps run for real.
Wine run and clang-tidy fixes not finished: wine needs approval here; clang-tidy reports include-cleaner, multilevel-pointer casts (use explicit casts), complexity in harness.c. Next: fix those, run wine.
