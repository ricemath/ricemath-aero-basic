--  NACA 5-digit standard mean line (src/naca5.rs defines it; go/naca5.go
--  guides). Every procedure sets Ok; when Ok is False, E holds the error.

with Ricemath_Aero_Basic.Uncertain;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Naca5 with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   --  Measured inputs and results (see the uncertainty section of
   --  docs/ada.md). The plain calls do not use them.
   package Unc is new Ricemath_Aero_Basic.Uncertain (Real);
   subtype Measured is Unc.Measured;
   subtype Measured_Result is Unc.Measured_Result;
   subtype Correlation_Matrix is Unc.Matrix;

   type Pair is array (0 .. 1) of Real;
   type Quad is array (0 .. 3) of Real;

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

   --  Naca5_Surface: [xu, yu, xl, yl] at X.
   --  Formula: the NACA4 thickness yt, the Naca5_Camber mean line, then
   --  (x -+ yt s / h, yc +- yt / h) with h = hypot (1, s). Units: chord
   --  fractions. Errors, in this order: Invalid_Input "design_cl", "p", "t"
   --  (not in (0, 1]), "x" (not in [0, 1]); Not_Converged; Not_Finite.
   procedure Naca5_Surface
     (Design_Cl, P, T, X : Real;
      Edge               : Trailing_Edge;
      Result             : out Quad;
      Ok                 : out Boolean;
      E                  : out Error);

   --  Same-name overloads for measured inputs. Result (1 .. 2) is m and k1
   --  (Naca5_Constants) or yc and slope (Naca5_Camber), each with value,
   --  deviation, gradient and Note. The place m is a root of an equation:
   --  its slope is the implicit derivative. The seam x = m of the camber is
   --  a corner (near_limit note on x) or a jump (unavailable output).
   --  Unavailable_Output is raised when no output is left. The overloads
   --  without Corr use the identity.
   procedure Naca5_Constants
     (Design_Cl, P : Measured;
      Corr         : Correlation_Matrix;
      Result       : out Unc.Result_List;
      Ok           : out Boolean;
      E            : out Error);
   procedure Naca5_Constants
     (Design_Cl, P : Measured;
      Result       : out Unc.Result_List;
      Ok           : out Boolean;
      E            : out Error);

   procedure Naca5_Camber
     (Design_Cl, P, X : Measured;
      Corr            : Correlation_Matrix;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error);
   procedure Naca5_Camber
     (Design_Cl, P, X : Measured;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error);

   --  Naca5_Surface for measured inputs. Result (1 .. 4) is xu, yu, xl and
   --  yl. The seam x = m is a jump of the slope: a near_limit note on x or
   --  an unavailable output.
   procedure Naca5_Surface
     (Design_Cl, P, T, X : Measured;
      Edge               : Trailing_Edge;
      Corr               : Correlation_Matrix;
      Result             : out Unc.Result_List;
      Ok                 : out Boolean;
      E                  : out Error);
   procedure Naca5_Surface
     (Design_Cl, P, T, X : Measured;
      Edge               : Trailing_Edge;
      Result             : out Unc.Result_List;
      Ok                 : out Boolean;
      E                  : out Error);
end Ricemath_Aero_Basic.Naca5;
