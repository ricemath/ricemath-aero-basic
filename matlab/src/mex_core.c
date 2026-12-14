/* MEX gateway of ricemath.aerobasic: one entry point over the C library. */
#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#include "mex.h"
#include "ricemath_aerobasic.h"
#include "ricemath_aerobasic_mex_table.h"

#define RM_NAME_MAX 64

static void rm_fail(const char *kind, const char *name, const char *text)
{
  char id[RM_NAME_MAX];
  (void)snprintf(id, sizeof id, "ricemath:aerobasic:%s", kind);
  mexErrMsgIdAndTxt(id, "%s: %s", name, text);
}

static const RmMexEntry *rm_find(const char *name)
{
  for (size_t i = 0; i < (size_t)RM_MEX_COUNT; i++) {
    if (strcmp(rm_mex_table[i].name, name) == 0) {
      return &rm_mex_table[i];
    }
  }
  return NULL;
}

static int rm_integer_ok(double v, char kind)
{
  const double lo = (kind == 'u') ? 0.0 : -2147483648.0;
  const double hi = (kind == 'u') ? 4294967295.0 : 2147483647.0;
  return (v >= lo) && (v <= hi) && (v == floor(v));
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

static void rm_check_inputs(const RmMexEntry *e, const mxArray *prhs[])
{
  for (int i = 0; i < e->nin; i++) {
    const mxArray *a = prhs[i + 1];
    if (!(mxIsDouble(a) || mxIsSingle(a)) || mxIsComplex(a) || mxIsSparse(a)) {
      rm_fail("invalid_input", e->name, "every input must be a real double or single array");
    }
  }
}

/* Finds the shape of the result: the first input that is not a scalar. */
static const mxArray *rm_shape(const RmMexEntry *e, const mxArray *prhs[])
{
  const mxArray *ref = NULL;
  for (int i = 0; i < e->nin; i++) {
    const mxArray *a = prhs[i + 1];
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

static void rm_throw_status(const RmMexEntry *e, int32_t code, const RmAerobasicErrorDetail *d)
{
  char text[RM_NAME_MAX + 200];
  (void)snprintf(text, sizeof text, "argument %u (%s): %s", (unsigned)((uint32_t)code >> 8),
                 d->field, d->reason);
  rm_fail(rm_aerobasic_error_kind_name(code), e->name, text);
}

static void rm_read_args(const RmMexEntry *e, const mxArray *prhs[], size_t k, double *a)
{
  for (int i = 0; i < e->nin; i++) {
    const mxArray *x = prhs[i + 1];
    a[i] = rm_element(x, (mxGetNumberOfElements(x) == 1) ? 0U : k);
    if (e->kinds[i] != 'd' && !rm_integer_ok(a[i], e->kinds[i])) {
      rm_fail("invalid_input", e->name, "an integer argument has no integer value in range");
    }
  }
}

static void rm_run(const RmMexEntry *e, const mxArray *prhs[], mxArray *outs[], int single,
                   size_t count)
{
  for (size_t k = 0; k < count; k++) {
    double a[RM_MEX_MAX_IN];
    double d64[RM_MEX_MAX_OUT];
    float d32[RM_MEX_MAX_OUT];
    RmAerobasicErrorDetail d;
    rm_read_args(e, prhs, k, a);
    (void)memset(&d, 0, sizeof d);
    const int32_t code = single ? e->call32(a, d32, &d) : e->call64(a, d64, &d);
    if (code != 0) {
      rm_throw_status(e, code, &d);
      return;
    }
    for (int j = 0; j < e->nout; j++) {
      if (single) {
        ((float *)mxGetData(outs[j]))[k] = d32[j];
      } else {
        ((double *)mxGetData(outs[j]))[k] = d64[j];
      }
    }
  }
}

static void rm_call(const RmMexEntry *e, mxArray *plhs[], const mxArray *prhs[])
{
  rm_check_inputs(e, prhs);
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
  rm_run(e, prhs, outs, single, mxGetNumberOfElements(ref));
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

static void rm_functions(mxArray *plhs[])
{
  plhs[0] = mxCreateCellMatrix((mwSize)RM_MEX_COUNT, 1);
  for (size_t i = 0; i < (size_t)RM_MEX_COUNT; i++) {
    mxSetCell(plhs[0], (mwIndex)i, mxCreateString(rm_mex_table[i].name));
  }
}

void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[])
{
  char name[RM_NAME_MAX];
  if (nrhs < 1 || nlhs > 1 || mxGetString(prhs[0], name, sizeof name) != 0) {
    rm_fail("usage", "ricemath_aerobasic_mex", "call with a function name and its inputs");
    return;
  }
  if (strcmp(name, "version") == 0) {
    plhs[0] = mxCreateString(rm_aerobasic_version());
    return;
  }
  if (strcmp(name, "functions") == 0) {
    rm_functions(plhs);
    return;
  }
  const RmMexEntry *e = rm_find(name);
  if (e == NULL) {
    rm_fail("usage", name, "unknown function");
    return;
  }
  if (nrhs != e->nin + 1) {
    rm_fail("usage", name, "wrong number of inputs");
    return;
  }
  rm_call(e, plhs, prhs);
}
