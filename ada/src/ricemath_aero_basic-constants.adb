package body Ricemath_Aero_Basic.Constants
  with SPARK_Mode => Off  --  Float arithmetic is not proved.
is
   A4_Open   : constant Long_Float := -0.1015;
   A4_Closed : constant Long_Float := -0.1036;
   D4_Open   : constant Long_Float := -0.406;
   D4_Closed : constant Long_Float := -0.4144;

   function A4 (Edge : Trailing_Edge) return Real is
     (case Edge is
         when Open   => Real (A4_Open),
         when Closed => Real (A4_Closed));

   function D4 (Edge : Trailing_Edge) return Real is
     (case Edge is
         when Open   => Real (D4_Open),
         when Closed => Real (D4_Closed));
end Ricemath_Aero_Basic.Constants;
