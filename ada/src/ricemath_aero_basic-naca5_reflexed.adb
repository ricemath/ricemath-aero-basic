with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Multi;
with Ricemath_Aero_Basic.Naca4;

package body Ricemath_Aero_Basic.Naca5_Reflexed
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package N4 is new Ricemath_Aero_Basic.Naca4 (Real);
   package Mu is new Ricemath_Aero_Basic.Multi (Unc);
   package Cst is new Ricemath_Aero_Basic.Constants (Long_Float);
   use type Mu.Dual;

   procedure Naca5_Reflex_Constants
     (Designation : Integer;
      Result      : out Triple;
      Ok          : out Boolean;
      E           : out Error)
   is
      P, M, K1 : Long_Float;
   begin
      Result := [others => 0.0];
      Ok := True;
      case Designation is
         when 221    =>
            P := 0.10;
            M := 0.1300;
            K1 := 51.99;

         when 231    =>
            P := 0.15;
            M := 0.2170;
            K1 := 15.793;

         when 241    =>
            P := 0.20;
            M := 318.0 / 1000.0;
            K1 := 6.520;

         when 251    =>
            P := 0.25;
            M := 0.4410;
            K1 := 3.191;

         when others =>
            Ok := False;
            E := Invalid ("designation", "must be one of 221, 231, 241, 251");
            return;
      end case;
      Result :=
        [Real (M),
         Real (K1),
         Real
           ((3.0 * (M - P) * (M - P) - M * M * M)
            / ((1.0 - M) * (1.0 - M) * (1.0 - M)))];
   end Naca5_Reflex_Constants;

   procedure Naca5_Reflex_Camber
     (Designation : Integer;
      Design_Cl   : Real;
      X           : Real;
      Result      : out Pair;
      Ok          : out Boolean;
      E           : out Error)
   is
      C : Triple;
   begin
      Result := [0.0, 0.0];
      Naca5_Reflex_Constants (Designation, C, Ok, E);
      if Ok then
         Ops.Check_Positive ("design_cl", Design_Cl, Ok, E);
      end if;
      if Ok and then Design_Cl > 2.0 then
         Ok := False;
         E := Invalid ("design_cl", "must be in (0, 2]");
      end if;
      if Ok then
         Ops.Check_In ("x", X, 0.0, 1.0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         M      : constant Real := C (0);
         K1     : constant Real := C (1) * (Design_Cl / 0.3);
         Ratio  : constant Real := C (2);
         A      : constant Real := X - M;
         Om     : constant Real := 1.0 - M;
         Common : constant Real := Ratio * Om * Om * Om + M * M * M;
         Cube   : constant Real :=
           (if X < M then A * A * A else Ratio * (A * A * A));
         Sq     : constant Real := (if X < M then A * A else Ratio * (A * A));
      begin
         Result :=
           [K1 / 6.0 * (Cube - Common * X + M * M * M),
            K1 / 6.0 * (3.0 * Sq - Common)];
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Naca5_Reflex_Camber;

   procedure Naca5_Reflex_Surface
     (Designation : Integer;
      Design_Cl   : Real;
      T           : Real;
      X           : Real;
      Edge        : Trailing_Edge;
      Result      : out Quad;
      Ok          : out Boolean;
      E           : out Error)
   is
      Mean : Pair;
   begin
      Result := [others => 0.0];
      Naca5_Reflex_Camber (Designation, Design_Cl, X, Mean, Ok, E);
      if Ok then
         Ops.Check_Positive ("t", T, Ok, E);
      end if;
      if Ok and then T > 1.0 then
         Ok := False;
         E := Invalid ("t", "must be at most 1");
      end if;
      if not Ok then
         return;
      end if;
      declare
         Yt : constant Real := N4.Thickness (T, X, Edge);
         H  : constant Real := Ops.Hypot (1.0, Mean (1));
         A  : constant Real := Yt * Mean (1) / H;
         B  : constant Real := Yt / H;
      begin
         Result := [X - A, Mean (0) + B, X + A, Mean (0) - B];
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Naca5_Reflex_Surface;

   --  The measured forms (src/naca5_reflexed/uncertain_forms.rs).
   subtype Dual is Mu.Dual;
   type Dual_Pair is array (0 .. 1) of Dual;
   type Dual_Quad is array (0 .. 3) of Dual;

   Cl_Table : constant Long_Float := 0.3;

   --  [yc, slope] on one side of the seam x = m.
   function Side_D
     (Below : Boolean; K1s, X : Dual; M, Ratio : Long_Float) return Dual_Pair
   is
      Om     : constant Long_Float := 1.0 - M;
      Common : constant Long_Float := Ratio * Om * Om * Om + M * M * M;
      Aa     : constant Dual := X - Mu.Cn (M);
      Cube   : constant Dual :=
        (if Below then Aa * Aa * Aa else Aa * Aa * Aa * Ratio);
      Sq     : constant Dual := (if Below then Aa * Aa else Aa * Aa * Ratio);
      K      : constant Dual := K1s * (1.0 / 6.0);
   begin
      return
        [K * (Cube - X * Common + Mu.Cn (M * M * M)),
         K * (Sq * 3.0 - Mu.Cn (Common))];
   end Side_D;

   --  The half thickness with slopes (Long_Float, as the plain one).
   function Thick_D (T, X : Dual; A4 : Long_Float) return Dual is
      Rt   : constant Dual :=
        (if X.V = 0.0
         then (0.0, [for K in Mu.Slot => X.G (K) * Mu.Big])
         else Mu.Root (X));
      Poly : constant Dual :=
        X
        * (Mu.Cn (-0.1260)
           + X * (Mu.Cn (-0.3516) + X * (Mu.Cn (0.2843) + X * A4)));
   begin
      return (T * (Rt * 0.2969 + Poly)) * 5.0;
   end Thick_D;

   function Surf_D (Yt, Yc, Sl, X : Dual) return Dual_Quad is
      H  : constant Dual := Mu.Root (Mu.Cn (1.0) + Sl * Sl);
      Aa : constant Dual := Yt * Sl / H;
      Bb : constant Dual := Yt / H;
   begin
      return [X - Aa, Yc + Bb, X + Aa, Yc - Bb];
   end Surf_D;

   procedure Naca5_Reflex_Camber
     (Designation : Integer;
      Design_Cl   : Measured;
      X           : Measured;
      Corr        : Correlation_Matrix;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error)
   is
      Inp : constant Mu.Inputs :=
        (Count   => 2,
         Names   =>
           [Mu.Pad ("design_cl"), Mu.Pad ("x"), others => Mu.Pad ("")],
         Values  =>
           [Long_Float (Design_Cl.Value), Long_Float (X.Value), 0.0, 0.0],
         Sds     =>
           [Long_Float (Design_Cl.Std_Dev), Long_Float (X.Std_Dev), 0.0, 0.0],
         Lo      => [0.0, 0.0, 0.0, 0.0],
         Hi      => [2.0, 1.0, 0.0, 0.0],
         Lo_Open => [True, others => False]);
      Pl  : Pair;
      C   : Triple;
      Any : Boolean := False;
   begin
      if Result'Length /= 2 then
         raise Constraint_Error with "Result must have two outputs";
      end if;
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Naca5_Reflex_Camber (Designation, Design_Cl.Value, X.Value, Pl, Ok, E);
      if not Ok then
         return;
      end if;
      Naca5_Reflex_Constants (Designation, C, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         M     : constant Long_Float := Long_Float (C (0));
         K1    : constant Long_Float := Long_Float (C (1));
         Ratio : constant Long_Float := Long_Float (C (2));
         K1s   : constant Dual := Mu.Var (Inp.Values (1), 1) * (K1 / Cl_Table);
         Dx    : constant Dual := Mu.Var (Inp.Values (2), 2);
         Below : constant Boolean := Inp.Values (2) < M;
         Nom   : constant Dual_Pair := Side_D (Below, K1s, Dx, M, Ratio);
         Oth   : constant Dual_Pair := Side_D (not Below, K1s, Dx, M, Ratio);
         S_N   : constant Dual_Pair :=
           Side_D (Below, K1s, Mu.Cn (M), M, Ratio);
         S_O   : constant Dual_Pair :=
           Side_D (not Below, K1s, Mu.Cn (M), M, Ratio);
         Av    : Boolean;
      begin
         for K in 0 .. 1 loop
            Mu.Output
              (Pl (K),
               Mu.Clean (Nom (K).G),
               Mu.Clean (Oth (K).G),
               S_N (K).V,
               S_O (K).V,
               True,
               Inp.Values (2) - M,
               [0.0, 1.0, 0.0, 0.0],
               "x",
               "jump at the seam x = m",
               Inp,
               Corr,
               Result (Result'First + K),
               Av);
            Any := Any or else Av;
         end loop;
      end;
      if not Any then
         raise Unc.Unavailable_Output with "no output is available";
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Naca5_Reflex_Camber;

   procedure Naca5_Reflex_Camber
     (Designation : Integer;
      Design_Cl   : Measured;
      X           : Measured;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error) is
   begin
      Naca5_Reflex_Camber
        (Designation, Design_Cl, X, Unc.Identity (2), Result, Ok, E);
   end Naca5_Reflex_Camber;

   procedure Naca5_Reflex_Surface
     (Designation : Integer;
      Design_Cl   : Measured;
      T           : Measured;
      X           : Measured;
      Edge        : Trailing_Edge;
      Corr        : Correlation_Matrix;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error)
   is
      Inp : constant Mu.Inputs :=
        (Count   => 3,
         Names   =>
           [Mu.Pad ("design_cl"), Mu.Pad ("t"), Mu.Pad ("x"), Mu.Pad ("")],
         Values  =>
           [Long_Float (Design_Cl.Value),
            Long_Float (T.Value),
            Long_Float (X.Value),
            0.0],
         Sds     =>
           [Long_Float (Design_Cl.Std_Dev),
            Long_Float (T.Std_Dev),
            Long_Float (X.Std_Dev),
            0.0],
         Lo      => [0.0, 0.0, 0.0, 0.0],
         Hi      => [2.0, 1.0, 1.0, 0.0],
         Lo_Open => [True, True, False, False]);
      Pl  : Quad;
      C   : Triple;
      Any : Boolean := False;
   begin
      if Result'Length /= 4 then
         raise Constraint_Error with "Result must have four outputs";
      end if;
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Naca5_Reflex_Surface
        (Designation, Design_Cl.Value, T.Value, X.Value, Edge, Pl, Ok, E);
      if not Ok then
         return;
      end if;
      Naca5_Reflex_Constants (Designation, C, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         A4    : constant Long_Float := Cst.A4 (Edge);
         M     : constant Long_Float := Long_Float (C (0));
         K1    : constant Long_Float := Long_Float (C (1));
         Ratio : constant Long_Float := Long_Float (C (2));
         K1s   : constant Dual := Mu.Var (Inp.Values (1), 1) * (K1 / Cl_Table);
         Dt    : constant Dual := Mu.Var (Inp.Values (2), 2);
         Dx    : constant Dual := Mu.Var (Inp.Values (3), 3);
         Yt    : constant Dual := Thick_D (Dt, Dx, A4);
         Yt_At : constant Dual := Thick_D (Dt, Mu.Cn (M), A4);
         Below : constant Boolean := Inp.Values (3) < M;
         Ln    : constant Dual_Pair := Side_D (Below, K1s, Dx, M, Ratio);
         Lo    : constant Dual_Pair := Side_D (not Below, K1s, Dx, M, Ratio);
         An    : constant Dual_Pair :=
           Side_D (Below, K1s, Mu.Cn (M), M, Ratio);
         Ao    : constant Dual_Pair :=
           Side_D (not Below, K1s, Mu.Cn (M), M, Ratio);
         Nom   : constant Dual_Quad := Surf_D (Yt, Ln (0), Ln (1), Dx);
         Oth   : constant Dual_Quad := Surf_D (Yt, Lo (0), Lo (1), Dx);
         S_N   : constant Dual_Quad :=
           Surf_D (Yt_At, An (0), An (1), Mu.Cn (M));
         S_O   : constant Dual_Quad :=
           Surf_D (Yt_At, Ao (0), Ao (1), Mu.Cn (M));
         Av    : Boolean;
      begin
         for K in 0 .. 3 loop
            Mu.Output
              (Pl (K),
               Mu.Clean (Nom (K).G),
               Mu.Clean (Oth (K).G),
               S_N (K).V,
               S_O (K).V,
               True,
               Inp.Values (3) - M,
               [0.0, 0.0, 1.0, 0.0],
               "x",
               "jump at the seam x = m",
               Inp,
               Corr,
               Result (Result'First + K),
               Av);
            Any := Any or else Av;
         end loop;
      end;
      if not Any then
         raise Unc.Unavailable_Output with "no output is available";
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Naca5_Reflex_Surface;

   procedure Naca5_Reflex_Surface
     (Designation : Integer;
      Design_Cl   : Measured;
      T           : Measured;
      X           : Measured;
      Edge        : Trailing_Edge;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error) is
   begin
      Naca5_Reflex_Surface
        (Designation, Design_Cl, T, X, Edge, Unc.Identity (3), Result, Ok, E);
   end Naca5_Reflex_Surface;
end Ricemath_Aero_Basic.Naca5_Reflexed;
