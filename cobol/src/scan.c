/* Turns one decimal token into a double. GnuCOBOL stores a CALL return as an int,
   so the value is written through a pointer. The text is a fixture token. */
#include <stdlib.h>

int rm_cobol_scan_f64(const char *text, double *out);

int rm_cobol_scan_f64(const char *text, double *out) {
    *out = strtod(text, 0);
    return 0;
}
