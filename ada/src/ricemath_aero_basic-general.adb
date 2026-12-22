with Ada.Numerics;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.General is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   Pi_R : constant Real := Real (Ada.Numerics.Pi);
   function Station (J, N : Natural) return Real
   is (Pi_R * Real (J + 1) / Real (N + 1));
   function Chord (Ar, Taper, Theta : Real) return Real
   is (2.0
       / (Ar * (1.0 + Taper))
       * (1.0 - (1.0 - Taper) * abs Ops.Cos (Theta)));
   procedure Check_Wing
     (Ar, Taper : Real; Alpha : Real_Array; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_Positive ("aspect_ratio", Ar, Ok, E);
      if Ok then
         Ops.Check_In ("taper", Taper, 0.0, 10.0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      if Alpha'Length not in 1 .. 500 then
         Ok := False;
         E := Invalid ("alpha", "length must be in 1..=500");
         return;
      end if;
      for A of Alpha loop
         Ops.Check_Finite ("alpha", A, Ok, E);
         if not Ok then
            return;
         end if;
      end loop;
   end Check_Wing;
   procedure Coefficients
     (Ar     : Real;
      A      : Real_Array;
      Stride : Positive;
      Result : out Triple;
      Ok     : out Boolean;
      E      : out Error)
   is
      First, Second, Total : Real := 0.0;
      Pa                   : constant Real := Pi_R * Ar;
   begin
      for K in 0 .. (A'Length - 1) / Stride loop
         declare
            V : constant Real := A (A'First + K * Stride);
         begin
            if K = 0 then
               First := V;
            end if;
            if K = 1 then
               Second := V;
            end if;
            Total := Total + Real (K + 1) * V * V;
         end;
      end loop;
      Result := [Pa * First, Pa * Total, -Pa * Second / 4.0];
      for V of Result loop
         Ops.Finite (V, Ok, E);
         if not Ok then
            return;
         end if;
      end loop;
   end Coefficients;
   procedure Lifting_Line_General
     (Aspect_Ratio, Taper : Real;
      Alpha               : Real_Array;
      A0                  : Real;
      Work                : in out Real_Array;
      Result              : out Triple;
      Ok                  : out Boolean;
      E                   : out Error)
   is
      N : constant Natural := Alpha'Length;
   begin
      Result := [others => 0.0];
      Check_Wing (Aspect_Ratio, Taper, Alpha, Ok, E);
      if Ok then
         Ops.Check_Positive ("a0", A0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      if Work'Length < N * (N + 1) then
         Ok := False;
         E := Invalid ("work", "length must be at least n*(n+1)");
         return;
      end if;
      for J in 0 .. N - 1 loop
         declare
            Theta : constant Real := Station (J, N);
            Sn    : constant Real := Ops.Sin (Theta);
            Mu    : constant Real :=
              A0 * Chord (Aspect_Ratio, Taper, Theta) / 4.0;
            Base  : constant Natural := Work'First + J * (N + 1);
         begin
            for K in 1 .. N loop
               Work (Base + K - 1) :=
                 Ops.Sin (Real (K) * Theta) * (Sn + Real (K) * Mu);
            end loop;
            Work (Base + N) := Mu * Alpha (Alpha'First + J) * Sn;
         end;
      end loop;
      Lin.Solve_Dense
        (Work (Work'First .. Work'First + N * (N + 1) - 1), N, Ok, E);
      if Ok then
         Coefficients
           (Aspect_Ratio,
            Work (Work'First + N .. Work'First + N * (N + 1) - 1),
            N + 1,
            Result,
            Ok,
            E);
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Lifting_Line_General;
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
      E                   : out Error)
   is
      N                                                                      :
        constant Natural := Alpha'Length;
      F                                                                      :
        constant Natural := Work'First;
      Residual, Induced, Current, Theta, Term, Effective, Cl, Wanted, Factor :
        Real;
   begin
      Result := [others => 0.0];
      Check_Wing (Aspect_Ratio, Taper, Alpha, Ok, E);
      if Ok then
         Ops.Check_Positive ("damping", Iteration (0), Ok, E);
      end if;
      if Ok then
         Ops.Check_In ("damping", Iteration (0), 0.0, 1.0, Ok, E);
      end if;
      if Ok then
         Ops.Check_Positive ("tolerance", Iteration (1), Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      if Max_Steps = 0 then
         Ok := False;
         E := Invalid ("max_steps", "must be positive");
         return;
      end if;
      if Work'Length < 2 * N then
         Ok := False;
         E := Invalid ("work", "length must be at least 2*n");
         return;
      end if;
      Work (F .. F + N - 1) := [others => 0.0];
      for Step in 1 .. Max_Steps loop
         Work (F + N .. F + 2 * N - 1) := [others => 0.0];
         Residual := 0.0;
         for J in 0 .. N - 1 loop
            Theta := Station (J, N);
            Induced := 0.0;
            Current := 0.0;
            for K in 0 .. N - 1 loop
               Term := Work (F + K) * Ops.Sin (Real (K + 1) * Theta);
               Current := Current + Term;
               Induced := Induced + Real (K + 1) * Term;
            end loop;
            Effective := Alpha (Alpha'First + J) - Induced / Ops.Sin (Theta);
            Ops.Finite (Effective, Ok, E);
            if not Ok then
               return;
            end if;
            begin
               Cl := Section (J, Effective);
            exception
               when others =>
                  Ok := False;
                  E := (Kind => Not_Finite);
                  return;
            end;
            Ops.Finite (Cl, Ok, E);
            if not Ok then
               return;
            end if;
            Wanted := Chord (Aspect_Ratio, Taper, Theta) * Cl / 4.0;
            Ops.Finite (Wanted, Ok, E);
            if not Ok then
               return;
            end if;
            Ops.Finite (Wanted - Current, Ok, E);
            if not Ok then
               return;
            end if;
            Residual := Real'Max (Residual, abs (Wanted - Current));
            for K in 0 .. N - 1 loop
               Work (F + N + K) :=
                 Work (F + N + K) + Wanted * Ops.Sin (Real (K + 1) * Theta);
               Ops.Finite (Work (F + N + K), Ok, E);
               if not Ok then
                  return;
               end if;
            end loop;
         end loop;
         if Residual <= Iteration (1) then
            Coefficients
              (Aspect_Ratio, Work (F .. F + N - 1), 1, Result, Ok, E);
            return;
         end if;
         Factor := 2.0 / Real (N + 1);
         for K in 0 .. N - 1 loop
            Work (F + K) :=
              Work (F + K)
              + Iteration (0) * (Factor * Work (F + N + K) - Work (F + K));
            Ops.Finite (Work (F + K), Ok, E);
            if not Ok then
               return;
            end if;
         end loop;
      end loop;
      Ok := False;
      E := (Kind => Not_Converged, Steps => Max_Steps);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Lifting_Line_Nonlinear;
   function Sub (A, B : Triple) return Triple
   is ([A (0) - B (0), A (1) - B (1), A (2) - B (2)]);
   function Cross (A, B : Triple) return Triple
   is ([A (1) * B (2) - A (2) * B (1),
        A (2) * B (0) - A (0) * B (2),
        A (0) * B (1) - A (1) * B (0)]);
   function Dot (A, B : Triple) return Real
   is (A (0) * B (0) + A (1) * B (1) + A (2) * B (2));
   function Unit (A : Triple) return Triple is
      Norm : constant Real := Ops.Hypot (Ops.Hypot (A (0), A (1)), A (2));
   begin
      return [A (0) / Norm, A (1) / Norm, A (2) / Norm];
   end Unit;
   function Leg (R : Triple) return Triple is
      C : constant Triple := Cross ([1.0, 0.0, 0.0], R);
      K : constant Real := (1.0 + Unit (R) (0)) / (4.0 * Pi_R * Dot (C, C));
   begin
      return [C (0) * K, C (1) * K, C (2) * K];
   end Leg;
   function Horseshoe (P, A, B : Triple) return Triple is
      R1 : constant Triple := Sub (P, A);
      R2 : constant Triple := Sub (P, B);
      C  : constant Triple := Cross (A => R1, B => R2);
      K  : constant Real :=
        Dot (Sub (A => B, B => A), Sub (Unit (R1), Unit (R2)))
        / (4.0 * Pi_R * Dot (C, C));
      La : constant Triple := Leg (R1);
      Lb : constant Triple := Leg (R2);
   begin
      return
        [C (0) * K - La (0) + Lb (0),
         C (1) * K - La (1) + Lb (1),
         C (2) * K - La (2) + Lb (2)];
   end Horseshoe;
   procedure Check_Lattice
     (Ar, Taper, Sweep, Alpha : Real;
      Strips, Rows            : Integer;
      Options                 : Vlm_Options;
      Work_Length             : Natural;
      Ok                      : out Boolean;
      E                       : out Error) is
   begin
      Ops.Check_Positive ("aspect_ratio", Ar, Ok, E);
      if Ok then
         Ops.Check_In ("taper", Taper, 0.0, 10.0, Ok, E);
      end if;
      if Ok then
         Ops.Check_In ("sweep", Sweep, -1.4, 1.4, Ok, E);
      end if;
      if Ok then
         Ops.Check_Finite ("alpha", Alpha, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      if Strips not in 2 .. 100 or else Strips mod 2 /= 0 then
         Ok := False;
         E := Invalid ("strips", "must be even and in 2..=100");
         return;
      end if;
      if Rows not in 1 .. 8 or else Strips * Rows > 200 then
         Ok := False;
         E := Invalid ("rows", "must be in 1..=8 with strips*rows <= 200");
         return;
      end if;
      Ops.Check_In ("dihedral", Options.Dihedral, -1.2, 1.2, Ok, E);
      if not Ok then
         return;
      end if;
      if Options.Slope_Count /= 0 and Options.Slope_Count /= Strips * Rows then
         Ok := False;
         E := Invalid ("camber_slope", "must be empty or strips*rows long");
         return;
      end if;
      for S of Options.Camber_Slope loop
         Ops.Check_In ("camber_slope", S, -1.0, 1.0, Ok, E);
         if not Ok then
            return;
         end if;
      end loop;
      for R of Options.Moment_Ref loop
         Ops.Check_Finite ("moment_ref", R, Ok, E);
         if not Ok then
            return;
         end if;
      end loop;
      if Work_Length < Strips * Rows * (Strips * Rows + 1) then
         Ok := False;
         E := Invalid ("work", "must hold N*(N+1) values");
      end if;
   end Check_Lattice;
   procedure Vlm_General
     (Aspect_Ratio, Taper, Sweep, Alpha : Real;
      Strips, Rows                      : Integer;
      Work                              : in out Real_Array;
      Result                            : out Triple;
      Ok                                : out Boolean;
      E                                 : out Error;
      Options                           : Vlm_Options :=
        (Slope_Count => 0, others => <>))
   is
      function Edge (K : Natural) return Real
      is (if Options.Strip_Spacing = Cosine
          then -Ops.Cos (Pi_R * Real (K) / Real (Strips))
          else -1.0 + 2.0 * Real (K) / Real (Strips));
      function Centre (K : Natural) return Real
      is ((Edge (K) + Edge (K + 1)) / 2.0);
      function Point (Y, F : Real) return Triple is
         Cr : constant Real := 4.0 / Aspect_Ratio / (1.0 + Taper);
         Ch : constant Real := Cr * (1.0 - (1.0 - Taper) * abs Y);
      begin
         return
           [abs Y * Ops.Sin (Sweep) / Ops.Cos (Sweep) + Ch * F,
            Y,
            abs Y * Ops.Sin (Options.Dihedral) / Ops.Cos (Options.Dihedral)];
      end Point;
      procedure Bound (K, R : Natural; A, B : out Triple) is
         F : constant Real := (Real (R) + 0.25) / Real (Rows);
      begin
         A := Point (Edge (K), F);
         B := Point (Edge (K + 1), F);
      end Bound;
      function Gamma (K : Natural) return Real is
         G : Real := 0.0;
      begin
         for R in 0 .. Rows - 1 loop
            G :=
              G
              + Work
                  (Work'First
                   + (K * Rows + R) * (Strips * Rows + 1)
                   + Strips * Rows);
         end loop;
         return G;
      end Gamma;
      function Line (Y, Z, Ya, Za : Real) return Pair is
         Dy : constant Real := Y - Ya;
         Dz : constant Real := Z - Za;
         F  : constant Real := 2.0 * Pi_R * (Dy * Dy + Dz * Dz);
      begin
         return [-Dz / F, Dy / F];
      end Line;
      N                               : Natural;
      A, B, P, Ma, Mb, Normal, Fv     : Triple;
      La, Lb, U                       : Pair;
      Yc, S, D, G, Rx, Rz, Area, Cref : Real;
      Lift, My, Cdi                   : Real := 0.0;
   begin
      Result := [others => 0.0];
      Check_Lattice
        (Aspect_Ratio,
         Taper,
         Sweep,
         Alpha,
         Strips,
         Rows,
         Options,
         Work'Length,
         Ok,
         E);
      if not Ok then
         return;
      end if;
      N := Strips * Rows;
      for I in 0 .. N - 1 loop
         Yc := Centre (I / Rows);
         P := Point (Yc, (Real (I mod Rows) + 0.75) / Real (Rows));
         S :=
           (if Options.Slope_Count = 0
            then 0.0
            else Options.Camber_Slope (I + 1));
         D := Ops.Sin (Options.Dihedral) / Ops.Cos (Options.Dihedral);
         if Yc < 0.0 then
            D := -D;
         end if;
         Normal := [-S, -D, 1.0];
         for J in 0 .. N - 1 loop
            Bound (J / Rows, J mod Rows, A, B);
            Work (Work'First + I * (N + 1) + J) :=
              Dot (Normal, Horseshoe (P, A, B));
         end loop;
         Work (Work'First + I * (N + 1) + N) :=
           -Dot (Normal, [Ops.Cos (Alpha), 0.0, Ops.Sin (Alpha)]);
      end loop;
      Lin.Solve_Dense
        (Work (Work'First .. Work'First + N * (N + 1) - 1), N, Ok, E);
      if not Ok then
         return;
      end if;
      for J in 0 .. N - 1 loop
         G := Work (Work'First + J * (N + 1) + N);
         Bound (J / Rows, J mod Rows, A, B);
         Fv :=
           Cross
             ([Ops.Cos (Alpha), 0.0, Ops.Sin (Alpha)], Sub (A => B, B => A));
         Rx := (A (0) + B (0)) / 2.0 - Options.Moment_Ref (0);
         Rz := (A (2) + B (2)) / 2.0 - Options.Moment_Ref (1);
         Lift := Lift + G * (B (1) - A (1));
         My := My + G * (Rz * Fv (0) - Rx * Fv (2));
      end loop;
      for I in 0 .. Strips - 1 loop
         P := Point (Centre (I), 0.0);
         Bound (I, 0, A, B);
         U := [others => 0.0];
         for M in 0 .. Strips - 1 loop
            Bound (M, 0, Ma, Mb);
            La := Line (P (1), P (2), Ma (1), Ma (2));
            Lb := Line (P (1), P (2), Mb (1), Mb (2));
            G := Gamma (M);
            U :=
              [U (0) + G * (Lb (0) - La (0)), U (1) + G * (Lb (1) - La (1))];
         end loop;
         Cdi :=
           Cdi
           + Gamma (I) * (U (0) * (B (2) - A (2)) - U (1) * (B (1) - A (1)));
      end loop;
      Area := 4.0 / Aspect_Ratio;
      Cref := Area / 2.0;
      Result := [2.0 * Lift / Area, Cdi / Area, 2.0 * My / (Area * Cref)];
      for V of Result loop
         Ops.Finite (V, Ok, E);
         if not Ok then
            return;
         end if;
      end loop;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Vlm_General;
end Ricemath_Aero_Basic.General;
