/* Replay of tests/data/uncertain_reference.tsv through the _U UDFs and checks of the _U result row.
   Included by harness.c, which owns check, g_xll and the call types. */
#define UC_LINE 4096u
#define UC_ARGS 8u
#define UC_REL 1e-9
typedef XLOPER12 *(*UcA1)(double);
typedef XLOPER12 *(*UcA2)(double, double);
typedef XLOPER12 *(*UcA3)(double, double, double);
typedef XLOPER12 *(*UcA4)(double, double, double, double);
typedef XLOPER12 *(*UcA5)(double, double, double, double, double);
typedef XLOPER12 *(*UcA6)(double, double, double, double, double, double);
/* Calls a registered UDF with n number arguments. */
static XLOPER12 *uc_call(FARPROC proc, const double *a, size_t n) {
  UcA1 f1;
  UcA2 f2;
  UcA3 f3;
  UcA4 f4;
  UcA5 f5;
  UcA6 f6;
  switch (n) {
    case 1: memcpy((void *)&f1, (const void *)&proc, sizeof f1); return f1(a[0]);
    case 2: memcpy((void *)&f2, (const void *)&proc, sizeof f2); return f2(a[0], a[1]);
    case 3: memcpy((void *)&f3, (const void *)&proc, sizeof f3); return f3(a[0], a[1], a[2]);
    case 4: memcpy((void *)&f4, (const void *)&proc, sizeof f4); return f4(a[0], a[1], a[2], a[3]);
    case 5: memcpy((void *)&f5, (const void *)&proc, sizeof f5); return f5(a[0], a[1], a[2], a[3], a[4]);
    case 6: memcpy((void *)&f6, (const void *)&proc, sizeof f6); return f6(a[0], a[1], a[2], a[3], a[4], a[5]);
    default: return NULL;
  }
}
static size_t uc_numbers(const char *text, double *dst, size_t cap) {
  size_t count = 0;
  const char *p = text;
  while (*p != '\0' && count < cap) {
    char *end = NULL;
    dst[count++] = strtod(p, &end);
    if (end == p) { break; }
    p = (*end == ',') ? end + 1 : end;
  }
  return count;
}
static bool uc_near(double a, double b) { return fabs(a - b) <= UC_REL * fmax(1.0, fabs(b)); }
static double uc_cell(const XLOPER12 *op, size_t index) {
  if ((op->xltype & xlTypeMask) == xltypeNum) { return op->val.num; }
  return op->val.array.lparray[index].val.num;
}
/* Splits one tab separated line into six fields; gives the count. */
static size_t uc_split(char *line, char **f) {
  size_t n = 0;
  char *p = line;
  while (n < 6u && p != NULL) {
    f[n++] = p;
    p = strchr(p, '\t');
    if (p != NULL) { *p++ = '\0'; }
  }
  return n;
}
/* Checks the _U and plain UDF of one reference row; 1 when they agree, 0 when not. */
static bool uc_row_ok(char **f) {
  char name[96];
  char *colon = strchr(f[0], ':');
  double exact = 0.0;
  if (colon != NULL) {
    *colon = '\0';
    exact = strtod(colon + 1, NULL);
  }
  double vals[UC_ARGS];
  double sds[UC_ARGS];
  double all[UC_ARGS];
  const size_t k = uc_numbers(f[2], vals, UC_ARGS);
  const size_t ks = uc_numbers(f[3], sds, UC_ARGS);
  const size_t out = (size_t)strtoul(f[1], NULL, 10);
  if (k != ks || k == 0u || k + 1u + ks > UC_ARGS) { return false; }
  (void)snprintf(name, sizeof name, "xll_%s_u", f[0]);
  FARPROC uproc = GetProcAddress(g_xll, name);
  (void)snprintf(name, sizeof name, "xll_%s", f[0]);
  FARPROC pproc = GetProcAddress(g_xll, name);
  if (uproc == NULL || pproc == NULL) { return false; }
  size_t total = 0;
  for (size_t i = 0; i < k; i++) { all[total++] = vals[i]; }
  if (colon != NULL) { all[total++] = exact; }
  const size_t plain_n = total;
  for (size_t i = 0; i < ks; i++) { all[total++] = sds[i]; }
  /* Both UDFs return the one thread-local result block: read the plain value before the _U call. */
  const XLOPER12 *plain = uc_call(pproc, all, plain_n);
  if (plain == NULL) { return false; }
  const double plain_value = uc_cell(plain, out);
  const XLOPER12 *got = uc_call(uproc, all, total);
  if (got == NULL || (got->xltype & xlTypeMask) != xltypeMulti) { return false; }
  if (got->val.array.columns != 3 || (int32_t)out >= got->val.array.rows) { return false; }
  const double std_dev = uc_cell(got, out * 3u + 1u);
  return uc_near(std_dev, strtod(f[5], NULL)) && bits(uc_cell(got, out * 3u)) == bits(plain_value);
}
/* Given the reference rows, when the _U UDF runs, then the value has the bits of the plain UDF and std_dev agrees. */
static void uncertain_replay(const char *dir) {
  char path[PATH_CAP];
  (void)snprintf(path, sizeof path, "%s/uncertain_reference.tsv", dir);
  FILE *file = fopen(path, "r");
  check(file != NULL, "uncertain_reference.tsv opens");
  if (file == NULL) { return; }
  char line[UC_LINE];
  size_t rows = 0;
  size_t bad = 0;
  while (fgets(line, sizeof line, file) != NULL) {
    char *f[6] = {0};
    if (uc_split(line, f) < 6u) { continue; }
    if (!uc_row_ok(f)) { bad++; }
    rows++;
  }
  (void)fclose(file);
  (void)printf("uncertain replay: %d rows, %d differences\n", (int)rows, (int)bad);
  check(rows > 30u, "uncertain replay ran rows");
  check(bad == 0u, "uncertain replay equals the reference");
}
/* Given a bad std_dev, when a _U UDF runs, then the cell is #NUM!; std_dev 0 gives std_dev 0 and an empty note. */
static void uncertain_edges(void) {
  FARPROC proc = GetProcAddress(g_xll, "xll_thwaites_l_cb_u");
  check(proc != NULL, "xll_thwaites_l_cb_u is exported");
  if (proc == NULL) { return; }
  const double negative[2] = {0.03, -1.0};
  const XLOPER12 *bad = uc_call(proc, negative, 2u);
  check(bad != NULL && bad->xltype == xltypeErr && bad->val.err == xlerrNum, "negative std_dev is #NUM!");
  const double not_a_number[2] = {0.03, (double)NAN};
  const XLOPER12 *nan_result = uc_call(proc, not_a_number, 2u);
  check(nan_result != NULL && nan_result->xltype == xltypeErr && nan_result->val.err == xlerrNum, "NaN std_dev is #NUM!");
  const double exact[2] = {0.03, 0.0};
  const XLOPER12 *row = uc_call(proc, exact, 2u);
  const bool shaped = row != NULL && (row->xltype & xlTypeMask) == xltypeMulti && row->val.array.rows == 1 && row->val.array.columns == 3;
  check(shaped, "one output is one row of three cells");
  if (shaped) {
    check(row->val.array.lparray[1].val.num == 0.0, "std_dev 0 gives std_dev 0");
    check((row->val.array.lparray[2].xltype & xlTypeMask) == xltypeStr && row->val.array.lparray[2].val.str[0] == 0, "the note is empty");
  }
  /* Four uncertain airspeed UDFs: valid call gives finite value and positive std_dev; invalid gives #NUM!. */
  {
    FARPROC p1 = GetProcAddress(g_xll, "xll_mach_from_impact_pressure_u");
    check(p1 != NULL, "xll_mach_from_impact_pressure_u is exported");
    if (p1 != NULL) {
      const double ok1[4] = {13861.45, 26436.0, 30.0, 40.0};
      const XLOPER12 *r1 = uc_call(p1, ok1, 4u);
      check(r1 != NULL && (r1->xltype & xlTypeMask) == xltypeMulti && uc_cell(r1, 1u) > 0.0, "mach_from_impact_pressure_u ok");
      const double bad1[4] = {-1.0, 26436.0, 1.0, 1.0};
      const XLOPER12 *e1 = uc_call(p1, bad1, 4u);
      check(e1 != NULL && e1->xltype == xltypeErr && e1->val.err == xlerrNum, "mach_from_impact_pressure_u invalid");
    }
    FARPROC p2 = GetProcAddress(g_xll, "xll_cas_from_mach_u");
    check(p2 != NULL, "xll_cas_from_mach_u is exported");
    if (p2 != NULL) {
      const double ok2[4] = {0.8, 26436.0, 0.01, 50.0};
      const XLOPER12 *r2 = uc_call(p2, ok2, 4u);
      check(r2 != NULL && (r2->xltype & xlTypeMask) == xltypeMulti && uc_cell(r2, 1u) > 0.0, "cas_from_mach_u ok");
    }
    FARPROC p3 = GetProcAddress(g_xll, "xll_tas_from_cas_u");
    check(p3 != NULL, "xll_tas_from_cas_u is exported");
    if (p3 != NULL) {
      const double ok3[6] = {150.0, 26436.0, 223.15, 1.0, 100.0, 1.0};
      const XLOPER12 *r3 = uc_call(p3, ok3, 6u);
      check(r3 != NULL && (r3->xltype & xlTypeMask) == xltypeMulti && uc_cell(r3, 1u) > 0.0, "tas_from_cas_u ok");
    }
    FARPROC p4 = GetProcAddress(g_xll, "xll_total_temperature_u");
    check(p4 != NULL, "xll_total_temperature_u is exported");
    if (p4 != NULL) {
      const double ok4[6] = {223.15, 0.8, 0.9, 0.5, 0.01, 0.02};
      const XLOPER12 *r4 = uc_call(p4, ok4, 6u);
      check(r4 != NULL && (r4->xltype & xlTypeMask) == xltypeMulti && uc_cell(r4, 1u) > 0.0, "total_temperature_u ok");
    }
  }
}
