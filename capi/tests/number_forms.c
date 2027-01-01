/* Checks the public number-form signatures and caller-owned error details. */
#include "ricemath_aerobasic.h"
#include <assert.h>

int main(void) {
    rm_ratio out = {0, 1};
    RmAerobasicErrorDetail detail;
    float single = 0.0f;
    assert(rm_aerobasic_knots_to_ms_ratio((rm_ratio){900, 1}, &out, &detail) == 0);
    assert(out.num == 463 && out.den == 1 && detail.code == 0);
    assert(rm_aerobasic_knots_to_ms_i64(INT64_C(900), &out, NULL) == 0);
    assert(out.num == 463 && out.den == 1);
    assert(rm_aerobasic_knots_to_ms_f32(900.0f, &single, NULL) == 0);
    assert(single == 463.0f);
    assert(rm_aerobasic_knots_to_ms_ratio((rm_ratio){1, 0}, &out, &detail) != 0);
    assert(out.num == 463 && out.den == 1);
    return 0;
}
