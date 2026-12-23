--  NACA 6-series mean line (src/naca6.rs defines it; go/naca6.go guides).
--  Every procedure sets Ok; when Ok is False, E holds the error.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Naca6 with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   type Pair is array (0 .. 1) of Real;

   --  Naca6_Mean_Line_G_H: the constants [g, h] for the loading extent A.
   --  Errors: Invalid_Input "a" (not finite, not in [0, 1)); Not_Finite.
   procedure Naca6_Mean_Line_G_H
     (A : Real; Result : out Pair; Ok : out Boolean; E : out Error);

   --  Naca6_Mean_Line: [yc, slope] at X (chord fractions; slope is dyc/dx).
   --  Errors, in this order: Invalid_Input "a", "design_cl" (not in
   --  (0, 2]), "x" (not in (0, 1]); Not_Finite.
   procedure Naca6_Mean_Line
     (A, Design_Cl, X : Real;
      Result          : out Pair;
      Ok              : out Boolean;
      E               : out Error);
end Ricemath_Aero_Basic.Naca6;
