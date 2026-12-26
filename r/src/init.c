#include <R.h>
#include <Rinternals.h>
#include <R_ext/Rdynload.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "ricemath_aerobasic.h"
#include "ricemath_aero_basic_uncertain.h"

#define STATUS_BAD_CALL 100

/* Reads a whole number in 0..max from the flat argument vector; 0 when it is not one. */
static int whole(double v, double max, size_t *out) {
  if (!(v >= 0.0) || v > max || v != floor(v)) return 0;
  *out = (size_t)v;
  return 1;
}

static double *zeros(size_t n) { return calloc(n + 1, sizeof(double)); }

/* Runs function number fn on the flat argument vector a (the order of the R wrappers).
   Gives the C code, or STATUS_BAD_CALL when the vector does not fit (no C call is made). */
static int run(int fn, const double *a, size_t na, double *out, size_t *nout, RmAerobasicErrorDetail *d) {
  size_t n = 0, k = 0, w = 0;
  double *work = NULL;
  int32_t rc;
  const double max = 100000.0;
  *nout = 0;
  switch (fn) {
  case 0: { /* n rows of n + 1 values */
    while ((n + 1) * (n + 2) <= na && n < 100000) n++;
    if (n == 0 || n * (n + 1) != na) return STATUS_BAD_CALL;
    double *m = zeros(na);
    if (!m) return STATUS_BAD_CALL;
    memcpy(m, a, na * sizeof(double));
    *nout = n;
    rc = rm_aerobasic_solve_dense(m, na, n, out, d);
    free(m);
    return rc;
  }
  case 1: if (na != 3 || !whole(a[2], 1, &k)) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_naca4_thickness(a[0], a[1], (int32_t)k, out, d);
  case 2: if (na != 3) return STATUS_BAD_CALL;
    *nout = 2; return rm_aerobasic_naca4_camber(a[0], a[1], a[2], out, d);
  case 3: if (na != 5 || !whole(a[4], 1, &k)) return STATUS_BAD_CALL;
    *nout = 4; return rm_aerobasic_naca4_surface(a[0], a[1], a[2], a[3], (int32_t)k, out, d);
  case 4: if (na != 2 || !whole(a[1], 1, &k)) return STATUS_BAD_CALL;
    *nout = 2; return rm_aerobasic_naca4_thickness_max(a[0], (int32_t)k, out, d);
  case 5: if (na != 3) return STATUS_BAD_CALL;
    *nout = 2; return rm_aerobasic_joukowski_point(a[0], a[1], a[2], out, d);
  case 6: if (na != 3) return STATUS_BAD_CALL;
    *nout = 3; return rm_aerobasic_joukowski_lift(a[0], a[1], a[2], out, d);
  case 7: if (na != 4) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_joukowski_cp(a[0], a[1], a[2], a[3], out, d);
  case 8: if (na != 6 || !whole(a[5], max, &n)) return STATUS_BAD_CALL;
    w = n * (n + 1); work = zeros(w); if (!work) return STATUS_BAD_CALL;
    *nout = 3; rc = rm_aerobasic_lifting_line(a[0], a[1], a[2], a[3], a[4], n, work, w, out, d);
    free(work); return rc;
  case 9: if (na != 3) return STATUS_BAD_CALL;
    *nout = 2; return rm_aerobasic_elliptic_wing(a[0], a[1], a[2], out, d);
  case 10: if (na != 2) return STATUS_BAD_CALL;
    *nout = 2; return rm_aerobasic_naca5_constants(a[0], a[1], out, d);
  case 11: if (na != 3) return STATUS_BAD_CALL;
    *nout = 2; return rm_aerobasic_naca5_camber(a[0], a[1], a[2], out, d);
  case 12: if (na != 5 || !whole(a[4], 1, &k)) return STATUS_BAD_CALL;
    *nout = 4; return rm_aerobasic_naca5_surface(a[0], a[1], a[2], a[3], (int32_t)k, out, d);
  case 13: if (na != 5 || !whole(a[3], 1, &k) || !whole(a[4], max, &n)) return STATUS_BAD_CALL;
    *nout = 2 * (n + 1);
    return rm_aerobasic_naca4_nodes(a[0], a[1], a[2], (int32_t)k, out, n + 1, d);
  case 14: { /* alpha, then the nodes as x, y pairs */
    if (na < 3 || (na - 1) % 2 != 0) return STATUS_BAD_CALL;
    size_t nodes = (na - 1) / 2;
    w = nodes * (nodes + 1);
    work = zeros(w);
    if (!work) return STATUS_BAD_CALL;
    *nout = 3 + (nodes - 1);
    rc = rm_aerobasic_hess_smith(a + 1, nodes, a[0], work, w, out + 3, nodes - 1, out, d);
    free(work);
    return rc;
  }
  case 15: if (na != 3) return STATUS_BAD_CALL;
    *nout = 4; return rm_aerobasic_thin_naca4(a[0], a[1], a[2], out, d);
  case 16: if (na != 3 || !whole(a[2], 4294967295.0, &n)) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_thin_naca4_fourier(a[0], a[1], (uint32_t)n, out, d);
  case 17: if (na != 5 || !whole(a[4], max, &n)) return STATUS_BAD_CALL;
    w = n * (n + 1); work = zeros(w); if (!work) return STATUS_BAD_CALL;
    *nout = 2; rc = rm_aerobasic_vlm(a[0], a[1], a[2], a[3], n, work, w, out, d);
    free(work); return rc;
  case 18: if (na < 1 || (na - 1) % 2 != 0) return STATUS_BAD_CALL;
    n = (na - 1) / 2;
    *nout = 1; return rm_aerobasic_thwaites_theta(a + 1, a + 1 + n, n, a[0], out, d);
  case 19: if (na != 3) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_thwaites_lambda(a[0], a[1], a[2], out, d);
  case 20: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_thwaites_l_cb(a[0], out, d);
  case 21: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_thwaites_h_cb(a[0], out, d);
  case 22: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_kp_delta_star_ratio(a[0], out, d);
  case 23: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_kp_theta_ratio(a[0], out, d);
  case 24: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_kp_wall_shear_parameter(a[0], out, d);
  case 25: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_head_h1_cb(a[0], out, d);
  case 26: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_head_entrainment_f_cb(a[0], out, d);
  case 27: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_ludwieg_tillmann_cf(a[0], a[1], out, d);
  case 28: if (na != 1 || !whole(a[0], 2147483647.0, &k)) return STATUS_BAD_CALL;
    *nout = 3; return rm_aerobasic_naca5_reflex_constants((int32_t)k, out, d);
  case 29: if (na != 3 || !whole(a[0], 2147483647.0, &k)) return STATUS_BAD_CALL;
    *nout = 2; return rm_aerobasic_naca5_reflex_camber((int32_t)k, a[1], a[2], out, d);
  case 30: if (na != 6 || !whole(a[0], 2147483647.0, &k) || !whole(a[5], 1, &n)) return STATUS_BAD_CALL;
    *nout = 4;
    return rm_aerobasic_naca5_reflex_surface((int32_t)k, a[1], a[2], a[3], (int32_t)n, out, d);
  case 31: if (na != 3) return STATUS_BAD_CALL;
    *nout = 2; return rm_aerobasic_naca6_mean_line(a[0], a[1], a[2], out, d);
  case 32: if (na != 1) return STATUS_BAD_CALL;
    *nout = 2; return rm_aerobasic_naca6_mean_line_g_h(a[0], out, d);
  case 33: { /* ar, taper, sweep, alpha, strips, rows, spacing, dihedral, xref, zref, slopes... */
    size_t rows = 0, sp = 0;
    if (na < 10 || !whole(a[4], max, &n) || !whole(a[5], max, &rows) || !whole(a[6], 1, &sp))
      return STATUS_BAD_CALL;
    /* A size the library rejects (strips, rows) needs no work space: it names the field. */
    w = (n <= 100 && rows <= 8) ? n * rows * (n * rows + 1) : 1;
    work = zeros(w); if (!work) return STATUS_BAD_CALL;
    *nout = 3;
    rc = rm_aerobasic_vlm_general(a[0], a[1], a[2], a[3], n, rows, (int32_t)sp, a[7], a + 10, na - 10,
                                  a + 8, work, w, out, d);
    free(work); return rc;
  }
  case 34: { /* ar, taper, a0, alpha... */
    if (na < 3) return STATUS_BAD_CALL;
    n = na - 3;
    w = n <= 500 ? n * (n + 1) : 1;
    work = zeros(w); if (!work) return STATUS_BAD_CALL;
    *nout = 3;
    rc = rm_aerobasic_lifting_line_general(a[0], a[1], a + 3, n, a[2], work, w, out, d);
    free(work); return rc;
  }
  case 35: if (na != 1) return STATUS_BAD_CALL;
    *nout = 4; return rm_aerobasic_standard_atmosphere(a[0], out, d);
  case 36: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_geopotential_altitude(a[0], a[1], out, d);
  case 37: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_geometric_altitude(a[0], a[1], out, d);
  case 38: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_pressure_altitude(a[0], out, d);
  case 39: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_density_altitude(a[0], out, d);
  case 40: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_prandtl_glauert(a[0], a[1], out, d);
  case 41: if (na != 3) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_impact_pressure_gamma(a[0], a[1], a[2], out, d);
  case 42: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_impact_pressure(a[0], a[1], out, d);
  case 43: if (na != 3) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_mach_from_impact_pressure_gamma(a[0], a[1], a[2], out, d);
  case 44: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_mach_from_impact_pressure(a[0], a[1], out, d);
  case 45: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_cas_from_mach(a[0], a[1], out, d);
  case 46: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_mach_from_cas(a[0], a[1], out, d);
  case 47: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_tas_from_mach(a[0], a[1], out, d);
  case 48: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_mach_from_tas(a[0], a[1], out, d);
  case 49: if (na != 3) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_cas_from_tas(a[0], a[1], a[2], out, d);
  case 50: if (na != 3) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_tas_from_cas(a[0], a[1], a[2], out, d);
  case 51: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_eas_from_mach(a[0], a[1], out, d);
  case 52: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_eas_from_tas(a[0], a[1], out, d);
  case 53: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_tas_from_eas(a[0], a[1], out, d);
  case 54: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_eas_from_cas(a[0], a[1], out, d);
  case 55: if (na != 3) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_dynamic_pressure_gamma(a[0], a[1], a[2], out, d);
  case 56: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_dynamic_pressure(a[0], a[1], out, d);
  case 57: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_dynamic_pressure_from_tas(a[0], a[1], out, d);
  case 58: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_compressibility_ratio(a[0], out, d);
  case 59: if (na != 3) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_total_temperature(a[0], a[1], a[2], out, d);
  case 60: if (na != 3) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_static_temperature(a[0], a[1], a[2], out, d);
  case 61: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_knots_to_ms(a[0], out, d);
  case 62: if (na != 1) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_feet_to_m(a[0], out, d);
  case 63: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_impact_pressure_at_altitude(a[0], a[1], out, d);
  case 64: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_cas_from_mach_at_altitude(a[0], a[1], out, d);
  case 65: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_mach_from_cas_at_altitude(a[0], a[1], out, d);
  case 66: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_tas_from_mach_at_altitude(a[0], a[1], out, d);
  case 67: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_tas_from_cas_at_altitude(a[0], a[1], out, d);
  case 68: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_cas_from_tas_at_altitude(a[0], a[1], out, d);
  case 69: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_eas_from_cas_at_altitude(a[0], a[1], out, d);
  case 70: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_dynamic_pressure_at_altitude(a[0], a[1], out, d);
  case 71: if (na != 4) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_sutherland_viscosity(a[0], a[1], a[2], a[3], out, d);
  case 72: if (na != 2) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_kinematic_viscosity(a[0], a[1], out, d);
  case 73: if (na != 4) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_reynolds_number(a[0], a[1], a[2], a[3], out, d);
  case 74: if (na != 4) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_reynolds_per_length(a[0], a[1], a[2], a[3], out, d);
  case 75: if (na != 3 || !whole(a[0], 2147483647.0, &k)) return STATUS_BAD_CALL;
    *nout = 2; return rm_aerobasic_naca6_thickness((int32_t)k, a[1], a[2], out, d);
  case 76: if (na != 1 || !whole(a[0], 2147483647.0, &k)) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_naca6_thickness_max((int32_t)k, out, d);
  case 77: if (na != 2 || !whole(a[0], 2147483647.0, &k)) return STATUS_BAD_CALL;
    *nout = 1; return rm_aerobasic_naca6_leading_edge_radius((int32_t)k, a[1], out, d);
  case 78: if (na != 5 || !whole(a[0], 2147483647.0, &k)) return STATUS_BAD_CALL;
    *nout = 4; return rm_aerobasic_naca6_surface((int32_t)k, a[1], a[2], a[3], a[4], out, d);
  default: return STATUS_BAD_CALL;
  }
}

