/* Trampoline for the C callback of lifting_line_nonlinear. GnuCOBOL programs take
   every argument by reference, so a COBOL program cannot be the C callback itself.
   The section function here is a C function; it calls the COBOL program by its
   PROCEDURE-POINTER. The COBOL program gets the station, the angle, the result and
   the caller parameters, all by reference. */
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include "ricemath_aerobasic.h"

typedef int (*rm_cobol_entry)(const void *, const void *, void *, const void *);

typedef struct {
    rm_cobol_entry entry;
    const void *params;
} rm_cobol_context;

int rm_cobol_lifting_line_nonlinear(double aspect_ratio, double taper, const double *alpha,
                                    size_t alpha_len, void *entry, const void *params,
                                    double damping, double tolerance, uint32_t max_steps,
                                    double *work, size_t work_len, double *out, void *detail);

static double rm_cobol_section(size_t station, double angle, void *context) {
    const rm_cobol_context *c = (const rm_cobol_context *)context;
    double result = 0.0;
    uint64_t at = (uint64_t)station;
    (void)c->entry(&at, &angle, &result, c->params);
    return result;
}

int rm_cobol_lifting_line_nonlinear(double aspect_ratio, double taper, const double *alpha,
                                    size_t alpha_len, void *entry, const void *params,
                                    double damping, double tolerance, uint32_t max_steps,
                                    double *work, size_t work_len, double *out, void *detail) {
    rm_cobol_context context;
    /* ISO C has no cast from an object pointer to a function pointer: copy the bits. */
    memcpy(&context.entry, &entry, sizeof context.entry);
    context.params = params;
    return (int)rm_aerobasic_lifting_line_nonlinear(
        aspect_ratio, taper, alpha, alpha_len, rm_cobol_section, &context, damping, tolerance,
        max_steps, work, work_len, out, (RmAerobasicErrorDetail *)detail);
}
