Previously not caught: 1; killed by this row: 0; equivalent: 1.

Lines are those of the head of this row; they are the same as the lines that the row text names.
This row adds no test file: the one MISSED mutant is equivalent, and the TIMEOUT mutant is
already detected by existing tests.

## Equivalent (no valid C caller can see the difference)

| Location | Mutation | Reason |
|---|---|---|
| `capi/src/lib.rs:240:16`, `solve` | `len > bound` to `len >= bound` | The two differ only at `len == isize::MAX / size_of::<T>()`, and at that length the real code calls `core::slice::from_raw_parts_mut(a, len)` (line 251) before the core checks the length, so a test must own a buffer of nearly `isize::MAX` bytes, which no process address space can hold; a dangling pointer would be undefined behaviour, and `T` is only `f32` or `f64`, so no zero-sized element can make the slice sound. |

The one-past-the-bound case of `solve` stays covered by
`solve_dense_rejects_overflowing_n_and_length_before_the_core` in
`capi/tests/mutants_1_text_error.rs`. The private helper `solve` cannot be tested in the
`#[cfg(test)]` module either, for the same reason: it makes the slice itself.

## Timeout

| Location | Mutation | Loop limit |
|---|---|---|
| `capi/src/lib.rs:105:13`, `text` | `end -= 1` to `end /= 1` | In the real code the `while !s.is_char_boundary(end)` loop has a limit: `end` gets smaller by 1 on each pass and a UTF-8 char has at most 4 bytes, so the loop stops after at most 3 passes. With the mutant, `end` does not change, so the loop runs with no limit when the cut falls inside a multibyte char; `text_drops_two_byte_char_at_the_last_byte` and `text_drops_three_byte_char_at_the_last_byte` in `capi/tests/mutants_1_text_error.rs` reach that case, so cargo-mutants reports TIMEOUT, which counts as detected. This row does not change the code. |

## Run

`cargo mutants` could not be run in this session (the command was not allowed), so step 1 of the
row was done from the row list: each listed mutant was found by its function and operator at the
named line and checked against the code.
