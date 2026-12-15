Not caught before this row: 1; killed by this row: 1; listed as equivalent: 0.

| Location | Mutation | Result |
|---|---|---|
| capi/src/lib.rs `solve`, `len > isize::MAX / size_of::<T>()` | `>` to `>=` | Killed by `length_at_bound_reaches_core_check`, which passes the exact bound. |

## Timeout

| Location | Mutation | Limit on the loop? |
|---|---|---|
| capi/src/lib.rs `text`, `end -= 1` | `-=` to `/=` | No. `end /= 1` never changes `end`, so the `while !s.is_char_boundary(end)` loop does not end when `end` is inside a multibyte character. The real code is correct; the code is not changed in this row. The location is reported here for the owner. |
