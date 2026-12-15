/* Own Excel interoperability declarations; see PROVENANCE.md. No SDK file used. */
#ifndef RICEMATH_XLL_ABI_H
#define RICEMATH_XLL_ABI_H
#include <stddef.h>
#include <stdint.h>
#ifndef _WIN64
#error "excel-xll supports 64-bit Windows only"
#endif
typedef uint16_t XCHAR; /* UTF-16, length prefix in element zero */
typedef struct xloper12 {
  union {
    double num;
    XCHAR *str;
    int32_t err, w;
    struct { struct xloper12 *lparray; int32_t rows, columns; } array;
    uint8_t pad[24]; /* Single reference: 20 bytes rounded to 8-byte alignment. */
  } val;
  uint32_t xltype;
} XLOPER12;
/* x64: 24-byte union aligned to 8, type at 24, tail padding rounds size to 32. */
_Static_assert(sizeof(XLOPER12) == 32, "XLOPER12 x64 size");
_Static_assert(offsetof(XLOPER12, xltype) == 24, "XLOPER12 x64 type offset");
_Static_assert(sizeof(XCHAR) == 2, "UTF-16 code unit size");
enum { xltypeNum = 0x0001u, xltypeStr = 0x0002u, xltypeErr = 0x0010u,
       xltypeMulti = 0x0040u, xltypeMissing = 0x0080u, xltypeSRef = 0x0400u,
       xltypeInt = 0x0800u, xlbitDLLFree = 0x4000u, xlTypeMask = 0x0FFFu };
enum { xlerrValue = 15, xlerrNum = 36, xlretSuccess = 0, xlretFailed = 32 };
/* Special calls must include xlSpecial; xlfRegister is an ordinary function. */
enum { xlSpecial = 0x4000, xlFree = xlSpecial, xlCoerce = xlSpecial | 2,
       xlGetName = xlSpecial | 9, xlfRegister = 149 };
#endif
