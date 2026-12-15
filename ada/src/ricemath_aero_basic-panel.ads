--  Hess-Smith panel method (src/panel.rs defines it; go/panel.go guides).

with Ricemath_Aero_Basic.Linalg;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Panel with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   package Lin is new Ricemath_Aero_Basic.Linalg (Real);
   subtype Real_Array is Lin.Real_Array;
   type Triple is array (0 .. 2) of Real;

   --  Hess_Smith: [cd_pressure_sum, cl, cm] of a closed contour.
   --  Formula: constant-strength source panels and one common vortex, no
   --  penetration at each panel midpoint plus the Kutta condition on the
   --  first and last panel; Cp = 1 - vt^2. Result = [2 g L / c, (cos fy -
   --  sin fx) / c, -mz / c^2] with g the vortex strength, L the contour
   --  length and c the chord. Units: nodes in chord units, Alpha in radians.
   --  Nodes holds x, y pairs (an even length); Work holds (n + 1) (n + 2)
   --  values (n panels); Cp receives n pressure coefficients.
   --  Errors, in this order: Invalid_Input "nodes" (under four points, not
   --  finite, a zero panel), "alpha", "work" (too short), "cp" (length is
   --  not n); Not_Finite; Singular.
   procedure Hess_Smith
     (Nodes  : Real_Array;
      Alpha  : Real;
      Work   : in out Real_Array;
      Cp     : in out Real_Array;
      Result : out Triple;
      Ok     : out Boolean;
      E      : out Error);
end Ricemath_Aero_Basic.Panel;
