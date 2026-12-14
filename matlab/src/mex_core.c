/* MEX gateway of ricemath.aerobasic: one entry point over the C library. */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "mex.h"
#include "ricemath_aerobasic.h"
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
    rm_fail(rm_aerobasic_error_kind_name(d->code), name, text);
    return;
  }
  mxDestroyArray(plhs[1]);
  mxArray *r = mxCreateStructMatrix(1, 1, 0, NULL);
  plhs[1] = r;
  rm_detail_field(r, "status", mxCreateDoubleScalar((double)d->code));
  rm_detail_field(r, "kind_name", mxCreateString(rm_aerobasic_error_kind_name(d->code)));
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
