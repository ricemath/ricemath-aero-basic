--  Prandtl lifting line (src/lifting_line.rs defines it; go/lifting_line.go
--  guides). Every procedure sets Ok; when Ok is False, E holds the error.

with Ricemath_Aero_Basic.Linalg;
with Ricemath_Aero_Basic.Uncertain;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Lifting_Line with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   package Lin is new Ricemath_Aero_Basic.Linalg (Real);

   --  Measured inputs and results (see the uncertainty section of
   --  docs/ada.md). The plain procedures do not use them.
   package Unc is new Ricemath_Aero_Basic.Uncertain (Real);
   subtype Measured is Unc.Measured;
   subtype Measured_Result is Unc.Measured_Result;
   subtype Correlation_Matrix is Unc.Matrix;

   type Pair is array (0 .. 1) of Real;
   type Triple is array (0 .. 2) of Real;

   --  Lifting_Line: [CL, CDi, e] of a straight tapered wing with washout.
   --  Formula: odd sine series, CL = pi AR A1, CDi = pi AR sum (k Ak^2),
   --  e = A1^2 / sum (k Ak^2). Units: angles in radians, A0 per radian.
   --  Errors, in this order: Invalid_Input "aspect_ratio", "taper" (not in
   --  [0, 10]), "alpha_root", "washout", "a0", "n" (not in 1 .. 500), "work"
   --  (fewer than N * (N + 1) values); then the errors of Solve_Dense;
   --  Not_Finite for a result (also zero loading). Work is overwritten.
   procedure Lifting_Line
     (Aspect_Ratio, Taper, Alpha_Root, Washout, A0 : Real;
      N                                            : Integer;
      Work                                         : in out Lin.Real_Array;
      Result                                       : out Triple;
      Ok                                           : out Boolean;
      E                                            : out Error);

   --  Elliptic_Wing: [CL, CDi] of an elliptic wing (efficiency one).
   --  Formula: CL = a0 alpha / (1 + a0 / (pi AR)), CDi = CL^2 / (pi AR).
   --  Units: radians. Errors: Invalid_Input "aspect_ratio", "a0", "alpha",
   --  in this order; Not_Finite for a result.
   procedure Elliptic_Wing
     (Aspect_Ratio, A0, Alpha : Real;
      Result                  : out Pair;
      Ok                      : out Boolean;
      E                       : out Error);

   --  Same-name overloads for measured inputs, in the plain argument order.
   --  Cl and Cdi get value, standard deviation, gradient (aspect_ratio, a0,
   --  alpha) and Note. The overload without Corr uses the identity.
   procedure Elliptic_Wing
     (Aspect_Ratio, A0, Alpha : Measured;
      Cl, Cdi                 : out Measured_Result;
      Ok                      : out Boolean;
      E                       : out Error);
   procedure Elliptic_Wing
     (Aspect_Ratio, A0, Alpha : Measured;
      Corr                    : Correlation_Matrix;
      Cl, Cdi                 : out Measured_Result;
      Ok                      : out Boolean;
      E                       : out Error);
end Ricemath_Aero_Basic.Lifting_Line;
