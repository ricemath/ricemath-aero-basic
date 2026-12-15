--  NACA 5-digit standard mean line (src/naca5.rs defines it; go/naca5.go
--  guides). Every procedure sets Ok; when Ok is False, E holds the error.
--  Naca5_Surface is not here: it needs the NACA4 thickness, which a later
--  row ports.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Naca5 with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   type Pair is array (0 .. 1) of Real;

   --  Naca5_Constants: [m, k1] of the mean line.
   --  Formula: m (1 - sqrt (m / 3)) = p solved by bisection in [p, 4/3];
   --  k1 = design_cl / (2 I1). Units: chord fractions; k1 has no unit.
   --  Errors, in this order: Invalid_Input "design_cl" (not finite, not in
   --  (0, 2]), "p" (not in [0.05, 0.4]); Not_Converged; Not_Finite.
   procedure Naca5_Constants
     (Design_Cl, P : Real; Result : out Pair; Ok : out Boolean; E : out Error);

   --  Naca5_Camber: [yc, slope] at X.
   --  Formula: x < m: yc = k1/6 (x^3 - 3 m x^2 + m^2 (3 - m) x); else
   --  yc = k1 m^3 / 6 (1 - x). Units: chord fractions; slope has no unit.
   --  Errors: as Naca5_Constants, then Invalid_Input "x" (not in [0, 1]).
   procedure Naca5_Camber
     (Design_Cl, P, X : Real;
      Result          : out Pair;
      Ok              : out Boolean;
      E               : out Error);
end Ricemath_Aero_Basic.Naca5;
