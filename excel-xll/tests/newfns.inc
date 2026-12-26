/* Replay of the tests/data reference files through the eight later UDFs.
   Included by harness.c, which owns check, is_err, is_multi, g_xll, call_doubles and the call types. */
#define NF_LINE 8192u
#define NF_FIELDS 8u
#define NF_TOKENS 16u
#define NF_ALPHA ((size_t)16)
#define NF_TOK_CAP ((size_t)256)
#define NF_DBL_EPS 2.220446049250313e-16
typedef XLOPER12 *(*FnLlGeneral)(double, double, XLOPER12 *, double, double);
typedef XLOPER12 *(*FnLlNonlinear)(double, double, XLOPER12 *, double, double, double, double, double, double);
typedef XLOPER12 *(*FnVlmGeneral)(double, double, double, double, double, double, double, double, XLOPER12 *, XLOPER12 *, double);
static XLOPER12 g_nf_alpha[NF_ALPHA * 4u];
static XLOPER12 g_nf_slopes[256];
static XLOPER12 g_nf_moment[2];
static double nf_abs(double v) { return v < 0.0 ? -v : v; }
static double nf_max(double a, double b) { return a > b ? a : b; }
/* Splits a line at tabs; gives the field count. */
static size_t nf_fields(char *line, char **f) {
  size_t n = 0;
  char *p = line;
  while (n < NF_FIELDS && p != NULL) {
    f[n++] = p;
    p = strpbrk(p, "\t\r\n");
    if (p == NULL) { break; }
    const char c = *p;
    *p++ = '\0';
    if (c != '\t') { break; }
  }
  return n;
}
/* Splits a text at a separator, in place. */
static size_t nf_tokens(char *text, char sep, char **tok) {
  size_t n = 0;
  char *p = text;
  while (n < NF_TOK_CAP && p != NULL) {
    tok[n++] = p;
    p = strchr(p, sep);
    if (p != NULL) { *p++ = '\0'; }
  }
  return n;
}
static void nf_cells(XLOPER12 *dst, const double *src, size_t n) {
  for (size_t i = 0; i < n; i++) { dst[i] = (XLOPER12){.val.num = src[i], .xltype = xltypeNum}; }
}
static bool nf_value(const XLOPER12 *r, size_t index, double *out) {
  if (r == NULL || r->xltype != xltypeMulti || r->val.array.rows != 1 || index >= (size_t)r->val.array.columns) { return false; }
  *out = r->val.array.lparray[index].val.num;
  return true;
}
static FILE *nf_open(const char *dir, const char *name) {
  char path[PATH_CAP];
  (void)snprintf(path, sizeof path, "%s/%s", dir, name);
  FILE *file = fopen(path, "r");
  check(file != NULL, name);
  return file;
}
static bool nf_row_ok(const char *label, const char *text, double got, double want, double bound, size_t *diffs) {
  if (nf_abs(got - want) <= bound) { return true; }
  if (*diffs < 5u) { (void)printf("DIFF: %s %s: got %.17g want %.17g\n", label, text, got, want); }
  (*diffs)++;
  return false;
}
/* NACA 5-digit reflexed and NACA 6-series files: function, method, args, index, o, k. */
static size_t nf_naca_file(const char *dir, const char *name, size_t *diffs) {
  FILE *file = nf_open(dir, name);
  if (file == NULL) { return 0; }
  static char line[NF_LINE];
  size_t rows = 0;
  while (fgets(line, (int)sizeof line, file) != NULL) {
    char *f[NF_FIELDS] = {0};
    if (line[0] == '#' || strncmp(line, "function", 8) == 0 || nf_fields(line, f) < 6u) { continue; }
    char symbol_name[96];
    (void)snprintf(symbol_name, sizeof symbol_name, "xll_%s", f[0]);
    FARPROC proc = GetProcAddress(g_xll, symbol_name);
    check(proc != NULL, symbol_name);
    char *tok[NF_TOK_CAP] = {0};
    const size_t na = nf_tokens(f[2], ',', tok);
    double a[NF_TOKENS] = {0};
    for (size_t i = 0; i < na && i < NF_TOKENS; i++) { a[i] = strtod(tok[i], NULL); }
    double got = 0.0;
    const bool ok = proc != NULL && na <= NF_TOKENS && nf_value(call_doubles(proc, a, na), strtoul(f[3], NULL, 10), &got);
    check(ok, f[0]);
    const double want = strtod(f[4], NULL);
    const double bound = strtod(f[5], NULL) * NF_DBL_EPS * nf_max(0.01, nf_abs(want));
    if (ok) { (void)nf_row_ok(f[0], f[2], got, want, bound, diffs); }
    rows++;
  }
  (void)fclose(file);
  return rows;
}
/* Given naca6_thickness.tsv, when XLL_NACA6_THICKNESS is called, then y is within k * 1e-5 of the printed value (args family, t and x in percent). */
static size_t nf_thickness_file(const char *dir, size_t *diffs) {
  FILE *file = nf_open(dir, "naca6_thickness.tsv");
  if (file == NULL) { return 0; }
  FARPROC proc = GetProcAddress(g_xll, "xll_naca6_thickness");
  check(proc != NULL, "xll_naca6_thickness");
  static char line[NF_LINE];
  size_t rows = 0;
  while (proc != NULL && fgets(line, (int)sizeof line, file) != NULL) {
    char *f[NF_FIELDS] = {0};
    if (line[0] == '#' || strncmp(line, "function", 8) == 0 || nf_fields(line, f) < 6u) { continue; }
    char *tok[NF_TOK_CAP] = {0};
    if (nf_tokens(f[2], ',', tok) != 3u) { continue; }
    const double a[3] = {strtod(tok[0], NULL), strtod(tok[1], NULL) / 100.0, strtod(tok[2], NULL) / 100.0};
    double got = 0.0;
    const bool ok = nf_value(call_doubles(proc, a, 3u), strtoul(f[3], NULL, 10), &got);
    check(ok, "naca6_thickness row");
    if (ok) { (void)nf_row_ok("naca6_thickness", f[2], got, strtod(f[4], NULL), strtod(f[5], NULL) * 1e-5, diffs); }
    rows++;
  }
  (void)fclose(file);
  return rows;
}
/* Lifting line file: function, method, case, args, index, o, x, k; args ar, taper, slope, beta, alpha... */
static size_t nf_ll_file(const char *dir, size_t *diffs) {
  FILE *file = nf_open(dir, "lifting_line_general.tsv");
  FnLlGeneral general = NULL;
  FnLlNonlinear nonlinear = NULL;
  if (file == NULL) { return 0; }
  if (symbol("xll_lifting_line_general", sizeof general, (void *)&general) == NULL ||
      symbol("xll_lifting_line_nonlinear", sizeof nonlinear, (void *)&nonlinear) == NULL) { (void)fclose(file); return 0; }
  static char line[NF_LINE];
  size_t rows = 0;
  while (fgets(line, (int)sizeof line, file) != NULL) {
    char *f[NF_FIELDS] = {0};
    if (line[0] == '#' || strncmp(line, "function", 8) == 0 || nf_fields(line, f) < NF_FIELDS) { continue; }
    char *tok[NF_TOK_CAP] = {0};
    const size_t na = nf_tokens(f[3], ',', tok);
    double a[NF_ALPHA * 4u] = {0};
    for (size_t i = 0; i < na && i < NF_ALPHA * 4u; i++) { a[i] = strtod(tok[i], NULL); }
    const size_t n = na - 4u;
    nf_cells(g_nf_alpha, &a[4], n);
    XLOPER12 range = {.val.array = {g_nf_alpha, 1, (int32_t)n}, .xltype = xltypeMulti};
    const double work = (double)n * ((double)n + 1.0);
    const bool is_general = strcmp(f[0], "lifting_line_general") == 0;
    const XLOPER12 *r = is_general ? general(a[0], a[1], &range, a[2], work)
                                   : nonlinear(a[0], a[1], &range, a[2], a[3], 0.025, NF_DBL_EPS * 0.5, 20000.0, work);
    double got = 0.0;
    const bool ok = nf_value(r, strtoul(f[4], NULL, 10), &got);
    check(ok, f[0]);
    const double want = strtod(f[5], NULL);
    const double bound = strtod(f[7], NULL) * NF_DBL_EPS * nf_max(0.01, nf_abs(want));
    if (ok) { (void)nf_row_ok(f[0], f[2], got, want, bound, diffs); }
    rows++;
  }
  (void)fclose(file);
  return rows;
}
/* Reads the ten numbers and the slope list of a vortex lattice row; gives the slope count. */
static size_t nf_vlm_args(char **tok, double *p, double *slopes) {
  for (size_t i = 0; i < 10u; i++) { p[i] = strtod(tok[i], NULL); }
  p[7] = strcmp(tok[7], "cosine") == 0 ? 1.0 : 0.0;
  if (strcmp(tok[10], "-") == 0) { return 0; }
  char *slope_text[NF_TOK_CAP] = {0};
  const size_t ns = nf_tokens(tok[10], ';', slope_text);
  for (size_t i = 0; i < ns && i < 256u; i++) { slopes[i] = strtod(slope_text[i], NULL); }
  return ns;
}
/* Vortex lattice file: function, case, args, index, value; args ar, taper, sweep, alpha, dihedral, strips, rows, spacing, xref, zref, slopes. */
static size_t nf_vlm_file(const char *dir, size_t *diffs) {
  FILE *file = nf_open(dir, "vlm_general.tsv");
  FnVlmGeneral fn = NULL;
  if (file == NULL) { return 0; }
  if (symbol("xll_vlm_general", sizeof fn, (void *)&fn) == NULL) { (void)fclose(file); return 0; }
  static char line[NF_LINE];
  size_t rows = 0;
  while (fgets(line, (int)sizeof line, file) != NULL) {
    char *f[NF_FIELDS] = {0};
    if (line[0] == '#' || strncmp(line, "function", 8) == 0 || nf_fields(line, f) < 5u) { continue; }
    char *tok[NF_TOK_CAP] = {0};
    const size_t nt = nf_tokens(f[2], ',', tok);
    check(nt == 11u, "vlm_general row has 11 arguments");
    if (nt < 11u) { continue; }
    double p[10] = {0};
    double slopes[256] = {0};
    const size_t ns = nf_vlm_args(tok, p, slopes);
    nf_cells(g_nf_slopes, slopes, ns);
    const double moment[2] = {p[8], p[9]};
    nf_cells(g_nf_moment, moment, 2u);
    XLOPER12 slope_range = {.val.array = {g_nf_slopes, 1, (int32_t)ns}, .xltype = xltypeMulti};
    XLOPER12 moment_range = {.val.array = {g_nf_moment, 1, 2}, .xltype = xltypeMulti};
    XLOPER12 missing = {.xltype = xltypeMissing};
    const double count = p[5] * p[6];
    const XLOPER12 *r = fn(p[0], p[1], p[2], p[3], p[5], p[6], p[7], p[4], ns == 0u ? &missing : &slope_range, &moment_range, count * (count + 1.0));
    double got = 0.0;
    const bool ok = nf_value(r, strtoul(f[3], NULL, 10), &got);
    check(ok, f[1]);
    const double want = strtod(f[4], NULL);
    if (ok) { (void)nf_row_ok("vlm_general", f[1], got, want, 1e-10 * nf_max(nf_abs(want), 1e-3), diffs); }
    rows++;
  }
  (void)fclose(file);
  return rows;
}
/* Given invalid input, when a new UDF is evaluated, then the worksheet error is #NUM! or #VALUE!. */
static void nf_error_cases(void) {
  FnD1 constants = NULL;
  FnD3 camber6 = NULL;
  FnD1 g_h = NULL;
  FnLlGeneral general = NULL;
  FnLlNonlinear nonlinear = NULL;
  FnVlmGeneral vlm = NULL;
  if (symbol("xll_naca5_reflex_constants", sizeof constants, (void *)&constants) == NULL ||
      symbol("xll_naca6_mean_line", sizeof camber6, (void *)&camber6) == NULL ||
      symbol("xll_naca6_mean_line_g_h", sizeof g_h, (void *)&g_h) == NULL ||
      symbol("xll_lifting_line_general", sizeof general, (void *)&general) == NULL ||
      symbol("xll_lifting_line_nonlinear", sizeof nonlinear, (void *)&nonlinear) == NULL ||
      symbol("xll_vlm_general", sizeof vlm, (void *)&vlm) == NULL) { return; }
  check(is_err(constants(999.0), xlerrNum), "reflex constants invalid designation");
  check(is_err(constants(221.5), xlerrNum), "reflex constants fractional designation");
  check(is_err(camber6(2.0, 0.4, 0.5), xlerrNum), "naca6 invalid a");
  check(is_err(g_h(2.0), xlerrNum), "naca6 g_h invalid a");
  const double alpha[3] = {0.05, 0.05, 0.05};
  nf_cells(g_nf_alpha, alpha, 3u);
  XLOPER12 range = {.val.array = {g_nf_alpha, 1, 3}, .xltype = xltypeMulti};
  check(is_err(general(6.0, 0.5, &range, -1.0, 12.0), xlerrNum), "lifting_line_general negative slope");
  check(is_err(general(6.0, 0.5, NULL, 6.0, 12.0), xlerrValue), "lifting_line_general no range");
  check(is_err(nonlinear(6.0, 0.5, &range, 6.0, 1.0, 0.0, 1e-12, 100.0, 12.0), xlerrNum), "lifting_line_nonlinear zero damping");
  check(is_err(nonlinear(6.0, 0.5, &range, 6.0, 1.0, 0.5, 1e-12, 100.0, 4.0), xlerrNum), "lifting_line_nonlinear short work");
  XLOPER12 missing = {.xltype = xltypeMissing};
  check(is_err(vlm(6.0, 0.5, 0.3, 0.05, 7.0, 2.0, 0.0, 0.0, &missing, &missing, 210.0), xlerrNum), "vlm_general odd strips");
  check(is_err(vlm(6.0, 0.5, 0.3, 0.05, 8.0, 2.0, 0.5, 0.0, &missing, &missing, 272.0), xlerrNum), "vlm_general fractional spacing");
  check(is_err(vlm(6.0, 0.5, 0.3, 0.05, 8.0, 2.0, 0.0, 0.0, &range, &missing, 272.0), xlerrNum), "vlm_general wrong slope count");
  check(is_err(vlm(6.0, 0.5, 0.3, 0.05, 8.0, 2.0, 0.0, 0.0, &missing, &range, 272.0), xlerrValue), "vlm_general three moment values");
}
/* Given the four 6-series UDFs, when called, then they equal the C library bits and an invalid family gives #NUM!. */
static void nf_naca6_new_cases(void) {
  FnD1 tmax = NULL;
  FnD2 radius = NULL;
  FnD3 thick = NULL;
  FnD5 surf = NULL;
  if (symbol("xll_naca6_thickness_max", sizeof tmax, (void *)&tmax) == NULL ||
      symbol("xll_naca6_leading_edge_radius", sizeof radius, (void *)&radius) == NULL ||
      symbol("xll_naca6_thickness", sizeof thick, (void *)&thick) == NULL ||
      symbol("xll_naca6_surface", sizeof surf, (void *)&surf) == NULL) { return; }
  double row[4] = {0};
  const double a1[1] = {64.0};
  bits_case("xll_naca6_thickness_max", rm_aerobasic_naca6_thickness_max(64, row, NULL), row, 1, a1, 1);
  const double a2[2] = {63.0, 0.09};
  bits_case("xll_naca6_leading_edge_radius", rm_aerobasic_naca6_leading_edge_radius(63, 0.09, row, NULL), row, 1, a2, 2);
  const double a3[3] = {65.0, 0.12, 0.4};
  bits_case("xll_naca6_thickness", rm_aerobasic_naca6_thickness(65, 0.12, 0.4, row, NULL), row, 2, a3, 3);
  const double a5[5] = {66.0, 0.12, 0.5, 0.3, 0.4};
  bits_case("xll_naca6_surface", rm_aerobasic_naca6_surface(66, 0.12, 0.5, 0.3, 0.4, row, NULL), row, 4, a5, 5);
  check(is_err(tmax(62.0), xlerrNum), "naca6 thickness_max invalid family");
  check(is_err(radius(67.0, 0.1), xlerrNum), "naca6 radius invalid family");
  check(is_err(thick(60.0, 0.1, 0.5), xlerrNum), "naca6 thickness invalid family");
  check(is_err(surf(63.5, 0.1, 0.5, 0.3, 0.4), xlerrNum), "naca6 surface fractional family");
}
/* Given the reference files, when each new UDF is called, then the values meet the Rust test bounds. */
static void new_function_replay(const char *dir) {
  size_t diffs = 0;
  const size_t reflex = nf_naca_file(dir, "naca5_reflexed.tsv", &diffs);
  const size_t six = nf_naca_file(dir, "naca6.tsv", &diffs);
  const size_t thick = nf_thickness_file(dir, &diffs);
  const size_t ll = nf_ll_file(dir, &diffs);
  const size_t vlm = nf_vlm_file(dir, &diffs);
  (void)printf("new functions: %d reflex rows, %d naca6 rows, %d lifting-line rows, %d vlm rows, %d differences\n",
               (int)reflex, (int)six, (int)ll, (int)vlm, (int)diffs);
  check(reflex > 0u && six > 0u, "naca reference rows replayed");
  check(thick > 500u, "naca6 thickness rows replayed");
  check(ll == 63u, "all 63 lifting-line rows replayed");
  check(vlm == 30u, "all 30 vlm_general rows replayed");
  check(diffs == 0u, "new functions equal the reference files");
  /* The reference file has no surface rows: compare with the C library bits. */
  double row[4] = {0};
  const double surface[5] = {221.0, 0.3, 0.12, 0.5, 0.0};
  bits_case("xll_naca5_reflex_surface", rm_aerobasic_naca5_reflex_surface(221, 0.3, 0.12, 0.5, 0, row, NULL), row, 4, surface, 5);
  nf_error_cases();
  nf_naca6_new_cases();
}
