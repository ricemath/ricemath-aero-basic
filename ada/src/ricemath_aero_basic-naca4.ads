--  NACA 4-digit geometry (src/naca4.rs defines it; go/naca4.go guides).
--  Lengths are in chord units. Every procedure sets Ok; when Ok is False, E
--  holds the error and the result is not set.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Naca4 with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   type Pair is array (0 .. 1) of Real;
   type Surface_Result is array (0 .. 3) of Real;

   --  Thickness: the half thickness yt of the section at X.
   --  Formula: yt = 5 t (0.2969 sqrt x - 0.1260 x - 0.3516 x^2 + 0.2843 x^3
   --  + a4 x^4), in Long_Float, rounded once to Real. Units: chord.
   --  Errors: Invalid_Input "t" (not in (0, 1]), then "x" (not in [0, 1]).
   procedure Thickness
     (T, X   : Real;
      Edge   : Trailing_Edge;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error);

   --  Camber: the mean line [yc, dyc/dx] at X.
   --  Formula: x < p: yc = m/p^2 (2 p x - x^2), slope = 2 m/p^2 (p - x);
   --  else yc = m/(1-p)^2 (1 - 2 p + 2 p x - x^2), slope = 2 m/(1-p)^2 (p - x).
   --  Both are 0 when m = 0. Units: chord; the slope has no unit.
   --  Errors: Invalid_Input "m" (not in [0, 0.5]), "p" (not in [0, 1), or 0
   --  with m > 0), "x" (not in [0, 1]); Not_Finite for a result.
   procedure Camber
     (M, P, X : Real;
      Result  : out Pair;
      Ok      : out Boolean;
      E       : out Error);

   --  Surface: the points [xu, yu, xl, yl] at the mean-line position X.
   --  Formula: xu = x - yt sin th, yu = yc + yt cos th, xl = x + yt sin th,
   --  yl = yc - yt cos th, th = atan (slope). Units: chord.
   --  Errors: "m", "p", "t", "x" as above, in this order; Not_Finite.
   procedure Surface
     (M, P, T, X : Real;
      Edge       : Trailing_Edge;
      Result     : out Surface_Result;
      Ok         : out Boolean;
      E          : out Error);

   --  Thickness_Max: the point [x_max, yt_max] of largest thickness.
   --  Formula: bisection on [0.1, 0.5] of the slope of yt (times sqrt x),
   --  then yt at the root. Units: chord. Errors: Invalid_Input "t";
   --  Not_Converged cannot happen for valid input.
   procedure Thickness_Max
     (T      : Real;
      Edge   : Trailing_Edge;
      Result : out Pair;
      Ok     : out Boolean;
      E      : out Error);
end Ricemath_Aero_Basic.Naca4;
