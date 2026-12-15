--  The public constants of the Rust crate, in the float type Real.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Constants with
    SPARK_Mode => Off  --  Real constants are built from Long_Float values.
is
   --  The coefficient of x^4 of the NACA 4-digit thickness polynomial.
   function A4 (Edge : Trailing_Edge) return Real;

   --  Four times A4.
   function D4 (Edge : Trailing_Edge) return Real;
end Ricemath_Aero_Basic.Constants;
