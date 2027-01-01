/* Replay of the airspeed, atmosphere and viscosity UDFs, and the header coverage test.
   Included by harness.c after newfns.inc, which owns the nf_ helpers. */
#define AS_NAME_CAP 96u
/* Functions of the C header that are not UDFs, each with the reason. */
static const char *const k_as_exceptions[][2] = {
  {"error_kind", "maps a status code to its kind; it is not a calculation, the add-in uses it inside every UDF"},
};
static bool as_is_exception(const char *name) {
  for (size_t i = 0; i < sizeof k_as_exceptions / sizeof k_as_exceptions[0]; i++) {
    if (strcmp(name, k_as_exceptions[i][0]) == 0) { return true; }
  }
  return false;
}
/* Gives the name of a double precision export at the start of a header line, or NULL. */
static bool as_header_name(const char *line, char *name) {
  static const char lead[] = "int32_t rm_aerobasic_";
  if (strncmp(line, lead, sizeof lead - 1u) != 0) { return false; }
  const char *start = line + sizeof lead - 1u;
  const char *paren = strchr(start, '(');
  if (paren == NULL || (size_t)(paren - start) >= AS_NAME_CAP) { return false; }
  const size_t length = (size_t)(paren - start);
  (void)memcpy(name, start, length);
  name[length] = '\0';
  return !(length > 4u && strcmp(name + length - 4u, "_f32") == 0);
}
/* The forms of this language come with its own task; require the plain C function. */
static bool as_deferred_number_form(const char *name) {
  const size_t length = strlen(name);
  size_t ending = 0;
  if (length > 6u && strcmp(name + length - 6u, "_ratio") == 0) { ending = 6u; }
  if (length > 4u && strcmp(name + length - 4u, "_i64") == 0) { ending = 4u; }
  if (ending == 0u) { return false; }
  FILE *file = fopen("capi/include/ricemath_aerobasic.h", "r");
  if (file == NULL) { return false; }
  char line[NF_LINE];
  bool found = false;
  while (fgets(line, (int)sizeof line, file) != NULL) {
    char plain[AS_NAME_CAP];
    if (as_header_name(line, plain) && strlen(plain) == length - ending
        && strncmp(name, plain, length - ending) == 0) {
      found = true;
      break;
    }
  }
  (void)fclose(file);
  return found;
}
/* Given the C header, when each double precision export is looked up, then it is a UDF or an exception.
   hidden names one UDF to treat as absent (a copy of the folder without it); gives the count of absent functions. */
