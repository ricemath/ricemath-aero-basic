/* Replay of the results file (R and END lines) through the registered UDFs.
   Compiled into the harness by harness.c, which owns check, bits, g_xll and the call types. */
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
