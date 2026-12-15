/*
 * Console harness for the XLL: plays the part of Excel (its own MdCallBack12), loads the XLL,
 * checks the registration and calls the UDFs through GetProcAddress.
 * Usage: harness.exe <xll> <fixture_results.tsv> <fixture dir>
 */
#include <math.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <windows.h>

#include "ricemath_aerobasic.h"
#include "xll_abi.h"

#define MAX_REG 32u
#define MAX_TSV (8u * 1024u * 1024u)
#define MAX_ARGS 20000u
#define TEXT_LEN 512u

typedef struct {
  char proc[TEXT_LEN];
  char type[TEXT_LEN];
  char name[TEXT_LEN];
} Registered;

static Registered g_reg[MAX_REG];
static size_t g_reg_count = 0;
static int g_free_count = 0;
static int g_coerce_count = 0;
static XLOPER12 *g_coerce_payload = NULL;
static int g_failures = 0;

__declspec(dllexport) int MdCallBack12(int fn, XLOPER12 *res, int count, XLOPER12 **opers);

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
int MdCallBack12(int fn, XLOPER12 *res, int count, XLOPER12 **opers) {
  static XCHAR module[] = {11, 'h', 'a', 'r', 'n', 'e', 's', 's', '.', 'e', 'x', 'e'};
  if (fn == xlGetName && res != NULL) {
    res->xltype = xltypeStr;
    res->val.str = module;
    return xlretSuccess;
  }
  if (fn == xlfRegister && res != NULL && count >= 4 && g_reg_count < MAX_REG) {
    narrow(g_reg[g_reg_count].proc, opers[1]);
    narrow(g_reg[g_reg_count].type, opers[2]);
    narrow(g_reg[g_reg_count].name, opers[3]);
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
} Expect;
static const Expect k_expect[] = {
#define UDF(fn, name, shape, type, argtext, help) {"xll_" #fn, type, "AEROBASIC." name},
#include "udf_list.h"
#undef UDF
};
#define ROWS (sizeof k_expect / sizeof k_expect[0])

static HMODULE g_xll = NULL;

static void *symbol(const char *name, size_t size, void *dst) {
  const FARPROC proc = GetProcAddress(g_xll, name);
  if (proc == NULL) {
    (void)printf("FAIL: missing export %s\n", name);
    g_failures++;
    return NULL;
  }
  memcpy(dst, &proc, size);
  return dst;
}

static uint64_t bits(double d) {
  uint64_t u = 0;
  memcpy(&u, &d, sizeof u);
  return u;
}

static double from_bits(uint64_t u) {
  double d = 0.0;
  memcpy(&d, &u, sizeof d);
  return d;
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
    check(k_expect[i].type[strlen(k_expect[i].type) - 1u] == '$', "thread safe type text");
  }
}

