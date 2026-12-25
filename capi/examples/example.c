/* Example of docs/c-api.md: typical calls and one failed call of the C library. */
#include "ricemath_aerobasic.h"
#include <stdio.h>

int main(void)
{
    double out[4] = {0, 0, 0, 0};
    float out32[4] = {0, 0, 0, 0};
    double work[64] = {0};
    RmAerobasicErrorDetail detail = {0};
    int32_t code = 0;
    int failed = 0;

    (void)printf("version %s\n", rm_aerobasic_version());
    failed |= rm_aerobasic_naca4_thickness(0.12, 0.3, 0, out, &detail);
    (void)printf("naca4_thickness t=0.12 x=0.3: %.15g\n", out[0]);
    failed |= rm_aerobasic_naca5_camber(0.3, 0.15, 0.25, out, &detail);
    (void)printf("naca5_camber cl=0.3 p=0.15 x=0.25: %.15g %.15g\n", out[0], out[1]);
    failed |= rm_aerobasic_joukowski_lift(0.1, 0.1, 0.05, out, &detail);
    (void)printf("joukowski_lift mu=(0.1,0.1) alpha=0.05: %.15g %.15g %.15g\n",
                 out[0], out[1], out[2]);
    failed |= rm_aerobasic_lifting_line(8, 0.5, 0.05, 0, 6.283185307179586, 4,
                                        work, 64, out, &detail);
    (void)printf("lifting_line AR=8 taper=0.5 n=4: %.15g %.15g %.15g\n",
                 out[0], out[1], out[2]);
    failed |= rm_aerobasic_thin_naca4_f32(0.02f, 0.4f, 0.05f, out32, &detail);
    (void)printf("thin_naca4_f32 m=0.02 p=0.4 alpha=0.05: %.6g %.6g %.6g %.6g\n",
                 (double)out32[0], (double)out32[1], (double)out32[2], (double)out32[3]);
    /* The plain functions take SI units: change knots and feet with the unit helpers first. */
    double speed = 0.0;
    failed |= rm_aerobasic_knots_to_ms(250.0, out, &detail);
    speed = out[0];
    failed |= rm_aerobasic_feet_to_m(35000.0, out, &detail);
    failed |= rm_aerobasic_tas_from_cas_at_altitude(speed, out[0], out, &detail);
    (void)printf("tas_from_cas_at_altitude cas=250 kn altitude=35000 ft: %.15g m/s\n", out[0]);

    code = rm_aerobasic_naca4_thickness(0.0, 0.3, 0, out, &detail);
    (void)printf("failed call naca4_thickness t=0: code %d kind %d %s position %d\n",
                 (int)code, (int)rm_aerobasic_error_kind(code),
                 rm_aerobasic_error_kind_name(code), (int)code / 256 - 1);
    (void)printf("detail field \"%s\" reason \"%s\"\n", detail.field, detail.reason);
    return failed != 0 || code == 0;
}
