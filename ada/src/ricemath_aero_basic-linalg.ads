--  Dense linear solve (src/linalg.rs is the definition, go/linalg.go the guide).

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Linalg with
    SPARK_Mode => Off  --  Float arithmetic.
is
   type Real_Array is array (Natural range <>) of Real;

   --  Solve_Dense solves A x = b by Gaussian elimination with partial pivoting.
   --  Formula: for each column k the pivot is the first row r >= k with the
   --  largest |a(r,k)|; rows swap; a(r,j) := a(r,j) - f * a(k,j) with
   --  f = a(r,k) / a(k,k); then back substitution in ascending j order.
   --  Units: those of the caller's equations. A holds N rows of N + 1 values
   --  (the coefficients, then the right-hand side). On success the last
   --  column holds the solution; the other values are overwritten.
   --  Errors (checked in this order): Invalid_Input "n" when N < 1 or N + 1
   --  overflows; "a" when A'Length /= N * (N + 1) or a value is not finite;
   --  Singular when a pivot is 0; Not_Finite when a solution value is not
   --  finite. When Ok is False, A may be overwritten.
   procedure Solve_Dense
     (A : in out Real_Array; N : Integer; Ok : out Boolean; E : out Error);
end Ricemath_Aero_Basic.Linalg;
