/* Excel XLL over the C API; thread-local results require no xlbitDLLFree. */
#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <minwindef.h>
#include <libloaderapi.h>
#include "ricemath_aerobasic.h"
#include "ricemath_aero_basic_uncertain.h"
#include "xll_abi.h"
#define XLL_EXPORT __declspec(dllexport)
#define MAX_N ((size_t)128)
#define MAX_CELLS (MAX_N * (MAX_N + 1u))
#define MAX_TEXT 255u
#define TWO_POW_53 9007199254740992.0
/* MdCallBack12 receives the argument count and vector before the result pointer. */
typedef int (*Excel12vFn)(int, int, XLOPER12 **, XLOPER12 *);
static Excel12vFn g_excel12v = NULL;
static _Thread_local XLOPER12 t_result;
static _Thread_local XLOPER12 t_cells[MAX_N + 1u];
static _Thread_local double t_matrix[MAX_CELLS];
static _Thread_local double t_out[MAX_N];
static int excel12v(int fn, XLOPER12 *res, int count, XLOPER12 **opers) {
  if (g_excel12v == NULL) { return xlretFailed; }
  return g_excel12v(fn, count, opers, res);
}
static XLOPER12 *error_result(int32_t err) { t_result = (XLOPER12){.val.err = err, .xltype = xltypeErr}; return &t_result; }
static XLOPER12 *status_result(int32_t code) {
  const int32_t kind = rm_aerobasic_error_kind(code);
  return error_result((kind >= RM_AEROBASIC_INVALID_INPUT && kind <= RM_AEROBASIC_SINGULAR) || kind == RM_AERO_BASIC_BAD_STD_DEV ? xlerrNum : xlerrValue);
}
/* Publish scalar, row or solution column from the thread-local C output buffer. */
static XLOPER12 *publish(int32_t code, size_t rows, size_t cols) {
  if (code != RM_AEROBASIC_OK) { return status_result(code); }
  const size_t count = rows == 0u ? 1u : rows * cols;
  if (count > MAX_N) { return error_result(xlerrValue); }
  for (size_t i = 0; i < count; i++) {
    t_cells[i] = (XLOPER12){.val.num = t_out[i], .xltype = xltypeNum};
  }
  t_result = rows == 0u ? t_cells[0] :
      (XLOPER12){.val.array = {t_cells, (int32_t)rows, (int32_t)cols}, .xltype = xltypeMulti};
  return &t_result;
}
static bool checked_int32(double d, int32_t *out) {
  if (!(d >= -2147483648.0 && d <= 2147483647.0)) { return false; }
  *out = (int32_t)d;
  return (double)*out == d;
}
static bool cell_number(const XLOPER12 *c, double *out) {
  const uint32_t type = c->xltype & xlTypeMask;
  if (type != xltypeNum && type != xltypeInt) { return false; }
  *out = type == xltypeNum ? c->val.num : (double)c->val.w;
  return true;
}
typedef int32_t (*D3Fn)(double, double, int32_t, double *, RmAerobasicErrorDetail *);
typedef int32_t (*D3TwoFn)(double, double, double, double *, RmAerobasicErrorDetail *);
typedef int32_t (*D5Fn)(double, double, double, double, int32_t, double *, RmAerobasicErrorDetail *);
static XLOPER12 *shape_d3_scalar(D3Fn fn, double t, double x, double te) {
  int32_t edge = 0;
  if (!checked_int32(te, &edge)) { return error_result(xlerrNum); }
  return publish(fn(t, x, edge, t_out, NULL), 0, 1);
}
static XLOPER12 *shape_d3_row(D3TwoFn fn, double a, double b, double c, size_t cols) { return publish(fn(a, b, c, t_out, NULL), 1, cols); }
static XLOPER12 *shape_d5_row4(D5Fn fn, double m, double p, double t, double x, double te) {
  int32_t edge = 0;
  if (!checked_int32(te, &edge)) { return error_result(xlerrNum); }
  return publish(fn(m, p, t, x, edge, t_out, NULL), 1, 4);
}
typedef int32_t (*D2IFn)(double, int32_t, double *, RmAerobasicErrorDetail *);
typedef int32_t (*D2Fn)(double, double, double *, RmAerobasicErrorDetail *);
typedef int32_t (*D4Fn)(double, double, double, double, double *, RmAerobasicErrorDetail *);
typedef int32_t (*D2UFn)(double, double, uint32_t, double *, RmAerobasicErrorDetail *);
typedef int32_t (*LlFn)(double, double, double, double, double, size_t, double *, size_t, double *, RmAerobasicErrorDetail *);
typedef int32_t (*VlmFn)(double, double, double, double, size_t, double *, size_t, double *, RmAerobasicErrorDetail *);
typedef int32_t (*NodesFn)(double, double, double, int32_t, double *, size_t, RmAerobasicErrorDetail *);
typedef int32_t (*PanelFn)(const double *, size_t, double, double *, size_t, double *, size_t, double *, RmAerobasicErrorDetail *);
static _Thread_local double t_nodes[2u * MAX_N];
static _Thread_local double t_cp[MAX_N];
static bool checked_size(double d, size_t *out) {
  if (!(d >= 0.0 && d <= TWO_POW_53)) { return false; }
  *out = (size_t)d;
  return (double)*out == d;
}
static XLOPER12 *shape_d2i_row2(D2IFn fn, double t, double te) {
  int32_t edge = 0;
  if (!checked_int32(te, &edge)) { return error_result(xlerrNum); }
  return publish(fn(t, edge, t_out, NULL), 1, 2);
}
typedef int32_t (*FamOutFn)(int32_t, double *, RmAerobasicErrorDetail *);
typedef int32_t (*Fam1Fn)(int32_t, double, double *, RmAerobasicErrorDetail *);
typedef int32_t (*Fam2Fn)(int32_t, double, double, double *, RmAerobasicErrorDetail *);
typedef int32_t (*Fam4Fn)(int32_t, double, double, double, double, double *, RmAerobasicErrorDetail *);
/* The family cell holds 63, 64, 65 or 66; the C library rejects other values. */
static XLOPER12 *shape_fam0(FamOutFn fn, double fam) {
  int32_t family = 0;
  if (!checked_int32(fam, &family)) { return error_result(xlerrNum); }
  return publish(fn(family, t_out, NULL), 0, 1);
}
static XLOPER12 *shape_fam1(Fam1Fn fn, double fam, double a) {
  int32_t family = 0;
  if (!checked_int32(fam, &family)) { return error_result(xlerrNum); }
  return publish(fn(family, a, t_out, NULL), 0, 1);
}
static XLOPER12 *shape_fam2_row2(Fam2Fn fn, double fam, double a, double b) {
  int32_t family = 0;
  if (!checked_int32(fam, &family)) { return error_result(xlerrNum); }
  return publish(fn(family, a, b, t_out, NULL), 1, 2);
}
static XLOPER12 *shape_fam4_row4(Fam4Fn fn, double fam, double a, double b, double c, double d) {
  int32_t family = 0;
  if (!checked_int32(fam, &family)) { return error_result(xlerrNum); }
  return publish(fn(family, a, b, c, d, t_out, NULL), 1, 4);
}
static XLOPER12 *shape_d2_row2(D2Fn fn, double a, double b) { return publish(fn(a, b, t_out, NULL), 1, 2); }
static XLOPER12 *shape_d4_scalar(D4Fn fn, double a, double b, double c, double d) { return publish(fn(a, b, c, d, t_out, NULL), 0, 1); }
static XLOPER12 *shape_d2u_scalar(D2UFn fn, double m, double p, double nd) {
  size_t n = 0;
  if (!checked_size(nd, &n) || n > UINT32_MAX) { return error_result(xlerrNum); }
  return publish(fn(m, p, (uint32_t)n, t_out, NULL), 0, 1);
}
/* Reads the count and the work size; the work buffer is the thread-local matrix. */
static bool read_sizes(double nd, double wd, size_t *n, size_t *work, XLOPER12 **err) {
  if (!checked_size(nd, n) || !checked_size(wd, work)) { *err = error_result(xlerrNum); return false; }
  if (*work > MAX_CELLS) { *err = error_result(xlerrValue); return false; }
  return true;
}
static XLOPER12 *shape_ll_row3(LlFn fn, double ar, double taper, double root, double washout, double a0, double nd, double wd) {
  size_t n = 0;
  size_t work = 0;
  XLOPER12 *err = NULL;
  if (!read_sizes(nd, wd, &n, &work, &err)) { return err; }
  return publish(fn(ar, taper, root, washout, a0, n, t_matrix, work, t_out, NULL), 1, 3);
}
static XLOPER12 *shape_vlm_row2(VlmFn fn, double ar, double taper, double sweep, double alpha, double nd, double wd) {
  size_t n = 0;
  size_t work = 0;
  XLOPER12 *err = NULL;
  if (!read_sizes(nd, wd, &n, &work, &err)) { return err; }
  return publish(fn(ar, taper, sweep, alpha, n, t_matrix, work, t_out, NULL), 1, 2);
}
static XLOPER12 *shape_nodes_row(NodesFn fn, double m, double p, double t, double te, double outd) {
  int32_t edge = 0;
  size_t len = 0;
  if (!checked_int32(te, &edge) || !checked_size(outd, &len)) { return error_result(xlerrNum); }
  if (len > MAX_N / 2u) { return error_result(xlerrValue); }
  return publish(fn(m, p, t, edge, t_out, len, NULL), 1, 2u * len);
}
/* Reads a range of numbers, row by row; coerces and frees a reference. */
static bool load_cells(XLOPER12 *a, double *dst, size_t cap, size_t *count) {
  XLOPER12 coerced = {0};
  const XLOPER12 *src = a;
  const bool owned = (a->xltype & xlTypeMask) != xltypeMulti;
  if (owned) {
    XLOPER12 want = {.val.w = xltypeMulti, .xltype = xltypeInt};
    XLOPER12 *args[2] = {a, &want};
    if (excel12v(xlCoerce, &coerced, 2, args) != xlretSuccess) { return false; }
    src = &coerced;
  }
  bool ok = (src->xltype & xlTypeMask) == xltypeMulti && src->val.array.lparray != NULL && src->val.array.rows > 0 && src->val.array.columns > 0;
  size_t cells = ok ? (size_t)src->val.array.rows * (size_t)src->val.array.columns : 0u;
  ok = ok && cells <= cap;
  for (size_t i = 0; ok && i < cells; i++) { ok = cell_number(&src->val.array.lparray[i], &dst[i]); }
  *count = cells;
  if (owned) {
    XLOPER12 *free_args[1] = {&coerced};
    (void)excel12v(xlFree, NULL, 1, free_args);
  }
  return ok;
}
static XLOPER12 *shape_panel(PanelFn fn, XLOPER12 *nodes, double alpha, double wd, double cd) {
  size_t cells = 0;
  size_t work = 0;
  size_t cps = 0;
  if (nodes == NULL) { return error_result(xlerrValue); }
  if (!checked_size(wd, &work) || !checked_size(cd, &cps)) { return error_result(xlerrNum); }
  if (work > MAX_CELLS || cps > MAX_N - 3u) { return error_result(xlerrValue); }
  if (!load_cells(nodes, t_nodes, 2u * MAX_N, &cells) || cells % 2u != 0u) { return error_result(xlerrValue); }
  const int32_t code = fn(t_nodes, cells / 2u, alpha, t_matrix, work, t_cp, cps, t_out, NULL);
  if (code == RM_AEROBASIC_OK) { memcpy(&t_out[3], t_cp, cps * sizeof t_cp[0]); }
  return publish(code, 1, 3u + cps);
}
typedef int32_t (*SolveCFn)(double *, size_t, size_t, double *, RmAerobasicErrorDetail *);
static bool read_matrix(const XLOPER12 *m, size_t n) {
  for (size_t i = 0; i < n * (n + 1u) && i < MAX_CELLS; i++) {
    if (!cell_number(&m->val.array.lparray[i], &t_matrix[i])) { return false; }
  }
  return true;
}
static XLOPER12 *shape_solve(SolveCFn fn, XLOPER12 *a, double nd) {
  if (a == NULL) { return error_result(xlerrValue); }
  if (!(nd >= 1.0 && nd <= TWO_POW_53)) { return error_result(xlerrNum); }
  if ((double)(uint64_t)nd != nd) { return error_result(xlerrNum); }
  if (nd > (double)MAX_N) { return error_result(xlerrValue); }
  const size_t n = (size_t)nd;
  XLOPER12 coerced = {0};
  const XLOPER12 *src = a;
  const bool owned = (a->xltype & xlTypeMask) != xltypeMulti;
  if (owned) {
    XLOPER12 want = {.val.w = xltypeMulti, .xltype = xltypeInt};
    XLOPER12 *args[2] = {a, &want};
    if (excel12v(xlCoerce, &coerced, 2, args) != xlretSuccess) { return error_result(xlerrValue); }
    src = &coerced;
  }
  XLOPER12 *result = NULL;
  if ((src->xltype & xlTypeMask) != xltypeMulti ||
      src->val.array.lparray == NULL || (size_t)src->val.array.rows != n || (size_t)src->val.array.columns != n + 1u || !read_matrix(src, n)) {
    result = error_result(xlerrValue);
  } else {
    result = publish(fn(t_matrix, n * (n + 1u), n, t_out, NULL), n, 1);
  }
  if (owned) {
    XLOPER12 *free_args[1] = {&coerced};
    (void)excel12v(xlFree, NULL, 1, free_args);
  }
  return result;
}
typedef int32_t (*D1Fn)(double, double *, RmAerobasicErrorDetail *);
typedef int32_t (*ThetaFn)(const double *, const double *, size_t, double, double *, RmAerobasicErrorDetail *);
static XLOPER12 *shape_d1_scalar(D1Fn fn, double a) { return publish(fn(a, t_out, NULL), 0, 1); }
static XLOPER12 *shape_d2_scalar(D2Fn fn, double a, double b) { return publish(fn(a, b, t_out, NULL), 0, 1); }
static XLOPER12 *shape_d3_real_scalar(D3TwoFn fn, double a, double b, double c) { return publish(fn(a, b, c, t_out, NULL), 0, 1); }
static XLOPER12 *shape_theta(ThetaFn fn, XLOPER12 *x, XLOPER12 *u, double nu) {
  size_t nx = 0;
  size_t nu_values = 0;
  if (x == NULL || u == NULL) { return error_result(xlerrValue); }
  if (!load_cells(x, t_nodes, MAX_N, &nx) || !load_cells(u, t_cp, MAX_N, &nu_values)) { return error_result(xlerrValue); }
  if (nx != nu_values) { return error_result(xlerrNum); }
  return publish(fn(t_nodes, t_cp, nx, nu, t_out, NULL), 0, 1);
}
typedef int32_t (*ReflexConstFn)(int32_t, double *, RmAerobasicErrorDetail *);
typedef int32_t (*ReflexCamberFn)(int32_t, double, double, double *, RmAerobasicErrorDetail *);
typedef int32_t (*ReflexSurfaceFn)(int32_t, double, double, double, int32_t, double *, RmAerobasicErrorDetail *);
typedef double (*SectionFn)(size_t, double, void *);
typedef int32_t (*LlGeneralFn)(double, double, const double *, size_t, double, double *, size_t, double *, RmAerobasicErrorDetail *);
typedef int32_t (*LlNonlinearFn)(double, double, const double *, size_t, SectionFn, void *, double, double, uint32_t, double *, size_t, double *, RmAerobasicErrorDetail *);
typedef int32_t (*VlmGeneralFn)(double, double, double, double, size_t, size_t, int32_t, double, const double *, size_t, const double *, double *, size_t, double *, RmAerobasicErrorDetail *);
static XLOPER12 *shape_d1_row2(D1Fn fn, double a) { return publish(fn(a, t_out, NULL), 1, 2); }
static XLOPER12 *shape_d1_row4(D1Fn fn, double a) { return publish(fn(a, t_out, NULL), 1, 4); }
static XLOPER12 *shape_reflex_const(ReflexConstFn fn, double designation) {
  int32_t id = 0;
  if (!checked_int32(designation, &id)) { return error_result(xlerrNum); }
  return publish(fn(id, t_out, NULL), 1, 3);
}
static XLOPER12 *shape_reflex_camber(ReflexCamberFn fn, double designation, double design_cl, double x) {
  int32_t id = 0;
  if (!checked_int32(designation, &id)) { return error_result(xlerrNum); }
  return publish(fn(id, design_cl, x, t_out, NULL), 1, 2);
}
static XLOPER12 *shape_reflex_surface(ReflexSurfaceFn fn, double designation, double design_cl, double t, double x, double te) {
  int32_t id = 0;
  int32_t edge = 0;
  if (!checked_int32(designation, &id) || !checked_int32(te, &edge)) { return error_result(xlerrNum); }
  return publish(fn(id, design_cl, t, x, edge, t_out, NULL), 1, 4);
}
/* A missing or empty optional argument is an empty list; anything else must be numbers. */
static bool load_optional(XLOPER12 *a, double *dst, size_t cap, size_t *count) {
  const uint32_t type = a == NULL ? xltypeMissing : a->xltype & xlTypeMask;
  *count = 0;
  return type == xltypeMissing || type == xltypeNil || load_cells(a, dst, cap, count);
}
static XLOPER12 *shape_ll_general(LlGeneralFn fn, double ar, double taper, XLOPER12 *alpha, double a0, double wd) {
  size_t n = 0;
  size_t work = 0;
  if (alpha == NULL || !load_cells(alpha, t_nodes, MAX_N, &n)) { return error_result(xlerrValue); }
  if (!checked_size(wd, &work)) { return error_result(xlerrNum); }
  if (work > MAX_CELLS) { return error_result(xlerrValue); }
  return publish(fn(ar, taper, t_nodes, n, a0, t_matrix, work, t_out, NULL), 1, 3);
}
/* Built-in section curve slope * a / (1 + beta * a * a); a callback must not reach Excel. */
typedef struct { double slope; double beta; size_t calls; } RationalCurve;
static double rational_section(size_t station, double angle, void *context) {
  RationalCurve *curve = context;
  (void)station;
  curve->calls += 1;
  return curve->slope * angle / (1.0 + curve->beta * angle * angle);
}
typedef struct { double ar; double taper; double slope; double beta; double damping; double tolerance; double steps; double work; } NonlinearArgs;
static XLOPER12 *shape_ll_nonlinear(LlNonlinearFn fn, const NonlinearArgs *in, XLOPER12 *alpha) {
  size_t n = 0;
  size_t work = 0;
  size_t steps = 0;
  if (alpha == NULL || !load_cells(alpha, t_nodes, MAX_N, &n)) { return error_result(xlerrValue); }
  if (!checked_size(in->work, &work) || !checked_size(in->steps, &steps) || steps > UINT32_MAX) { return error_result(xlerrNum); }
  if (work > MAX_CELLS) { return error_result(xlerrValue); }
  RationalCurve curve = {in->slope, in->beta, 0};
  return publish(fn(in->ar, in->taper, t_nodes, n, rational_section, &curve, in->damping, in->tolerance, (uint32_t)steps, t_matrix, work, t_out, NULL), 1, 3);
}
typedef struct { double ar; double taper; double sweep; double alpha; double strips; double rows; double spacing; double dihedral; double work; } VlmArgs;
static XLOPER12 *shape_vlm_general(VlmGeneralFn fn, const VlmArgs *in, XLOPER12 *slopes, XLOPER12 *moment) {
  size_t strips = 0;
  size_t rows = 0;
  size_t work = 0;
  size_t slope_count = 0;
  size_t moment_count = 0;
  int32_t spacing = 0;
  if (!checked_size(in->strips, &strips) || !checked_size(in->rows, &rows) || !checked_size(in->work, &work) || !checked_int32(in->spacing, &spacing)) {
    return error_result(xlerrNum);
  }
  if (work > MAX_CELLS) { return error_result(xlerrValue); }
  if (!load_optional(slopes, t_nodes, 2u * MAX_N, &slope_count) || !load_optional(moment, t_cp, 2u, &moment_count)) { return error_result(xlerrValue); }
  if (moment_count == 0u) { t_cp[0] = 0.0; t_cp[1] = 0.0; }
  if (moment_count != 0u && moment_count != 2u) { return error_result(xlerrValue); }
  return publish(fn(in->ar, in->taper, in->sweep, in->alpha, strips, rows, spacing, in->dihedral, t_nodes, slope_count, t_cp, t_matrix, work, t_out, NULL), 1, 3);
}
#define SHAPE_FAM0_ARGS double a
#define SHAPE_FAM0_CALL(f) shape_fam0(f, a)
#define SHAPE_FAM1_ARGS double a, double b
#define SHAPE_FAM1_CALL(f) shape_fam1(f, a, b)
#define SHAPE_FAM2_ROW2_ARGS double a, double b, double c
#define SHAPE_FAM2_ROW2_CALL(f) shape_fam2_row2(f, a, b, c)
#define SHAPE_FAM4_ROW4_ARGS double a, double b, double c, double d, double e
#define SHAPE_FAM4_ROW4_CALL(f) shape_fam4_row4(f, a, b, c, d, e)
#define SHAPE_D1_ROW2_ARGS double a
#define SHAPE_D1_ROW2_CALL(f) shape_d1_row2(f, a)
#define SHAPE_D1_ROW4_ARGS double a
#define SHAPE_D1_ROW4_CALL(f) shape_d1_row4(f, a)
#define SHAPE_RX_CONST_ARGS double a
#define SHAPE_RX_CONST_CALL(f) shape_reflex_const(f, a)
#define SHAPE_RX_CAMBER_ARGS double a, double b, double c
#define SHAPE_RX_CAMBER_CALL(f) shape_reflex_camber(f, a, b, c)
#define SHAPE_RX_SURFACE_ARGS double a, double b, double c, double d, double e
#define SHAPE_RX_SURFACE_CALL(f) shape_reflex_surface(f, a, b, c, d, e)
#define SHAPE_LLG_ARGS double a, double b, XLOPER12 *c, double d, double e
#define SHAPE_LLG_CALL(f) shape_ll_general(f, a, b, c, d, e)
#define SHAPE_LLN_ARGS double a, double b, XLOPER12 *c, double d, double e, double f, double g, double h, double i
#define SHAPE_LLN_CALL(fp) shape_ll_nonlinear(fp, &(const NonlinearArgs){a, b, d, e, f, g, h, i}, c)
#define SHAPE_VLMG_ARGS double a, double b, double c, double d, double e, double f, double g, double h, XLOPER12 *i, XLOPER12 *j, double k
#define SHAPE_VLMG_CALL(fp) shape_vlm_general(fp, &(const VlmArgs){a, b, c, d, e, f, g, h, k}, i, j)
#define SHAPE_D1_SCALAR_ARGS double a
#define SHAPE_D1_SCALAR_CALL(f) shape_d1_scalar(f, a)
#define SHAPE_D2_SCALAR_ARGS double a, double b
#define SHAPE_D2_SCALAR_CALL(f) shape_d2_scalar(f, a, b)
#define SHAPE_D3_REAL_SCALAR_ARGS double a, double b, double c
#define SHAPE_D3_REAL_SCALAR_CALL(f) shape_d3_real_scalar(f, a, b, c)
#define SHAPE_THETA_ARGS XLOPER12 *a, XLOPER12 *b, double c
#define SHAPE_THETA_CALL(f) shape_theta(f, a, b, c)
#define SHAPE_D3_SCALAR_ARGS double a, double b, double c
#define SHAPE_D3_SCALAR_CALL(f) shape_d3_scalar(f, a, b, c)
#define SHAPE_D3_ROW2_ARGS double a, double b, double c
#define SHAPE_D3_ROW2_CALL(f) shape_d3_row(f, a, b, c, 2u)
#define SHAPE_D3_ROW3_ARGS double a, double b, double c
#define SHAPE_D3_ROW3_CALL(f) shape_d3_row(f, a, b, c, 3u)
#define SHAPE_D3_ROW4_ARGS double a, double b, double c
#define SHAPE_D3_ROW4_CALL(f) shape_d3_row(f, a, b, c, 4u)
#define SHAPE_D2I_ROW2_ARGS double a, double b
#define SHAPE_D2I_ROW2_CALL(f) shape_d2i_row2(f, a, b)
#define SHAPE_D2_ROW2_ARGS double a, double b
#define SHAPE_D2_ROW2_CALL(f) shape_d2_row2(f, a, b)
#define SHAPE_D4_SCALAR_ARGS double a, double b, double c, double d
#define SHAPE_D4_SCALAR_CALL(f) shape_d4_scalar(f, a, b, c, d)
#define SHAPE_D2U_SCALAR_ARGS double a, double b, double c
#define SHAPE_D2U_SCALAR_CALL(f) shape_d2u_scalar(f, a, b, c)
#define SHAPE_LL_ROW3_ARGS double a, double b, double c, double d, double e, double f, double g
#define SHAPE_LL_ROW3_CALL(fp) shape_ll_row3(fp, a, b, c, d, e, f, g)
#define SHAPE_VLM_ROW2_ARGS double a, double b, double c, double d, double e, double f
#define SHAPE_VLM_ROW2_CALL(fp) shape_vlm_row2(fp, a, b, c, d, e, f)
#define SHAPE_NODES_ROW_ARGS double a, double b, double c, double d, double e
#define SHAPE_NODES_ROW_CALL(fp) shape_nodes_row(fp, a, b, c, d, e)
#define SHAPE_PANEL_ARGS XLOPER12 *a, double b, double c, double d
#define SHAPE_PANEL_CALL(fp) shape_panel(fp, a, b, c, d)
#define SHAPE_D5_ROW4_ARGS double a, double b, double c, double d, double e
#define SHAPE_D5_ROW4_CALL(f) shape_d5_row4(f, a, b, c, d, e)
#define SHAPE_SOLVE_ARGS XLOPER12 *a, double b
#define SHAPE_SOLVE_CALL(f) shape_solve(f, a, b)
static XLOPER12 *shape_text(const char *text);
#define SHAPE_TEXT_ARGS void
#define SHAPE_TEXT_CALL(f) shape_text(f())
#define UDF(fn, name, shape, type, argtext, help) \
  XLL_EXPORT XLOPER12 *xll_##fn(shape##_ARGS); \
  XLOPER12 *(xll_##fn)(shape##_ARGS) { return shape##_CALL(rm_aerobasic_##fn); }
#include "udf_list.h"
#undef UDF
static const char *const k_rows[][6] = {
#define UDF(fn, name, shape, type, argtext, help) {"xll_" #fn, type, "AEROBASIC." name, argtext, "ricemath aerobasic", help},
#include "udf_list.h"
#undef UDF
#define UDF_U(fn, name, type, argtext, names, help, nout, params, result_type, call) {"xll_" #fn "_u", type, "AEROBASIC." name, argtext, "ricemath aerobasic", help},
#include "udf_list_u.h"
#undef UDF_U
};
typedef struct { XCHAR s[MAX_TEXT + 1u]; } CountedText;
/* Excel strings use a UTF-16 length prefix; metadata is ASCII, at most 255 characters. */
static void set_str(XLOPER12 *op, CountedText *dst, const char *text) {
  const size_t length = strlen(text);
  const size_t count = length < MAX_TEXT ? length : MAX_TEXT;
  for (size_t i = 0; i < count; i++) { dst->s[i + 1u] = (XCHAR)(unsigned char)text[i]; }
  dst->s[0] = (XCHAR)count;
  *op = (XLOPER12){.val.str = dst->s, .xltype = xltypeStr};
}
/* The C version is ASCII; copy it into caller-thread Excel counted text. */
static XLOPER12 *shape_text(const char *text) {
  static _Thread_local CountedText t_text;
  set_str(&t_result, &t_text, text);
  return &t_result;
}
/* A _U function: one row for each output with value, std_dev and note (empty, near_limit or the reason). */
#define MAX_U_ROWS 4u
#define U_COLS 3u
#define M(v, s) ((rm_measured){.value = (v), .std_dev = (s)})
static _Thread_local CountedText t_notes[MAX_U_ROWS];
static _Thread_local XLOPER12 t_ucells[MAX_U_ROWS * U_COLS];
/* An exact choice outside the integer range goes to the library as a value it refuses. */
static int32_t exact_i32(double d) {
  int32_t v = 0;
  return checked_int32(d, &v) ? v : INT32_MIN;
}
static uint32_t exact_u32(double d) {
  size_t v = 0;
  return checked_size(d, &v) && v <= UINT32_MAX ? (uint32_t)v : UINT32_MAX;
}
/* Writes "near_limit: <name>" where the name is the 1-based item of the comma list. */
static void near_text(XLOPER12 *cell, CountedText *dst, uint32_t index, const char *names) {
  static const char lead[] = "near_limit: ";
  char text[MAX_TEXT + 1u] = {0};
  size_t at = 0;
  for (size_t i = 0; lead[i] != '\0'; i++) { text[at++] = lead[i]; }
  uint32_t item = 1u;
  for (const char *c = names; *c != '\0' && at < MAX_TEXT; c++) {
    if (*c == ',') { item++; }
    else if (item == index) { text[at++] = *c; }
  }
  set_str(cell, dst, text);
}
static XLOPER12 *publish_u(int32_t code, const rm_measured_out *o, size_t rows, const char *names) {
  if (code != RM_AEROBASIC_OK) { return status_result(code); }
  for (size_t r = 0; r < rows; r++) {
    XLOPER12 *c = &t_ucells[r * U_COLS];
    const uint32_t kind = o[r].note & 255u;
    if (kind == RM_AERO_BASIC_NOTE_UNAVAILABLE) {
      c[0] = (XLOPER12){.val.err = xlerrNA, .xltype = xltypeErr};
      c[1] = c[0];
      set_str(&c[2], &t_notes[r], rm_aero_basic_note_text(o[r].note));
      continue;
    }
    c[0] = (XLOPER12){.val.num = o[r].value, .xltype = xltypeNum};
    c[1] = (XLOPER12){.val.num = o[r].std_dev, .xltype = xltypeNum};
    if (kind == RM_AERO_BASIC_NOTE_NEAR_LIMIT) { near_text(&c[2], &t_notes[r], (o[r].note >> 8) & 255u, names); }
    else { set_str(&c[2], &t_notes[r], ""); }
  }
  t_result = (XLOPER12){.val.array = {t_ucells, (int32_t)rows, (int32_t)U_COLS}, .xltype = xltypeMulti};
  return &t_result;
}
#define UDF_U(fn, name, type, argtext, names, help, nout, params, result_type, call) \
  XLL_EXPORT XLOPER12 *xll_##fn##_u params; \
  XLOPER12 *xll_##fn##_u params { \
    _Static_assert(sizeof(result_type) == (nout) * sizeof(rm_measured_out), "result layout"); \
    result_type res; \
    rm_measured_out o[nout]; \
    (void)memset(&res, 0, sizeof res); \
    const int32_t code = rm_aero_basic_##fn##_u call; \
    (void)memcpy(o, &res, sizeof o); \
    return publish_u(code, o, (nout), names); \
  }
