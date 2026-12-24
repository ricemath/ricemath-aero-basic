/* Copies the static note text of the C library into a COBOL buffer of 80 bytes (space filled).
   GnuCOBOL cannot read a returned C string without a LINKAGE item, so the program may call this
   helper instead. The library text is static and never freed. */
#include <stdint.h>
#include <string.h>

const char *rm_aero_basic_note_text(uint32_t note);
int rm_cobol_note_text(uint32_t note, void *buffer);

int rm_cobol_note_text(uint32_t note, void *buffer) {
    char *out = (char *)buffer;
    const char *text = rm_aero_basic_note_text(note);
    size_t n = text ? strlen(text) : 0;
    if (n > 80) {
        n = 80;
    }
    memset(out, ' ', 80);
    if (n > 0) {
        memcpy(out, text, n);
    }
    return (int)n;
}
