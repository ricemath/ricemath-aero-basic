--  Full-span lifting line and three-dimensional vortex lattice.
with Ricemath_Aero_Basic.Linalg;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.General with SPARK_Mode => Off is
   package Lin is new Ricemath_Aero_Basic.Linalg (Real);
   subtype Real_Array is Lin.Real_Array;
   type Triple is array (0 .. 2) of Real;
   type Pair is array (0 .. 1) of Real;
   type Spacing is (Equal, Cosine);
   subtype Panel_Count is Natural range 0 .. 200;
   type Vlm_Options (Slope_Count : Panel_Count := 0) is record
      Strip_Spacing : Spacing := Equal;
      Dihedral      : Real := 0.0;
      Moment_Ref    : Pair := [others => 0.0];
      Camber_Slope  : Real_Array (1 .. Slope_Count) := [others => 0.0];
   end record;
   --  Alpha is radians at theta=pi*(j+1)/(n+1), n in 1..500.
   --  AR>0, taper in [0,10], A0>0 per radian. Work needs n*(n+1).
   --  Returns [CL, CDi, Cl]. Errors name invalid inputs, singular or nonfinite.
   procedure Lifting_Line_General
     (Aspect_Ratio, Taper : Real;
      Alpha               : Real_Array;
      A0                  : Real;
      Work                : in out Real_Array;
      Result              : out Triple;
      Ok                  : out Boolean;
      E                   : out Error);
   --  Native callback receives zero-based station and effective radians.
   --  Iteration=[damping in (0,1], positive residual tolerance], Max_Steps>0.
   --  Work needs 2*n. Callback exceptions become Not_Finite locally.
   --  Other errors: invalid inputs, nonfinite arithmetic, Not_Converged.
   procedure Lifting_Line_Nonlinear
     (Aspect_Ratio, Taper : Real;
      Alpha               : Real_Array;
      Section             :
        not null access function (Station : Natural; Angle : Real) return Real;
      Iteration           : Pair;
      Max_Steps           : Natural;
      Work                : in out Real_Array;
      Result              : out Triple;
      Ok                  : out Boolean;
      E                   : out Error);
   --  Plain call: use Options=(Slope_Count=>0, others=><>).
   --  Angles in radians, lengths in half-span units. Returns [CL, CDi, CM].
   --  Strips even in 2..100, Rows in 1..8, N=Strips*Rows<=200.
   --  AR>0, taper in [0,10], |sweep|<=1.4, |dihedral|<=1.2.
   --  Slopes empty or N values in [-1,1]. Work needs N*(N+1).
   --  Errors: invalid inputs, singular system, nonfinite arithmetic.
   procedure Vlm_General
     (Aspect_Ratio, Taper, Sweep, Alpha : Real;
      Strips, Rows                      : Integer;
      Work                              : in out Real_Array;
      Result                            : out Triple;
      Ok                                : out Boolean;
      E                                 : out Error;
      Options                           : Vlm_Options :=
        (Slope_Count => 0, others => <>));
end Ricemath_Aero_Basic.General;
