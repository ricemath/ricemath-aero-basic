/* Given the C ABI, when called from C99, then layouts, values and faults agree. */
#include "ricemath_aerobasic.h"
#include <math.h>
#include <stdio.h>
#include <string.h>
#include <stddef.h>
#include <stdint.h>

static unsigned checks;
static int failed;

static void check(int ok, const char *name)
{
    ++checks;
    if (ok == 0) {
        (void)printf("FAIL: %s\n", name);
        failed = 1;
    }
}

static void detail_check(int32_t code, const RmAerobasicErrorDetail *detail,
                         int32_t want, const char *field, const char *reason)
{
    check(code == want, field);
    check(detail->code == want, "detail code");
    check(detail->set == 0, "detail set");
    check(strcmp(detail->field, field) == 0, "detail field");
    check(strcmp(detail->reason, reason) == 0, "detail reason");
    check(detail->expected == 0 && detail->found == 0 && detail->index == 0,
          "unset integers");
    check(detail->expected_value == 0 && detail->found_value == 0,
          "unset reals");
}

/* One definition emits identical checks for the double and float exports.
 * Exact zero results below use cases.tsv: t0, s0, p0, c0, t13, f22, e3.
 * Other successes check status and physical ranges, without rounded oracles.
 */
#define DEFINE_SMOKE(T, SUFFIX, TAG) \
static void geometry_##TAG(void) \
{ \
    T out[4] = {99, 99, 99, 99}; \
    RmAerobasicErrorDetail detail; \
    (void)memset(&detail, 0x7f, sizeof detail); \
    detail_check(rm_aerobasic_naca4_thickness##SUFFIX((T)0.12, 0, 0, out, &detail), \
                 &detail, 0, "", ""); \
    check(out[0] == 0 && out[1] == 99, "thickness exact zero and extent " #TAG); \
    check(rm_aerobasic_naca4_camber##SUFFIX((T)0.02, (T)0.4, 0, out, &detail) == 0, "camber " #TAG); \
    check(out[0] == 0, "camber exact zero " #TAG); \
    check(rm_aerobasic_naca4_surface##SUFFIX((T)0.02, (T)0.4, (T)0.12, 0, 0, out, &detail) == 0, "surface " #TAG); \
    check(out[0] == 0 && out[1] == 0 && out[2] == 0 && out[3] == 0, "surface exact zeros " #TAG); \
    check(rm_aerobasic_naca4_thickness_max##SUFFIX((T)0.12, 0, out, &detail) == 0, "thickness max " #TAG); \
    check(out[0] > 0 && out[0] < 1 && out[1] > 0, "thickness max range " #TAG); \
    check(rm_aerobasic_naca5_constants##SUFFIX((T)0.3, (T)0.15, out, &detail) == 0, "naca5 constants " #TAG); \
    check(out[0] > 0 && out[0] < 1 && out[1] > 0, "naca5 constants range " #TAG); \
    check(rm_aerobasic_naca5_camber##SUFFIX((T)0.3, (T)0.15, 0, out, &detail) == 0, "naca5 camber " #TAG); \
    check(out[0] == 0, "naca5 camber exact zero " #TAG); \
    check(rm_aerobasic_naca5_surface##SUFFIX((T)0.3, (T)0.15, (T)0.12, 0, 0, out, &detail) == 0, "naca5 surface " #TAG); \
    check(out[0] == 0 && out[1] == 0 && out[2] == 0 && out[3] == 0, "naca5 surface exact zeros " #TAG); \
} \
static void flow_##TAG(void) \
{ \
    T out[4] = {0}; \
    RmAerobasicErrorDetail detail = {0}; \
    check(rm_aerobasic_joukowski_point##SUFFIX(0, 0, 0, out, &detail) == 0, "Joukowski point " #TAG); \
    check(out[0] == 2 && out[1] == 0, "Joukowski point exact " #TAG); \
    check(rm_aerobasic_joukowski_lift##SUFFIX((T)0.1, (T)0.1, 0, out, &detail) == 0, "Joukowski lift " #TAG); \
    check(isfinite(out[0]) && out[0] > 0, "Joukowski lift positive " #TAG); \
    check(rm_aerobasic_joukowski_cp##SUFFIX((T)0.1, (T)0.1, 0, 1, out, &detail) == 0, "Joukowski cp " #TAG); \
    check(isfinite(out[0]) && out[0] <= 1, "Joukowski cp range " #TAG); \
    check(rm_aerobasic_thin_naca4##SUFFIX(0, 0, (T)0.05, out, &detail) == 0, "thin airfoil " #TAG); \
    check(out[0] == 0, "thin exact zero " #TAG); \
    check(rm_aerobasic_thin_naca4_fourier##SUFFIX((T)0.04, (T)0.5, 2, out, &detail) == 0, "Fourier " #TAG); \
    check(out[0] == 0, "Fourier exact zero " #TAG); \
    check(rm_aerobasic_elliptic_wing##SUFFIX(8, (T)6.283185307179586, 0, out, &detail) == 0, "elliptic wing " #TAG); \
    check(out[0] == 0 && out[1] == 0, "elliptic exact zeros " #TAG); \
} \
static void solvers_##TAG(void) \
{ \
    T out[4] = {0}; \
    T work[4096] = {0}; \
    T nodes[50] = {0}; \
    T cp[24] = {0}; \
    T matrix[6] = {1, 0, 2, 0, 1, 3}; \
    RmAerobasicErrorDetail detail = {0}; \
    check(rm_aerobasic_solve_dense##SUFFIX(matrix, 6, 2, out, &detail) == 0, "solve " #TAG); \
    check(out[0] == 2 && out[1] == 3, "identity solve " #TAG); \
    check(rm_aerobasic_naca4_nodes##SUFFIX((T)0.02, (T)0.4, (T)0.12, 1, nodes, 25, &detail) == 0, "nodes " #TAG); \
    check(nodes[24] == 0 && nodes[25] == 0, "nodes exact leading edge " #TAG); \
    check(rm_aerobasic_hess_smith##SUFFIX(nodes, 25, 0, work, 4096, cp, 24, out, &detail) == 0, "panels " #TAG); \
    check(isfinite(out[0]) && isfinite(cp[0]), "panel finite results " #TAG); \
    check(rm_aerobasic_lifting_line##SUFFIX(8, 1, (T)0.05, 0, (T)6.283185307179586, 4, work, 4096, out, &detail) == 0, "lifting line " #TAG); \
    check(out[0] > 0 && out[1] > 0, "lifting line positive " #TAG); \
    { T bx[3] = {0, 1, 2}; T bu[3] = {1, 1, 1}; \
      check(rm_aerobasic_thwaites_theta##SUFFIX(bx, bu, 3, (T)1.5e-5, out, &detail) == 0 && out[0] > 0, "thwaites theta " #TAG); \
      check(rm_aerobasic_thwaites_theta##SUFFIX(bx, bu, 1, (T)1.5e-5, out, &detail) != 0, "thwaites theta short " #TAG); } \
    check(rm_aerobasic_thwaites_lambda##SUFFIX((T)0.001, (T)1.5e-5, 10, out, &detail) == 0 && out[0] > 0, "thwaites lambda " #TAG); \
    check(rm_aerobasic_thwaites_l_cb##SUFFIX(0, out, &detail) == 0 && fabs((double)out[0] - 0.22) < 1e-6, "thwaites l " #TAG); \
    check(rm_aerobasic_thwaites_h_cb##SUFFIX(0, out, &detail) == 0 && fabs((double)out[0] - 2.59) < 0.02, "thwaites h " #TAG); \
    check(rm_aerobasic_kp_delta_star_ratio##SUFFIX(0, out, &detail) == 0 && fabs((double)out[0] - 0.3) < 1e-6, "kp delta star " #TAG); \
    check(rm_aerobasic_kp_theta_ratio##SUFFIX(0, out, &detail) == 0 && fabs((double)out[0] - 37.0 / 315.0) < 1e-6, "kp theta " #TAG); \
    check(rm_aerobasic_kp_wall_shear_parameter##SUFFIX(0, out, &detail) == 0 && out[0] == 2, "kp wall shear " #TAG); \
    check(rm_aerobasic_head_h1_cb##SUFFIX((T)1.4, out, &detail) == 0 && out[0] > (T)3.3, "head h1 " #TAG); \
    check(rm_aerobasic_head_entrainment_f_cb##SUFFIX((T)4, out, &detail) == 0 && out[0] > 0, "head f " #TAG); \
    check(rm_aerobasic_ludwieg_tillmann_cf##SUFFIX((T)1.4, 1000, out, &detail) == 0 && out[0] > 0, "ludwieg tillmann " #TAG); \
    check(rm_aerobasic_head_h1_cb##SUFFIX((T)1.1, out, &detail) != 0 && detail.code == 257, "head h1 pole " #TAG); \
    check(rm_aerobasic_vlm##SUFFIX(8, 1, 0, (T)0.05, 4, work, 4096, out, &detail) == 0, "vlm " #TAG); \
    check(out[0] > 0 && out[1] > 0, "vlm positive " #TAG); \
} \
static void faults_##TAG(void) \
{ \
    T out[4] = {99, 99, 99, 99}; \
    T buffer[4] = {1, 2, 3, 4}; \
    T work[4] = {0}; \
    T cp[1] = {0}; \
    RmAerobasicErrorDetail detail = {0}; \
    detail_check(rm_aerobasic_solve_dense##SUFFIX(buffer, 4, 0, out, &detail), &detail, 769, "n", "must be at least 1"); \
    detail_check(rm_aerobasic_naca4_thickness##SUFFIX(0, 0, 0, out, &detail), &detail, 257, "t", "must be finite and greater than 0"); \
    detail_check(rm_aerobasic_naca5_constants##SUFFIX(0, (T)0.15, out, &detail), &detail, 257, "design_cl", "must be finite and greater than 0"); \
    detail_check(rm_aerobasic_joukowski_point##SUFFIX(0, 0, (T)NAN, out, &detail), &detail, 769, "theta", "must be finite"); \
    detail_check(rm_aerobasic_thin_naca4_fourier##SUFFIX(0, 0, 0, out, &detail), &detail, 769, "n", "must be in 1..=100000"); \
    detail_check(rm_aerobasic_naca4_nodes##SUFFIX(0, 0, 0, 0, out, 2, &detail), &detail, 769, "t", "must be finite and greater than 0"); \
    detail_check(rm_aerobasic_hess_smith##SUFFIX(buffer, 2, 0, work, 4, cp, 1, out, &detail), &detail, 257, "nodes", "must contain at least four points"); \
    detail_check(rm_aerobasic_lifting_line##SUFFIX(0, 1, 0, 0, 1, 1, buffer, 4, out, &detail), &detail, 257, "aspect_ratio", "must be finite and greater than 0"); \
    detail_check(rm_aerobasic_vlm##SUFFIX(0, 1, 0, 0, 2, buffer, 4, out, &detail), &detail, 257, "aspect_ratio", "must be finite and greater than 0"); \
    check(out[0] == 99 && out[1] == 99 && out[2] == 99 && out[3] == 99, "faults preserve output " #TAG); \
    check(buffer[0] == 1 && buffer[1] == 2 && buffer[2] == 3 && buffer[3] == 4, "faults preserve buffers " #TAG); \
    detail_check(rm_aerobasic_naca4_surface##SUFFIX(0, 0, 0, 0, 0, NULL, &detail), &detail, 1541, "out", "the pointer is null"); \
    check(out[0] == 99, "null out preserves sentinel " #TAG); \
    check(rm_aerobasic_naca4_thickness##SUFFIX(0, 0, 0, out, NULL) == 257, "null detail failure " #TAG); \
    check(out[0] == 99, "null detail failure preserves output " #TAG); \
    check(rm_aerobasic_naca4_thickness##SUFFIX((T)0.12, 0, 0, out, NULL) == 0 && out[0] == 0, "null detail success " #TAG); \
}

DEFINE_SMOKE(double, , f64)
DEFINE_SMOKE(float, _f32, f32)

static void layout(void)
{
    check(sizeof(RmAerobasicErrorDetail) == 208, "detail size");
    check(offsetof(RmAerobasicErrorDetail, code) == 0, "code offset");
    check(offsetof(RmAerobasicErrorDetail, set) == 4, "set offset");
    check(offsetof(RmAerobasicErrorDetail, expected) == 8, "expected offset");
    check(offsetof(RmAerobasicErrorDetail, found) == 16, "found offset");
    check(offsetof(RmAerobasicErrorDetail, index) == 24, "index offset");
    check(offsetof(RmAerobasicErrorDetail, expected_value) == 32, "expected_value offset");
    check(offsetof(RmAerobasicErrorDetail, found_value) == 40, "found_value offset");
    check(offsetof(RmAerobasicErrorDetail, field) == 48, "field offset");
    check(offsetof(RmAerobasicErrorDetail, reason) == 80, "reason offset");
}

static void fixed_functions(void)
{
    static const char *const names[] = {
        "ok", "invalid_input", "not_finite", "not_converged",
        "singular", "null_pointer", "panic", "unknown"
    };
    for (int32_t kind = 0; kind < 8; ++kind) {
        check(rm_aerobasic_error_kind(256 + kind) == kind, "packed kind");
        check(strcmp(rm_aerobasic_error_kind_name(256 + kind), names[kind]) == 0,
              "kind name");
    }
    check(strcmp(rm_aerobasic_error_kind_name(255), "unknown") == 0, "unknown kind");
    check(strcmp(rm_aerobasic_version(), "0.1.2") == 0, "version");
}

int main(void)
{
    layout();
    fixed_functions();
    geometry_f64();
    flow_f64();
    solvers_f64();
    faults_f64();
    geometry_f32();
    flow_f32();
    solvers_f32();
    faults_f32();
    (void)printf("%u checks\n", checks);
    return failed;
}