/* The result is list(status, values, field, reason). */
SEXP ab_call(SEXP fn, SEXP args) {
  if (TYPEOF(fn) != INTSXP || XLENGTH(fn) != 1 || TYPEOF(args) != REALSXP) error("bad call");
  size_t na = (size_t)XLENGTH(args);
  if (na > 20000000) error("too many values");
  size_t cap = 2 * (100001 + na) + 8;
  double *out = zeros(cap);
  if (!out) error("out of memory");
  RmAerobasicErrorDetail d;
  memset(&d, 0, sizeof d);
  size_t nout = 0;
  int status = run(INTEGER(fn)[0], REAL(args), na, out, &nout, &d);
  d.field[sizeof d.field - 1] = 0;
  d.reason[sizeof d.reason - 1] = 0;
  SEXP res = PROTECT(allocVector(VECSXP, 4));
  SET_VECTOR_ELT(res, 0, ScalarInteger(status));
  SEXP vals = PROTECT(allocVector(REALSXP, status == 0 ? (R_xlen_t)nout : 0));
  if (status == 0) memcpy(REAL(vals), out, nout * sizeof(double));
  SET_VECTOR_ELT(res, 1, vals);
  SET_VECTOR_ELT(res, 2, mkString(d.field));
  SET_VECTOR_ELT(res, 3, mkString(status == STATUS_BAD_CALL ? "bad call" : d.reason));
  free(out);
  UNPROTECT(2);
  return res;
}

