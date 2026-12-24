#include "ricemath_aerobasic.h"
#include <stdio.h>

int main(void) {
    double x[] = {0, 0.25, 0.5, 1}, u[] = {5, 5, 5, 5};
    float xf[] = {0, 0.25f, 0.5f, 1}, uf[] = {5, 5, 5, 5};
    double out;
    float outf;
    RmAerobasicErrorDetail detail;
    if (rm_aerobasic_thwaites_theta(x, u, 4, 1e-5, &out, &detail) != 0) return 1;
    printf("thwaites_theta %.17g\n", (double) out);
    if (rm_aerobasic_thwaites_theta_f32(xf, uf, 4, 1e-5f, &outf, &detail) != 0) return 1;
    printf("thwaites_theta_f32 %.17g\n", (double) outf);
    if (rm_aerobasic_thwaites_lambda(0.001, 1e-5, 0.1, &out, &detail) != 0) return 1;
    printf("thwaites_lambda %.17g\n", (double) out);
    if (rm_aerobasic_thwaites_lambda_f32(0.001f, 1e-5f, 0.1f, &outf, &detail) != 0) return 1;
    printf("thwaites_lambda_f32 %.17g\n", (double) outf);
    if (rm_aerobasic_thwaites_h_cb(0.02, &out, &detail) != 0) return 1;
    printf("thwaites_h_cb %.17g\n", (double) out);
    if (rm_aerobasic_thwaites_h_cb_f32(0.02f, &outf, &detail) != 0) return 1;
    printf("thwaites_h_cb_f32 %.17g\n", (double) outf);
    if (rm_aerobasic_kp_delta_star_ratio(0.02, &out, &detail) != 0) return 1;
    printf("kp_delta_star_ratio %.17g\n", (double) out);
    if (rm_aerobasic_kp_delta_star_ratio_f32(0.02f, &outf, &detail) != 0) return 1;
    printf("kp_delta_star_ratio_f32 %.17g\n", (double) outf);
    if (rm_aerobasic_kp_theta_ratio(0.02, &out, &detail) != 0) return 1;
    printf("kp_theta_ratio %.17g\n", (double) out);
    if (rm_aerobasic_kp_theta_ratio_f32(0.02f, &outf, &detail) != 0) return 1;
    printf("kp_theta_ratio_f32 %.17g\n", (double) outf);
    if (rm_aerobasic_kp_wall_shear_parameter(0.02, &out, &detail) != 0) return 1;
    printf("kp_wall_shear_parameter %.17g\n", (double) out);
    if (rm_aerobasic_kp_wall_shear_parameter_f32(0.02f, &outf, &detail) != 0) return 1;
    printf("kp_wall_shear_parameter_f32 %.17g\n", (double) outf);
    return 0;
}
