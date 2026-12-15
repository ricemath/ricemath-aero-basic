/*
 * Own declarations of the Excel C API facts that the XLL uses (interoperability facts only, see
 * PROVENANCE.md). No Microsoft SDK file is used. 64-bit Windows only: the layout below is the
 * x64 layout; a 32-bit build is not supported.
 */
#ifndef RICEMATH_XLL_ABI_H
#define RICEMATH_XLL_ABI_H
#include <stddef.h>
#include <stdint.h>

#ifndef _WIN64
#error "excel-xll supports 64-bit Windows only"
#endif

typedef uint16_t XCHAR; /* UTF-16 code unit; a counted string holds its length in element 0 */

typedef struct xloper12 {
  union {
    double num;
    XCHAR *str;
    int32_t xbool;
    int32_t err;
    int32_t w;
    struct {
      struct xloper12 *lparray;
      int32_t rows;
      int32_t columns;
    } array;
    uint8_t pad[16]; /* the widest documented member (reference, big data) is 16 bytes */
  } val;
  uint32_t xltype;
} XLOPER12;

/*
 * Size derivation (x64): the union is 16 bytes (8-byte alignment from pointer and double members),
 * xltype follows at offset 16, and 4 bytes of tail padding round the struct to 24.
 */
_Static_assert(sizeof(XLOPER12) == 24, "XLOPER12 is 24 bytes on x64");
_Static_assert(offsetof(XLOPER12, xltype) == 16, "xltype follows the 16 byte value union");
_Static_assert(sizeof(XCHAR) == 2, "XCHAR is a 16 bit unit");

#define xltypeNum 0x0001u
#define xltypeStr 0x0002u
#define xltypeBool 0x0004u
#define xltypeRef 0x0008u
#define xltypeErr 0x0010u
#define xltypeMulti 0x0040u
#define xltypeMissing 0x0080u
#define xltypeNil 0x0100u
#define xltypeSRef 0x0400u
#define xltypeInt 0x0800u
#define xlbitXLFree 0x1000u
#define xlbitDLLFree 0x4000u
#define xlTypeMask 0x0FFFu

#define xlerrNull 0
#define xlerrDiv0 7
#define xlerrValue 15
#define xlerrRef 23
#define xlerrName 29
#define xlerrNum 36
#define xlerrNA 42

#define xlretSuccess 0
#define xlretFailed 32

/* Function numbers. xlFree, xlCoerce and xlGetName are special numbers: the bit xlSpecial is set. */
#define xlSpecial 0x4000
#define xlFree (0 | xlSpecial)
#define xlCoerce (2 | xlSpecial)
#define xlGetName (9 | xlSpecial)
#define xlfRegister 149

#endif
