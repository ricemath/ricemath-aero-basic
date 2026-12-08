Previously not caught: 1; killed by this row: 0; equivalent: 1.

Lines are those of the head of this row; they are the same as the lines that the row text names.
This row adds no test file: no sound test can kill the one MISSED mutant. The same MISSED and
TIMEOUT mutants are in `capi-4-solve.md`.

## Equivalent (no valid C caller can see the difference)

| Location | Mutation | Reason |
|---|---|---|
| `capi/src/lib.rs:240:16`, `solve` | `len > bound` to `len >= bound` | The two differ only at `len == isize::MAX.unsigned_abs() / size_of::<T>()`, where the real code calls `core::slice::from_raw_parts_mut(a, len)` (line 251) and so needs a caller buffer of nearly `isize::MAX` bytes, which a test cannot own. |

A shorter or dangling buffer at that length is undefined behaviour, so a test must not use one.
A test in the `#[cfg(test)]` module has the same limit, because `solve` makes the slice itself.
A way to separate the check from the slice needs a change to the code of `solve`, and this row
is tests only.

## Timeout

| Location | Mutation | Loop limit |
|---|---|---|
| `capi/src/lib.rs:105:13`, `text` | `end -= 1` to `end /= 1` | The real `while !s.is_char_boundary(end)` loop stops, because `end` gets smaller on each pass and index 0 is a char boundary; the changed line leaves `end` as it is, so the changed loop has no limit when the cut is inside a multibyte char. |

The tests `text_drops_two_byte_char_at_the_last_byte` and
`text_drops_three_byte_char_at_the_last_byte` in `capi/tests/mutants_1_text_error.rs` cut inside
a multibyte char.

## Run

`cargo mutants` did not run in this session, because the command needed an approval. The MISSED
mutant was put in by hand: all tests of `ricemath-aero-basic-capi` passed with it, and the change
was then taken out. The TIMEOUT mutant was checked by reading the code only.
