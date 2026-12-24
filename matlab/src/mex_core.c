/* MEX gateway of ricemath.aerobasic: one entry point over the C library. */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "mex.h"
#include "ricemath_aerobasic.h"
#include "ricemath_aero_basic_uncertain.h"
#define RM_NAME_MAX 64
static void rm_fail(const char *kind, const char *name, const char *text)
{
  char id[RM_NAME_MAX];
  (void)snprintf(id, sizeof id, "ricemath:aerobasic:%s", kind);
  mexErrMsgIdAndTxt(id, "%s: %s", name, text);
}
static double rm_element(const mxArray *a, size_t k)
{
  if (mxIsSingle(a)) {
    const float *p = (const float *)mxGetData(a);
    return (double)p[k];
  }
  const double *q = (const double *)mxGetData(a);
  return q[k];
}
static int rm_integer_ok(double v, char kind)
{
  const double lo = (kind == 'u') ? 0.0 : -2147483648.0;
  const double hi = (kind == 'u') ? 4294967295.0 : 2147483647.0;
  return v >= lo && v <= hi && v == floor(v);
}
static void rm_real(const mxArray *a)
{
  if (!(mxIsDouble(a) || mxIsSingle(a)) || mxIsComplex(a) || mxIsSparse(a)) {
    rm_fail("invalid_input", "gateway", "inputs must be real double or single arrays");
  }
}
static double rm_scalar(const mxArray *a, char kind)
{
  rm_real(a);
  if (mxGetNumberOfElements(a) != 1) {
    rm_fail("invalid_input", "gateway", "a scalar argument must contain one value");
  }
  const double v = rm_element(a, 0);
  const int valid = (kind == 's') ? (v >= 0 && v <= 9007199254740991.0 &&
      v < (double)SIZE_MAX && v == floor(v)) : (kind == 'd' || rm_integer_ok(v, kind));
  if (!valid) {
    rm_fail("invalid_input", "gateway", "an integer argument is out of range");
  }
  return v;
}
static size_t rm_vector_length(const mxArray *a)
{
  rm_real(a);
  if (mxGetNumberOfDimensions(a) != 2 || (mxGetM(a) > 1 && mxGetN(a) > 1)) {
    rm_fail("invalid_input", "gateway", "a slice argument must be a vector");
  }
  return mxGetNumberOfElements(a);
}
static mxArray *rm_buffer(size_t n, int single)
{
  if (n > (size_t)PTRDIFF_MAX / sizeof(double)) {
    rm_fail("invalid_input", "gateway", "buffer size overflows");
  }
  /* Keep a non-null pointer for C's empty-slice convention. */
  mxArray *a = mxCreateNumericMatrix((mwSize)(n > 0 ? n : 1), 1,
                                    single ? mxSINGLE_CLASS : mxDOUBLE_CLASS, mxREAL);
  mxSetM(a, (mwSize)n);
  return a;
}
static mxArray *rm_copy_vector(const mxArray *a, int single)
{
  const size_t n = rm_vector_length(a);
  mxArray *v = rm_buffer(n, single);
  for (size_t i = 0; i < n; i++) {
    if (single) {
      ((float *)mxGetData(v))[i] = (float)rm_element(a, i);
    } else {
      ((double *)mxGetData(v))[i] = rm_element(a, i);
    }
  }
  return v;
}
static size_t rm_work_length(size_t n)
{
  if (n == SIZE_MAX || n > SIZE_MAX / (n + 1) / sizeof(double)) {
    rm_fail("invalid_input", "gateway", "workspace size overflows");
  }
  return n * (n + 1);
}
static mxArray *rm_pack(mxArray *out, int n, const char **keys, mxArray *cp)
{
  if (n == 1) {
    return out;
  }
  mxArray *r = mxCreateStructMatrix(1, 1, n, keys);
  const int single = mxIsSingle(out);
  for (int i = 0; i < n - (cp != NULL); i++) {
    mxArray *v = rm_buffer(1, single);
    (void)memcpy(mxGetData(v), (const char *)mxGetData(out) +
                 (size_t)i * mxGetElementSize(out), mxGetElementSize(out));
    mxSetFieldByNumber(r, 0, i, v);
  }
  if (cp != NULL) {
    mxSetFieldByNumber(r, 0, n - 1, cp);
  }
  mxDestroyArray(out);
  return r;
}
#include "ricemath_aerobasic_mex_table.h"
static int rm_buffer_call(const char *name, int nrhs, mxArray **result,
                          const mxArray *prhs[], RmAerobasicErrorDetail *d)
{
  for (size_t i = 0; i < RM_MEX_BUFFER_COUNT; i++) {
    const RmMexBufferEntry *e = &rm_mex_buffers[i];
    if (strcmp(name, e->name) != 0) {
      continue;
    }
    if (nrhs != e->nin + 1) {
      rm_fail("usage", name, "wrong number of inputs");
    }
    int single = 0;
    for (int j = 1; j < nrhs; j++) {
      single = single || mxIsSingle(prhs[j]);
    }
    (void)e->call(prhs, single, result, d);
    return 1;
  }
  return 0;
}
/* Finds the shape of the result: the first input that is not a scalar. */
static const mxArray *rm_shape(const RmMexEntry *e, const mxArray *prhs[])
{
  const mxArray *ref = NULL;
  for (int i = 0; i < e->nin; i++) {
    const mxArray *a = prhs[i + 1];
    if (!(mxIsDouble(a) || mxIsSingle(a)) || mxIsComplex(a) || mxIsSparse(a)) {
      rm_fail("invalid_input", e->name, "every input must be a real double or single array");
    }
    if (mxGetNumberOfElements(a) == 1) {
      continue;
    }
    if (ref == NULL) {
      ref = a;
    } else if (mxGetNumberOfDimensions(a) != mxGetNumberOfDimensions(ref) ||
               memcmp(mxGetDimensions(a), mxGetDimensions(ref),
                      (size_t)mxGetNumberOfDimensions(a) * sizeof(mwSize)) != 0) {
      rm_fail("invalid_input", e->name, "the inputs must be scalars or arrays of one size");
    }
  }
  return (ref != NULL) ? ref : prhs[1];
}
static const char *rm_kind_name(int32_t code)
{
  switch (code & 0xff) {
    case RM_AERO_BASIC_BAD_STD_DEV:
      return "bad_std_dev";
    case RM_AERO_BASIC_BAD_CORRELATION:
      return "bad_correlation";
    case RM_AERO_BASIC_UNAVAILABLE:
      return "unavailable";
    default:
      return rm_aerobasic_error_kind_name(code);
  }
}
/* Reads one scalar struct with the fields value and std_dev. */
static void rm_record(const char *name, const mxArray *a, double *value, double *std_dev)
{
  if (mxGetNumberOfElements(a) != 1) {
    rm_fail("invalid_input", name, "a measured input must be one struct, not a struct array");
  }
  const mxArray *v = mxGetField(a, 0, "value");
  const mxArray *s = mxGetField(a, 0, "std_dev");
  if (v == NULL || s == NULL) {
    rm_fail("invalid_input", name, "a measured input needs the fields value and std_dev");
  }
  *value = rm_scalar(v, 'd');
  *std_dev = rm_scalar(s, 'd');
}
static void rm_gather(const RmMexEntry *e, const RmMexMeasured *m, const mxArray *prhs[],
                      double *v, double *s, double *x)
{
  size_t r = 0;
  size_t k = 0;
  for (int i = 0; i < e->nin; i++) {
    const mxArray *a = prhs[i + 1];
    if (e->kinds[i] != 'd') {
      if (mxIsStruct(a)) {
        rm_fail("invalid_input", e->name, "an exact argument must be a plain number");
      }
      x[k] = rm_scalar(a, e->kinds[i]);
      k++;
    } else if (mxIsStruct(a)) {
      rm_record(e->name, a, &v[r], &s[r]);
      r++;
    } else {
      v[r] = rm_scalar(a, 'd');
      s[r] = 0.0;
      r++;
    }
  }
  (void)m;
}
static void rm_note_warning(const char *name, const RmMexMeasured *m, uint32_t seen)
{
  for (unsigned i = 0; i < 32U; i++) {
    if ((seen & (1U << i)) != 0U) {
      const char *input = (i == 0U) ? "an input" : m->names[i - 1U];
      mexWarnMsgIdAndTxt("ricemath:aerobasic:near_limit",
                         "%s: near_limit: %s is within 2 standard deviations of a limit or a seam",
                         name, input);
    }
  }
}
static mxArray *rm_out_struct(const rm_measured_out *o, const double *grad, size_t n)
{
  const char *keys[] = {"value", "std_dev", "gradient"};
  mxArray *r = mxCreateStructMatrix(1, 1, 3, keys);
  mxSetFieldByNumber(r, 0, 0, mxCreateDoubleScalar(o->value));
  mxSetFieldByNumber(r, 0, 1, mxCreateDoubleScalar(o->std_dev));
  mxArray *g = mxCreateDoubleMatrix(1, (mwSize)n, mxREAL);
  (void)memcpy(mxGetData(g), grad, n * sizeof(double));
  mxSetFieldByNumber(r, 0, 2, g);
  return r;
}
/* Measured call: reached only after the plain path found a nonnumeric argument. */
static void rm_measured_call(const RmMexEntry *e, mxArray *plhs[], const mxArray *prhs[],
                             RmAerobasicErrorDetail *d)
{
  const RmMexMeasured *m = NULL;
  for (size_t i = 0; i < (size_t)RM_MEX_MEASURED_COUNT; i++) {
    if (strcmp(rm_mex_measured[i].name, e->name) == 0) {
      m = &rm_mex_measured[i];
    }
  }
  if (m == NULL) {
    rm_fail("invalid_input", e->name, "this function takes no measured input");
  }
  double v[RM_MEX_MAX_IN] = {0};
  double s[RM_MEX_MAX_IN] = {0};
  double x[RM_MEX_MAX_IN] = {0};
  rm_gather(e, m, prhs, v, s, x);
  rm_measured_out out[RM_MEX_MAX_OUT];
  double grad[RM_MEX_MAX_OUT * RM_MEX_MAX_IN] = {0};
  (void)memset(out, 0, sizeof out);
  const size_t n = (size_t)m->nreal;
  plhs[0] = mxCreateDoubleMatrix(0, 0, mxREAL);
  if (m->call(v, s, x, out, grad, d) != 0) {
    if ((d->code & 0xff) == RM_AERO_BASIC_BAD_STD_DEV) {
      (void)snprintf(d->field, sizeof d->field, "std_dev");
    }
    return;
  }
  mxDestroyArray(plhs[0]);
  uint32_t seen = 0;
  mxArray *gone = mxCreateStructMatrix(1, 1, 0, NULL);
  for (int j = 0; j < e->nout; j++) {
    const uint32_t kind = out[j].note & 0xffU;
    if (kind == RM_AERO_BASIC_NOTE_NEAR_LIMIT) {
      seen |= 1U << ((out[j].note >> 8) & 0x1fU);
    } else if (kind == RM_AERO_BASIC_NOTE_UNAVAILABLE) {
      mxAddField(gone, e->fields[j]);
      mxSetField(gone, 0, e->fields[j], mxCreateString(rm_aero_basic_note_text(out[j].note)));
    }
  }
  rm_note_warning(e->name, m, seen);
  if (e->nout == 1) {
    plhs[0] = rm_out_struct(&out[0], grad, n);
    mxDestroyArray(gone);
    return;
  }
  const char *keys[RM_MEX_MAX_OUT];
  for (int j = 0; j < e->nout; j++) {
    keys[j] = e->fields[j];
  }
  plhs[0] = mxCreateStructMatrix(1, 1, e->nout, keys);
  for (int j = 0; j < e->nout; j++) {
    mxSetFieldByNumber(plhs[0], 0, j, rm_out_struct(&out[j], &grad[(size_t)j * n], n));
  }
  const int at = mxAddField(plhs[0], "unavailable");
  mxSetFieldByNumber(plhs[0], 0, at, gone);
}
static int rm_all_numeric(const RmMexEntry *e, const mxArray *prhs[])
{
  for (int i = 0; i < e->nin; i++) {
    const mxArray *a = prhs[i + 1];
    if (!(mxIsDouble(a) || mxIsSingle(a))) {
      return 0;
    }
  }
  return 1;
}
static int32_t rm_run(const RmMexEntry *e, const mxArray *prhs[], mxArray *outs[], int single,
                   size_t count, RmAerobasicErrorDetail *d)
{
  for (size_t k = 0; k < count; k++) {
    double a[RM_MEX_MAX_IN];
    double d64[RM_MEX_MAX_OUT];
    float d32[RM_MEX_MAX_OUT];
    for (int i = 0; i < e->nin; i++) {
      const mxArray *x = prhs[i + 1];
      a[i] = rm_element(x, (mxGetNumberOfElements(x) == 1) ? 0U : k);
      if (e->kinds[i] != 'd' && !rm_integer_ok(a[i], e->kinds[i])) {
        rm_fail("invalid_input", e->name, "an integer argument has no integer value in range");
      }
    }
    (void)memset(d, 0, sizeof *d);
    const int32_t code = single ? e->call32(a, d32, d) : e->call64(a, d64, d);
    if (code != 0) {
      return code;
    }
    for (int j = 0; j < e->nout; j++) {
      if (single) {
        ((float *)mxGetData(outs[j]))[k] = d32[j];
      } else {
        ((double *)mxGetData(outs[j]))[k] = d64[j];
      }
    }
  }
  return 0;
}
static void rm_call(const RmMexEntry *e, mxArray *plhs[], const mxArray *prhs[], RmAerobasicErrorDetail *d)
{
  if (!rm_all_numeric(e, prhs)) {
    rm_measured_call(e, plhs, prhs, d);
    return;
  }
  int single = 0;
  for (int i = 0; i < e->nin; i++) {
    single = single || mxIsSingle(prhs[i + 1]);
  }
  const mxArray *ref = rm_shape(e, prhs);
  mxArray *outs[RM_MEX_MAX_OUT];
  const mxClassID cls = single ? mxSINGLE_CLASS : mxDOUBLE_CLASS;
  for (int j = 0; j < e->nout; j++) {
    outs[j] = mxCreateNumericArray(mxGetNumberOfDimensions(ref), mxGetDimensions(ref), cls,
                                   mxREAL);
  }
  if (rm_run(e, prhs, outs, single, mxGetNumberOfElements(ref), d) != 0) {
    for (int j = 0; j < e->nout; j++) {
      mxDestroyArray(outs[j]);
    }
    plhs[0] = mxCreateDoubleMatrix(0, 0, mxREAL);
    return;
  }
  if (e->nout == 1) {
    plhs[0] = outs[0];
    return;
  }
  const char *keys[RM_MEX_MAX_OUT];
  for (int j = 0; j < e->nout; j++) {
    keys[j] = e->fields[j];
  }
  plhs[0] = mxCreateStructMatrix(1, 1, e->nout, keys);
  for (int j = 0; j < e->nout; j++) {
    mxSetFieldByNumber(plhs[0], 0, j, outs[j]);
  }
}
/* Numeric details are added only when the C set mask says they are present. */
static void rm_detail_field(mxArray *r, const char *key, mxArray *v)
{
  const int field = mxAddField(r, key);
  mxSetFieldByNumber(r, 0, field, v);
}
static mxArray *rm_u64(uint64_t value)
{
  mxArray *v = mxCreateNumericMatrix(1, 1, mxUINT64_CLASS, mxREAL);
  (void)memcpy(mxGetData(v), &value, sizeof value);
  return v;
}
static void rm_finish(int nlhs, mxArray *plhs[], const char *name,
                      const RmAerobasicErrorDetail *d)
{
  if (d->code == 0) {
    return;
  }
  mxDestroyArray(plhs[0]);
  plhs[0] = mxCreateDoubleMatrix(0, 0, mxREAL);
  if (nlhs < 2) {
    char text[RM_NAME_MAX + 200];
    (void)snprintf(text, sizeof text, "argument %u (%s): %s",
                   (unsigned)((uint32_t)d->code >> 8), d->field, d->reason);
    rm_fail(rm_kind_name(d->code), name, text);
    return;
  }
  mxDestroyArray(plhs[1]);
  mxArray *r = mxCreateStructMatrix(1, 1, 0, NULL);
  plhs[1] = r;
  rm_detail_field(r, "status", mxCreateDoubleScalar((double)d->code));
  rm_detail_field(r, "kind_name", mxCreateString(rm_kind_name(d->code)));
  const uint32_t argument = (uint32_t)d->code >> 8;
  if (argument != 0) {
    rm_detail_field(r, "argument", mxCreateDoubleScalar((double)argument));
  }
  if (d->field[0] != '\0') {
    rm_detail_field(r, "field", mxCreateString(d->field));
  }
  if (d->reason[0] != '\0') {
    rm_detail_field(r, "reason", mxCreateString(d->reason));
  }
  if ((d->set & RM_AEROBASIC_DETAIL_EXPECTED) != 0) {
    rm_detail_field(r, "expected", rm_u64(d->expected));
  }
  if ((d->set & RM_AEROBASIC_DETAIL_FOUND) != 0) {
    rm_detail_field(r, "found", rm_u64(d->found));
  }
  if ((d->set & RM_AEROBASIC_DETAIL_INDEX) != 0) {
    rm_detail_field(r, "index", rm_u64(d->index));
  }
  if ((d->set & RM_AEROBASIC_DETAIL_EXPECTED_VALUE) != 0) {
    rm_detail_field(r, "expected_value", mxCreateDoubleScalar(d->expected_value));
  }
  if ((d->set & RM_AEROBASIC_DETAIL_FOUND_VALUE) != 0) {
    rm_detail_field(r, "found_value", mxCreateDoubleScalar(d->found_value));
  }
}
void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[])
{
  char name[RM_NAME_MAX];
  if (nrhs < 1 || nlhs > 2 || !mxIsChar(prhs[0]) || mxGetString(prhs[0], name, sizeof name) != 0) {
    rm_fail("usage", "ricemath_aerobasic_mex", "call with a function name and its inputs");
    return;
  }
  if (nlhs > 1) {
    plhs[1] = mxCreateDoubleMatrix(0, 0, mxREAL);
  }
  RmAerobasicErrorDetail d = {0};
  if (strcmp(name, "version") == 0) {
    plhs[0] = mxCreateString(rm_aerobasic_version());
    return;
  }
  if (strcmp(name, "functions") == 0) {
    plhs[0] = mxCreateCellMatrix((mwSize)(RM_MEX_COUNT + RM_MEX_BUFFER_COUNT), 1);
    for (size_t i = 0; i < (size_t)RM_MEX_COUNT; i++) {
      mxSetCell(plhs[0], (mwIndex)i, mxCreateString(rm_mex_table[i].name));
    }
    for (size_t i = 0; i < (size_t)RM_MEX_BUFFER_COUNT; i++) {
      mxSetCell(plhs[0], (mwIndex)(RM_MEX_COUNT + i), mxCreateString(rm_mex_buffers[i].name));
    }
    return;
  }
  if (rm_buffer_call(name, nrhs, &plhs[0], prhs, &d)) {
    rm_finish(nlhs, plhs, name, &d);
    return;
  }
  const RmMexEntry *e = NULL;
  for (size_t i = 0; i < (size_t)RM_MEX_COUNT; i++) {
    if (strcmp(rm_mex_table[i].name, name) == 0) {
      e = &rm_mex_table[i];
      break;
    }
  }
  if (e == NULL) {
    rm_fail("usage", name, "unknown function");
    return;
  }
  if (nrhs != e->nin + 1) {
    rm_fail("usage", name, "wrong number of inputs");
    return;
  }
  rm_call(e, plhs, prhs, &d);
  rm_finish(nlhs, plhs, name, &d);
}
