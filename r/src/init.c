#include <R.h>
#include <Rinternals.h>
#include <R_ext/Rdynload.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "ricemath_aerobasic.h"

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

static const R_CallMethodDef calls[] = {
  {"ab_call", (DL_FUNC)&ab_call, 2},
  {"ab_lifting_line_nonlinear", (DL_FUNC)&ab_lifting_line_nonlinear, 3},
  {"ab_kind_name", (DL_FUNC)&ab_kind_name, 1},
  {"ab_version", (DL_FUNC)&ab_version, 0},
  {NULL, NULL, 0}
};

void R_init_ricemathaerobasic(DllInfo *info) {
  R_registerRoutines(info, NULL, calls, NULL, NULL);
  R_useDynamicSymbols(info, FALSE);
}
