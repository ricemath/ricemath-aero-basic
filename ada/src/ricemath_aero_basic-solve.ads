--  Root finding (src/solve.rs defines it; go/solve.go guides).

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Solve with
    SPARK_Mode => Off  --  Float arithmetic.
is
   Max_Steps : constant := 2200;

   --  Bisect finds a root of F in [Lo, Hi] where F (Lo) < 0 and F (Hi) > 0.
   --  Formula: m = a + (b - a) * 0.5, keep the half that holds the sign change;
   --  stop when m is not inside (a, b) and give the end with the smaller |F|.
   --  Units: those of the caller's F. An end with F = 0 is returned at once.
   --  Errors: Not_Converged with Steps = 0 when there is no bracket, with
   --  the step number when F gives NaN, with Max_Steps after Max_Steps steps.
   generic
      with function F (X : Real) return Real;
   procedure Bisect
     (Lo, Hi : Real; Root : out Real; Ok : out Boolean; E : out Error);
end Ricemath_Aero_Basic.Solve;