/* The state of one nonlinear solve: the R function, its environment and a failure flag. */
typedef struct { SEXP fn; SEXP rho; int failed; } SectionCtx;

/* Calls the R function as fn(station, angle). An R error is caught here (R_tryEval): it never
   crosses the C call. A failed call gives NaN, so the library stops with not_finite. */
static double section_cb(size_t j, double angle, void *p) {
  SectionCtx *c = (SectionCtx *)p;
  if (c->failed) return NAN;
  int err = 0;
  SEXP call = PROTECT(lang3(c->fn, ScalarReal((double)(j + 1)), ScalarReal(angle)));
  SEXP v = R_tryEval(call, c->rho, &err);
  double r = NAN;
  if (err || v == NULL || TYPEOF(v) != REALSXP || XLENGTH(v) != 1) c->failed = 1;
  else r = REAL(v)[0];
  UNPROTECT(1);
  return r;
}

/* args: aspect_ratio, taper, damping, tolerance, max_steps, alpha...; the result is as ab_call. */
SEXP ab_lifting_line_nonlinear(SEXP args, SEXP fn, SEXP rho) {
  if (TYPEOF(args) != REALSXP || !isFunction(fn) || !isEnvironment(rho)) error("bad call");
  size_t na = (size_t)XLENGTH(args);
  const double *a = REAL(args);
  size_t steps = 0;
  double out[3] = {0, 0, 0};
  RmAerobasicErrorDetail d;
  memset(&d, 0, sizeof d);
  SectionCtx ctx = {fn, rho, 0};
  int status = STATUS_BAD_CALL;
  if (na >= 6 && whole(a[4], 4294967295.0, &steps)) {
    size_t n = na - 5;
    size_t w = n <= 500 ? 2 * n : 1;
    double *work = zeros(w);
    if (!work) error("out of memory");
    status = rm_aerobasic_lifting_line_nonlinear(a[0], a[1], a + 5, n, section_cb, &ctx, a[2], a[3],
                                                 (uint32_t)steps, work, w, out, &d);
    free(work);
  }
  d.field[sizeof d.field - 1] = 0;
  d.reason[sizeof d.reason - 1] = 0;
  SEXP res = PROTECT(allocVector(VECSXP, 4));
  SET_VECTOR_ELT(res, 0, ScalarInteger(status));
  SEXP vals = PROTECT(allocVector(REALSXP, status == 0 ? 3 : 0));
  if (status == 0) memcpy(REAL(vals), out, sizeof out);
  SET_VECTOR_ELT(res, 1, vals);
  SET_VECTOR_ELT(res, 2, mkString(d.field));
  SET_VECTOR_ELT(res, 3, mkString(status == STATUS_BAD_CALL ? "bad call"
                                  : ctx.failed ? "the section function failed or gave no single number"
                                               : d.reason));
  UNPROTECT(2);
  return res;
}

