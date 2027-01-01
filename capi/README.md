# C library

The C ABI, caller-owned buffers and error details are described in [the C API page](../docs/c-api.md).

## Number types

Plain forms take and give `double`; `_f32` forms take and give `float`.
`_ratio` takes `rm_ratio { int64_t num; int64_t den; }` for each real input.
Exact results use the same reduced ratio type; rounded results keep `double`.
A zero denominator or an exact result outside signed 64-bit numerator/denominator storage is an error.
`_i64` takes `int64_t` inputs and gives the same result type as `_ratio`.
It is necessary because C silently converts `int64_t` to `double`, including above 2^53.
An `int32_t` fits `_i64` without loss. Rounded forms reject unrepresentable integers,
including 2^53 + 1, also when passed as an integral ratio.

With writable `double value`, `float single` and `rm_ratio ratio`:

| Call | Output | Status |
| --- | --- | --- |
| `rm_aerobasic_knots_to_ms(900, &value, NULL)` | `463` | 0 |
| `rm_aerobasic_knots_to_ms_f32(900.0f, &single, NULL)` | `463` | 0 |
| `rm_aerobasic_knots_to_ms_ratio((rm_ratio){900, 1}, &ratio, NULL)` | `{463, 1}` | 0 |
| `rm_aerobasic_knots_to_ms_i64(INT64_C(900), &ratio, NULL)` | `{463, 1}` | 0 |

Errors leave outputs unchanged and write caller-owned detail storage when provided.
The [exclusions](../docs/c-number-form-exclusions.md) name functions without forms and explain why.
The generator reads the shared [number-form index](../docs/number-forms.tsv).
