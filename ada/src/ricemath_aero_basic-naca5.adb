with Ada.Numerics.Generic_Elementary_Functions;
with Ada.Numerics.Long_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Multi;
with Ricemath_Aero_Basic.Naca4;
with Ricemath_Aero_Basic.Solve;

package body Ricemath_Aero_Basic.Naca5
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Slv is new Ricemath_Aero_Basic.Solve (Real);
   package Fn is new Ada.Numerics.Generic_Elementary_Functions (Real);
   package Mu is new Ricemath_Aero_Basic.Multi (Unc);
   package N4 is new Ricemath_Aero_Basic.Naca4 (Real);
   package Cst is new Ricemath_Aero_Basic.Constants (Long_Float);
   use type Mu.Dual;

   procedure Check_Inputs
     (Design_Cl, P : Real; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_Positive ("design_cl", Design_Cl, Ok, E);
      if Ok and then Design_Cl > 2.0 then
         Ok := False;
         E := Invalid ("design_cl", "must be in (0, 2]");
      end if;
      if Ok then
         Ops.Check_In ("p", P, 0.05, 0.4, Ok, E);
      end if;
   end Check_Inputs;

   --  The integral I1 of the mean line, with the Rust operation order.
   function I1 (M : Real) return Real is
      S1 : constant Real := 2.0 * Fn.Sqrt (M * (1.0 - M));
      Cm : constant Real := 1.0 - (M + M);
      Tm : constant Real := Ops.Atan2 (S1, Cm);
      S2 : constant Real := Tm * 0.5 + S1 * Cm * 0.5;
      S3 : constant Real := S1 - S1 * S1 * S1 / 3.0;
      A  : constant Real := ((0.75 - 3.0 * M) + M * M * (3.0 - M)) * S1;
      B  : constant Real := (3.0 * M - 1.5) * S2;
   begin
      return (A + B + 0.75 * S3) / 6.0 + M * M * M * S1 / 6.0;
   end I1;

   procedure Constants_Of
     (Design_Cl, P : Real; Result : out Pair; Ok : out Boolean; E : out Error)
   is
      function Root (M : Real) return Real
      is (M * (1.0 - Fn.Sqrt (M / 3.0)) - P);
      procedure Find is new Slv.Bisect (Root);
      M : Real;
      Q : Real;
   begin
      Result := [0.0, 0.0];
      Find (P, 4.0 / 3.0, M, Ok, E);
      if Ok then
         Q := I1 (M);
         Result := [M, Design_Cl / (Q + Q)];
      end if;
   end Constants_Of;

   procedure Finish (Result : Pair; Ok : out Boolean; E : out Error) is
   begin
      Ok := True;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Finish;

   procedure Naca5_Constants
     (Design_Cl, P : Real; Result : out Pair; Ok : out Boolean; E : out Error)
   is
   begin
      Result := [0.0, 0.0];
      Check_Inputs (Design_Cl, P, Ok, E);
      if Ok then
         Constants_Of (Design_Cl, P, Result, Ok, E);
      end if;
      if Ok then
         Finish (Result, Ok, E);
      end if;
   end Naca5_Constants;

   procedure Naca5_Camber
     (Design_Cl, P, X : Real;
      Result          : out Pair;
      Ok              : out Boolean;
      E               : out Error)
   is
      C : Pair;
   begin
      Result := [0.0, 0.0];
      Check_Inputs (Design_Cl, P, Ok, E);
      if Ok then
         Ops.Check_In ("x", X, 0.0, 1.0, Ok, E);
      end if;
      if Ok then
         Constants_Of (Design_Cl, P, C, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         M : constant Real := C (0);
         K : constant Real := C (1);
      begin
         if X < M then
            declare
               Cc : constant Real := K / 6.0;
               D  : constant Real := M * M * (3.0 - M);
            begin
               Result :=
                 [Cc * (X * (X * (X - 3.0 * M) + D)),
                  Cc * (3.0 * X * (X - (M + M)) + D)];
            end;
         else
            declare
               Ee : constant Real := K * M * M * M / 6.0;
            begin
               Result := [Ee * (1.0 - X), -Ee];
            end;
         end if;
      end;
      Finish (Result, Ok, E);
   end Naca5_Camber;

   procedure Naca5_Surface
     (Design_Cl, P, T, X : Real;
      Edge               : Trailing_Edge;
      Result             : out Quad;
      Ok                 : out Boolean;
      E                  : out Error)
   is
      C : Pair;
   begin
      Result := [others => 0.0];
      Check_Inputs (Design_Cl, P, Ok, E);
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
      if Ok then
         Constants_Of (Design_Cl, P, C, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         Yt : constant Real := N4.Thickness (T, X, Edge);
         M  : constant Real := C (0);
         K  : constant Real := C (1);
         Yc : Real;
         Sl : Real;
      begin
         if X < M then
            declare
               Cc : constant Real := K / 6.0;
               D  : constant Real := M * M * (3.0 - M);
            begin
               Yc := Cc * (X * (X * (X - 3.0 * M) + D));
               Sl := Cc * (3.0 * X * (X - (M + M)) + D);
            end;
         else
            declare
               Ee : constant Real := K * M * M * M / 6.0;
            begin
               Yc := Ee * (1.0 - X);
               Sl := -Ee;
            end;
         end if;
         declare
            H : constant Real := Ops.Hypot (1.0, Sl);
            A : constant Real := Yt * Sl / H;
            B : constant Real := Yt / H;
         begin
            Result := [X - A, Yc + B, X + A, Yc - B];
         end;
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Naca5_Surface;

   subtype Dual is Mu.Dual;
   type Dual_Pair is array (0 .. 1) of Dual;

   --  [m, k1] with slopes; the slope of m is the implicit derivative of
   --  its equation (never a derivative of the bisection).
   function Consts_D (Cl, P : Dual; M_V : Long_Float) return Dual_Pair is
      Slope : constant Long_Float :=
        1.0
        / (1.0
           - 1.5 * Ada.Numerics.Long_Elementary_Functions.Sqrt (M_V / 3.0));
      M     : constant Dual := (M_V, [for K in Mu.Slot => P.G (K) * Slope]);
      One   : constant Dual := Mu.Cn (1.0);
      S1    : constant Dual := Mu.Root (M * (One - M)) * 2.0;
      Cm    : constant Dual := One - (M + M);
      Tm    : constant Dual := Mu.Atan2 (S1, Cm);
      S2    : constant Dual := Tm * 0.5 + S1 * Cm * 0.5;
      S3    : constant Dual := S1 - S1 * S1 * S1 * (1.0 / 3.0);
      I1    : constant Dual :=
        (((Mu.Cn (0.75) - M * 3.0) + M * M * (Mu.Cn (3.0) - M))
         * S1
         + (M * 3.0 - Mu.Cn (1.5)) * S2
         + S3 * 0.75)
        * (1.0 / 6.0)
        + M * M * M * S1 * (1.0 / 6.0);
   begin
      return [M, Cl / (I1 + I1)];
   end Consts_D;

   function Line_Side (Below : Boolean; M, K1, X : Dual) return Dual_Pair is
   begin
      if Below then
         declare
            Cc : constant Dual := K1 * (1.0 / 6.0);
            D  : constant Dual := M * M * (Mu.Cn (3.0) - M);
         begin
            return
              [Cc * (X * (X * (X - M * 3.0) + D)),
               Cc * ((X * 3.0) * (X - (M + M)) + D)];
         end;
      end if;
      declare
         Ee : constant Dual := K1 * M * M * M * (1.0 / 6.0);
      begin
         return [Ee * (Mu.Cn (1.0) - X), -Ee];
      end;
   end Line_Side;

   procedure Naca5_Constants
     (Design_Cl, P : Measured;
      Corr         : Correlation_Matrix;
      Result       : out Unc.Result_List;
      Ok           : out Boolean;
      E            : out Error)
   is
      Inp : constant Mu.Inputs :=
        (Count   => 2,
         Names   =>
           [Mu.Pad ("design_cl"), Mu.Pad ("p"), others => Mu.Pad ("")],
         Values  =>
           [Long_Float (Design_Cl.Value), Long_Float (P.Value), 0.0, 0.0],
         Sds     =>
           [Long_Float (Design_Cl.Std_Dev), Long_Float (P.Std_Dev), 0.0, 0.0],
         Lo      => [0.0, 0.05, 0.0, 0.0],
         Hi      => [2.0, 0.4, 0.0, 0.0],
         Lo_Open => [True, others => False]);
      Pl  : Pair;
      Any : Boolean := False;
   begin
      if Result'Length /= 2 then
         raise Constraint_Error with "Result must have two outputs";
      end if;
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Naca5_Constants (Design_Cl.Value, P.Value, Pl, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         D  : constant Dual_Pair :=
           Consts_D
             (Mu.Var (Inp.Values (1), 1),
              Mu.Var (Inp.Values (2), 2),
              Long_Float (Pl (0)));
         Av : Boolean;
      begin
         for K in 0 .. 1 loop
            Mu.Output
              (Pl (K),
               Mu.Clean (D (K).G),
               Mu.Clean (D (K).G),
               0.0,
               0.0,
               False,
               0.0,
               [others => 0.0],
               "",
               "",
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
   end Naca5_Constants;

   procedure Naca5_Constants
     (Design_Cl, P : Measured;
      Result       : out Unc.Result_List;
      Ok           : out Boolean;
      E            : out Error) is
   begin
      Naca5_Constants (Design_Cl, P, Unc.Identity (2), Result, Ok, E);
   end Naca5_Constants;

   procedure Naca5_Camber
     (Design_Cl, P, X : Measured;
      Corr            : Correlation_Matrix;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error)
   is
      Inp : constant Mu.Inputs :=
        (Count   => 3,
         Names   =>
           [Mu.Pad ("design_cl"), Mu.Pad ("p"), Mu.Pad ("x"), Mu.Pad ("")],
         Values  =>
           [Long_Float (Design_Cl.Value),
            Long_Float (P.Value),
            Long_Float (X.Value),
            0.0],
         Sds     =>
           [Long_Float (Design_Cl.Std_Dev),
            Long_Float (P.Std_Dev),
            Long_Float (X.Std_Dev),
            0.0],
         Lo      => [0.0, 0.05, 0.0, 0.0],
         Hi      => [2.0, 0.4, 1.0, 0.0],
         Lo_Open => [True, others => False]);
      Pl  : Pair;
      Cn  : Pair;
      Any : Boolean := False;
   begin
      if Result'Length /= 2 then
         raise Constraint_Error with "Result must have two outputs";
      end if;
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Naca5_Camber (Design_Cl.Value, P.Value, X.Value, Pl, Ok, E);
      if not Ok then
         return;
      end if;
      Naca5_Constants (Design_Cl.Value, P.Value, Cn, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         M_V   : constant Long_Float := Long_Float (Cn (0));
         Mk    : constant Dual_Pair :=
           Consts_D
             (Mu.Var (Inp.Values (1), 1), Mu.Var (Inp.Values (2), 2), M_V);
         M     : constant Dual := Mk (0);
         K1    : constant Dual := Mk (1);
         Dx    : constant Dual := Mu.Var (Inp.Values (3), 3);
         Below : constant Boolean := Inp.Values (3) < M_V;
         Nom   : constant Dual_Pair := Line_Side (Below, M, K1, Dx);
         Oth   : constant Dual_Pair := Line_Side (not Below, M, K1, Dx);
         S_N   : constant Dual_Pair := Line_Side (Below, M, K1, M);
         S_O   : constant Dual_Pair := Line_Side (not Below, M, K1, M);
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
               Inp.Values (3) - M_V,
               [-M.G (1), -M.G (2), 1.0, 0.0],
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
   end Naca5_Camber;

   procedure Naca5_Camber
     (Design_Cl, P, X : Measured;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error) is
   begin
      Naca5_Camber (Design_Cl, P, X, Unc.Identity (3), Result, Ok, E);
   end Naca5_Camber;

   type Dual_Quad is array (0 .. 3) of Dual;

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

   procedure Naca5_Surface
     (Design_Cl, P, T, X : Measured;
      Edge               : Trailing_Edge;
      Corr               : Correlation_Matrix;
      Result             : out Unc.Result_List;
      Ok                 : out Boolean;
      E                  : out Error)
   is
      Inp : constant Mu.Inputs :=
        (Count   => 4,
         Names   =>
           [Mu.Pad ("design_cl"), Mu.Pad ("p"), Mu.Pad ("t"), Mu.Pad ("x")],
         Values  =>
           [Long_Float (Design_Cl.Value),
            Long_Float (P.Value),
            Long_Float (T.Value),
            Long_Float (X.Value)],
         Sds     =>
           [Long_Float (Design_Cl.Std_Dev),
            Long_Float (P.Std_Dev),
            Long_Float (T.Std_Dev),
            Long_Float (X.Std_Dev)],
         Lo      => [0.0, 0.05, 0.0, 0.0],
         Hi      => [2.0, 0.4, 1.0, 1.0],
         Lo_Open => [True, False, True, False]);
      Pl  : Quad;
      Cn  : Pair;
      Any : Boolean := False;
   begin
      if Result'Length /= 4 then
         raise Constraint_Error with "Result must have four outputs";
      end if;
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Naca5_Surface
        (Design_Cl.Value, P.Value, T.Value, X.Value, Edge, Pl, Ok, E);
      if not Ok then
         return;
      end if;
      Naca5_Constants (Design_Cl.Value, P.Value, Cn, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         A4    : constant Long_Float := Cst.A4 (Edge);
         M_V   : constant Long_Float := Long_Float (Cn (0));
         Mk    : constant Dual_Pair :=
           Consts_D
             (Mu.Var (Inp.Values (1), 1), Mu.Var (Inp.Values (2), 2), M_V);
         M     : constant Dual := Mk (0);
         K1    : constant Dual := Mk (1);
         Dt    : constant Dual := Mu.Var (Inp.Values (3), 3);
         Dx    : constant Dual := Mu.Var (Inp.Values (4), 4);
         Yt    : constant Dual := Thick_D (Dt, Dx, A4);
         Yt_At : constant Dual := Thick_D (Dt, M, A4);
         Below : constant Boolean := Inp.Values (4) < M_V;
         Ln    : constant Dual_Pair := Line_Side (Below, M, K1, Dx);
         Lo    : constant Dual_Pair := Line_Side (not Below, M, K1, Dx);
         An    : constant Dual_Pair := Line_Side (Below, M, K1, M);
         Ao    : constant Dual_Pair := Line_Side (not Below, M, K1, M);
         Nom   : constant Dual_Quad := Surf_D (Yt, Ln (0), Ln (1), Dx);
         Oth   : constant Dual_Quad := Surf_D (Yt, Lo (0), Lo (1), Dx);
         S_N   : constant Dual_Quad := Surf_D (Yt_At, An (0), An (1), M);
         S_O   : constant Dual_Quad := Surf_D (Yt_At, Ao (0), Ao (1), M);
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
               Inp.Values (4) - M_V,
               [-M.G (1), -M.G (2), 0.0, 1.0],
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
   end Naca5_Surface;

   procedure Naca5_Surface
     (Design_Cl, P, T, X : Measured;
      Edge               : Trailing_Edge;
      Result             : out Unc.Result_List;
      Ok                 : out Boolean;
      E                  : out Error) is
   begin
      Naca5_Surface
        (Design_Cl, P, T, X, Edge, Unc.Identity (4), Result, Ok, E);
   end Naca5_Surface;
end Ricemath_Aero_Basic.Naca5;
