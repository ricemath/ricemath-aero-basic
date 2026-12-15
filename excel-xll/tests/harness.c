/*
 * Console harness for the XLL: plays the part of Excel (its own MdCallBack12), loads the XLL,
 * checks the registration and calls the UDFs through GetProcAddress.
 * Usage: harness.exe <xll> <fixture_results.tsv> <fixture dir>
 */
#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>
#include <wchar.h>
#include <stdio.h>
#include <string.h>
#include <minwindef.h>
#include <libloaderapi.h>

#include "ricemath_aerobasic.h"
#include "xll_abi.h"

/* Independent constants catch a mutually consistent but incorrect shared declaration. */
_Static_assert(sizeof(XLOPER12) == 32u, "Excel x64 operand size");
_Static_assert(offsetof(XLOPER12, xltype) == 24u, "Excel x64 type offset");
_Static_assert(xlFree == 0x4000 && xlCoerce == 0x4002 && xlGetName == 0x4009, "Excel special calls");

#define MAX_REG 32u
#define TEXT_LEN 512u
#define PATH_CAP 32768u

typedef struct {
  char proc[TEXT_LEN];
  char type[TEXT_LEN];
  char name[TEXT_LEN];
  char args[TEXT_LEN];
  char category[TEXT_LEN];
  char help[TEXT_LEN];
} Registered;

static Registered g_reg[MAX_REG];
static size_t g_reg_count = 0;
static int g_free_count = 0;
static int g_coerce_count = 0;
static XLOPER12 *g_coerce_payload = NULL;
static int g_failures = 0;

__declspec(dllexport) int MdCallBack12(int fn, int count, XLOPER12 **opers, XLOPER12 *res);

static void check(bool ok, const char *what) {
  if (!ok) {
    (void)printf("FAIL: %s\n", what);
    g_failures++;
  }
}

static void narrow(char *dst, const XLOPER12 *op) {
  size_t n = 0;
  if ((op->xltype & xlTypeMask) == xltypeStr && op->val.str != NULL) {
    const size_t len = op->val.str[0];
    for (; n < len && n + 1u < TEXT_LEN; n++) {
      dst[n] = (char)op->val.str[n + 1u];
    }
  }
  dst[n] = '\0';
}

