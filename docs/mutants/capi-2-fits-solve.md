Previously not caught: 2; killed by this row: 1; equivalent: 1.

Lines are those of the head of this row; they are the same as the lines that the row text names.

## Killed

| Location | Mutation | Observable difference and regression test |
|---|---|---|
| `capi/src/lib.rs:290:12`, `fits` | `len > bound` to `len >= bound` | `fits` makes no slice, so it can be called at `len == isize::MAX / size_of::<T>()` with no buffer; the real code accepts that length and the mutant rejects it, so `tests::fits_accepts_the_exact_byte_limit` in the `#[cfg(test)]` module of `capi/src/lib.rs` fails (checked by hand: the test fails with the change and passes without it). The same test checks that one element more gives code `2 * 256 + 1`, kind `invalid_input`, field `work` and reason `length overflows`. |

`fits` is a private helper. Each exported caller (`view` and `view_mut`) makes a slice of the
checked length right after the check, so no exported function can show the boundary without a
real buffer of that length. For this reason the test is in the `#[cfg(test)]` module, and the row
makes no file `capi/tests/mutants_2_fits_solve.rs`.

## Equivalent (no valid C caller can see the difference)

| Location | Mutation | Reason |
|---|---|---|
| `capi/src/lib.rs:240:16`, `solve` | `len > bound` to `len >= bound` | The two differ only at `len == isize::MAX / size_of::<T>()`, and at that length the real code calls `core::slice::from_raw_parts_mut(a, len)` (line 251) before the core checks anything, so a test must own a buffer of nearly `isize::MAX` bytes; no sound test can do that, and a dangling pointer would be undefined behaviour. |

The one-past-the-bound case of `solve` stays covered by
`solve_dense_rejects_overflowing_n_and_length_before_the_core` in `capi/tests/mutants_1_text_error.rs`.

## Timeout

| Location | Mutation | Loop limit |
|---|---|---|
| `capi/src/lib.rs:105:13`, `text` | `end -= 1` to `end /= 1` | In the real code the `while !s.is_char_boundary(end)` loop has a limit: `end` gets smaller by 1 each pass and index 0 is always a char boundary, so it stops after at most 3 passes (a UTF-8 char has at most 4 bytes). With the mutant, `end` does not change, so the loop runs with no limit when the cut falls inside a multibyte char. The tests `text_drops_two_byte_char_at_the_last_byte` and `text_drops_three_byte_char_at_the_last_byte` in `capi/tests/mutants_1_text_error.rs` reach that case, so cargo-mutants reports TIMEOUT, and that counts as detected. This row does not change the code. |

## Run

`cargo mutants` could not be run in this session (the command was not allowed), so step 1 of the
row was done by hand for the listed mutants: the `fits` change was put in by hand, the new test
failed, and the change was taken out again.
