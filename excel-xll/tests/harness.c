/* Console Excel callback double: registration, bit equality, errors and coercion. */
#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>
#include <wchar.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <minwindef.h>
#include <libloaderapi.h>
#include "ricemath_aerobasic.h"
#include "xll_abi.h"
/* Independent constants catch a mutually consistent but incorrect shared declaration. */
_Static_assert(sizeof(XLOPER12) == 32u, "Excel x64 operand size");
_Static_assert(offsetof(XLOPER12, xltype) == 24u, "Excel x64 type offset");
_Static_assert(xlFree == 0x4000 && xlCoerce == 0x4002 && xlGetName == 0x4009, "Excel special calls");
#define PATH_CAP 32768u
static const char *const k_expect[][6] = {
#define UDF(fn, name, shape, type, argtext, help) {"xll_" #fn, type, "AEROBASIC." name, argtext, "ricemath aerobasic", help},
#include "udf_list.h"
#undef UDF
#define UDF_U(fn, name, type, argtext, names, help, nout, params, result_type, call) {"xll_" #fn "_u", type, "AEROBASIC." name, argtext, "ricemath aerobasic", help},
#include "udf_list_u.h"
#undef UDF_U
};
#define ROWS (sizeof k_expect / sizeof k_expect[0])
static size_t g_reg_count = 0;
static int g_free_count = 0, g_coerce_count = 0;
static XLOPER12 *g_coerce_payload = NULL;
static int g_failures = 0;
__declspec(dllexport) int MdCallBack12(int fn, int count, XLOPER12 **opers, XLOPER12 *res);
static void check(bool ok, const char *what) {
  if (ok) { return; }
  (void)printf("FAIL: %s\n", what);
  g_failures++;
}
static bool text_equals(const XLOPER12 *op, const char *text) {
  if (op->xltype != xltypeStr || op->val.str == NULL || op->val.str[0] != strlen(text)) { return false; }
  for (size_t i = 0; i < strlen(text); i++) {
    if (op->val.str[i + 1u] != (XCHAR)(unsigned char)text[i]) { return false; }
  }
  return true;
}
int MdCallBack12(int fn, int count, XLOPER12 **opers, XLOPER12 *res) {
  static XCHAR module[] = {11, 'h', 'a', 'r', 'n', 'e', 's', 's', '.', 'e', 'x', 'e'};
  if (fn == xlGetName && res != NULL) {
    *res = (XLOPER12){.val.str = module, .xltype = xltypeStr};
    return xlretSuccess;
  }
  if (fn == xlfRegister) { check(g_reg_count < ROWS, "no extra registrations"); }
  if (fn == xlfRegister && res != NULL && count == 10 && g_reg_count < ROWS) {
    const size_t fields[] = {1, 2, 3, 4, 6, 9};
    for (size_t i = 0; i < 6u; i++) { check(text_equals(opers[fields[i]], k_expect[g_reg_count][i]), "registered metadata"); }
    const char *type = k_expect[g_reg_count][1];
    check(type[strlen(type) - 1u] == '$', "thread safe type text");
    g_reg_count++;
    *res = (XLOPER12){.val.num = 1.0, .xltype = xltypeNum};
    return xlretSuccess;
  }
  if (fn == xlCoerce && res != NULL && count == 2 && g_coerce_payload != NULL) {
    g_coerce_count++;
    *res = *g_coerce_payload;
    return xlretSuccess;
  }
  if (fn == xlFree) {
    g_free_count++;
    return xlretSuccess;
  }
  return xlretFailed;
}
typedef XLOPER12 *(*FnD3)(double, double, double);
typedef XLOPER12 *(*FnD5)(double, double, double, double, double);
typedef XLOPER12 *(*FnSolve)(XLOPER12 *, double);
typedef int (*FnOpen)(void);
static HMODULE g_xll = NULL;
static void *symbol(const char *name, size_t size, void *dst) {
  FARPROC proc = GetProcAddress(g_xll, name);
  check(proc != NULL, name);
  if (proc == NULL) { return NULL; }
  memcpy(dst, (const void *)&proc, size);
  return dst;
}
static uint64_t bits(double d) { uint64_t u = 0; memcpy(&u, &d, sizeof u); return u; }
static bool is_num(const XLOPER12 *r, double want) { return r->xltype == xltypeNum && bits(r->val.num) == bits(want); }
static bool is_err(const XLOPER12 *r, int32_t err) { return r->xltype == xltypeErr && r->val.err == err; }
static bool is_multi(const XLOPER12 *r, const double *want, int32_t rows, int32_t cols) {
  if (r->xltype != xltypeMulti || r->val.array.rows != rows || r->val.array.columns != cols) { return false; }
  for (int32_t i = 0; i < rows * cols; i++) {
    if (!is_num(&r->val.array.lparray[i], want[i])) { return false; }
  }
  return true;
}
static void own_cases(void) {
  FnD3 thickness = NULL;
  FnD3 camber = NULL;
  FnD5 surface = NULL;
  FnSolve solve = NULL;
  if (symbol("xll_naca4_thickness", sizeof thickness, (void *)&thickness) == NULL ||
      symbol("xll_naca4_camber", sizeof camber, (void *)&camber) == NULL ||
      symbol("xll_naca4_surface", sizeof surface, (void *)&surface) == NULL ||
      symbol("xll_solve_dense", sizeof solve, (void *)&solve) == NULL) { return; }
  double one = 0.0;
  double row[4] = {0.0, 0.0, 0.0, 0.0};
  check(rm_aerobasic_naca4_thickness(0.12, 0.3, 0, &one, NULL) == 0 && is_num(thickness(0.12, 0.3, 0.0), one), "thickness bits");
  check(is_err(thickness(-0.12, 0.3, 0.0), xlerrNum), "thickness invalid t");
  check(is_err(thickness(0.12, 0.3, 0.5), xlerrNum), "thickness fractional te");
  check(is_err(thickness(0.12, 0.3, 4294967296.0), xlerrNum), "thickness te out of range");
  check(rm_aerobasic_naca4_camber(0.02, 0.4, 0.3, row, NULL) == 0 && is_multi(camber(0.02, 0.4, 0.3), row, 1, 2), "camber bits");
  check(is_err(camber(0.9, 0.4, 0.3), xlerrNum), "camber invalid m");
  check(rm_aerobasic_naca4_surface(0.02, 0.4, 0.12, 0.3, 1, row, NULL) == 0 && is_multi(surface(0.02, 0.4, 0.12, 0.3, 1.0), row, 1, 4), "surface bits");
  check(is_err(surface(0.02, 0.4, 0.12, 2.0, 1.0), xlerrNum), "surface invalid x");
  XLOPER12 cells[6] = {0};
  double a[6] = {2.0, 0.0, 4.0, 1.0, 3.0, 5.0};
  for (size_t i = 0; i < 6u; i++) {
    cells[i] = (XLOPER12){.val.num = a[i], .xltype = xltypeNum};
  }
  XLOPER12 matrix = {.val.array = {cells, 2, 3}, .xltype = xltypeMulti};
  double sol[2] = {0.0, 0.0};
  check(rm_aerobasic_solve_dense(a, 6, 2, sol, NULL) == 0 && is_multi(solve(&matrix, 2.0), sol, 2, 1), "solve bits");
  check(is_err(solve(NULL, 2.0), xlerrValue), "solve null input");
  matrix.val.array.lparray = NULL;
  check(is_err(solve(&matrix, 2.0), xlerrValue), "solve null matrix storage");
  matrix.val.array.lparray = cells;
  check(is_err(solve(&matrix, 0.0), xlerrNum), "solve n zero");
  check(is_err(solve(&matrix, 9007199254740994.0), xlerrNum), "solve n above 2^53");
  check(is_err(solve(&matrix, 3.0), xlerrValue), "solve wrong shape");
  XLOPER12 ref = {.xltype = xltypeSRef};
  g_coerce_payload = &matrix;
  const int before_free = g_free_count;
  const XLOPER12 *r = solve(&ref, 2.0);
  check(g_coerce_count == 1 && g_free_count == before_free + 1, "solve coerces and frees a reference");
  check(is_multi(r, sol, 2, 1), "solve valid after coerce");
  g_coerce_payload = NULL;
}
/* Replay of the results file (R and END lines) through the registered UDFs. */
#define LINE_CAP 65536u
#define FIELD_COUNT 8u
#define VAL_CAP 160u
#define ARG_MAX 6u
#define DIFF_SHOWN 10u
enum { KIND_DIRECT, KIND_WORK, KIND_NODES, KIND_PANEL, KIND_SOLVE, KIND_THETA };
enum { SHAPE_ROW, SHAPE_SCALAR, SHAPE_COLUMN };
typedef struct { const char *name; int kind; int shape; int count_arg; } ReplayFn;
/* Index = function number of the results file. count_arg is the integer argument or -1. */
static const ReplayFn k_replay[] = {
  {"xll_solve_dense", KIND_SOLVE, SHAPE_COLUMN, -1}, {"xll_naca4_thickness", KIND_DIRECT, SHAPE_SCALAR, -1},
  {"xll_naca4_camber", KIND_DIRECT, SHAPE_ROW, -1}, {"xll_naca4_surface", KIND_DIRECT, SHAPE_ROW, -1},
  {"xll_naca4_thickness_max", KIND_DIRECT, SHAPE_ROW, -1}, {"xll_joukowski_point", KIND_DIRECT, SHAPE_ROW, -1},
  {"xll_joukowski_lift", KIND_DIRECT, SHAPE_ROW, -1}, {"xll_joukowski_cp", KIND_DIRECT, SHAPE_SCALAR, -1},
  {"xll_lifting_line", KIND_WORK, SHAPE_ROW, 5}, {"xll_elliptic_wing", KIND_DIRECT, SHAPE_ROW, -1},
  {"xll_naca5_constants", KIND_DIRECT, SHAPE_ROW, -1}, {"xll_naca5_camber", KIND_DIRECT, SHAPE_ROW, -1},
  {"xll_naca5_surface", KIND_DIRECT, SHAPE_ROW, -1}, {"xll_naca4_nodes", KIND_NODES, SHAPE_ROW, 4},
  {"xll_hess_smith", KIND_PANEL, SHAPE_ROW, -1}, {"xll_thin_naca4", KIND_DIRECT, SHAPE_ROW, -1},
  {"xll_thin_naca4_fourier", KIND_DIRECT, SHAPE_SCALAR, 2}, {"xll_vlm", KIND_WORK, SHAPE_ROW, 4},
  {"xll_thwaites_theta", KIND_THETA, SHAPE_SCALAR, -1},
  {"xll_thwaites_lambda", KIND_DIRECT, SHAPE_SCALAR, -1},
  {"xll_thwaites_l_cb", KIND_DIRECT, SHAPE_SCALAR, -1},
  {"xll_thwaites_h_cb", KIND_DIRECT, SHAPE_SCALAR, -1},
  {"xll_kp_delta_star_ratio", KIND_DIRECT, SHAPE_SCALAR, -1},
  {"xll_kp_theta_ratio", KIND_DIRECT, SHAPE_SCALAR, -1},
  {"xll_kp_wall_shear_parameter", KIND_DIRECT, SHAPE_SCALAR, -1},
  {"xll_head_h1_cb", KIND_DIRECT, SHAPE_SCALAR, -1},
  {"xll_head_entrainment_f_cb", KIND_DIRECT, SHAPE_SCALAR, -1},
  {"xll_ludwieg_tillmann_cf", KIND_DIRECT, SHAPE_SCALAR, -1},

};
#define REPLAY_FNS (sizeof k_replay / sizeof k_replay[0])
typedef struct { size_t rows, replayed, unregistered, skipped, f32, diffs, end; bool saw_end; bool seen[REPLAY_FNS]; } ReplayStats;
typedef XLOPER12 *(*FnPanel)(XLOPER12 *, double, double, double);
typedef XLOPER12 *(*FnD1)(double);
typedef XLOPER12 *(*FnTheta)(XLOPER12 *, XLOPER12 *, double);
typedef XLOPER12 *(*FnD2)(double, double);
typedef XLOPER12 *(*FnD4)(double, double, double, double);
typedef XLOPER12 *(*FnD6)(double, double, double, double, double, double);
typedef XLOPER12 *(*FnD7)(double, double, double, double, double, double, double);
static XLOPER12 g_cells[VAL_CAP];
/* Reads comma separated hex bit patterns; "-" is none. Gives VAL_CAP + 1 on overflow. */
static size_t parse_hex(const char *field, double *dst) {
  if (field[0] == '-' && field[1] == '\0') { return 0; }
  size_t count = 0;
  const char *p = field;
  while (*p != '\0') {
    char *end = NULL;
    const uint64_t u = strtoull(p, &end, 16);
    if (count >= VAL_CAP || end - p != 16 || (*end != ',' && *end != '\0')) { return VAL_CAP + 1u; }
    memcpy(&dst[count], &u, sizeof u);
    count++;
    if (*end != ',') { break; }
    p = end + 1;
    if (*p == '\0') { return VAL_CAP + 1u; }
  }
  return count;
}
static XLOPER12 *call_doubles(FARPROC proc, const double *u, size_t n) {
  switch (n) {
    case 1: { FnD1 f; memcpy((void *)&f, (const void *)&proc, sizeof f); return f(u[0]); }
    case 2: { FnD2 f; memcpy((void *)&f, (const void *)&proc, sizeof f); return f(u[0], u[1]); }
    case 3: { FnD3 f; memcpy((void *)&f, (const void *)&proc, sizeof f); return f(u[0], u[1], u[2]); }
    case 4: { FnD4 f; memcpy((void *)&f, (const void *)&proc, sizeof f); return f(u[0], u[1], u[2], u[3]); }
    case 5: { FnD5 f; memcpy((void *)&f, (const void *)&proc, sizeof f); return f(u[0], u[1], u[2], u[3], u[4]); }
    case 6: { FnD6 f; memcpy((void *)&f, (const void *)&proc, sizeof f); return f(u[0], u[1], u[2], u[3], u[4], u[5]); }
    case 7: { FnD7 f; memcpy((void *)&f, (const void *)&proc, sizeof f); return f(u[0], u[1], u[2], u[3], u[4], u[5], u[6]); }
    default: return NULL;
  }
}
/* solve_dense takes the matrix with n rows of n + 1 cells; hess_smith takes the node pairs. */
static XLOPER12 *call_range(FARPROC proc, const ReplayFn *fn, const double *a, size_t n) {
  const bool panel = fn->kind == KIND_PANEL;
  const size_t skip = panel ? 1u : 0u;
  if (n < skip || n - skip > VAL_CAP) { return NULL; }
  const size_t cells = n - skip;
  size_t side = 1;
  while (side * (side + 1u) < cells) { side++; }
  const bool square = !panel && side * (side + 1u) == cells;
  const size_t rows = panel || !square ? 1u : side;
  const size_t cols = panel || !square ? cells : side + 1u;
  for (size_t i = 0; i < cells; i++) { g_cells[i] = (XLOPER12){.val.num = a[i + skip], .xltype = xltypeNum}; }
  static XLOPER12 range;
  range = (XLOPER12){.val.array = {g_cells, (int32_t)rows, (int32_t)cols}, .xltype = xltypeMulti};
  if (!panel) {
    FnSolve f;
    memcpy((void *)&f, (const void *)&proc, sizeof f);
    return f(&range, square ? (double)side : 0.0);
  }
  FnPanel f;
  memcpy((void *)&f, (const void *)&proc, sizeof f);
  const size_t points = cells / 2u;
  const double len = (double)points;
  return f(&range, a[0], len * (len + 1.0), len - 1.0);
}
/* Maps the arguments of the results file to the arguments of the UDF and calls it. */
static XLOPER12 *call_udf(FARPROC proc, const ReplayFn *fn, const double *a, size_t n) {
  if (fn->kind == KIND_THETA) {
    if (n < 1u || (n - 1u) % 2u != 0u) { return NULL; }
    const size_t count = (n - 1u) / 2u;
    for (size_t i = 0; i < 2u * count; i++) { g_cells[i] = (XLOPER12){.val.num = a[i + 1u], .xltype = xltypeNum}; }
    static XLOPER12 x;
    static XLOPER12 u;
    x = (XLOPER12){.val.array = {g_cells, 1, (int32_t)count}, .xltype = xltypeMulti};
    u = (XLOPER12){.val.array = {g_cells + count, 1, (int32_t)count}, .xltype = xltypeMulti};
    FnTheta f;
    memcpy((void *)&f, (const void *)&proc, sizeof f);
    return f(&x, &u, a[0]);
  }
  if (fn->kind == KIND_SOLVE || fn->kind == KIND_PANEL) { return call_range(proc, fn, a, n); }
  double u[ARG_MAX + 1u] = {0};
  if (n > ARG_MAX || n == 0u) { return NULL; }
  memcpy(u, a, n * sizeof u[0]);
  size_t count = n;
  if (fn->kind == KIND_WORK) { u[count++] = u[n - 1u] * (u[n - 1u] + 1.0); }
  if (fn->kind == KIND_NODES) { u[n - 1u] += 1.0; }
  return call_doubles(proc, u, count);
}
static const char *compare(const XLOPER12 *r, const ReplayFn *fn, long status, const double *want, size_t nw) {
  if (r == NULL) { return "no result"; }
  if (status != 0) {
    const int32_t kind = rm_aerobasic_error_kind((int32_t)status);
    const int32_t err = kind >= RM_AEROBASIC_INVALID_INPUT && kind <= RM_AEROBASIC_SINGULAR ? xlerrNum : xlerrValue;
    return is_err(r, err) ? NULL : "wrong error";
  }
  if (fn->shape == SHAPE_SCALAR) { return nw == 1u && is_num(r, want[0]) ? NULL : "scalar bits"; }
  const int32_t rows = fn->shape == SHAPE_COLUMN ? (int32_t)nw : 1;
  const int32_t cols = fn->shape == SHAPE_COLUMN ? 1 : (int32_t)nw;
  return is_multi(r, want, rows, cols) ? NULL : "value bits";
}
/* Rule: an integer argument above 2^53 gives #NUM! and the row is not replayed. */
static bool has_large_count(const ReplayFn *fn, const double *a, size_t n) {
  return fn->count_arg >= 0 && (size_t)fn->count_arg < n && a[fn->count_arg] > 9007199254740992.0;
}
static void report(ReplayStats *st, const char *name, const char *test_case, const char *why) {
  if (st->diffs < DIFF_SHOWN) { (void)printf("DIFF: %s case %s: %s\n", name, test_case, why); }
  st->diffs++;
}
static void replay_row(char **f, ReplayStats *st) {
  static double a[VAL_CAP + 1u];
  static double want[VAL_CAP + 1u];
  char *end = NULL;
  const unsigned long number = strtoul(f[2], &end, 10);
  if (strcmp(f[1], "f64") != 0) { st->f32++; return; }
  if (*end != '\0' || number >= REPLAY_FNS) { report(st, f[2], f[3], "unknown function number"); return; }
  const ReplayFn *fn = &k_replay[number];
  FARPROC proc = GetProcAddress(g_xll, fn->name);
  if (proc == NULL) { st->unregistered++; return; }
  const size_t na = parse_hex(f[4], a);
  const size_t nw = parse_hex(f[5], want);
  const long status = strtol(f[6], NULL, 10);
  if (na > VAL_CAP || nw > VAL_CAP) { report(st, fn->name, f[3], "too many values"); return; }
  if (has_large_count(fn, a, na)) { st->skipped++; return; }
  const char *why = compare(call_udf(proc, fn, a, na), fn, status, want, nw);
  st->replayed++;
  st->seen[number] = true;
  if (why != NULL) { report(st, fn->name, f[3], why); }
}
static void replay_line(char *line, ReplayStats *st) {
  char *f[FIELD_COUNT] = {0};
  size_t n = 0;
  for (char *p = line; n < FIELD_COUNT; n++) {
    f[n] = p;
    p = strchr(p, '\t');
    if (p == NULL) { n++; break; }
    *p++ = '\0';
  }
  if (n == FIELD_COUNT && strcmp(f[0], "R") == 0) { st->rows++; replay_row(f, st); return; }
  if (strncmp(f[0], "END ", 4) == 0) { st->saw_end = true; st->end = strtoul(&f[0][4], NULL, 10); }
}
/* Replays every line of the results file; a missing file or a difference fails. */
static void replay_results(const char *path) {
  FILE *file = fopen(path, "r");
  check(file != NULL, "results file opens");
  if (file == NULL) { return; }
  static char line[LINE_CAP];
  ReplayStats st = {0};
  while (fgets(line, (int)sizeof line, file) != NULL) {
    char *newline = strpbrk(line, "\r\n");
    if (newline != NULL) { *newline = '\0'; }
    replay_line(line, &st);
  }
  (void)fclose(file);
  (void)printf("replay: %d rows, %d replayed, %d f32 not replayed, %d skipped above 2^53, %d of functions not registered, %d differences\n",
               (int)st.rows, (int)st.replayed, (int)st.f32, (int)st.skipped, (int)st.unregistered, (int)st.diffs);
  check(st.saw_end && st.end == st.rows, "END count equals the R lines");
  check(st.diffs == 0u, "replay equals the results file");
  check(st.unregistered == 0u, "every replay function is exported");
  check(st.replayed > 0u, "replay ran rows");
  for (size_t i = 0; i < REPLAY_FNS; i++) {
    if (!st.seen[i]) { (void)printf("FAIL: no native replay row for %s\n", k_replay[i].name); }
    check(st.seen[i], "every function has a native Rust replay row");
  }
}
/* Given corrupt result fields, when parsed, then malformed values cannot replay as zero. */
static void replay_parser_cases(void) {
  double values[VAL_CAP + 1u] = {0};
  check(parse_hex("-", values) == 0u, "none is an empty result");
  check(parse_hex("garbage", values) > VAL_CAP, "reject non-hex bits");
  check(parse_hex("0000000000000000junk", values) > VAL_CAP, "reject trailing hex junk");
  check(parse_hex("0000000000000000,", values) > VAL_CAP, "reject missing comma value");
  const ReplayFn *fn = &k_replay[8];
  const double large[6] = {6, 1, 0, 0, 6, 9007199254740994.0};
  const double limit[6] = {6, 1, 0, 0, 6, 9007199254740992.0};
  check(has_large_count(fn, large, 6) && !has_large_count(fn, limit, 6), "exact skip boundary above 2^53");
}
/* One valid input per new UDF: the UDF gives the bits of the C export. */
static void bits_case(const char *name, int32_t code, const double *want, size_t n, const double *args, size_t nargs) {
  FARPROC proc = GetProcAddress(g_xll, name);
  check(proc != NULL && code == 0, name);
  if (proc == NULL) { return; }
  const XLOPER12 *r = call_doubles(proc, args, nargs);
  check(r != NULL && (n == 1u ? is_num(r, want[0]) || is_multi(r, want, 1, 1) : is_multi(r, want, 1, (int32_t)n)), name);
}
static void ll_cases(void) {
  double o[4] = {0};
  double work[72] = {0};
  const double ll[7] = {6.0, 1.0, 0.1, 0.0, 6.283185307179586, 8.0, 72.0};
  bits_case("xll_lifting_line", rm_aerobasic_lifting_line(6.0, 1.0, 0.1, 0.0, 6.283185307179586, 8, work, 72, o, NULL), o, 3, ll, 7);
  const double vlm[6] = {6.0, 1.0, 0.0, 0.1, 10.0, 110.0};
  double w110[110] = {0};
  bits_case("xll_vlm", rm_aerobasic_vlm(6.0, 1.0, 0.0, 0.1, 10, w110, 110, o, NULL), o, 2, vlm, 6);
  const double ell[3] = {6.0, 6.283185307179586, 0.1};
  bits_case("xll_elliptic_wing", rm_aerobasic_elliptic_wing(6.0, 6.283185307179586, 0.1, o, NULL), o, 2, ell, 3);
}
static void shape_cases(void) {
  double o[4] = {0};
  const double tm[2] = {0.12, 0.0};
  bits_case("xll_naca4_thickness_max", rm_aerobasic_naca4_thickness_max(0.12, 0, o, NULL), o, 2, tm, 2);
  const double jp[3] = {0.0, 0.0, 0.0};
  bits_case("xll_joukowski_point", rm_aerobasic_joukowski_point(0.0, 0.0, 0.0, o, NULL), o, 2, jp, 3);
  bits_case("xll_joukowski_lift", rm_aerobasic_joukowski_lift(0.0, 0.0, 0.0, o, NULL), o, 3, jp, 3);
  const double jc[4] = {0.1, 0.0, 0.0, 0.05};
  bits_case("xll_joukowski_cp", rm_aerobasic_joukowski_cp(0.1, 0.0, 0.0, 0.05, o, NULL), o, 1, jc, 4);
  const double n5[2] = {0.3, 0.05};
  bits_case("xll_naca5_constants", rm_aerobasic_naca5_constants(0.3, 0.05, o, NULL), o, 2, n5, 2);
  const double n5c[3] = {0.3, 0.15, 0.0};
  bits_case("xll_naca5_camber", rm_aerobasic_naca5_camber(0.3, 0.15, 0.0, o, NULL), o, 2, n5c, 3);
  const double n5s[5] = {0.3, 0.15, 0.12, 0.0, 0.0};
  bits_case("xll_naca5_surface", rm_aerobasic_naca5_surface(0.3, 0.15, 0.12, 0.0, 0, o, NULL), o, 4, n5s, 5);
  const double th[3] = {0.02, 0.4, 0.0};
  bits_case("xll_thin_naca4", rm_aerobasic_thin_naca4(0.02, 0.4, 0.0, o, NULL), o, 4, th, 3);
  const double fo[3] = {0.02, 0.4, 1.0};
  bits_case("xll_thin_naca4_fourier", rm_aerobasic_thin_naca4_fourier(0.02, 0.4, 1, o, NULL), o, 1, fo, 3);
}
static void panel_cases(void) {
  double nodes[42] = {0};
  double work[462] = {0};
  double cp[20] = {0};
  double want[23] = {0};
  const double nn[5] = {0.02, 0.4, 0.12, 0.0, 21.0};
  bits_case("xll_naca4_nodes", rm_aerobasic_naca4_nodes(0.02, 0.4, 0.12, 0, nodes, 21, NULL), nodes, 42, nn, 5);
  FnPanel panel = NULL;
  if (symbol("xll_hess_smith", sizeof panel, (void *)&panel) == NULL) { return; }
  check(rm_aerobasic_hess_smith(nodes, 21, 0.05, work, 462, cp, 20, want, NULL) == 0, "hess_smith C call");
  memcpy(&want[3], cp, sizeof cp);
  XLOPER12 cells[42] = {0};
  for (size_t i = 0; i < 42u; i++) { cells[i] = (XLOPER12){.val.num = nodes[i], .xltype = xltypeNum}; }
  XLOPER12 range = {.val.array = {cells, 21, 2}, .xltype = xltypeMulti};
  check(is_multi(panel(&range, 0.05, 462.0, 20.0), want, 1, 23), "hess_smith bits");
  check(is_err(panel(&range, 0.05, 462.0, 200.0), xlerrValue), "hess_smith cp too long");
  check(is_err(panel(&range, 0.05, 9007199254740994.0, 20.0), xlerrNum), "hess_smith work above 2^53");
  check(is_err(panel(NULL, 0.05, 462.0, 20.0), xlerrValue), "hess_smith null nodes");
}
/* Every C export in scope needs a UDF row; the callback and text functions are not in scope. */
static void export_rows(void) {
  for (size_t i = 0; i < REPLAY_FNS; i++) {
    bool found = false;
    for (size_t j = 0; j < ROWS; j++) { found = found || strcmp(k_expect[j][0], k_replay[i].name) == 0; }
    if (!found) { (void)printf("FAIL: no UDF row for rm_aerobasic_%s\n", k_replay[i].name + 4); }
    check(found, "every C export has a UDF row");
  }
}
/* Given invalid count arguments, when UDFs run, then they return the specified Excel error. */
static void count_cases(void) {
  const double ll[7] = {6, 1, 0.1, 0, 6, 9007199254740994.0, 72};
  const double vlm[6] = {6, 1, 0, 0.1, 2.5, 110};
  const double nodes[5] = {0.02, 0.4, 0.12, 0, 9007199254740994.0};
  const double fourier[3] = {0.02, 0.4, 4294967296.0};
  const char *names[] = {"xll_lifting_line", "xll_vlm", "xll_naca4_nodes", "xll_thin_naca4_fourier"};
  const double *args[] = {ll, vlm, nodes, fourier};
  const size_t counts[] = {7, 6, 5, 3};
  for (size_t j = 0; j < 4u; j++) {
    FARPROC proc = GetProcAddress(g_xll, names[j]);
    check(proc != NULL && is_err(call_doubles(proc, args[j], counts[j]), xlerrNum), names[j]);
  }
}
/* Document checks share the harness's loader, registration rows and assertions. */
#define DOC_LINE_CAP 4096u
#define EXAMPLE_LINES 4u
static const char k_example_marker[] = "<!-- expected output of the XLL harness example -->";
/* Given exported UDFs, when evaluated, then the example uses their actual results. */
static void example_number(char *line, size_t cap, const char *formula,
                           const char *name, const double *args, size_t n) {
  FARPROC proc = GetProcAddress(g_xll, name);
  check(proc != NULL, name);
  if (proc == NULL) { return; }
  const XLOPER12 *r = call_doubles(proc, args, n);
  check(r != NULL && r->xltype == xltypeNum, "example scalar result");
  if (r == NULL || r->xltype != xltypeNum) { return; }
  (void)snprintf(line, cap, "%s = %.12g\n", formula, r->val.num);
}
static void example_lines(char lines[EXAMPLE_LINES][DOC_LINE_CAP]) {
  const double thickness[] = {0.12, 0.3, 0};
  const double pressure[] = {0.1, 0.0, 0.0, 0.05};
  const double fourier[] = {0.02, 0.4, 1};
  example_number(lines[0], DOC_LINE_CAP, "AEROBASIC.NACA4_THICKNESS(0.12,0.3,0)", "xll_naca4_thickness", thickness, 3);
  example_number(lines[1], DOC_LINE_CAP, "AEROBASIC.JOUKOWSKI_CP(0.1,0,0,0.05)", "xll_joukowski_cp", pressure, 4);
  example_number(lines[2], DOC_LINE_CAP, "AEROBASIC.THIN_NACA4_FOURIER(0.02,0.4,1)", "xll_thin_naca4_fourier", fourier, 3);
  FnD3 fn = NULL;
  if (symbol("xll_naca4_thickness", sizeof fn, (void *)&fn) != NULL) {
    check(is_err(fn(-0.12, 0.3, 0), xlerrNum), "example #NUM! result");
    (void)snprintf(lines[3], DOC_LINE_CAP, "AEROBASIC.NACA4_THICKNESS(-0.12,0.3,0) = #NUM!\n");
  }
}
/* Given a changed example line, when compared, then show the first difference. */
static bool example_line_matches(const char *actual, const char *expected, size_t i) {
  if (strcmp(actual, expected) == 0) { return true; }
  (void)printf("XLL document example line %u differs\nexpected: %sactual: %s\n", (unsigned int)(i + 1u), expected, actual);
  return false;
}
static bool example_matches(FILE *doc, const char *const lines[EXAMPLE_LINES]) {
  char actual[DOC_LINE_CAP] = {0};
  for (size_t i = 0; i < EXAMPLE_LINES; i++) {
    if (fgets(actual, (int)sizeof actual, doc) == NULL) {
      (void)printf("XLL document example line %u missing: %s", (unsigned int)(i + 1u), lines[i]);
      return false;
    }
    if (!example_line_matches(actual, lines[i], i)) { return false; }
  }
  return fgets(actual, (int)sizeof actual, doc) != NULL && strcmp(actual, "```\n") == 0;
}
static const char *const k_document_terms[] = {
  "64-bit Excel for Windows only", "not signed", "no web server", "never code-signed",
  "Install and unblock", "Properties", "Unblock", "SmartScreen",
  "No Microsoft SDK file", "size checks", "MIT OR Apache-2.0"
};
#define DOC_TERMS (sizeof k_document_terms / sizeof k_document_terms[0])
static void document_terms(const char *line, bool terms[DOC_TERMS]) {
  for (size_t i = 0; i < DOC_TERMS; i++) { terms[i] = terms[i] || strstr(line, k_document_terms[i]) != NULL; }
  check(strstr(line, "TODO") == NULL, "document has no TODO");
}
/* Given the document, when scanned, then every registered Excel id has a function table row. */
static void document_check(void) {
  char lines[EXAMPLE_LINES][DOC_LINE_CAP] = {{0}};
  example_lines(lines);
  const char *expected[EXAMPLE_LINES] = {lines[0], lines[1], lines[2], lines[3]};
  for (size_t i = 0; i < EXAMPLE_LINES; i++) { (void)fputs(lines[i], stdout); }
  FILE *doc = fopen("docs/excel-xll.md", "r");
  check(doc != NULL, "open docs/excel-xll.md");
  if (doc == NULL) { return; }
  bool found[ROWS] = {false};
  bool terms[DOC_TERMS] = {false};
  bool marker = false;
  bool example = false;
  char line[DOC_LINE_CAP];
  while (fgets(line, (int)sizeof line, doc) != NULL) {
    for (size_t i = 0; i < ROWS; i++) {
      char prefix[128];
      (void)snprintf(prefix, sizeof prefix, "| `%s` |", k_expect[i][2]);
      found[i] = found[i] || strncmp(line, prefix, strlen(prefix)) == 0;
    }
    document_terms(line, terms);
    if (strncmp(line, k_example_marker, strlen(k_example_marker)) == 0) {
      marker = true;
      const bool fence = fgets(line, (int)sizeof line, doc) != NULL && strcmp(line, "```text\n") == 0;
      example = fence && example_matches(doc, expected);
      break;
    }
  }
  for (size_t i = 0; i < DOC_TERMS; i++) { check(terms[i], k_document_terms[i]); }
  check(marker && example, "document example equals XLL output");
  for (size_t i = 0; i < ROWS; i++) { check(found[i], k_expect[i][2]); }
  check(fclose(doc) == 0, "close XLL document");
}
/* Given a changed example, when compared, then reject it without changing a file. */
static void document_negative_case(void) {
  (void)puts("Expected diagnostic for the changed-example test:");
  check(!example_line_matches("changed example line\n", "original example line\n", 0), "changed example is rejected");
  check(!example_line_matches("", "missing example line\n", 1), "missing example is rejected");
}
static void widen(wchar_t *dst, const char *src, size_t cap) {
  size_t i = 0;
  for (; i + 1u < cap && src[i] != '\0'; i++) { dst[i] = src[i] == '/' ? L'\\' : (wchar_t)(unsigned char)src[i]; }
  dst[i] = L'\0';
}
/* Boundary-layer replay: oracle rows of tests/fixtures/x38_boundary_layer.tsv (mpmath, 50 digits) and the
   closed forms of tests/thwaites_kph.rs, called through the UDFs; the Rust tests meet them at relative 1e-12. */
