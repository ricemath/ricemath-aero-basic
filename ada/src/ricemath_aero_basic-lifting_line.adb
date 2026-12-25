with Ada.Numerics;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Lifting_Line
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);

   Pi_R : constant Real := Real (Ada.Numerics.Pi);

   --  The augmented monoplane equations, in the Rust operation order.
   procedure Fill
     (Ar, Taper, Alpha_Root, Washout, A0 : Real;
      N                                  : Positive;
      Work                               : in out Lin.Real_Array)
   is
      Cr_B    : constant Real := 2.0 / (Ar * (1.0 + Taper));
      Twice_N : constant Real := Real (2 * N);
   begin
      for J in 1 .. N loop
         declare
            Theta  : constant Real := Pi_R * Real (J) / Twice_N;
            Cosine : constant Real := Ops.Cos (Theta);
            Sine   : constant Real := Ops.Sin (Theta);
            Mu     : constant Real :=
              A0 * 0.25 * Cr_B * (1.0 - (1.0 - Taper) * Cosine);
            Alpha  : constant Real := Alpha_Root - Washout * Cosine;
            Base   : constant Natural := Work'First + (J - 1) * (N + 1);
         begin
            for K in 1 .. N loop
               declare
                  Odd : constant Real := Real (2 * K - 1);
               begin
                  Work (Base + K - 1) :=
                    Ops.Sin (Odd * Theta) * (Sine + Odd * Mu);
               end;
            end loop;
            Work (Base + N) := Mu * Alpha * Sine;
         end;
      end loop;
   end Fill;

   procedure Lifting_Line
     (Aspect_Ratio, Taper, Alpha_Root, Washout, A0 : Real;
      N                                            : Integer;
      Work                                         : in out Lin.Real_Array;
      Result                                       : out Triple;
      Ok                                           : out Boolean;
      E                                            : out Error) is
   begin
      Result := [others => 0.0];
      Ops.Check_Positive ("aspect_ratio", Aspect_Ratio, Ok, E);
      if Ok then
         Ops.Check_In ("taper", Taper, 0.0, 10.0, Ok, E);
      end if;
      if Ok then
         Ops.Check_Finite ("alpha_root", Alpha_Root, Ok, E);
      end if;
      if Ok then
         Ops.Check_Finite ("washout", Washout, Ok, E);
      end if;
      if Ok then
         Ops.Check_Positive ("a0", A0, Ok, E);
      end if;
      if Ok and then not (N in 1 .. 500) then
         Ok := False;
         E := Invalid ("n", "must be in 1..=500");
      end if;
      if Ok and then Work'Length < N * (N + 1) then
         Ok := False;
         E := Invalid ("work", "length must be at least n * (n + 1)");
      end if;
      if not Ok then
         return;
      end if;
      declare
         Last  : constant Natural := Work'First + N * (N + 1) - 1;
         Total : Real := 0.0;
         First : Real;
         Pa    : constant Real := Pi_R * Aspect_Ratio;
      begin
         Fill (Aspect_Ratio, Taper, Alpha_Root, Washout, A0, N, Work);
         Lin.Solve_Dense (Work (Work'First .. Last), N, Ok, E);
         if not Ok then
            return;
         end if;
         First := Work (Work'First + N);
         for K in 1 .. N loop
            declare
               Coefficient : constant Real :=
                 Work (Work'First + (K - 1) * (N + 1) + N);
            begin
               Total := Total + Real (2 * K - 1) * Coefficient * Coefficient;
            end;
         end loop;
         Result := [Pa * First, Pa * Total, First * First / Total];
         for V of Result loop
            if Ok then
               Ops.Finite (V, Ok, E);
            end if;
         end loop;
      end;
   end Lifting_Line;

   procedure Elliptic_Wing
     (Aspect_Ratio, A0, Alpha : Real;
      Result                  : out Pair;
      Ok                      : out Boolean;
      E                       : out Error) is
   begin
      Result := [0.0, 0.0];
      Ops.Check_Positive ("aspect_ratio", Aspect_Ratio, Ok, E);
      if Ok then
         Ops.Check_Positive ("a0", A0, Ok, E);
      end if;
      if Ok then
         Ops.Check_Finite ("alpha", Alpha, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         Pa : constant Real := Pi_R * Aspect_Ratio;
         Cl : constant Real := A0 * Alpha / (1.0 + A0 / Pa);
      begin
         Result := [Cl, Cl * Cl / Pa];
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Elliptic_Wing;

   --  Measured overloads. The derivatives are written here in Ada.
   procedure Elliptic_Wing
     (Aspect_Ratio, A0, Alpha : Measured;
      Corr                    : Correlation_Matrix;
      Cl, Cdi                 : out Measured_Result;
      Ok                      : out Boolean;
      E                       : out Error)
   is
      S    : constant Unc.Real_Array :=
        [Aspect_Ratio.Std_Dev, A0.Std_Dev, Alpha.Std_Dev];
      P    : Pair;
      Pa   : Real;
      D    : Real;
      Val  : Real;
      G1   : Unc.Real_Array (1 .. 3);
      G2   : Unc.Real_Array (1 .. 3);
      Note : Unc.Note_Record;
   begin
      Cl := (Inputs => 3, others => <>);
      Cdi := (Inputs => 3, others => <>);
      Unc.Check_Std_Devs (S, Ok, E);
      if not Ok then
         return;
      end if;
      Unc.Check_Corr (Corr, 3, Ok, E);
      if not Ok then
         return;
      end if;
      Elliptic_Wing (Aspect_Ratio.Value, A0.Value, Alpha.Value, P, Ok, E);
      if not Ok then
         return;
      end if;
      Pa := Pi_R * Aspect_Ratio.Value;
      D := 1.0 + A0.Value / Pa;
      Val := A0.Value * Alpha.Value / D;
      G1 :=
        [A0.Value
         * A0.Value
         * Alpha.Value
         / (Pi_R * Aspect_Ratio.Value * Aspect_Ratio.Value * D * D),
         Alpha.Value / (D * D),
         A0.Value / D];
      G2 :=
        [2.0 * Val * G1 (1) / Pa - Val * Val / (Pa * Aspect_Ratio.Value),
         2.0 * Val * G1 (2) / Pa,
         2.0 * Val * G1 (3) / Pa];
      for K in 1 .. 3 loop
         if Ok then
            Ops.Finite (G1 (K), Ok, E);
         end if;
         if Ok then
            Ops.Finite (G2 (K), Ok, E);
         end if;
      end loop;
      if not Ok then
         return;
      end if;
      if Unc.Near_Limit_Of
           (Aspect_Ratio.Value, Aspect_Ratio.Std_Dev, 0.0, Real'Last)
      then
         Note := Unc.Near ("aspect_ratio");
      elsif Unc.Near_Limit_Of (A0.Value, A0.Std_Dev, 0.0, Real'Last) then
         Note := Unc.Near ("a0");
      end if;
      Cl :=
        (Inputs   => 3,
         Value    => P (0),
         Std_Dev  => Unc.Deviation (G1, S, Corr),
         Gradient => G1,
         Note     => Note);
      Cdi :=
        (Inputs   => 3,
         Value    => P (1),
         Std_Dev  => Unc.Deviation (G2, S, Corr),
         Gradient => G2,
         Note     => Note);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Elliptic_Wing;

   procedure Elliptic_Wing
     (Aspect_Ratio, A0, Alpha : Measured;
      Cl, Cdi                 : out Measured_Result;
      Ok                      : out Boolean;
      E                       : out Error) is
   begin
      Elliptic_Wing
        (Aspect_Ratio, A0, Alpha, Unc.Identity (3), Cl, Cdi, Ok, E);
   end Elliptic_Wing;
end Ricemath_Aero_Basic.Lifting_Line;
