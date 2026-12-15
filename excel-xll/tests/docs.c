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
/* Given a changed or missing example line, when compared, then show the first difference. */
static bool example_matches(FILE *doc, char lines[EXAMPLE_LINES][DOC_LINE_CAP]) {
  char actual[DOC_LINE_CAP] = {0};
  for (size_t i = 0; i < EXAMPLE_LINES; i++) {
    if (fgets(actual, (int)sizeof actual, doc) == NULL) {
      (void)printf("FAIL: XLL document example line %u missing: %s", (unsigned int)(i + 1u), lines[i]);
      return false;
    }
    if (strcmp(actual, lines[i]) != 0) {
      (void)printf("FAIL: XLL document example line %u\nexpected: %sactual: %s\n", (unsigned int)(i + 1u), lines[i], actual);
      return false;
    }
  }
  return fgets(actual, (int)sizeof actual, doc) != NULL && strcmp(actual, "```\n") == 0;
}
static const char *const k_document_terms[] = {
  "64-bit Excel for Windows only", "not signed", "not published", "never code-signed",
  "Install and unblock (owner steps)", "Properties", "Unblock", "SmartScreen",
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
      example = fence && example_matches(doc, lines);
      break;
    }
  }
  for (size_t i = 0; i < DOC_TERMS; i++) { check(terms[i], k_document_terms[i]); }
  check(marker && example, "document example equals XLL output");
  for (size_t i = 0; i < ROWS; i++) { check(found[i], k_expect[i][2]); }
  check(fclose(doc) == 0, "close XLL document");
}
/* Given a changed example, when compared, then the checker rejects it without changing a file. */
static void document_negative_case(void) {
  FILE *doc = tmpfile();
  check(doc != NULL, "temporary document example");
  if (doc == NULL) { return; }
  char lines[EXAMPLE_LINES][DOC_LINE_CAP] = {{0}};
  example_lines(lines);
  if (fputs("changed example line\n", doc) >= 0 && fseek(doc, 0, SEEK_SET) == 0) {
    (void)puts("Expected diagnostic for the changed-example test:");
    check(!example_matches(doc, lines), "changed example is rejected");
  } else { check(false, "prepare changed example"); }
  check(fclose(doc) == 0, "close temporary example");
}
