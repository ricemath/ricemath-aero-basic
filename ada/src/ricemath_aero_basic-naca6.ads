--  NACA 6-series mean line (src/naca6.rs defines it; go/naca6.go guides).
--  Every procedure sets Ok; when Ok is False, E holds the error.

with Ricemath_Aero_Basic.Uncertain;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Naca6 with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   --  Measured inputs and results (see the uncertainty section of
   --  docs/ada.md). The plain calls do not use them.
   package Unc is new Ricemath_Aero_Basic.Uncertain (Real);
   subtype Measured is Unc.Measured;
   subtype Measured_Result is Unc.Measured_Result;
   subtype Correlation_Matrix is Unc.Matrix;

   type Pair is array (0 .. 1) of Real;

   --  Naca6_Mean_Line_G_H: the constants [g, h] for the loading extent A.
   --  Errors: Invalid_Input "a" (not finite, not in [0, 1)); Not_Finite.
   procedure Naca6_Mean_Line_G_H
     (A : Real; Result : out Pair; Ok : out Boolean; E : out Error);

   --  Naca6_Mean_Line: [yc, slope] at X (chord fractions; slope is dyc/dx).
   --  A is in [0, 1]; at A = 1 the limit formula is used.
   --  Errors, in this order: Invalid_Input "a", "design_cl" (not in
   --  (0, 2]), "x" (not in (0, 1]); Not_Finite.
   procedure Naca6_Mean_Line
     (A, Design_Cl, X : Real;
      Result          : out Pair;
      Ok              : out Boolean;
      E               : out Error);

   --  Same-name overloads for measured inputs. Result (1 .. 2) is g and h
   --  (Naca6_Mean_Line_G_H) or yc and slope (Naca6_Mean_Line), each with
   --  value, deviation, gradient and Note. The slope has an infinite
   --  derivative at X = A: it is unavailable within 2 standard deviations
   --  of that place and at X = 1 when X has a deviation. Unavailable_Output
   --  is raised when no output is left. The overloads without Corr use the
   --  identity.
   procedure Naca6_Mean_Line_G_H
     (A      : Measured;
      Corr   : Correlation_Matrix;
      Result : out Unc.Result_List;
      Ok     : out Boolean;
      E      : out Error);
   procedure Naca6_Mean_Line_G_H
     (A      : Measured;
      Result : out Unc.Result_List;
      Ok     : out Boolean;
      E      : out Error);

   procedure Naca6_Mean_Line
     (A, Design_Cl, X : Measured;
      Corr            : Correlation_Matrix;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error);
   procedure Naca6_Mean_Line
     (A, Design_Cl, X : Measured;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error);
end Ricemath_Aero_Basic.Naca6;