/* The part of Excel: records registrations, answers xlGetName, xlCoerce and xlFree. */
int MdCallBack12(int fn, int count, XLOPER12 **opers, XLOPER12 *res) {
  static XCHAR module[] = {11, 'h', 'a', 'r', 'n', 'e', 's', 's', '.', 'e', 'x', 'e'};
  if (fn == xlGetName && res != NULL) {
    res->xltype = xltypeStr;
    res->val.str = module;
    return xlretSuccess;
  }
  if (fn == xlfRegister && res != NULL && count == 10 && g_reg_count < MAX_REG) {
    narrow(g_reg[g_reg_count].proc, opers[1]);
    narrow(g_reg[g_reg_count].type, opers[2]);
    narrow(g_reg[g_reg_count].name, opers[3]);
    narrow(g_reg[g_reg_count].args, opers[4]);
    narrow(g_reg[g_reg_count].category, opers[6]);
    narrow(g_reg[g_reg_count].help, opers[9]);
    g_reg_count++;
    res->xltype = xltypeNum;
    res->val.num = 1.0;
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

/* The expected rows come from the same list as the XLL. */
typedef struct {
  const char *proc;
  const char *type;
  const char *name;
  const char *args;
  const char *help;
} Expect;
static const Expect k_expect[] = {
#define UDF(fn, name, shape, type, argtext, help) {"xll_" #fn, type, "AEROBASIC." name, argtext, help},
#include "udf_list.h"
#undef UDF
};
#define ROWS (sizeof k_expect / sizeof k_expect[0])

static HMODULE g_xll = NULL;

static void *symbol(const char *name, size_t size, void *dst) {
  FARPROC proc = GetProcAddress(g_xll, name);
  if (proc == NULL) {
    (void)printf("FAIL: missing export %s\n", name);
    g_failures++;
    return NULL;
  }
  memcpy(dst, (const void *)&proc, size);
  return dst;
}

static uint64_t bits(double d) {
  uint64_t u = 0;
  memcpy(&u, &d, sizeof u);
  return u;
}

static bool is_num(const XLOPER12 *r, double want) {
  return (r->xltype & xlTypeMask) == xltypeNum && bits(r->val.num) == bits(want);
}

static bool is_err(const XLOPER12 *r, int32_t err) {
  return (r->xltype & xlTypeMask) == xltypeErr && r->val.err == err;
}

static bool is_row(const XLOPER12 *r, const double *want, int32_t cols) {
  if ((r->xltype & xlTypeMask) != xltypeMulti || r->val.array.rows != 1 || r->val.array.columns != cols ||
      (r->xltype & xlbitDLLFree) != 0u) {
    return false;
  }
  for (int32_t i = 0; i < cols; i++) {
    const XLOPER12 *c = &r->val.array.lparray[i];
    if ((c->xltype & xlTypeMask) != xltypeNum || bits(c->val.num) != bits(want[i])) {
      return false;
    }
  }
  return true;
}

static void check_registration(void) {
  check(g_reg_count == ROWS, "every row registered once");
  for (size_t i = 0; i < ROWS && i < g_reg_count; i++) {
    check(strcmp(g_reg[i].proc, k_expect[i].proc) == 0, "registered procedure");
    check(strcmp(g_reg[i].type, k_expect[i].type) == 0, "registered type text");
    check(strcmp(g_reg[i].name, k_expect[i].name) == 0, "registered name");
    check(strcmp(g_reg[i].args, k_expect[i].args) == 0, "registered arguments");
    check(strcmp(g_reg[i].category, "ricemath aerobasic") == 0, "registered category");
    check(strcmp(g_reg[i].help, k_expect[i].help) == 0, "registered help with units");
    check(k_expect[i].type[strlen(k_expect[i].type) - 1u] == '$', "thread safe type text");
  }
}

static void own_cases(void) {
  FnD3 thickness = NULL;
  FnD3 camber = NULL;
  FnD5 surface = NULL;
  FnSolve solve = NULL;
  if (symbol("xll_naca4_thickness", sizeof thickness, (void *)&thickness) == NULL ||
      symbol("xll_naca4_camber", sizeof camber, (void *)&camber) == NULL ||
      symbol("xll_naca4_surface", sizeof surface, (void *)&surface) == NULL ||
      symbol("xll_solve_dense", sizeof solve, (void *)&solve) == NULL) {
    return;
  }
  double one = 0.0;
  double row[4] = {0.0, 0.0, 0.0, 0.0};
  check(rm_aerobasic_naca4_thickness(0.12, 0.3, 0, &one, NULL) == 0, "C thickness");
  check(is_num(thickness(0.12, 0.3, 0.0), one), "thickness valid");
  check(is_err(thickness(-0.12, 0.3, 0.0), xlerrNum), "thickness invalid t");
  check(is_err(thickness(0.12, 0.3, 0.5), xlerrNum), "thickness fractional te");
  check(is_err(thickness(0.12, 0.3, 4294967296.0), xlerrNum), "thickness te out of range");
  check(rm_aerobasic_naca4_camber(0.02, 0.4, 0.3, row, NULL) == 0, "C camber");
  check(is_row(camber(0.02, 0.4, 0.3), row, 2), "camber valid");
  check(is_err(camber(0.9, 0.4, 0.3), xlerrNum), "camber invalid m");
  check(rm_aerobasic_naca4_surface(0.02, 0.4, 0.12, 0.3, 1, row, NULL) == 0, "C surface");
  check(is_row(surface(0.02, 0.4, 0.12, 0.3, 1.0), row, 4), "surface valid");
  check(is_err(surface(0.02, 0.4, 0.12, 2.0, 1.0), xlerrNum), "surface invalid x");
  XLOPER12 cells[6];
  const double values[6] = {2.0, 0.0, 4.0, 1.0, 3.0, 5.0};
  memset(cells, 0, sizeof cells);
  for (size_t i = 0; i < 6u; i++) {
    cells[i].xltype = xltypeNum;
    cells[i].val.num = values[i];
  }
  XLOPER12 matrix;
  memset(&matrix, 0, sizeof matrix);
  matrix.xltype = xltypeMulti;
  matrix.val.array.lparray = cells;
  matrix.val.array.rows = 2;
  matrix.val.array.columns = 3;
  double a[6] = {2.0, 0.0, 4.0, 1.0, 3.0, 5.0};
  double sol[2] = {0.0, 0.0};
  check(rm_aerobasic_solve_dense(a, 6, 2, sol, NULL) == 0, "C solve");
  const XLOPER12 *r = solve(&matrix, 2.0);
  check((r->xltype & xlTypeMask) == xltypeMulti && r->val.array.rows == 2 && r->val.array.columns == 1 &&
            bits(r->val.array.lparray[0].val.num) == bits(sol[0]) &&
            bits(r->val.array.lparray[1].val.num) == bits(sol[1]),
        "solve valid");
  check(is_err(solve(NULL, 2.0), xlerrValue), "solve null input");
  matrix.val.array.lparray = NULL;
  check(is_err(solve(&matrix, 2.0), xlerrValue), "solve null matrix storage");
  matrix.val.array.lparray = cells;
  check(is_err(solve(&matrix, 0.0), xlerrNum), "solve n zero");
  check(is_err(solve(&matrix, 9007199254740994.0), xlerrNum), "solve n above 2^53");
  check(is_err(solve(&matrix, 3.0), xlerrValue), "solve wrong shape");
  XLOPER12 ref;
  memset(&ref, 0, sizeof ref);
  ref.xltype = xltypeSRef;
  g_coerce_payload = &matrix;
  const int before_free = g_free_count;
  r = solve(&ref, 2.0);
  check(g_coerce_count == 1 && g_free_count == before_free + 1, "solve coerces and frees a reference");
  check((r->xltype & xlTypeMask) == xltypeMulti && bits(r->val.array.lparray[1].val.num) == bits(sol[1]),
        "solve valid after coerce");
  g_coerce_payload = NULL;
}

static void widen(wchar_t *dst, const char *src, size_t cap) {
  size_t i = 0;
  for (; i + 1u < cap && src[i] != '\0'; i++) {
    dst[i] = src[i] == '/' ? L'\\' : (wchar_t)(unsigned char)src[i];
  }
  dst[i] = L'\0';
}

int main(int argc, char **argv) {
  if (argc < 4) {
    (void)printf("usage: harness <xll> <fixture_results.tsv> <fixture dir>\n");
    return 2;
  }
  wchar_t path[PATH_CAP];
  widen(path, argv[1], PATH_CAP);
  g_xll = LoadLibraryW(path);
  if (g_xll == NULL) {
    (void)printf("FAIL: cannot load %s\n", argv[1]);
    return 1;
  }
  FnOpen open_fn = NULL;
  if (symbol("xlAutoOpen", sizeof open_fn, (void *)&open_fn) == NULL) {
    return 1;
  }
  check(sizeof(XLOPER12) == 32u && offsetof(XLOPER12, xltype) == 24u, "Windows x64 Excel ABI layout");
  check(open_fn() == 1, "xlAutoOpen returns 1");
  check_registration();
  own_cases();
  (void)printf("harness: %d registered, %d failures\n", (int)g_reg_count, g_failures);
  return g_failures == 0 ? 0 : 1;
}