SEXP ab_kind_name(SEXP code) {
  if (TYPEOF(code) != INTSXP || XLENGTH(code) != 1) error("bad call");
  return mkString(rm_aerobasic_error_kind_name(INTEGER(code)[0]));
}

SEXP ab_version(void) { return mkString(rm_aerobasic_version()); }

/* Uncertain inputs: one table row per in-scope function. The shape tells where the exact
   integers go: 0 none, 1 designation first, 2 edge last, 3 both, 4 unsigned order last. */
typedef int32_t (*prop0_fn)(const double *, const double *, const double *, rm_measured_out *, double *,
                            RmAerobasicErrorDetail *);
typedef int32_t (*prop1_fn)(int32_t, const double *, const double *, const double *, rm_measured_out *,
                            double *, RmAerobasicErrorDetail *);
typedef int32_t (*prop2_fn)(const double *, const double *, const double *, int32_t, rm_measured_out *,
                            double *, RmAerobasicErrorDetail *);
typedef int32_t (*prop2u_fn)(const double *, const double *, const double *, uint32_t, rm_measured_out *,
                             double *, RmAerobasicErrorDetail *);
typedef int32_t (*prop3_fn)(int32_t, const double *, const double *, const double *, int32_t,
                            rm_measured_out *, double *, RmAerobasicErrorDetail *);