#include "udf_list_u.h"
#undef UDF_U
static void register_row(const XLOPER12 *module, const char *const *row) {
  CountedText text[6];
  XLOPER12 ops[10] = {0};
  XLOPER12 res = {0};
  XLOPER12 *args[10];
  ops[0] = *module;
  const size_t fields[] = {1, 2, 3, 4, 6, 9};
  for (size_t i = 0; i < 6u; i++) { set_str(&ops[fields[i]], &text[i], row[i]); }
  ops[5] = (XLOPER12){.val.num = 1.0, .xltype = xltypeNum}; /* function */
  ops[7].xltype = xltypeMissing; /* shortcut */
  ops[8].xltype = xltypeMissing; /* help topic */
  for (size_t i = 0; i < 10u; i++) { args[i] = &ops[i]; }
  (void)excel12v(xlfRegister, &res, 10, args);
  XLOPER12 *free_args[1] = {&res};
  (void)excel12v(xlFree, NULL, 1, free_args);
}
XLL_EXPORT int xlAutoOpen(void);
XLL_EXPORT int xlAutoClose(void);
XLL_EXPORT XLOPER12 *xlAddInManagerInfo12(const XLOPER12 *action);
int xlAutoOpen(void) {
  FARPROC proc = GetProcAddress(GetModuleHandleW(NULL), "MdCallBack12");
  if (proc == NULL) { return 0; }
  memcpy((void *)&g_excel12v, (const void *)&proc, sizeof g_excel12v);
  XLOPER12 module = {0};
  if (excel12v(xlGetName, &module, 0, NULL) != xlretSuccess) { return 0; }
  for (size_t i = 0; i < sizeof k_rows / sizeof k_rows[0]; i++) { register_row(&module, k_rows[i]); }
  XLOPER12 *free_args[1] = {&module};
  (void)excel12v(xlFree, NULL, 1, free_args);
  return 1;
}
int xlAutoClose(void) { return 1; }
XLOPER12 *xlAddInManagerInfo12(const XLOPER12 *action) {
  static _Thread_local CountedText t_name;
  double kind = 0.0;
  if (action == NULL || !cell_number(action, &kind) || kind != 1.0) { return error_result(xlerrValue); }
  set_str(&t_result, &t_name, "ricemath aerobasic");
  return &t_result;
}
