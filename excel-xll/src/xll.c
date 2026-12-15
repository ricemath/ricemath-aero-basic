/*
 * Excel XLL over the static library of the C API: registration, error mapping and the UDFs.
 * Results are thread-local XLOPER12 values (no xlbitDLLFree), so every UDF is thread safe.
 */
#include <stdbool.h>
#include <stdint.h>
#include <string.h>
#include <minwindef.h>
#include <libloaderapi.h>

#include "ricemath_aerobasic.h"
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
  if (g_excel12v == NULL) {
    return xlretFailed;
  }
  return g_excel12v(fn, count, opers, res);
}

/* ---- results ---- */

static XLOPER12 *error_result(int32_t err) {
  t_result.xltype = xltypeErr;
  t_result.val.err = err;
  return &t_result;
}

/* Kinds 1 to 4 (invalid input, not finite, not converged, singular) give no value: #NUM!. */
static XLOPER12 *status_result(int32_t code) {
  const int32_t kind = rm_aerobasic_error_kind(code);
  return error_result(kind >= RM_AEROBASIC_INVALID_INPUT && kind <= RM_AEROBASIC_SINGULAR ? xlerrNum : xlerrValue);
}

static XLOPER12 *multi_result(const double *v, size_t count, size_t rows, size_t cols) {
  if (count > MAX_N + 1u || count != rows * cols) {
    return error_result(xlerrValue);
  }
  for (size_t i = 0; i < count; i++) {
    t_cells[i].xltype = xltypeNum;
    t_cells[i].val.num = v[i];
  }
  t_result.xltype = xltypeMulti;
  t_result.val.array.lparray = t_cells;
  t_result.val.array.rows = (int32_t)rows;
  t_result.val.array.columns = (int32_t)cols;
  return &t_result;
}

/* ---- argument checks ---- */

static bool checked_int32(double d, int32_t *out) {
  if (!(d >= -2147483648.0 && d <= 2147483647.0)) {
    return false;
  }
  const int32_t v = (int32_t)d;
  *out = v;
  return (double)v == d;
}

static bool cell_number(const XLOPER12 *c, double *out) {
  const uint32_t type = c->xltype & xlTypeMask;
  if (type == xltypeNum) {
    *out = c->val.num;
    return true;
  }
  if (type == xltypeInt) {
    *out = (double)c->val.w;
    return true;
  }
  return false;
}

/* ---- shape helpers ---- */

typedef int32_t (*D3Fn)(double, double, int32_t, double *, RmAerobasicErrorDetail *);
typedef int32_t (*D3TwoFn)(double, double, double, double *, RmAerobasicErrorDetail *);
typedef int32_t (*D5Fn)(double, double, double, double, int32_t, double *, RmAerobasicErrorDetail *);

static XLOPER12 *shape_d3_scalar(D3Fn fn, double t, double x, double te) {
  int32_t edge = 0;
  double out = 0.0;
  if (!checked_int32(te, &edge)) {
    return error_result(xlerrNum);
  }
  const int32_t code = fn(t, x, edge, &out, NULL);
  if (code != RM_AEROBASIC_OK) {
    return status_result(code);
  }
  t_result.xltype = xltypeNum;
  t_result.val.num = out;
  return &t_result;
}

static XLOPER12 *shape_d3_row2(D3TwoFn fn, double a, double b, double c) {
  double out[2] = {0.0, 0.0};
  const int32_t code = fn(a, b, c, out, NULL);
  return code != RM_AEROBASIC_OK ? status_result(code) : multi_result(out, 2, 1, 2);
}

static XLOPER12 *shape_d5_row4(D5Fn fn, double m, double p, double t, double x, double te) {
  int32_t edge = 0;
  double out[4] = {0.0, 0.0, 0.0, 0.0};
  if (!checked_int32(te, &edge)) {
    return error_result(xlerrNum);
  }
  const int32_t code = fn(m, p, t, x, edge, out, NULL);
  return code != RM_AEROBASIC_OK ? status_result(code) : multi_result(out, 4, 1, 4);
}

typedef int32_t (*SolveCFn)(double *, size_t, size_t, double *, RmAerobasicErrorDetail *);

/* Reads the n by n+1 matrix cells (row by row) into t_matrix; false when a cell is not a number. */
static bool read_matrix(const XLOPER12 *m, size_t n) {
  const size_t cols = n + 1u;
  for (size_t i = 0; i < n * cols && i < MAX_CELLS; i++) {
    if (!cell_number(&m->val.array.lparray[i], &t_matrix[i])) {
      return false;
    }
  }
  return true;
}

static XLOPER12 *shape_solve(SolveCFn fn, XLOPER12 *a, double nd) {
  if (a == NULL) {
    return error_result(xlerrValue);
  }
  if (!(nd >= 1.0 && nd <= TWO_POW_53)) {
    return error_result(xlerrNum);
  }
  const double whole = (double)(uint64_t)nd;
  if (whole != nd) {
    return error_result(xlerrNum);
  }
  if (nd > (double)MAX_N) {
    return error_result(xlerrValue);
  }
  const size_t n = (size_t)nd;
  XLOPER12 coerced;
  memset(&coerced, 0, sizeof coerced);
  const XLOPER12 *src = a;
  bool owned = false;
  if ((a->xltype & xlTypeMask) != xltypeMulti) {
    XLOPER12 want;
    memset(&want, 0, sizeof want);
    want.xltype = xltypeInt;
    want.val.w = (int32_t)xltypeMulti;
    XLOPER12 *args[2] = {a, &want};
    if (excel12v(xlCoerce, &coerced, 2, args) != xlretSuccess) {
      return error_result(xlerrValue);
    }
    src = &coerced;
    owned = true;
  }
  XLOPER12 *result = NULL;
  if ((src->xltype & xlTypeMask) != xltypeMulti || src->val.array.rows < 0 || src->val.array.columns < 0 ||
      src->val.array.lparray == NULL || (size_t)src->val.array.rows != n || (size_t)src->val.array.columns != n + 1u || !read_matrix(src, n)) {
    result = error_result(xlerrValue);
  } else {
    const int32_t code = fn(t_matrix, n * (n + 1u), n, t_out, NULL);
    result = code != RM_AEROBASIC_OK ? status_result(code) : multi_result(t_out, n, n, 1);
  }
  if (owned) {
    XLOPER12 *free_args[1] = {&coerced};
    (void)excel12v(xlFree, NULL, 1, free_args);
  }
  return result;
}