typedef struct {
  const char *name;
  int shape;
  int nout;
  void (*fn)(void);
} PropRow;

#define ROW(n, shape, nout) {#n, shape, nout, (void (*)(void))&rm_aerobasic_##n##_propagate}
static const PropRow prop_rows[] = {
  ROW(naca4_thickness, 2, 1), ROW(naca4_camber, 0, 2), ROW(naca4_surface, 2, 4),
  ROW(naca4_thickness_max, 2, 2), ROW(joukowski_point, 0, 2), ROW(joukowski_lift, 0, 3),
  ROW(joukowski_cp, 0, 1), ROW(elliptic_wing, 0, 2), ROW(naca5_constants, 0, 2),
  ROW(naca5_camber, 0, 2), ROW(naca5_surface, 2, 4), ROW(thin_naca4, 0, 4),
  ROW(thin_naca4_fourier, 4, 1), ROW(thwaites_lambda, 0, 1), ROW(thwaites_l_cb, 0, 1),
  ROW(thwaites_h_cb, 0, 1), ROW(kp_delta_star_ratio, 0, 1), ROW(kp_theta_ratio, 0, 1),
  ROW(kp_wall_shear_parameter, 0, 1), ROW(head_h1_cb, 0, 1), ROW(head_entrainment_f_cb, 0, 1),
  ROW(ludwieg_tillmann_cf, 0, 1), ROW(naca5_reflex_camber, 1, 2), ROW(naca5_reflex_surface, 3, 4),
  ROW(naca6_mean_line, 0, 2), ROW(naca6_mean_line_g_h, 0, 2),
  ROW(mach_from_impact_pressure, 0, 1), ROW(cas_from_mach, 0, 1),
  ROW(tas_from_cas, 0, 1), ROW(total_temperature, 0, 1),
  {NULL, 0, 0, NULL}
};

/* ab_propagate(name, values, std_devs, corr or NULL, exact) gives list(status, value, std_dev,
   note, grad, field, reason) with the attribute note_text. Lengths are checked before the C call. */
