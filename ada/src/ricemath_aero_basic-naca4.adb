with Ada.Numerics.Long_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Naca4
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Cst is new Ricemath_Aero_Basic.Constants (Long_Float);

   procedure Check_Mp (M, P : Real; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_In ("m", M, 0.0, 0.5, Ok, E);
      if Ok then
         Ops.Check_In ("p", P, 0.0, 1.0, Ok, E);
      end if;
      if Ok and then (P >= 1.0 or else (M > 0.0 and then P <= 0.0)) then
         Ok := False;
         E := Invalid ("p", "must be in (0, 1) when m > 0, and below 1");
      end if;
   end Check_Mp;

   --  The thickness is evaluated in Long_Float, as in Rust.
   function Thickness (T, X : Real; Edge : Trailing_Edge) return Real is
      Tt : constant Long_Float := Long_Float (T);
      Xx : constant Long_Float := Long_Float (X);
      A4 : constant Long_Float := Cst.A4 (Edge);
   begin
      return
        Real
          (5.0
           * Tt
           * (0.2969
              * Ada.Numerics.Long_Elementary_Functions.Sqrt (Xx)
              + Xx * (-0.1260 + Xx * (-0.3516 + Xx * (0.2843 + Xx * A4)))));
   end Thickness;

   --  Camber: [yc, slope].
   procedure Camber (M, P, X : Real; Yc, Slope : out Real) is
   begin
      if M <= 0.0 then
         Yc := 0.0;
         Slope := 0.0;
      elsif X < P then
         declare
            C : constant Real := M / (P * P);
         begin
            Yc := C * (X * ((P + P) - X));
            Slope := (C + C) * (P - X);
         end;
      else
         declare
            Q : constant Real := 1.0 - P;
            C : constant Real := M / (Q * Q);
         begin
            Yc := C * ((1.0 - X) * (Q + (X - P)));
            Slope := (C + C) * (P - X);
         end;
      end if;
   end Camber;

   procedure Surface
     (M, P, T, X : Real;
      Edge       : Trailing_Edge;
      Result     : out Quad;
      Ok         : out Boolean;
      E          : out Error)
   is
      Yc, Slope : Real;
   begin
      Result := [others => 0.0];
      Check_Mp (M, P, Ok, E);
      if Ok then
         Ops.Check_Positive ("t", T, Ok, E);
      end if;
      if Ok and then T > 1.0 then
         Ok := False;
         E := Invalid ("t", "must be at most 1");
      end if;
      if Ok then
         Ops.Check_In ("x", X, 0.0, 1.0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      Camber (M, P, X, Yc, Slope);
      Ops.Finite (Yc, Ok, E);
      if Ok then
         Ops.Finite (Slope, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         Yt : constant Real := Thickness (T, X, Edge);
         H  : constant Real := Ops.Hypot (1.0, Slope);
         A  : constant Real := Yt * Slope / H;
         B  : constant Real := Yt / H;
      begin
         Result := [X - A, Yc + B, X + A, Yc - B];
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Surface;

   --  Measured overload of Thickness; the derivatives are written in Ada.
   procedure Thickness
     (T, X   : Measured;
      Edge   : Trailing_Edge;
      Corr   : Correlation_Matrix;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error)
   is
      S    : constant Unc.Real_Array := [T.Std_Dev, X.Std_Dev];
      Tt   : constant Long_Float := Long_Float (T.Value);
      Xx   : constant Long_Float := Long_Float (X.Value);
      A4   : constant Long_Float := Cst.A4 (Edge);
      G    : Unc.Real_Array (1 .. 2);
      Y    : Real;
      Poly : Long_Float;
      Dpol : Long_Float;
      Root : Long_Float;
   begin
      Result := (Inputs => 2, others => <>);
      Unc.Check_Std_Devs (S, Ok, E);
      if not Ok then
         return;
      end if;
      Unc.Check_Corr (Corr, 2, Ok, E);
      if not Ok then
         return;
      end if;
      Ops.Check_Positive ("t", T.Value, Ok, E);
      if Ok and then T.Value > 1.0 then
         Ok := False;
         E := Invalid ("t", "must be in (0, 1]");
      end if;
      if Ok then
         Ops.Check_In ("x", X.Value, 0.0, 1.0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      Y := Thickness (T.Value, X.Value, Edge);
      Root := Ada.Numerics.Long_Elementary_Functions.Sqrt (Xx);
      Poly := Xx * (-0.1260 + Xx * (-0.3516 + Xx * (0.2843 + Xx * A4)));
      Dpol := -0.1260 + Xx * (-0.7032 + Xx * (0.8529 + Xx * 4.0 * A4));
      G (1) := Real (5.0 * (0.2969 * Root + Poly));
      if X.Value <= 0.0 then
         Result.Note := Unc.Gone ("slope in x is infinite at x = 0");
         raise Unc.Unavailable_Output with "slope in x is infinite at x = 0";
      end if;
      G (2) := Real (5.0 * Tt * (0.2969 / (2.0 * Root) + Dpol));
      Ops.Finite (G (2), Ok, E);
      if not Ok then
         return;
      end if;
      Result :=
        (Inputs   => 2,
         Value    => Y,
         Std_Dev  => Unc.Deviation (G, S, Corr),
         Gradient => G,
         Note     => <>);
      if Unc.Near_Limit_Of (T.Value, T.Std_Dev, 0.0, 1.0) then
         Result.Note := Unc.Near ("t");
      elsif Unc.Near_Limit_Of (X.Value, X.Std_Dev, 0.0, 1.0) then
         Result.Note := Unc.Near ("x");
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Thickness;

   procedure Thickness
     (T, X   : Measured;
      Edge   : Trailing_Edge;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error) is
   begin
      Thickness (T, X, Edge, Unc.Identity (2), Result, Ok, E);
   end Thickness;

   --  Forward-mode numbers with four partial derivatives (m, p, t, x), in
   --  Long_Float as the Rust core does.
   subtype Slot is Positive range 1 .. 4;
   type Slopes is array (Slot) of Long_Float;
   type Dual is record
      V : Long_Float;
      G : Slopes;
   end record;
   type Dual_Row is array (Slot) of Dual;

   Big : constant Long_Float := 1.0E300;  --  slope stand-in at x = 0

   function Cn (V : Long_Float) return Dual
   is (V, [others => 0.0]);
   function Var (V : Long_Float; I : Slot) return Dual
   is (V, [for K in Slot => (if K = I then 1.0 else 0.0)]);
   function "+" (A, B : Dual) return Dual
   is (A.V + B.V, [for K in Slot => A.G (K) + B.G (K)]);
   function "-" (A, B : Dual) return Dual
   is (A.V - B.V, [for K in Slot => A.G (K) - B.G (K)]);
   function "*" (A, B : Dual) return Dual
   is (A.V * B.V, [for K in Slot => A.G (K) * B.V + A.V * B.G (K)]);
   function "/" (A, B : Dual) return Dual is
      Q : constant Long_Float := A.V / B.V;
   begin
      return (Q, [for K in Slot => (A.G (K) - Q * B.G (K)) / B.V]);
   end "/";
   function Root (A : Dual) return Dual is
      R : constant Long_Float :=
        Ada.Numerics.Long_Elementary_Functions.Sqrt (A.V);
   begin
      return (R, [for K in Slot => A.G (K) / (2.0 * R)]);
   end Root;

   type Four is array (1 .. 4) of Dual;

   --  The surface from the plain formulas on one side of the seam.
   function Surf_Side
     (Below : Boolean; D : Dual_Row; A4 : Long_Float) return Four
   is
      One      : constant Dual := Cn (1.0);
      M        : Dual renames D (1);
      P        : Dual renames D (2);
      T        : Dual renames D (3);
      X        : Dual renames D (4);
      Yc, Sl   : Dual;
      Rt, Poly : Dual;
   begin
      if Below then
         declare
            C : constant Dual := M / (P * P);
         begin
            Yc := C * (X * ((P + P) - X));
            Sl := (C + C) * (P - X);
         end;
      else
         declare
            Q : constant Dual := One - P;
            C : constant Dual := M / (Q * Q);
         begin
            Yc := C * ((One - X) * (Q + (X - P)));
            Sl := (C + C) * (P - X);
         end;
      end if;
      if X.V = 0.0 then
         Rt := (0.0, [for K in Slot => X.G (K) * Big]);
      else
         Rt := Root (X);
      end if;
      Poly :=
        X
        * (Cn (-0.1260)
           + X * (Cn (-0.3516) + X * (Cn (0.2843) + X * Cn (A4))));
      declare
         Yt : constant Dual := (T * (Rt * Cn (0.2969) + Poly)) * Cn (5.0);
         H  : constant Dual := Root (One + Sl * Sl);
         Aa : constant Dual := Yt * Sl / H;
         Bb : constant Dual := Yt / H;
      begin
         return [X - Aa, Yc + Bb, X + Aa, Yc - Bb];
      end;
   end Surf_Side;

   --  The deviation of one gradient; an input with no deviation adds none.
   function Dev (G, S : Slopes; C : Correlation_Matrix) return Long_Float is
      V : Long_Float := 0.0;
      A : Long_Float;
      B : Long_Float;
   begin
      for I in Slot loop
         for J in Slot loop
            if S (I) > 0.0 and then S (J) > 0.0 then
               A := G (I) * S (I);
               B := G (J) * S (J);
               V :=
                 V
                 + A
                   * B
                   * Long_Float (C (C'First (1) + I - 1, C'First (2) + J - 1));
            end if;
         end loop;
      end loop;
      return
        Ada.Numerics.Long_Elementary_Functions.Sqrt (Long_Float'Max (V, 0.0));
   end Dev;

   procedure Surface
     (M, P, T, X : Measured;
      Edge       : Trailing_Edge;
      Corr       : Correlation_Matrix;
      Result     : out Unc.Result_List;
      Ok         : out Boolean;
      E          : out Error)
   is
      Sd     : constant Unc.Real_Array :=
        [M.Std_Dev, P.Std_Dev, T.Std_Dev, X.Std_Dev];
      Names  : constant array (Slot) of Character := "mptx";
      Lo     : constant array (Slot) of Real := [0.0, 0.0, 0.0, 0.0];
      Hi     : constant array (Slot) of Real := [0.5, 1.0, 1.0, 1.0];
      Ins    : constant array (Slot) of Real :=
        [M.Value, P.Value, T.Value, X.Value];
      Q      : Quad;
      A4     : constant Long_Float := Cst.A4 (Edge);
      S      : Slopes;
      Dd     : Dual_Row;
      At_P   : Dual_Row;
      Below  : constant Boolean := X.Value < P.Value;
      Nom    : Four;
      Oth    : Four;
      Seam   : Four;
      Seam_O : Four;
      Near   : Boolean := False;
      Any    : Boolean := False;
      Warn   : Character := ' ';
      Dist   : constant Long_Float := Long_Float (X.Value - P.Value);
      Seam_G : constant Slopes := [0.0, -1.0, 0.0, 1.0];
      Sd_S   : Long_Float;
   begin
      if Result'Length /= 4 then
         raise Constraint_Error with "Result must have four outputs";
      end if;
      Unc.Check_Std_Devs (Sd, Ok, E);
      if Ok then
         Unc.Check_Corr (Corr, 4, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      Surface (M.Value, P.Value, T.Value, X.Value, Edge, Q, Ok, E);
      if not Ok then
         return;
      end if;
      for K in Slot loop
         S (K) := Long_Float (Sd (K));
         Dd (K) := Var (Long_Float (Ins (K)), K);
      end loop;
      At_P := Dd;
      At_P (4) := Var (Long_Float (P.Value), 2);
      Nom := Surf_Side (Below, Dd, A4);
      Oth := Surf_Side (not Below, Dd, A4);
      Seam := Surf_Side (Below, At_P, A4);
      Seam_O := Surf_Side (not Below, At_P, A4);
      Sd_S := Dev (Seam_G, S, Corr);
      Near := Sd_S > 0.0 and then abs Dist <= 2.0 * Sd_S;
      for K in Slot loop
         if Unc.Near_Limit_Of (Ins (K), Sd (K), Lo (K), Hi (K)) then
            Warn := Names (K);
            exit;
         end if;
      end loop;
      for K in 1 .. 4 loop
         declare
            R    : Unc.Measured_Result renames Result (Result'First + K - 1);
            G    : Slopes := Nom (K).G;
            Ua   : constant Long_Float := Dev (Nom (K).G, S, Corr);
            Ub   : constant Long_Float := Dev (Oth (K).G, S, Corr);
            U    : constant Long_Float := Long_Float'Max (Ua, Ub);
            Step : constant Long_Float := abs (Seam (K).V - Seam_O (K).V);
            Gone : Boolean := False;
            Mark : Character := Warn;
         begin
            R := (Inputs => 4, others => <>);
            R.Value := Q (K - 1);
            if Near then
               if Step
                 > 0.01
                   * U
                   + 1.0E-12
                     * Long_Float'Max (abs Seam (K).V, abs Seam_O (K).V)
               then
                  Gone := True;
               else
                  if U > 0.0 then
                     if Ub > Ua then
                        G := Oth (K).G;
                     end if;
                     for J in Slot loop
                        G (J) := G (J) * ((U + Step) / U);
                     end loop;
                  end if;
                  Mark := 'x';
               end if;
            end if;
            if Gone then
               R.Value := 0.0;
               R.Note := Unc.Gone ("jump at the seam x = p");
            else
               begin
                  declare
                     Dv : constant Long_Float := Dev (G, S, Corr);
                  begin
                     if not (Dv <= Long_Float'Last) then
                        raise Constraint_Error;  --  infinite or not a number

                     end if;
                     R.Std_Dev := Real (Dv);
                  end;
                  for J in Slot loop
                     R.Gradient (J) := Real (G (J));
                  end loop;
                  Any := True;
                  if Mark /= ' ' then
                     R.Note := Unc.Near ([1 => Mark]);
                  end if;
               exception
                  when Constraint_Error =>
                     R.Value := 0.0;
                     R.Gradient := [others => 0.0];
                     R.Note := Unc.Gone ("slope in x is infinite at x = 0");
               end;
            end if;
         end;
      end loop;
      if not Any then
         raise Unc.Unavailable_Output with "no output is available";
      end if;
   end Surface;

   procedure Surface
     (M, P, T, X : Measured;
      Edge       : Trailing_Edge;
      Result     : out Unc.Result_List;
      Ok         : out Boolean;
      E          : out Error) is
   begin
      Surface (M, P, T, X, Edge, Unc.Identity (4), Result, Ok, E);
   end Surface;

   --  Camber of one side of the seam x = p (plain formulas, Dual numbers).
   type Two is array (1 .. 2) of Dual;

   function Cam_Side (Below : Boolean; D : Dual_Row) return Two is
      One : constant Dual := Cn (1.0);
      M   : Dual renames D (1);
      P   : Dual renames D (2);
      X   : Dual renames D (4);
   begin
      if Below then
         declare
            C : constant Dual := M / (P * P);
         begin
            return [C * (X * ((P + P) - X)), (C + C) * (P - X)];
         end;
      else
         declare
            Q : constant Dual := One - P;
            C : constant Dual := M / (Q * Q);
         begin
            return [C * ((One - X) * (Q + (X - P))), (C + C) * (P - X)];
         end;
      end if;
   end Cam_Side;

   procedure Camber
     (M, P, X : Measured;
      Corr    : Correlation_Matrix;
      Result  : out Unc.Result_List;
      Ok      : out Boolean;
      E       : out Error)
   is
      --  Slots: 1 = m, 2 = p, 4 = x (slot 3 is unused and has no deviation).
      Pos    : constant array (1 .. 3) of Slot := [1, 2, 4];
      Sd     : constant Unc.Real_Array :=
        [M.Std_Dev, P.Std_Dev, X.Std_Dev];
      Names  : constant array (1 .. 3) of Character := "mpx";
      Lo     : constant array (1 .. 3) of Real := [0.0, 0.0, 0.0];
      Hi     : constant array (1 .. 3) of Real := [0.5, 1.0, 1.0];
      Ins    : constant array (1 .. 3) of Real :=
        [M.Value, P.Value, X.Value];
      Full   : Correlation_Matrix (1 .. 4, 1 .. 4) := Unc.Identity (4);
      S      : Slopes := [others => 0.0];
      Dd     : Dual_Row := [others => Cn (0.0)];
      Below  : constant Boolean := X.Value < P.Value;
      Yc, Sl : Real;
      Nom    : Two;
      Oth    : Two;
      Warn   : Character := ' ';
      Dist   : constant Long_Float := Long_Float (X.Value - P.Value);
      Seam_G : constant Slopes := [0.0, -1.0, 0.0, 1.0];
      Sd_S   : Long_Float;
      Near   : Boolean;
      Any    : Boolean := False;
   begin
      if Result'Length /= 2 then
         raise Constraint_Error with "Result must have two outputs";
      end if;
      Unc.Check_Std_Devs (Sd, Ok, E);
      if Ok then
         Unc.Check_Corr (Corr, 3, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      Check_Mp (M.Value, P.Value, Ok, E);
      if Ok then
         Ops.Check_In ("x", X.Value, 0.0, 1.0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      Camber (M.Value, P.Value, X.Value, Yc, Sl);
      for A in 1 .. 3 loop
         S (Pos (A)) := Long_Float (Sd (A));
         Dd (Pos (A)) := Var (Long_Float (Ins (A)), Pos (A));
         for B in 1 .. 3 loop
            Full (Pos (A), Pos (B)) :=
              Corr (Corr'First (1) + A - 1, Corr'First (2) + B - 1);
         end loop;
      end loop;
      if M.Value <= 0.0 then
         --  No camber: both outputs are exactly 0 and have no seam.
         Nom := [Cn (0.0), Cn (0.0)];
         Oth := Nom;
         Oth := Nom;
         Sd_S := 0.0;
      else
         Nom := Cam_Side (Below, Dd);
         Oth := Cam_Side (not Below, Dd);
         Sd_S := Dev (Seam_G, S, Full);
      end if;
      Near := Sd_S > 0.0 and then abs Dist <= 2.0 * Sd_S;
      for A in 1 .. 3 loop
         if Unc.Near_Limit_Of (Ins (A), Sd (A), Lo (A), Hi (A)) then
            Warn := Names (A);
            exit;
         end if;
      end loop;
      for K in 1 .. 2 loop
         declare
            R  : Unc.Measured_Result renames Result (Result'First + K - 1);
            G  : Slopes := Nom (K).G;
            Ua : constant Long_Float := Dev (Nom (K).G, S, Full);
            Ub : constant Long_Float := Dev (Oth (K).G, S, Full);
            Mark : Character := Warn;
         begin
            R := (Inputs => 3, others => <>);
            R.Value := (if K = 1 then Yc else Sl);
            if Near then
               --  A corner: the value is continuous, take the larger slope.
               if Ub > Ua then
                  G := Oth (K).G;
               end if;
               Mark := 'x';
            end if;
            declare
               Dv : constant Long_Float := Dev (G, S, Full);
            begin
               if not (Dv <= Long_Float'Last) then
                  raise Constraint_Error;
               end if;
               R.Std_Dev := Real (Dv);
            end;
            for A in 1 .. 3 loop
               R.Gradient (A) := Real (G (Pos (A)));
            end loop;
            Any := True;
            if Mark /= ' ' then
               R.Note := Unc.Near ([1 => Mark]);
            end if;
         exception
            when Constraint_Error =>
               R.Value := 0.0;
               R.Gradient := [others => 0.0];
               R.Note := Unc.Gone ("slope is not finite");
         end;
      end loop;
      if not Any then
         raise Unc.Unavailable_Output with "no output is available";
      end if;
   end Camber;

   procedure Camber
     (M, P, X : Measured;
      Result  : out Unc.Result_List;
      Ok      : out Boolean;
      E       : out Error) is
   begin
      Camber (M, P, X, Unc.Identity (3), Result, Ok, E);
   end Camber;
end Ricemath_Aero_Basic.Naca4;
