--  NACA 4-digit surface point (src/naca4.rs defines it; go/naca4.go guides).
--  The thickness and the camber functions come in a later row.

with Ricemath_Aero_Basic.Uncertain;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Naca4 with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   --  Measured inputs and results (see the uncertainty section of
   --  docs/ada.md). The plain calls do not use them.
   package Unc is new Ricemath_Aero_Basic.Uncertain (Real);
   subtype Measured is Unc.Measured;
   subtype Measured_Result is Unc.Measured_Result;
   subtype Correlation_Matrix is Unc.Matrix;

   type Quad is array (0 .. 3) of Real;
   type Pair is array (0 .. 1) of Real;

   --  Check_Mp: the input rules of m and p.
   --  Errors, in this order: Invalid_Input "m" (not in [0, 0.5]), "p" (not in
   --  [0, 1], or p = 1, or m > 0 and p <= 0).
   procedure Check_Mp (M, P : Real; Ok : out Boolean; E : out Error);

   --  Thickness: the half thickness yt at X, no input check (the caller
   --  checks T in (0, 1] and X in [0, 1]).
   function Thickness (T, X : Real; Edge : Trailing_Edge) return Real;

   --  Surface: [xu, yu, xl, yl] at chord fraction X.
   --  Formula: yt = 5 t (0.2969 sqrt x + x (-0.126 + x (-0.3516 + x (0.2843
   --  + a4 x)))) in Long_Float; point = (x -+ yt s / h, yc +- yt / h) with
   --  s the mean-line slope and h = hypot (1, s). Units: chord fractions.
   --  Errors, in this order: Invalid_Input "m", "p", "t" (not in (0, 1]),
   --  "x" (not in [0, 1]); Not_Finite.
   procedure Surface
     (M, P, T, X : Real;
      Edge       : Trailing_Edge;
      Result     : out Quad;
      Ok         : out Boolean;
      E          : out Error);

   --  Same-name overload of Surface for measured M, P, T and X (Edge stays
   --  exact). Result (1 .. 4) is xu, yu, xl, yl, each with value, deviation,
   --  gradient (m, p, t, x) and Note. The seam x = p is a corner (near_limit
   --  note) or a jump (unavailable output); at x = 0 the slope in x is
   --  infinite (unavailable output when X has a deviation). The nominal
   --  errors of the plain call come back unchanged. Unavailable_Output is
   --  raised when no output is left.
   procedure Surface
     (M, P, T, X : Measured;
      Edge       : Trailing_Edge;
      Corr       : Correlation_Matrix;
      Result     : out Unc.Result_List;
      Ok         : out Boolean;
      E          : out Error);
   procedure Surface
     (M, P, T, X : Measured;
      Edge       : Trailing_Edge;
      Result     : out Unc.Result_List;
      Ok         : out Boolean;
      E          : out Error);

   --  Same-name overload of Thickness for measured T and X (Edge stays
   --  exact). Result has value, deviation, gradient (t, x) and Note. The
   --  slope in X is infinite at X = 0: Unavailable_Output is raised and the
   --  Note names the reason. The overload without Corr uses the identity.
   procedure Thickness
     (T, X   : Measured;
      Edge   : Trailing_Edge;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);
   procedure Thickness
     (T, X   : Measured;
      Edge   : Trailing_Edge;
      Corr   : Correlation_Matrix;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error);

   --  Camber: [yc, slope] of the mean line at X.
   --  Errors, in this order: Invalid_Input "m", "p", "x" (not in [0, 1]);
   --  Not_Finite.
   procedure Camber
     (M, P, X : Real;
      Result  : out Pair;
      Ok      : out Boolean;
      E       : out Error);

   --  Same-name overload of Camber for measured M, P and X. Result (1 .. 2)
   --  is yc and slope, each with value, deviation, gradient (m, p, x) and
   --  Note. The seam x = p is a corner (near_limit note on x) or a jump
   --  (unavailable output). Unavailable_Output is raised when no output is
   --  left.
   procedure Camber
     (M, P, X : Measured;
      Corr    : Correlation_Matrix;
      Result  : out Unc.Result_List;
      Ok      : out Boolean;
      E       : out Error);
   procedure Camber
     (M, P, X : Measured;
      Result  : out Unc.Result_List;
      Ok      : out Boolean;
      E       : out Error);

   --  Thickness_Max: [x, y], the place and the value of the largest half
   --  thickness (x by bisection of the slope in [0.1, 0.5]).
   --  Errors: Invalid_Input "t" (not in (0, 1]); Not_Converged.
   procedure Thickness_Max
     (T      : Real;
      Edge   : Trailing_Edge;
      Result : out Pair;
      Ok     : out Boolean;
      E      : out Error);

   --  Same-name overload of Thickness_Max for a measured T (Edge stays
   --  exact). Result (1 .. 2) is x and y. The place has no slope in T: its
   --  deviation is 0.
   procedure Thickness_Max
     (T      : Measured;
      Edge   : Trailing_Edge;
      Result : out Unc.Result_List;
      Ok     : out Boolean;
      E      : out Error);
end Ricemath_Aero_Basic.Naca4;