#define BL_FNS 10u
#define BL_ROWS_CAP 64u
#define BL_TOL 1e-12
static const char *const k_bl_names[BL_FNS] = {
  "xll_thwaites_theta", "xll_thwaites_lambda", "xll_thwaites_l_cb", "xll_thwaites_h_cb", "xll_kp_delta_star_ratio",
  "xll_kp_theta_ratio", "xll_kp_wall_shear_parameter", "xll_head_h1_cb", "xll_head_entrainment_f_cb", "xll_ludwieg_tillmann_cf"};
static size_t bl_index(const char *name) {
  char full[64];
  (void)snprintf(full, sizeof full, "xll_%s", name);
  for (size_t i = 0; i < BL_FNS; i++) { if (strcmp(full, k_bl_names[i]) == 0) { return i; } }
  return BL_FNS;
}
static double fabs_d(double v) { return v < 0.0 ? -v : v; }
/* Calls one UDF with up to three numbers and compares the number with want; tol is absolute plus relative. */
static void bl_check(bool *seen, size_t index, const double *a, size_t n, double want, double rel, double abs_tol) {
  FARPROC proc = GetProcAddress(g_xll, k_bl_names[index]);
  check(proc != NULL, "boundary-layer function is exported");
  if (proc == NULL) { return; }
  double u[ARG_MAX + 1u] = {0};
  memcpy(u, a, n * sizeof u[0]);
  const XLOPER12 *r = call_doubles(proc, u, n);
  const bool ok = r != NULL && r->xltype == xltypeNum && fabs_d(r->val.num - want) <= rel * fabs_d(want) + abs_tol;
  if (!ok) { (void)printf("DIFF: %s args %g: want %.17g\n", k_bl_names[index], a[0], want); }
  check(ok, "boundary-layer row agrees with the Rust result");
  seen[index] = true;
}
/* Splits one tab line into four fields in place; false when it has fewer. */
static bool bl_split(char *line, char **f) {
  size_t n = 0;
  char *p = line;
  while (n < 4u && p != NULL) {
    f[n++] = p;
    p = strpbrk(p, "\t\r\n");
    if (p == NULL) { break; }
    const char c = *p;
    *p++ = '\0';
    if (c != '\t') { break; }
  }
  return n == 4u;
}
static size_t bl_numbers(const char *text, double *a) {
  size_t na = 0;
  const char *p = text;
  while (na < 3u && *p != '\0') {
    char *end = NULL;
    a[na++] = strtod(p, &end);
    p = *end == ',' ? end + 1 : end;
  }
  return na;
}
static size_t bl_oracle_rows(FILE *file, bool *seen) {
  static char line[LINE_CAP];
  size_t rows = 0;
  while (fgets(line, (int)sizeof line, file) != NULL) {
    char *f[4] = {0};
    if (line[0] == '#' || !bl_split(line, f) || strcmp(f[0], "function") == 0) { continue; }
    const size_t index = bl_index(f[0]);
    check(index < BL_FNS, "oracle row names a boundary-layer function");
    if (index >= BL_FNS) { continue; }
    double a[3] = {0};
    const size_t na = bl_numbers(f[2], a);
    bl_check(seen, index, a, na, strtod(f[3], NULL), BL_TOL, 0.0);
    rows++;
  }
  return rows;
}
static void bl_known_points(bool *seen) {
  double l3[3] = {0.0, 1e-5, 2.0};
  l3[0] = sqrt(0.075 * 1e-5 / 2.0);
  const double zero = 0.0;
  const double minus12 = -12.0;
  bl_check(seen, 4, &zero, 1, 3.0 / 10.0, BL_TOL, BL_TOL);
  bl_check(seen, 5, &zero, 1, 37.0 / 315.0, BL_TOL, BL_TOL);
  bl_check(seen, 6, &zero, 1, 2.0, BL_TOL, BL_TOL);
  bl_check(seen, 6, &minus12, 1, 0.0, BL_TOL, BL_TOL);
  bl_check(seen, 1, l3, 3, 0.075, BL_TOL, BL_TOL);
  bl_check(seen, 3, &zero, 1, 2.59, 0.0, 0.02);
}
/* Flat plate: Blasius theta = 0.664 sqrt(nu x / U) within 2 percent, as the Rust doc test. */
static void bl_blasius(bool *seen) {
  FARPROC theta = GetProcAddress(g_xll, k_bl_names[0]);
  check(theta != NULL, "thwaites_theta is exported");
  if (theta == NULL) { return; }
  static XLOPER12 x;
  static XLOPER12 u;
  g_cells[0] = (XLOPER12){.val.num = 0.0, .xltype = xltypeNum};
  g_cells[1] = (XLOPER12){.val.num = 0.5, .xltype = xltypeNum};
  g_cells[2] = (XLOPER12){.val.num = 1.0, .xltype = xltypeNum};
  for (size_t i = 3; i < 6u; i++) { g_cells[i] = (XLOPER12){.val.num = 10.0, .xltype = xltypeNum}; }
  x = (XLOPER12){.val.array = {g_cells, 1, 3}, .xltype = xltypeMulti};
  u = (XLOPER12){.val.array = {g_cells + 3, 1, 3}, .xltype = xltypeMulti};
  FnTheta f;
  memcpy((void *)&f, (const void *)&theta, sizeof f);
  const XLOPER12 *r = f(&x, &u, 1.5e-5);
  const double blasius = 0.664 * sqrt(1.5e-5 / 10.0);
  check(r != NULL && r->xltype == xltypeNum && fabs_d(r->val.num / blasius - 1.0) < 0.02, "thwaites_theta matches Blasius");
  seen[0] = true;
}
static void boundary_layer_replay(const char *dir) {
  char path[PATH_CAP];
  (void)snprintf(path, sizeof path, "%s/x38_boundary_layer.tsv", dir);
  FILE *file = fopen(path, "r");
  check(file != NULL, "x38 oracle fixture opens");
  if (file == NULL) { return; }
  bool seen[BL_FNS] = {false};
  const size_t rows = bl_oracle_rows(file, seen);
  (void)fclose(file);
  check(rows >= 19u, "all oracle rows replayed");
  bl_known_points(seen);
  bl_blasius(seen);
  for (size_t i = 0; i < BL_FNS; i++) {
    if (!seen[i]) { (void)printf("no replay row for %s\n", k_bl_names[i]); }
    check(seen[i], "each of the ten boundary-layer functions has a replay row");
  }
}
#include "newfns.inc"
#include "airspeed.inc"
#include "uncertain.inc"
/* Given a loaded XLL, when VERSION is called, then it returns the C version as Excel text. */
static void version_cases(void) {
  typedef XLOPER12 *(*VersionFn)(void);
  VersionFn version = NULL;
  if (symbol("xll_version", sizeof version, (void *)&version) == NULL) { return; }
  const char *expected = rm_aerobasic_version();
  check(expected != NULL && expected[0] != '\0', "C version is nonempty");
  if (expected == NULL) { return; }
  check(text_equals(version(), expected), "VERSION returns the C version as counted text");
  FnD3 thickness = NULL;
  if (symbol("xll_naca4_thickness", sizeof thickness, (void *)&thickness) == NULL) { return; }
  check(thickness(0.12, 0.3, 0.0)->xltype == xltypeNum, "numeric call before VERSION");
  check(text_equals(version(), expected), "VERSION survives a numeric result");
  check(is_err(thickness(-0.12, 0.3, 0.0), xlerrNum), "error call before VERSION");
  check(text_equals(version(), expected), "VERSION survives numeric calls and errors");
  check(text_equals(version(), expected), "VERSION supports repeated calls");
}
int main(int argc, char **argv) {
  if (argc != 2 && argc < 5) { return 2; }
  wchar_t path[PATH_CAP];
  widen(path, argv[1], PATH_CAP);
  g_xll = LoadLibraryW(path);
  check(g_xll != NULL, "load XLL");
  if (g_xll == NULL) { return 1; }
  FnOpen open_fn = NULL;
  if (symbol("xlAutoOpen", sizeof open_fn, (void *)&open_fn) == NULL) { return 1; }
  check(open_fn() == 1, "xlAutoOpen returns 1");
  check(g_reg_count == ROWS, "every row registered once");
  version_cases();
  if (argc == 2) {
    (void)printf("version: %d failures\n", g_failures);
    return g_failures == 0 ? 0 : 1;
  }
  document_check();
  document_negative_case();
  replay_parser_cases();
  own_cases();
  export_rows();
  ll_cases();
  shape_cases();
  panel_cases();
  count_cases();
  replay_results(argv[2]);
  boundary_layer_replay(argv[3]);
  new_function_replay(argv[4]);
  airspeed_replay(argv[3]);
  uncertain_replay(argv[4]);
  uncertain_edges();
  (void)printf("harness: %d registered, %d failures\n", (int)g_reg_count, g_failures);
  return g_failures == 0 ? 0 : 1;
}
