--  NACA 5-digit reflexed mean lines, designations 221, 231, 241, 251
--  (src/naca5_reflexed.rs defines it; go/naca5_reflexed.go guides).
--  Every procedure sets Ok; when Ok is False, E holds the error.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Naca5_Reflexed with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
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
end Ricemath_Aero_Basic.Naca5_Reflexed;
