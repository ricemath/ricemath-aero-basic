--  NACA 5-digit reflexed mean lines, designations 221, 231, 241, 251
--  (src/naca5_reflexed.rs defines it; go/naca5_reflexed.go guides).
--  Every procedure sets Ok; when Ok is False, E holds the error.

with Ricemath_Aero_Basic.Uncertain;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Naca5_Reflexed with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   --  Measured inputs and results (see the uncertainty section of
   --  docs/ada.md). The plain calls do not use them.
   package Unc is new Ricemath_Aero_Basic.Uncertain (Real);
   subtype Measured is Unc.Measured;
   subtype Measured_Result is Unc.Measured_Result;
   subtype Correlation_Matrix is Unc.Matrix;

   type Pair is array (0 .. 1) of Real;
   type Triple is array (0 .. 2) of Real;
   type Quad is array (0 .. 3) of Real;

   --  Naca5_Reflex_Constants: [m, k1, k2/k1] (k1 is for design_cl 0.3).
   --  Errors: Invalid_Input "designation" (not 221, 231, 241 or 251).
   procedure Naca5_Reflex_Constants
     (Designation : Integer;
      Result      : out Triple;
      Ok          : out Boolean;
      E           : out Error);

   --  Naca5_Reflex_Camber: [yc, slope] at X (chord fractions).
   --  Errors, in this order: Invalid_Input "designation", "design_cl" (not
   --  in (0, 2]), "x" (not in [0, 1]); Not_Finite.
   procedure Naca5_Reflex_Camber
     (Designation : Integer;
      Design_Cl   : Real;
      X           : Real;
      Result      : out Pair;
      Ok          : out Boolean;
      E           : out Error);

   --  Naca5_Reflex_Surface: [xu, yu, xl, yl] in chord fractions.
   --  Errors: as Naca5_Reflex_Camber, then Invalid_Input "t" (not in
   --  (0, 1]); Not_Finite.
   procedure Naca5_Reflex_Surface
     (Designation : Integer;
      Design_Cl   : Real;
      T           : Real;
      X           : Real;
      Edge        : Trailing_Edge;
      Result      : out Quad;
      Ok          : out Boolean;
      E           : out Error);

   --  Same-name overloads for measured Design_Cl, X (and T). The
   --  designation is exact. Result (1 .. 2) is yc and slope; Result
   --  (1 .. 4) of the surface is xu, yu, xl and yl. The seam x = m is a jump
   --  of the slope: a near_limit note on x or an unavailable output.
   --  Unavailable_Output is raised when no output is left. The overloads
   --  without Corr use the identity.
   procedure Naca5_Reflex_Camber
     (Designation : Integer;
      Design_Cl   : Measured;
      X           : Measured;
      Corr        : Correlation_Matrix;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error);
   procedure Naca5_Reflex_Camber
     (Designation : Integer;
      Design_Cl   : Measured;
      X           : Measured;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error);

   procedure Naca5_Reflex_Surface
     (Designation : Integer;
      Design_Cl   : Measured;
      T           : Measured;
      X           : Measured;
      Edge        : Trailing_Edge;
      Corr        : Correlation_Matrix;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error);
   procedure Naca5_Reflex_Surface
     (Designation : Integer;
      Design_Cl   : Measured;
      T           : Measured;
      X           : Measured;
      Edge        : Trailing_Edge;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error);
end Ricemath_Aero_Basic.Naca5_Reflexed;
