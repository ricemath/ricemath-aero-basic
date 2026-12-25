--  Thin-airfoil theory of the NACA 4-digit mean line (src/thin_airfoil.rs
--  defines it; go/thin_airfoil.go guides).

with Ricemath_Aero_Basic.Uncertain;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Thin_Airfoil with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   --  Measured inputs and results (see the uncertainty section of
   --  docs/ada.md). The plain calls do not use them.
   package Unc is new Ricemath_Aero_Basic.Uncertain (Real);
   subtype Measured is Unc.Measured;
   subtype Measured_Result is Unc.Measured_Result;
   subtype Correlation_Matrix is Unc.Matrix;

   type Quad is array (0 .. 3) of Real;

   --  Thin_Naca4: [alpha_l0, cl, cm_le, cm_c4] of a NACA 4-digit mean line.
   --  Formula: alpha_l0 = (I0 - I1) / pi, cl = 2 pi (alpha - alpha_l0),
   --  cm_le = -(pi / 2) (A0 + A1 - A2 / 2), cm_c4 = (pi / 4) (A2 - A1), with
   --  A0 = alpha - I0 / pi and An = 2 In / pi. Units: alpha in radians; the
   --  coefficients have no unit. A flat plate (m = 0) has alpha_l0 = 0.
   --  Errors, in this order: Invalid_Input "m", "p" (as Naca4.Check_Mp),
   --  "alpha" (not finite); Not_Finite.
   procedure Thin_Naca4
     (M, P, Alpha : Real; Result : out Quad; Ok : out Boolean; E : out Error);

   --  Thin_Naca4_Fourier: An = 2 In / pi, In = int_0^pi (dyc/dx) cos (n th)
   --  dth with x = (1 - cos th) / 2, in Long_Float and rounded once to Real.
   --  Units: none. A flat plate has An = 0.
   --  Errors, in this order: Invalid_Input "m", "p", "n" (not in
   --  1 .. 100_000); Not_Finite.
   procedure Thin_Naca4_Fourier
     (M, P   : Real;
      N      : Natural;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error);

   --  Gap_Direct and Gap_Series: I0 - I1 of the fore branch only (factor 1,
   --  break angle T), by the direct form and by the Taylor series. Gap picks
   --  the series when T < 1. Used by the tests of the branch limit.
   function Gap_Direct (T : Long_Float) return Long_Float;
   function Gap_Series (T : Long_Float) return Long_Float;
   function Gap (T : Long_Float) return Long_Float;

   --  Same-name overloads for measured inputs. Result (1 .. 4) of
   --  Thin_Naca4 is alpha_l0, cl, cm_le and cm_c4, each with value,
   --  deviation, gradient and Note; the order N of Thin_Naca4_Fourier is
   --  exact. The overloads without Corr use the identity.
   --  Unavailable_Output is raised when no output is left.
   procedure Thin_Naca4
     (M, P, Alpha : Measured;
      Corr        : Correlation_Matrix;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error);
   procedure Thin_Naca4
     (M, P, Alpha : Measured;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error);

   procedure Thin_Naca4_Fourier
     (M, P   : Measured;
      N      : Natural;
      Corr   : Correlation_Matrix;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);
   procedure Thin_Naca4_Fourier
     (M, P   : Measured;
      N      : Natural;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);
end Ricemath_Aero_Basic.Thin_Airfoil;
