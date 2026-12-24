/* Prototypes for CALL STATIC of capi/include/ricemath_aerobasic.h.
   cobc passes every BY REFERENCE item as unsigned char *, so pointer
   parameters are void * here. The scalar widths match the header:
   double, float, int32_t, uint32_t and size_t. Without a prototype,
   a float argument would be promoted to double. */
#ifndef RICEMATH_COBOL_CDECL_H
#define RICEMATH_COBOL_CDECL_H
#include <stddef.h>
#include <stdint.h>

/* COBOL RETURNING stores an int, so the scanned double is written through a pointer. */
int rm_cobol_scan_f64(const void *text, void *out);

int rm_aerobasic_solve_dense(void *a, size_t a_len, size_t n, void *out, void *detail);
int rm_aerobasic_solve_dense_f32(void *a, size_t a_len, size_t n, void *out, void *detail);
int rm_aerobasic_naca4_thickness(double t, double x, int32_t te, void *out, void *detail);
int rm_aerobasic_naca4_thickness_f32(float t, float x, int32_t te, void *out, void *detail);
int rm_aerobasic_naca4_camber(double m, double p, double x, void *out, void *detail);
int rm_aerobasic_naca4_camber_f32(float m, float p, float x, void *out, void *detail);
int rm_aerobasic_naca4_surface(double m, double p, double t, double x, int32_t te, void *out, void *detail);
int rm_aerobasic_naca4_surface_f32(float m, float p, float t, float x, int32_t te, void *out, void *detail);
int rm_aerobasic_naca4_thickness_max(double t, int32_t te, void *out, void *detail);
int rm_aerobasic_naca4_thickness_max_f32(float t, int32_t te, void *out, void *detail);
int rm_aerobasic_joukowski_point(double mux, double muy, double theta, void *out, void *detail);
int rm_aerobasic_joukowski_point_f32(float mux, float muy, float theta, void *out, void *detail);
int rm_aerobasic_joukowski_lift(double mux, double muy, double alpha, void *out, void *detail);
int rm_aerobasic_joukowski_lift_f32(float mux, float muy, float alpha, void *out, void *detail);
int rm_aerobasic_joukowski_cp(double mux, double muy, double alpha, double theta, void *out, void *detail);
int rm_aerobasic_joukowski_cp_f32(float mux, float muy, float alpha, float theta, void *out, void *detail);
int rm_aerobasic_lifting_line(double aspect_ratio, double taper, double alpha_root, double washout, double a0, size_t n, void *work, size_t work_len, void *out, void *detail);
int rm_aerobasic_lifting_line_f32(float aspect_ratio, float taper, float alpha_root, float washout, float a0, size_t n, void *work, size_t work_len, void *out, void *detail);
int rm_aerobasic_elliptic_wing(double aspect_ratio, double a0, double alpha, void *out, void *detail);
int rm_aerobasic_elliptic_wing_f32(float aspect_ratio, float a0, float alpha, void *out, void *detail);
int rm_aerobasic_naca5_constants(double design_cl, double p, void *out, void *detail);
int rm_aerobasic_naca5_constants_f32(float design_cl, float p, void *out, void *detail);
int rm_aerobasic_naca5_camber(double design_cl, double p, double x, void *out, void *detail);
int rm_aerobasic_naca5_camber_f32(float design_cl, float p, float x, void *out, void *detail);
int rm_aerobasic_naca5_surface(double design_cl, double p, double t, double x, int32_t te, void *out, void *detail);
int rm_aerobasic_naca5_surface_f32(float design_cl, float p, float t, float x, int32_t te, void *out, void *detail);
int rm_aerobasic_naca4_nodes(double m, double p, double t, int32_t te, void *out, size_t out_len, void *detail);
int rm_aerobasic_naca4_nodes_f32(float m, float p, float t, int32_t te, void *out, size_t out_len, void *detail);
int rm_aerobasic_hess_smith(const void *nodes, size_t nodes_len, double alpha, void *work, size_t work_len, void *cp, size_t cp_len, void *out, void *detail);
int rm_aerobasic_hess_smith_f32(const void *nodes, size_t nodes_len, float alpha, void *work, size_t work_len, void *cp, size_t cp_len, void *out, void *detail);
int rm_aerobasic_thin_naca4(double m, double p, double alpha, void *out, void *detail);
int rm_aerobasic_thin_naca4_f32(float m, float p, float alpha, void *out, void *detail);
int rm_aerobasic_thin_naca4_fourier(double m, double p, uint32_t n, void *out, void *detail);
int rm_aerobasic_thin_naca4_fourier_f32(float m, float p, uint32_t n, void *out, void *detail);
int rm_aerobasic_vlm(double aspect_ratio, double taper, double sweep, double alpha, size_t n, void *work, size_t work_len, void *out, void *detail);
int rm_aerobasic_vlm_f32(float aspect_ratio, float taper, float sweep, float alpha, size_t n, void *work, size_t work_len, void *out, void *detail);
int rm_aerobasic_vlm_general(double aspect_ratio, double taper, double sweep, double alpha, size_t strips, size_t rows, int32_t spacing, double dihedral, const void *camber_slope, size_t camber_slope_len, const void *moment_ref, void *work, size_t work_len, void *out, void *detail);
int rm_aerobasic_vlm_general_f32(float aspect_ratio, float taper, float sweep, float alpha, size_t strips, size_t rows, int32_t spacing, float dihedral, const void *camber_slope, size_t camber_slope_len, const void *moment_ref, void *work, size_t work_len, void *out, void *detail);
int rm_aerobasic_lifting_line_general(double aspect_ratio, double taper, const void *alpha, size_t alpha_len, double a0, void *work, size_t work_len, void *out, void *detail);
int rm_aerobasic_lifting_line_general_f32(float aspect_ratio, float taper, const void *alpha, size_t alpha_len, float a0, void *work, size_t work_len, void *out, void *detail);
int rm_aerobasic_naca5_reflex_constants(int32_t designation, void *out, void *detail);
int rm_aerobasic_naca5_reflex_constants_f32(int32_t designation, void *out, void *detail);
int rm_aerobasic_naca5_reflex_camber(int32_t designation, double design_cl, double x, void *out, void *detail);
int rm_aerobasic_naca5_reflex_camber_f32(int32_t designation, float design_cl, float x, void *out, void *detail);
int rm_aerobasic_naca5_reflex_surface(int32_t designation, double design_cl, double t, double x, int32_t te, void *out, void *detail);
int rm_aerobasic_naca5_reflex_surface_f32(int32_t designation, float design_cl, float t, float x, int32_t te, void *out, void *detail);
int rm_aerobasic_naca6_mean_line(double a, double design_cl, double x, void *out, void *detail);
int rm_aerobasic_naca6_mean_line_f32(float a, float design_cl, float x, void *out, void *detail);
int rm_aerobasic_naca6_mean_line_g_h(double a, void *out, void *detail);
int rm_aerobasic_naca6_mean_line_g_h_f32(float a, void *out, void *detail);
/* Trampoline of nonlinear.c: calls lifting_line_nonlinear with a C section function that
   calls the COBOL program at entry as entry(station, angle, result, params). */
int rm_cobol_lifting_line_nonlinear(double aspect_ratio, double taper, const void *alpha, size_t alpha_len, void *entry, const void *params, double damping, double tolerance, uint32_t max_steps, void *work, size_t work_len, void *out, void *detail);
int rm_aerobasic_error_kind(int32_t code);
void *rm_aerobasic_error_kind_name(int32_t code);
void *rm_aerobasic_version(void);
#endif
