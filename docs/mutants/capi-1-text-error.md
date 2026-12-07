Previously not caught: 3; killed by this row: 3; equivalent: 2.

Tests: `capi/tests/mutants_1_text_error.rs`. Lines are those of the head of this row (the row text
named lines 104 and 123; the code is now one line lower).

## Killed

| Location | Mutation | Observable difference and regression test |
|---|---|---|
| `capi/src/lib.rs:105`, `text` | `end -= 1` to `end += 1` | A multibyte character across the last free byte is copied, so the final byte of `field` or `reason` is not nul; `text_drops_two_byte_char_at_the_last_byte` and `text_drops_three_byte_char_at_the_last_byte` fail. |
| `capi/src/lib.rs:105`, `text` | `end -= 1` to `end /= 1` | The boundary loop never ends; the same tests do not finish and cargo-mutants reports TIMEOUT (detected). |
| `capi/src/lib.rs:124`, `error_code` | delete arm `Error::NotFinite` | The code becomes 7 (unknown), not 2; `not_finite_has_its_own_code_and_text` fails. |

The first cargo-mutants run of this row also reported 5 MISSED mutants outside the row list. Three
are now killed: `capi/src/lib.rs:240:9` `||` to `&&` and `240:16` `>` to `==` in `solve`, by
`solve_dense_rejects_overflowing_n_and_length_before_the_core`, and `capi/src/lib.rs:290:12` `>`
to `==` in `fits`, by `work_length_one_past_the_byte_limit_is_rejected`.

## Equivalent (no valid C caller can see the difference)

| Location | Mutation | Reason |
|---|---|---|
| `capi/src/lib.rs:240:16`, `solve` | `len > bound` to `len >= bound` | The two differ only at `len == isize::MAX / size_of::<T>()`, a buffer of nearly `isize::MAX` bytes that no caller can own, so the real code at that length already requires an invalid pointer and no sound test can call it. |
| `capi/src/lib.rs:290:12`, `fits` | `len > bound` to `len >= bound` | The two differ only at `len == isize::MAX / size_of::<T>()`, a buffer of nearly `isize::MAX` bytes that no caller can own, so the real code at that length already requires an invalid pointer and no sound test can call it. |
