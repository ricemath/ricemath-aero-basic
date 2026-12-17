--  Vortex lattice of one chordwise row (src/vlm.rs defines it; go/vlm.go
--  guides). Every procedure sets Ok; when Ok is False, E holds the error.

with Ricemath_Aero_Basic.Linalg;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Vlm with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   package Lin is new Ricemath_Aero_Basic.Linalg (Real);

   type Pair is array (0 .. 1) of Real;

   --  Vlm: [CL, CDi] of a flat swept tapered wing (span 2, area S = 4 / AR)
   --  with N horseshoe vortices. Formula: CL = 2 sum (Gamma_k) (2 / N) / S;
   --  CDi = -sum (Gamma_i w_i) (2 / N) / S with the Trefftz plane velocity
   --  w_i. Units: sweep and alpha in radians; the results have no unit.
   --  Errors, in this order: Invalid_Input "aspect_ratio", "taper" (not in
   --  [0, 10]), "sweep" (|sweep| > 1.4), "alpha", "n" (odd or not in
   --  2 .. 500), "work" (fewer than N * (N + 1) values); then the errors of
   --  Solve_Dense; Not_Finite for a result. Work is overwritten.
   procedure Vlm
     (Aspect_Ratio, Taper, Sweep, Alpha : Real;
      N                                 : Integer;
      Work                              : in out Lin.Real_Array;
      Result                            : out Pair;
      Ok                                : out Boolean;
      E                                 : out Error);

   --  Check: the input checks of Vlm only, with the length of Work.
   procedure Check
     (Aspect_Ratio, Taper, Sweep, Alpha : Real;
      N, Work_Length                    : Integer;
      Ok                                : out Boolean;
      E                                 : out Error);
end Ricemath_Aero_Basic.Vlm;
