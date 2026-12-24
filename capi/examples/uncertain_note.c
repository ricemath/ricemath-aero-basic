/* Plain and measured calls of naca4_camber, and a check of status and note. */
#include <stdio.h>
#include "ricemath_aero_basic_uncertain.h"

static void show(const char *name, const rm_measured_out *o)
{
  unsigned kind = o->note & 0xffu;
  if (kind == RM_AERO_BASIC_NOTE_UNAVAILABLE) {
    printf("%s: no standard deviation (%s)\n", name, rm_aero_basic_note_text(o->note));
  } else if (kind == RM_AERO_BASIC_NOTE_NEAR_LIMIT) {
    printf("%s: %.6g +- %.3g, warning: %s\n", name, o->value, o->std_dev, rm_aero_basic_note_text(o->note));
  } else {
    printf("%s: %.6g +- %.3g\n", name, o->value, o->std_dev);
  }
}

int main(void)
{
  double plain[2];
  rm_aero_basic_naca4_camber_result res;
  RmAerobasicErrorDetail detail;
  rm_measured m = {0.02, 0.002};
  rm_measured p = {0.4, 0.002};
  rm_measured x = {0.3, 0.002};
  int32_t code = rm_aerobasic_naca4_camber(0.02, 0.4, 0.3, plain, &detail);
  if (code != 0) {
    return 1;
  }
  printf("plain: yc %.6g slope %.6g\n", plain[0], plain[1]);
  code = rm_aero_basic_naca4_camber_u(m, p, x, &res, &detail);
  if (code != 0) {
    printf("failed: code %d field %s reason %s\n", (int)code, detail.field, detail.reason);
    return 1;
  }
  /* A status of 0 can still carry a note: look at it for every output. */
  show("yc", &res.yc);
  show("slope", &res.slope);
  m.std_dev = -1.0;
  code = rm_aero_basic_naca4_camber_u(m, p, x, &res, &detail);
  printf("bad std_dev: code %d field %s\n", (int)code, detail.field);
  return (code & 0xff) == 8 ? 0 : 1;
}