/* ---- the UDFs ---- */

#define SHAPE_D3_SCALAR_ARGS double a, double b, double c
#define SHAPE_D3_SCALAR_CALL(f) shape_d3_scalar(f, a, b, c)
#define SHAPE_D3_ROW2_ARGS double a, double b, double c
#define SHAPE_D3_ROW2_CALL(f) shape_d3_row2(f, a, b, c)
#define SHAPE_D5_ROW4_ARGS double a, double b, double c, double d, double e
#define SHAPE_D5_ROW4_CALL(f) shape_d5_row4(f, a, b, c, d, e)
#define SHAPE_SOLVE_ARGS XLOPER12 *a, double b
#define SHAPE_SOLVE_CALL(f) shape_solve(f, a, b)

#define UDF(fn, name, shape, type, argtext, help) XLL_EXPORT XLOPER12 *xll_##fn(shape##_ARGS);
#include "udf_list.h"
#undef UDF

#define UDF(fn, name, shape, type, argtext, help) \
  XLOPER12 *(xll_##fn)(shape##_ARGS) { return shape##_CALL(rm_aerobasic_##fn); }
#include "udf_list.h"
#undef UDF

/* ---- registration ---- */

typedef struct {
  const char *proc;
  const char *type;
  const char *name;
  const char *args;
  const char *help;
} UdfRow;

static const UdfRow k_rows[] = {
#define UDF(fn, name, shape, type, argtext, help) {"xll_" #fn, type, "AEROBASIC." name, argtext, help},
#include "udf_list.h"
#undef UDF
};

typedef struct {
  XCHAR s[MAX_TEXT + 1u];
} CountedText;

/* Counted UTF-16 text from ASCII text; longer text is cut at 255 characters. */
static void set_text(CountedText *dst, const char *text) {
  const size_t length = strlen(text);
  const size_t count = length < MAX_TEXT ? length : MAX_TEXT;
  size_t i = 0;
  while (i < count) {
    dst->s[i + 1u] = (XCHAR)(unsigned char)text[i];
    i++;
  }
  dst->s[0] = (XCHAR)i;
}

static void set_str(XLOPER12 *op, CountedText *t, const char *text) {
  set_text(t, text);
  op->xltype = xltypeStr;
  op->val.str = t->s;
}

static void register_row(const XLOPER12 *module, const UdfRow *row) {
  CountedText text[6];
  XLOPER12 ops[11];
  XLOPER12 *args[11];
  XLOPER12 res;
  memset(ops, 0, sizeof ops);
  memset(&res, 0, sizeof res);
  ops[0] = *module;
  set_str(&ops[1], &text[0], row->proc);
  set_str(&ops[2], &text[1], row->type);
  set_str(&ops[3], &text[2], row->name);
  set_str(&ops[4], &text[3], row->args);
  ops[5].xltype = xltypeNum;
  ops[5].val.num = 1.0; /* macro type 1: function */
  set_str(&ops[6], &text[4], "ricemath aerobasic");
  ops[7].xltype = xltypeMissing; /* shortcut */
  ops[8].xltype = xltypeMissing; /* help topic */
  set_str(&ops[9], &text[5], row->help);
  for (size_t i = 0; i < 10u; i++) {
    args[i] = &ops[i];
  }
  (void)excel12v(xlfRegister, &res, 10, args);
  XLOPER12 *free_args[1] = {&res};
  (void)excel12v(xlFree, NULL, 1, free_args);
}

XLL_EXPORT int xlAutoOpen(void);
XLL_EXPORT int xlAutoClose(void);
XLL_EXPORT XLOPER12 *xlAddInManagerInfo12(const XLOPER12 *action);

int xlAutoOpen(void) {
  FARPROC proc = GetProcAddress(GetModuleHandleW(NULL), "MdCallBack12");
  if (proc == NULL) {
    return 0;
  }
  memcpy((void *)&g_excel12v, (const void *)&proc, sizeof g_excel12v);
  XLOPER12 module;
  memset(&module, 0, sizeof module);
  if (excel12v(xlGetName, &module, 0, NULL) != xlretSuccess) {
    return 0;
  }
  for (size_t i = 0; i < sizeof k_rows / sizeof k_rows[0]; i++) {
    register_row(&module, &k_rows[i]);
  }
  XLOPER12 *free_args[1] = {&module};
  (void)excel12v(xlFree, NULL, 1, free_args);
  return 1;
}

int xlAutoClose(void) { return 1; }

XLOPER12 *xlAddInManagerInfo12(const XLOPER12 *action) {
  static _Thread_local CountedText t_name;
  double kind = 0.0;
  if (action == NULL || !cell_number(action, &kind) || kind != 1.0) {
    return error_result(xlerrValue);
  }
  set_str(&t_result, &t_name, "ricemath aerobasic");
  return &t_result;
}
