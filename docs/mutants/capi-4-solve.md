Previously not caught: 1; killed by this row: 0; equivalent: 1.

Lines are those of the head of this row; they are the same as the lines that the row text names.
This row adds no test file: the one MISSED mutant is equivalent, and the TIMEOUT mutant is
already detected by existing tests. The same two mutants are in `capi-2-fits-solve.md` and
`capi-3-solve.md`, and the code of `solve` and `text` has not changed since those rows.

## Equivalent (no valid C caller can see the difference)

| Location | Mutation | Reason |
|---|---|---|
| `capi/src/lib.rs:240:16`, `solve` | `len > bound` to `len >= bound` | The two differ only at `len == isize::MAX.unsigned_abs() / size_of::<T>()`, and at that length the real code calls `core::slice::from_raw_parts_mut(a, len)` (line 251) before `solve_dense` checks `n * (n + 1) == a.len()` (`src/linalg.rs:65`), so a sound test must own a buffer of nearly `isize::MAX` bytes, which no process address space can hold, and a shorter buffer breaks the `# Safety` contract of `rm_aerobasic_solve_dense` (undefined behaviour). |

Why no other test reaches it:

- `T` is only `f32` or `f64` (the two exports of the `export!` macro), so no zero-sized element
  can make a slice of that length sound.
- `solve` is a private helper that makes the slice itself, so a test in the `#[cfg(test)]`
  module of `capi/src/lib.rs` has the same problem; unlike `fits` (line 290), the check and the
  slice are in one function.
- The one-past-the-bound case of `solve` stays covered by
  `solve_dense_rejects_overflowing_n_and_length_before_the_core` in
  `capi/tests/mutants_1_text_error.rs`.

A way to kill this mutant needs a change outside a `#[cfg(test)]` module (for example, `solve`
calls `fits::<T>(len, "a", p)` before it makes the slice, as `view_mut` does); this row is
tests only, so it makes no such change.

## Timeout

| Location | Mutation | Loop limit |
|---|---|---|
| `capi/src/lib.rs:105:13`, `text` | `end -= 1` to `end /= 1` | In the real code the `while !s.is_char_boundary(end)` loop has a limit: `end` gets smaller by 1 on each pass and index 0 is always a char boundary, so the loop stops after at most 3 passes (a UTF-8 char has at most 4 bytes). With the mutant, `end` does not change, so the loop runs with no limit when the cut falls inside a multibyte char; `text_drops_two_byte_char_at_the_last_byte` and `text_drops_three_byte_char_at_the_last_byte` in `capi/tests/mutants_1_text_error.rs` reach that case, so cargo-mutants reports TIMEOUT, which counts as detected. Only the mutant can loop with no limit; the real code needs no change. |

## Run

`cargo mutants` could not be run in this session (the command needed an approval that was not
given), so step 1 of the row was done from the row list: each listed mutant was found by its
function and operator at the named line and checked against the code.