static size_t as_coverage(const char *hidden, bool quiet) {
  FILE *file = fopen("capi/include/ricemath_aerobasic.h", "r");
  check(file != NULL, "C header opens");
  if (file == NULL) { return 0; }
  char line[NF_LINE];
  size_t missing = 0;
  size_t seen = 0;
  while (fgets(line, (int)sizeof line, file) != NULL) {
    char name[AS_NAME_CAP];
    if (!as_header_name(line, name) || as_is_exception(name) || as_deferred_number_form(name)) { continue; }
    char symbol_name[AS_NAME_CAP + 8u];
    (void)snprintf(symbol_name, sizeof symbol_name, "xll_%s", name);
    seen++;
    const bool present = GetProcAddress(g_xll, symbol_name) != NULL && (hidden == NULL || strcmp(hidden, name) != 0);
    if (present) { continue; }
    missing++;
    if (!quiet) { (void)printf("FAIL: the C function %s is not in the XLL\n", name); }
  }
  (void)fclose(file);
  check(seen > 70u, "coverage read the C header");
  return missing;
}
/* Rule: the relative bound of each reference file, as the Rust tests. */
static bool as_close(const char *function, double got, double want) {
  const double diff = nf_abs(got - want);
  if (strcmp(function, "pressure_altitude") == 0 || strcmp(function, "density_altitude") == 0) { return diff < 1e-7; }
  if (strcmp(function, "geopotential_altitude") == 0 || strcmp(function, "geometric_altitude") == 0) {
    return diff <= 1e-14 * nf_abs(want) || diff < 1e-9;
  }
  if (strcmp(function, "prandtl_glauert") == 0) { return diff <= 1e-14 * nf_abs(want) + 1e-300; }
  return diff <= 1e-12 * nf_abs(want) + 1e-300;
}
static size_t as_atmosphere_index(const char *function, const char *test_case) {
  static const char *const k_cases[] = {"T", "P", "rho", "a"};
  size_t index = 0;
  for (size_t i = 0; i < 4u && strcmp(function, "standard_atmosphere") == 0; i++) {
    if (strcmp(test_case, k_cases[i]) == 0) { index = i; }
  }
  return index;
}
/* One row: function, case, args, value. */
static void as_row(char **f, size_t *diffs) {
  char symbol_name[AS_NAME_CAP + 8u];
  (void)snprintf(symbol_name, sizeof symbol_name, "xll_%s", f[0]);
  FARPROC proc = GetProcAddress(g_xll, symbol_name);
  check(proc != NULL, symbol_name);
  char *tok[NF_TOK_CAP] = {0};
  const size_t na = nf_tokens(f[2], ',', tok);
  double a[NF_TOKENS] = {0};
  for (size_t i = 0; i < na && i < NF_TOKENS; i++) { a[i] = strtod(tok[i], NULL); }
  double got = 0.0;
  const XLOPER12 *r = proc != NULL && na <= NF_TOKENS ? call_doubles(proc, a, na) : NULL;
  const bool scalar = r != NULL && r->xltype == xltypeNum;
  if (scalar) { got = r->val.num; }
  const bool ok = scalar || nf_value(r, as_atmosphere_index(f[0], f[1]), &got);
  check(ok, f[0]);
  if (!ok || as_close(f[0], got, strtod(f[3], NULL))) { return; }
  if (*diffs < 5u) { (void)printf("DIFF: %s %s %s: got %.17g want %s\n", f[0], f[1], f[2], got, f[3]); }
  (*diffs)++;
}
/* Reads a reference file: each row is replayed through its UDF. */
static size_t as_file(const char *dir, const char *name, size_t *diffs) {
  FILE *file = nf_open(dir, name);
  if (file == NULL) { return 0; }
  static char line[NF_LINE];
  size_t rows = 0;
  while (fgets(line, (int)sizeof line, file) != NULL) {
    char *f[NF_FIELDS] = {0};
    if (line[0] == '#' || strncmp(line, "function", 8) == 0 || nf_fields(line, f) < 4u) { continue; }
    as_row(f, diffs);
    rows++;
  }
  (void)fclose(file);
  return rows;
}
static double g_as_out[4];
/* One valid input per function: the UDF gives the bits of the C export. */
static void as_bits(const char *name, int32_t code, const double *args, size_t n) { bits_case(name, code, g_as_out, 1, args, n); }
/* One invalid input per function: the UDF gives #NUM! as the C library refuses it. */
static void as_err(const char *name, int32_t code, const double *args, size_t n) {
  check(code != 0, name);
  FARPROC proc = GetProcAddress(g_xll, name);
  check(proc != NULL, name);
  if (proc == NULL) { return; }
  check(is_err(call_doubles(proc, args, n), xlerrNum), name);
}
#define AS_COUNT(...) (sizeof((const double[]){__VA_ARGS__}) / sizeof(double))
#define AB(fn, ...) as_bits("xll_" #fn, rm_aerobasic_##fn(__VA_ARGS__, g_as_out, NULL), (const double[]){__VA_ARGS__}, AS_COUNT(__VA_ARGS__))
#define AE(fn, ...) as_err("xll_" #fn, rm_aerobasic_##fn(__VA_ARGS__, g_as_out, NULL), (const double[]){__VA_ARGS__}, AS_COUNT(__VA_ARGS__))
static void as_bits_cases(void) {
  AB(cas_from_mach, 0.8, 26436.0);
  AB(cas_from_mach_at_altitude, 0.8, 5000.0);
  AB(cas_from_tas, 200.0, 26436.0, 288.15);
  AB(cas_from_tas_at_altitude, 200.0, 5000.0);
  AB(compressibility_ratio, 0.8);
  AB(density_altitude, 0.4);
  AB(dynamic_pressure, 0.8, 26436.0);
  AB(dynamic_pressure_at_altitude, 0.8, 5000.0);
  AB(dynamic_pressure_from_tas, 200.0, 0.5);
  AB(dynamic_pressure_gamma, 0.8, 26436.0, 1.4);
  AB(eas_from_cas, 150.0, 26436.0);
  AB(eas_from_cas_at_altitude, 150.0, 5000.0);
  AB(eas_from_mach, 0.8, 26436.0);
  AB(eas_from_tas, 200.0, 0.5);
  AB(feet_to_m, 1000.0);
  AB(geometric_altitude, 10000.0, 6356766.0);
  AB(geopotential_altitude, 10000.0, 6356766.0);
  AB(impact_pressure, 0.8, 26436.0);
  AB(impact_pressure_at_altitude, 0.8, 5000.0);
  AB(impact_pressure_gamma, 0.8, 26436.0, 1.4);
  AB(kinematic_viscosity, 1.8e-5, 1.225);
  AB(knots_to_ms, 100.0);
  AB(mach_from_cas, 150.0, 26436.0);
  AB(mach_from_cas_at_altitude, 150.0, 5000.0);
  AB(mach_from_impact_pressure, 13861.45, 26436.0);
  AB(mach_from_impact_pressure_gamma, 13861.45, 26436.0, 1.4);
  AB(mach_from_tas, 200.0, 288.15);
  AB(prandtl_glauert, 0.1, 0.6);
  AB(pressure_altitude, 26436.0);
  AB(reynolds_number, 1.225, 100.0, 1.0, 1.8e-5);
  AB(reynolds_per_length, 0.8, 26436.0, 288.15, 1.8e-5);
  AB(static_temperature, 288.15, 0.8, 0.85);
  AB(sutherland_viscosity, 288.15, 1.716e-5, 273.15, 110.4);
  AB(tas_from_cas, 150.0, 26436.0, 288.15);
  AB(tas_from_cas_at_altitude, 150.0, 5000.0);
  AB(tas_from_eas, 100.0, 0.5);
  AB(tas_from_mach, 0.8, 288.15);
  AB(tas_from_mach_at_altitude, 0.8, 5000.0);
  AB(total_temperature, 288.15, 0.8, 0.85);
  double o[4] = {0};
  const double h = 10000.0;
  bits_case("xll_standard_atmosphere", rm_aerobasic_standard_atmosphere(h, o, NULL), o, 4, &h, 1);
}
static void as_error_cases(void) {
  AE(cas_from_mach, -0.8, 26436.0);
  AE(cas_from_mach_at_altitude, -0.8, 5000.0);
  AE(cas_from_tas, -200.0, 26436.0, 288.15);
  AE(cas_from_tas_at_altitude, -200.0, 5000.0);
  AE(compressibility_ratio, -0.8);
  AE(density_altitude, -0.4);
  AE(dynamic_pressure, -0.8, 26436.0);
  AE(dynamic_pressure_at_altitude, -0.8, 5000.0);
  AE(dynamic_pressure_from_tas, 200.0, -0.5);
  AE(dynamic_pressure_gamma, 0.8, 26436.0, -1.4);
  AE(eas_from_cas, -150.0, 26436.0);
  AE(eas_from_cas_at_altitude, -150.0, 5000.0);
  AE(eas_from_mach, -0.8, 26436.0);
  AE(eas_from_tas, 200.0, -0.5);
  AE(geometric_altitude, 10000.0, -6356766.0);
  AE(geopotential_altitude, 10000.0, -6356766.0);
  AE(impact_pressure, -0.8, 26436.0);
  AE(impact_pressure_at_altitude, -0.8, 5000.0);
  AE(impact_pressure_gamma, 0.8, 26436.0, -1.4);
  AE(kinematic_viscosity, 1.8e-5, -1.225);
  AE(mach_from_cas, -150.0, 26436.0);
  AE(mach_from_cas_at_altitude, -150.0, 5000.0);
  AE(mach_from_impact_pressure, -13861.45, 26436.0);
  AE(mach_from_impact_pressure_gamma, 13861.45, 26436.0, -1.4);
  AE(mach_from_tas, 200.0, -288.15);
  AE(prandtl_glauert, 0.1, 1.5);
  AE(pressure_altitude, -26436.0);
  AE(reynolds_number, 1.225, 100.0, 1.0, -1.8e-5);
  AE(reynolds_per_length, 0.8, 26436.0, 288.15, -1.8e-5);
  AE(standard_atmosphere, 1.0e9);
  AE(static_temperature, 288.15, 0.8, 5.0);
  AE(sutherland_viscosity, -288.15, 1.716e-5, 273.15, 110.4);
  AE(tas_from_cas, -150.0, 26436.0, 288.15);
  AE(tas_from_cas_at_altitude, -150.0, 5000.0);
  AE(tas_from_eas, 100.0, -0.5);
  AE(tas_from_mach, 0.8, -288.15);
  AE(tas_from_mach_at_altitude, -0.8, 5000.0);
  AE(total_temperature, -288.15, 0.8, 0.85);
  AE(feet_to_m, NAN);
  AE(knots_to_ms, NAN);
}
/* Given a folder without one UDF, when the coverage test runs, then it fails and names that function. */
static void as_coverage_cases(void) {
  check(as_deferred_number_form("naca4_thickness_ratio"), "defer paired ratio form");
  check(as_deferred_number_form("naca4_thickness_i64"), "defer paired integer form");
  check(!as_deferred_number_form("compressibility_ratio"), "plain ratio name still needs coverage");
  check(!as_deferred_number_form("unknown_i64"), "orphan form still needs coverage");
  check(!as_deferred_number_form("naca4_thickness_f32"), "float form is not deferred");
  check(as_coverage(NULL, false) == 0u, "every function of the C header is a UDF or an exception");
  (void)puts("Expected diagnostic for the missing-function coverage test:");
  check(as_coverage("cas_from_mach", false) == 1u, "coverage fails when cas_from_mach is missing");
  check(as_coverage("total_temperature", true) == 1u, "coverage fails when total_temperature is missing");
}
static void airspeed_replay(const char *dir) {
  size_t diffs = 0;
  const size_t air = as_file(dir, "airspeed.tsv", &diffs);
  const size_t atm = as_file(dir, "atmosphere.tsv", &diffs);
  (void)printf("airspeed: %d airspeed rows, %d atmosphere rows, %d differences\n", (int)air, (int)atm, (int)diffs);
  check(air > 1000u && atm > 100u, "airspeed and atmosphere reference rows replayed");
  check(diffs == 0u, "airspeed UDFs equal the reference files");
  as_bits_cases();
  as_error_cases();
  as_coverage_cases();
}