SEXP ab_propagate(SEXP name, SEXP values, SEXP sds, SEXP corr, SEXP exact) {
  if (TYPEOF(name) != STRSXP || XLENGTH(name) != 1 || TYPEOF(values) != REALSXP ||
      TYPEOF(sds) != REALSXP || XLENGTH(sds) != XLENGTH(values) || TYPEOF(exact) != REALSXP)
    error("bad call");
  const PropRow *row = prop_rows;
  const char *want = CHAR(STRING_ELT(name, 0));
  while (row->name && strcmp(row->name, want) != 0) row++;
  if (!row->name) error("bad call");
  size_t n = (size_t)XLENGTH(values);
  if (n == 0 || n > 8) error("bad call");
  const double *c = NULL;
  if (corr != R_NilValue) {
    if (TYPEOF(corr) != REALSXP || (size_t)XLENGTH(corr) != n * n) error("bad call");
    c = REAL(corr);
  }
  size_t nex = row->shape == 3 ? 2 : row->shape == 0 ? 0 : 1;
  if ((size_t)XLENGTH(exact) != nex) error("bad call");
  int32_t first = 0, last = 0;
  if (row->shape == 1 || row->shape == 3) first = (int32_t)REAL(exact)[0];
  if (row->shape == 2 || row->shape == 4) last = (int32_t)REAL(exact)[0];
  if (row->shape == 3) last = (int32_t)REAL(exact)[1];
  size_t m = (size_t)row->nout;
  rm_measured_out outs[4];
  double grad[4 * 8];
  memset(outs, 0, sizeof outs);
  memset(grad, 0, sizeof grad);
  RmAerobasicErrorDetail d;
  memset(&d, 0, sizeof d);
  const double *v = REAL(values), *s = REAL(sds);
  int32_t st = 0;
  switch (row->shape) {
  case 0: st = ((prop0_fn)row->fn)(v, s, c, outs, grad, &d); break;
  case 1: st = ((prop1_fn)row->fn)(first, v, s, c, outs, grad, &d); break;
  case 2: st = ((prop2_fn)row->fn)(v, s, c, last, outs, grad, &d); break;
  case 3: st = ((prop3_fn)row->fn)(first, v, s, c, last, outs, grad, &d); break;
  default: st = ((prop2u_fn)row->fn)(v, s, c, (uint32_t)last, outs, grad, &d); break;
  }
  d.field[sizeof d.field - 1] = 0;
  d.reason[sizeof d.reason - 1] = 0;
  SEXP res = PROTECT(allocVector(VECSXP, 7));
  SET_VECTOR_ELT(res, 0, ScalarInteger(st));
  size_t k = st == 0 ? m : 0;
  SEXP val = PROTECT(allocVector(REALSXP, k)), sd = PROTECT(allocVector(REALSXP, k));
  SEXP note = PROTECT(allocVector(INTSXP, k)), g = PROTECT(allocVector(REALSXP, k * n));
  SEXP text = PROTECT(allocVector(STRSXP, k));
  for (size_t i = 0; i < k; i++) {
    REAL(val)[i] = outs[i].value;
    REAL(sd)[i] = outs[i].std_dev;
    INTEGER(note)[i] = (int)outs[i].note;
    SET_STRING_ELT(text, i, mkChar(rm_aero_basic_note_text(outs[i].note)));
    for (size_t j = 0; j < n; j++) REAL(g)[i * n + j] = grad[i * n + j];
  }
  SET_VECTOR_ELT(res, 1, val);
  SET_VECTOR_ELT(res, 2, sd);
  SET_VECTOR_ELT(res, 3, note);
  SET_VECTOR_ELT(res, 4, g);
  SET_VECTOR_ELT(res, 5, mkString(d.field));
  SET_VECTOR_ELT(res, 6, mkString(d.reason));
  setAttrib(res, install("note_text"), text);
  UNPROTECT(6);
  return res;
}

static const R_CallMethodDef calls[] = {
  {"ab_call", (DL_FUNC)&ab_call, 2},
  {"ab_lifting_line_nonlinear", (DL_FUNC)&ab_lifting_line_nonlinear, 3},
  {"ab_propagate", (DL_FUNC)&ab_propagate, 5},
  {"ab_kind_name", (DL_FUNC)&ab_kind_name, 1},
  {"ab_version", (DL_FUNC)&ab_version, 0},
  {NULL, NULL, 0}
};

void R_init_ricemathaerobasic(DllInfo *info) {
  R_registerRoutines(info, NULL, calls, NULL, NULL);
  R_useDynamicSymbols(info, FALSE);
}