static void own_cases(void) {
  FnD3 thickness = NULL;
  FnD3 camber = NULL;
  FnD5 surface = NULL;
  FnSolve solve = NULL;
  if (symbol("xll_naca4_thickness", sizeof thickness, &thickness) == NULL ||
      symbol("xll_naca4_camber", sizeof camber, &camber) == NULL ||
      symbol("xll_naca4_surface", sizeof surface, &surface) == NULL ||
      symbol("xll_solve_dense", sizeof solve, &solve) == NULL) {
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
  XLOPER12 *r = solve(&matrix, 2.0);
  check((r->xltype & xlTypeMask) == xltypeMulti && r->val.array.rows == 2 && r->val.array.columns == 1 &&
            bits(r->val.array.lparray[0].val.num) == bits(sol[0]) &&
            bits(r->val.array.lparray[1].val.num) == bits(sol[1]),
        "solve valid");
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

/* ---- fixture rows ---- */

static char *g_tsv = NULL;

static bool load_file(const char *path) {
  FILE *f = fopen(path, "rb");
  if (f == NULL) {
    return false;
  }
  g_tsv = (char *)malloc(MAX_TSV);
  if (g_tsv == NULL) {
    (void)fclose(f);
    return false;
  }
  const size_t got = fread(g_tsv, 1, MAX_TSV - 1u, f);
  g_tsv[got] = '\0';
  (void)fclose(f);
  return got > 0;
}

/* Parses comma separated 16 digit hex doubles; "-" is none. Gives the count, or -1 on a bad field. */
static long parse_hex(const char *s, const char *end, double *out, size_t cap) {
  if (end - s == 1 && *s == '-') {
    return 0;
  }
  size_t n = 0;
  while (s < end) {
    if (n >= cap || end - s < 16) {
      return -1;
    }
    uint64_t u = 0;
    for (int i = 0; i < 16; i++) {
      const char c = s[i];
      const int d = (c >= '0' && c <= '9') ? c - '0' : (c >= 'a' && c <= 'f') ? c - 'a' + 10 : -1;
      if (d < 0) {
        return -1;
      }
      u = (u << 4) | (uint64_t)d;
    }
    out[n++] = from_bits(u);
    s += 16;
    if (s < end && *s == ',') {
      s++;
    }
  }
  return (long)n;
}

static double g_args[MAX_ARGS];
static double g_want[MAX_ARGS];

static void fixture_row(const char *const *f, const char *const *e, int function, const char *where) {
  const long na = parse_hex(f[4], e[4], g_args, MAX_ARGS);
  const long nw = parse_hex(f[5], e[5], g_want, MAX_ARGS);
  const int status = atoi(f[6]);
  if (na < 0 || nw < 0) {
    (void)printf("FAIL: bad hex in row %s\n", where);
    g_failures++;
    return;
  }
  XLOPER12 *r = NULL;
  static XLOPER12 cells[MAX_ARGS];
  XLOPER12 matrix;
  FnD3 d3 = NULL;
  FnD5 d5 = NULL;
  FnSolve solve = NULL;
  if (function == 0) {
    long n = 1;
    while (n * (n + 1) < na) {
      n++;
    }
    if (symbol("xll_solve_dense", sizeof solve, &solve) == NULL || n * (n + 1) != na) {
      return;
    }
    memset(&matrix, 0, sizeof matrix);
    for (long i = 0; i < na; i++) {
      cells[i].xltype = xltypeNum;
      cells[i].val.num = g_args[i];
    }
    matrix.xltype = xltypeMulti;
    matrix.val.array.lparray = cells;
    matrix.val.array.rows = (int32_t)n;
    matrix.val.array.columns = (int32_t)n + 1;
    r = solve(&matrix, (double)n);
  } else if (function == 1 && na == 3) {
    r = symbol("xll_naca4_thickness", sizeof d3, &d3) == NULL ? NULL : d3(g_args[0], g_args[1], g_args[2]);
  } else if (function == 2 && na == 3) {
    r = symbol("xll_naca4_camber", sizeof d3, &d3) == NULL ? NULL : d3(g_args[0], g_args[1], g_args[2]);
  } else if (function == 3 && na == 5) {
    r = symbol("xll_naca4_surface", sizeof d5, &d5) == NULL
            ? NULL
            : d5(g_args[0], g_args[1], g_args[2], g_args[3], g_args[4]);
  }
  if (r == NULL) {
    return;
  }
  bool ok = false;
  if (status != 0) {
    const int kind = status & 0xff;
    ok = is_err(r, kind >= 1 && kind <= 4 ? xlerrNum : xlerrValue);
  } else if (nw == 1 && function == 1) {
    ok = is_num(r, g_want[0]);
  } else if (function == 0) {
    ok = (r->xltype & xlTypeMask) == xltypeMulti && r->val.array.rows == (int32_t)nw &&
         r->val.array.columns == 1;
    for (long i = 0; ok && i < nw; i++) {
      ok = bits(r->val.array.lparray[i].val.num) == bits(g_want[i]);
    }
  } else {
    ok = nw <= 4 && is_row(r, g_want, (int32_t)nw);
  }
  if (!ok) {
    (void)printf("FAIL: fixture row %s\n", where);
    g_failures++;
  }
}

static int replay_rows(void) {
  int checked = 0;
  char *line = g_tsv;
  while (*line != '\0') {
    char *next = strchr(line, '\n');
    const char *end = next != NULL ? next : line + strlen(line);
    const char *f[8];
    const char *e[8];
    size_t nf = 0;
    const char *p = line;
    while (nf < 8u && p <= end) {
      const char *tab = memchr(p, '\t', (size_t)(end - p));
      f[nf] = p;
      e[nf] = tab != NULL ? tab : end;
      nf++;
      p = (tab != NULL ? tab : end) + 1;
    }
    if (nf == 8u && f[0][0] == 'R' && (e[1] - f[1]) == 3 && memcmp(f[1], "f64", 3) == 0) {
      const int function = atoi(f[2]);
      if (function >= 0 && function <= 3) {
        char where[64];
        (void)snprintf(where, sizeof where, "%d %.*s", function, (int)(e[3] - f[3]), f[3]);
        fixture_row(f, e, function, where);
        checked++;
      }
    }
    if (next == NULL) {
      break;
    }
    line = next + 1;
  }
  return checked;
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
  wchar_t rel[MAX_PATH];
  wchar_t full[MAX_PATH];
  widen(rel, argv[1], MAX_PATH);
  if (GetFullPathNameW(rel, MAX_PATH, full, NULL) == 0u) {
    return 2;
  }
  g_xll = LoadLibraryW(full);
  if (g_xll == NULL) {
    (void)printf("FAIL: cannot load %s\n", argv[1]);
    return 1;
  }
  FnOpen open_fn = NULL;
  if (symbol("xlAutoOpen", sizeof open_fn, &open_fn) == NULL) {
    return 1;
  }
  check(sizeof(XLOPER12) == 32u && offsetof(XLOPER12, xltype) == 24u, "Windows x64 Excel ABI layout");
  check(open_fn() == 1, "xlAutoOpen returns 1");
  check_registration();
  own_cases();
  int checked = 0;
  if (load_file(argv[2])) {
    checked = replay_rows();
  }
  check(checked > 0, "fixture rows replayed");
  free(g_tsv);
  (void)printf("harness: %d registered, %d fixture rows, %d failures\n", (int)g_reg_count, checked, g_failures);
  return g_failures == 0 ? 0 : 1;
}
