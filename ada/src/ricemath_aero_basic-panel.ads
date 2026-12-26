--  Hess-Smith panel method (src/panel.rs defines it; the Ada code is
--  written from that Rust function, not from any other program).

with Ricemath_Aero_Basic.Linalg;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Panel with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   package Lin is new Ricemath_Aero_Basic.Linalg (Real);
   subtype Real_Array is Lin.Real_Array;

   --  Result (0 .. 2) = [cl_circulation, cl_pressure, cm_origin].
   type Result_Array is array (0 .. 2) of Real;

   --  Hess_Smith: lift, moment and surface pressure of a closed airfoil.
   --  Nodes holds N + 1 points as x0, y0, x1, y1, ... from the trailing
   --  edge along the lower surface to the leading edge and back along the
   --  upper surface (clockwise). Work needs (N + 1) * (N + 2) values, and
   --  Cp needs N values (N = panel count). Alpha is in radians.
   --  Formula: source and vortex panels with the Kutta condition, solved by
   --  Linalg.Solve_Dense; cp = 1 - vt^2; the coefficients as in the Rust
   --  function. Units: chord fractions and unit free stream.
   --  Errors, in this order: Invalid_Input "nodes" (fewer than four points,
   --  a nonfinite value or a nonpositive panel length), "alpha" (not finite),
   --  "work" (too short), "cp" (length not N); Singular; Not_Finite.
   procedure Hess_Smith
     (Nodes  : Real_Array;
      Alpha  : Real;
      Work   : in out Real_Array;
      Cp     : in out Real_Array;
      Result : out Result_Array;
      Ok     : out Boolean;
      E      : out Error);
end Ricemath_Aero_Basic.Panel;
