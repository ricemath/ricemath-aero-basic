/* Turns one decimal token into a double. GnuCOBOL stores a CALL return as an int,
   so the value is written through a pointer. The text is a fixture token. */
#include <stdlib.h>

int rm_cobol_scan_f64(const char *text, double *out);

int rm_cobol_scan_f64(const char *text, double *out) {
    *out = strtod(text, 0);
    return 0;
}

/* Scans a comma separated list of decimal tokens; returns how many were stored (at most max). */
int rm_cobol_scan_list(const char *text, double *out, int max);

int rm_cobol_scan_list(const char *text, double *out, int max) {
    int n = 0;
    char *end = 0;
    while (n < max) {
        double v = strtod(text, &end);
        if (end == text) {
            break;
        }
        out[n++] = v;
        text = end;
        if (*text != ',') {
            break;
        }
        text++;
    }
    return n;
}
