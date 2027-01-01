# Exact numbers in Rust

The owner's exact-number rule applies to new arithmetic. An exact number contains
no measurement: it is an integer, a fraction of integers in a formula, a number
defined by a standard, or a mathematical constant. Round it to the float type
only once. This task changes no existing library number or public name.

The rule has seven parts:

- a. Write a fraction as two integers and one division in the float type:
  `1.0 / 3.0`, never `0.3333333333333333`.
- b. Combine exact factors before rounding: `(2/3) * (9/4)` becomes the one
  fraction `3/2`.
- c. Use the fewest roundings. For `1/q`, divide by the integer (`x / 3.0`);
  otherwise multiply by one constant.
- d. For an integer exponent, use products or `powi`. Use `sqrt` for `1/2`,
  `cbrt` for `1/3`, and `pow` with one constant for another fixed `p/q`.
- e. Take mathematical constants from `core::f64::consts` (or `f32`), or use
  one constant with 17 significant digits and its exact formula in a comment.
  Write all digits of a number that a standard defines. This does not authorize
  reading a paid standard or adding a dependency.
- f. Write powers of ten as `1eN` with nonnegative `N`. Divide instead of using
  a negative exponent: `x / 1e7`.
- g. A measured, fitted or chosen number is not exact. Write it as its source
  prints it, and mark it `cited` with the citation from its documentation.

## Gate check and marks

Run `python3 -I tools/check_exact_numbers.py --self-test` to check the scanner's
in-memory cases, then `python3 -I tools/check_exact_numbers.py` to check the scope.
The gate runs these commands through `tools/gate.d/15-exact-numbers.sh`.
A successful check prints `check_exact_numbers: ok`. A refused literal produces
`<file>:<line>: literal <literal> is not exact; use a fraction or mark` and exit 1.
A missing scope file or a listed path that is not a file also causes failure.

The scanner checks decimal number tokens with a point, exponent or float suffix.
It removes underscores and float suffixes and uses exact rational arithmetic;
an integer value or a power-of-two denominator passes. It ignores Rust comments
(including nested block comments), strings, raw strings, character literals,
integer literals, tuple indices, ranges and integer method calls. Lifetimes are
not character literals. Scanning stops at a code line `#[cfg(test)]`.

Only these line comments authorize otherwise refused decimal literals:

- `// cited: <source>` on the literal's line: measured, fitted or chosen values,
  with their documentation's citation.
- `// cited-begin: <source>` through `// cited-end`: a region of such values.
- `// exact-ok: <reason>` on the literal's line: only an algorithm tolerance or
  limit, never a formula coefficient.
- `// exact-ok-begin: <reason>` through `// exact-ok-end`: only a table of
  mathematical constants under rule e; the reason gives the formula or generator.

A mark must start the comment text; `// note: cited: x` does not authorize a
literal. Each colon needs nonempty text. A region ends at its matching end mark;
numbers on following lines need their own authorization. Marks inside strings
or block comments do not authorize literals. Reviewers check the meaning of a
mark: the scanner checks its syntax and coverage, not whether a source actually
supports a coefficient. The scanner also cannot establish algebraic equivalence
or enforce every rewrite of parts b through f; those remain review rules.

## Scope and deferred files

`tools/exact_scope.txt` contains **23** sorted paths. They are the tracked,
handwritten Rust sources that already pass. A task adding a source file with new
functions adds its path to this scope. Generated files stay outside it. No library
source was edited to obtain this scope.

The baseline inventory contains 41 Rust source files outside a `generated`
folder: 23 pass, and the following 18 contain **296** refused literals. The counts
come from this checker, not hand-entered fixture values. These files remain out
of scope for a later task. The coefficient file also identifies its generator in
its module documentation.

| Source file | Refused literals |
|---|---:|
| `src/airspeed.rs` | 1 |
| `src/atmosphere.rs` | 10 |
| `src/naca4.rs` | 13 |
| `src/naca4/uncertain_forms.rs` | 8 |
| `src/naca4/uncertain_more.rs` | 4 |
| `src/naca5.rs` | 2 |
| `src/naca5/uncertain_forms.rs` | 6 |
| `src/naca5_reflexed.rs` | 11 |
| `src/naca6_thickness.rs` | 7 |
| `src/naca6_thickness/coeffs.rs` | 128 |
| `src/simd/aarch64.rs` | 6 |
| `src/simd/x86_64.rs` | 6 |
| `src/thwaites.rs` | 26 |
| `src/thwaites/uncertain_forms.rs` | 54 |
| `src/uncertain.rs` | 6 |
| `src/uncertain_multi.rs` | 2 |
| `src/vlm.rs` | 2 |
| `src/vlm_general.rs` | 4 |

The 13 files under `src/generated/` are excluded as generated code, irrespective
of their decimal literals. This inventory documents existing debt; it changes no
floating-point result and supplies no new scientific constants or data tables.
