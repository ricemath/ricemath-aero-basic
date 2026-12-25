with Ada.Numerics;
with Ada.Numerics.Generic_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Multi;
with Ricemath_Aero_Basic.Naca4;

package body Ricemath_Aero_Basic.Thin_Airfoil
  with SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   Max_Order : constant := 100_000;
   Pi_L      : constant Long_Float := Ada.Numerics.Pi;

   --  The integrals, in the type T. Fourier uses Long_Float, as Rust does.
   generic
      type T is digits <>;
   package Calc is
      type Factors is record
         Fore, Aft, Sin_B, Cos_B, Theta : T;
      end record;
      function Make (M, P : T) return Factors;
      function Integral (M, P : T; N : Natural) return T;
      function Gap (S : Factors) return T;
      function Gap_Series (X : T) return T;
      function Direct (S : Factors) return T;
   end Calc;

   package body Calc is
      package Fn is new Ada.Numerics.Generic_Elementary_Functions (T);
      Pi       : constant T := T (Pi_L);
      Quarter  : constant T := 0.25;
      Frac_Pi4 : constant T := T (Pi_L / 4.0);

      function Make (M, P : T) return Factors is
         Sb : constant T := 2.0 * Fn.Sqrt (P * (1.0 - P));
         Cb : constant T := 1.0 - (P + P);
      begin
         return
           (Fore  => (M + M) / (P * P),
            Aft   => (M + M) / ((1.0 - P) * (1.0 - P)),
            Sin_B => Sb,
            Cos_B => Cb,
            Theta => Fn.Arctan (Sb, Cb));
      end Make;

      function Integral_0 (S : Factors) return T is
         Fp : constant T := (S.Sin_B - S.Cos_B * S.Theta) * 0.5;
         Ap : constant T := -((S.Cos_B * (Pi - S.Theta) + S.Sin_B) * 0.5);
      begin
         return S.Fore * Fp + S.Aft * Ap;
      end Integral_0;

      function Integral_1 (S : Factors) return T is
         Fp : constant T := (S.Theta - S.Sin_B * S.Cos_B) * Quarter;
      begin
         return (S.Fore - S.Aft) * Fp + S.Aft * Frac_Pi4;
      end Integral_1;

      function Integral_N (S : Factors; N : Natural) return T is
         F     : constant T := T (N);
         Nt    : constant T := F * S.Theta;
         Numer : constant T :=
           S.Cos_B * Fn.Sin (Nt) / F - S.Sin_B * Fn.Cos (Nt);
         Denom : constant T := 2.0 * (F * F - 1.0);
      begin
         return (S.Fore - S.Aft) * (Numer / Denom);
      end Integral_N;

      function Integral (M, P : T; N : Natural) return T is
      begin
         if M <= 0.0 then
            return 0.0;
         end if;
         declare
            S : constant Factors := Make (M, P);
         begin
            return
              (if N = 0
               then Integral_0 (S)
               elsif N = 1
               then Integral_1 (S)
               else Integral_N (S, N));
         end;
      end Integral;

      function Direct (S : Factors) return T
      is (Integral_0 (S) - Integral_1 (S));

      --  (sin t (2 + cos t) - t (1 + 2 cos t)) / 4 by its Taylor series.
      function Gap_Series (X : T) return T is
         T2    : constant T := X * X;
         Power : T := X * T2 * T2;
         Even  : T := 24.0;
         Four  : T := 16.0;
         Sign  : T := 1.0;
         Sum   : T := 0.0;
      begin
         for K in 2 .. 15 loop
            declare
               Odd  : constant T := Even * T (2 * K + 1);
               Coef : constant T := (2.0 + Four) / Odd - 2.0 / Even;
            begin
               Sum := Sum + Sign * Coef * Power;
               Power := Power * T2;
               Even := Odd * T (2 * K + 2);
               Four := Four * 4.0;
               Sign := -Sign;
            end;
         end loop;
         return Sum * 0.5 * 0.5;
      end Gap_Series;

      --  I0 - I1 with the common terms grouped per branch.
      function Gap (S : Factors) return T is
         Fp     : constant T := (S.Sin_B - S.Cos_B * S.Theta) * 0.5;
         Shared : constant T := (S.Theta - S.Sin_B * S.Cos_B) * Quarter;
         Ap     : constant T := -((S.Cos_B * (Pi - S.Theta) + S.Sin_B) * 0.5);
         Fg     : constant T :=
           (if S.Theta < 1.0 then Gap_Series (S.Theta) else Fp - Shared);
      begin
         return S.Fore * Fg + S.Aft * ((Ap + Shared) - Frac_Pi4);
      end Gap;
   end Calc;

   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Mp is new Ricemath_Aero_Basic.Naca4 (Real);
   package CR is new Calc (Real);
   package CL is new Calc (Long_Float);
   package Mu is new Ricemath_Aero_Basic.Multi (Unc);
   use type Mu.Dual;
   package FL is new Ada.Numerics.Generic_Elementary_Functions (Long_Float);
   Pi_R       : constant Real := Real (Pi_L);
   Half_Pi_R  : constant Real := Real (Pi_L / 2.0);
   Quart_Pi_R : constant Real := Real (Pi_L / 4.0);
   function Fore_Only (T : Long_Float) return CL.Factors
   is (Fore  => 1.0,
       Aft   => 0.0,
       Sin_B => FL.Sin (T),
       Cos_B => FL.Cos (T),
       Theta => T);
   function Gap_Direct (T : Long_Float) return Long_Float
   is (CL.Direct (Fore_Only (T)));
   function Gap_Series (T : Long_Float) return Long_Float
   is (CL.Gap_Series (T));
   function Gap (T : Long_Float) return Long_Float
   is (CL.Gap (Fore_Only (T)));
   procedure Thin_Naca4
     (M, P, Alpha : Real; Result : out Quad; Ok : out Boolean; E : out Error)
   is
      I0, I1, I2, G : Real;
   begin
      Result := [others => 0.0];
      Mp.Check_Mp (M, P, Ok, E);
      if Ok then
         Ops.Check_Finite ("alpha", Alpha, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      I0 := CR.Integral (M, P, 0);
      I1 := CR.Integral (M, P, 1);
      I2 := CR.Integral (M, P, 2);
      G := (if M <= 0.0 then 0.0 else CR.Gap (CR.Make (M, P)));
      declare
         Alpha_L0 : constant Real := G / Pi_R;
         Mode_0   : constant Real := Alpha - I0 / Pi_R;
         Mode_1   : constant Real := (I1 + I1) / Pi_R;
         Mode_2   : constant Real := (I2 + I2) / Pi_R;
      begin
         Result :=
           [Alpha_L0,
            (Pi_R + Pi_R) * (Alpha - Alpha_L0),
            -(Half_Pi_R * ((Mode_0 + Mode_1) - Mode_2 * 0.5)),
            Quart_Pi_R * (Mode_2 - Mode_1)];
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Thin_Naca4;

   procedure Thin_Naca4_Fourier
     (M, P   : Real;
      N      : Natural;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error) is
   begin
      Result := 0.0;
      Mp.Check_Mp (M, P, Ok, E);
      if Ok and then (N = 0 or else N > Max_Order) then
         Ok := False;
         E := Invalid ("n", "must be in 1..=100000");
      end if;
      if not Ok then
         return;
      end if;
      declare
         I_N : constant Long_Float :=
           CL.Integral (Long_Float (M), Long_Float (P), N);
      begin
         Result := Real ((I_N + I_N) / Pi_L);
      end;
      Ops.Finite (Result, Ok, E);
   end Thin_Naca4_Fourier;

   --  The measured forms: the formulas of Calc with forward-mode numbers
   --  (src/thin_airfoil/uncertain_forms.rs).
   subtype Dual is Mu.Dual;

   type Dual_Factors is record
      Fore, Aft, Sin_B, Cos_B, Theta : Dual;
   end record;

   function Factors_D (M, P : Dual) return Dual_Factors is
      One : constant Dual := Mu.Cn (1.0);
      Sb  : constant Dual := Mu.Root (P * (One - P)) * 2.0;
      Cb  : constant Dual := One - P * 2.0;
   begin
      return
        (Fore  => (M * 2.0) / (P * P),
         Aft   => (M * 2.0) / ((One - P) * (One - P)),
         Sin_B => Sb,
         Cos_B => Cb,
         Theta => Mu.Atan2 (Sb, Cb));
   end Factors_D;

   function Int_0 (S : Dual_Factors) return Dual is
      Fp : constant Dual := (S.Sin_B - S.Cos_B * S.Theta) * 0.5;
      Ap : constant Dual :=
        -((S.Cos_B * (Mu.Cn (Pi_L) - S.Theta) + S.Sin_B) * 0.5);
   begin
      return S.Fore * Fp + S.Aft * Ap;
   end Int_0;

   function Int_1 (S : Dual_Factors) return Dual is
      Fp : constant Dual := (S.Theta - S.Sin_B * S.Cos_B) * 0.25;
   begin
      return (S.Fore - S.Aft) * Fp + S.Aft * (Pi_L / 4.0);
   end Int_1;

   function Int_N (S : Dual_Factors; N : Positive) return Dual is
      F     : constant Long_Float := Long_Float (N);
      Nt    : constant Dual := S.Theta * F;
      Numer : constant Dual :=
        S.Cos_B * Mu.Sin (Nt) * (1.0 / F) - S.Sin_B * Mu.Cos (Nt);
   begin
      return (S.Fore - S.Aft) * (Numer * (1.0 / (2.0 * (F * F - 1.0))));
   end Int_N;

   function Gap_Series_D (X : Dual) return Dual is
      T2    : constant Dual := X * X;
      Power : Dual := X * T2 * T2;
      Even  : Long_Float := 24.0;
      Four  : Long_Float := 16.0;
      Sign  : Long_Float := 1.0;
      Sum   : Dual := Mu.Cn (0.0);
   begin
      for K in 2 .. 15 loop
         declare
            Odd  : constant Long_Float := Even * Long_Float (2 * K + 1);
            Coef : constant Long_Float := (2.0 + Four) / Odd - 2.0 / Even;
         begin
            Sum := Sum + Power * (Sign * Coef);
            Power := Power * T2;
            Even := Odd * Long_Float (2 * K + 2);
            Four := Four * 4.0;
            Sign := -Sign;
         end;
      end loop;
      return Sum * 0.25;
   end Gap_Series_D;

   function Gap_D (S : Dual_Factors) return Dual is
      Fp     : constant Dual := (S.Sin_B - S.Cos_B * S.Theta) * 0.5;
      Shared : constant Dual := (S.Theta - S.Sin_B * S.Cos_B) * 0.25;
      Ap     : constant Dual :=
        -((S.Cos_B * (Mu.Cn (Pi_L) - S.Theta) + S.Sin_B) * 0.5);
      Fg     : constant Dual :=
        (if S.Theta.V < 1.0 then Gap_Series_D (S.Theta) else Fp - Shared);
   begin
      return S.Fore * Fg + S.Aft * ((Ap + Shared) - Mu.Cn (Pi_L / 4.0));
   end Gap_D;

   procedure Thin_Naca4
     (M, P, Alpha : Measured;
      Corr        : Correlation_Matrix;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error)
   is
      Inp : constant Mu.Inputs :=
        (Count   => 3,
         Names   =>
           [Mu.Pad ("m"), Mu.Pad ("p"), Mu.Pad ("alpha"), Mu.Pad ("")],
         Values  =>
           [Long_Float (M.Value),
            Long_Float (P.Value),
            Long_Float (Alpha.Value),
            0.0],
         Sds     =>
           [Long_Float (M.Std_Dev),
            Long_Float (P.Std_Dev),
            Long_Float (Alpha.Std_Dev),
            0.0],
         Lo      => [0.0, 0.0, -Long_Float'Last, 0.0],
         Hi      => [0.5, 1.0, Long_Float'Last, 0.0],
         Lo_Open => [False, True, False, False]);
      Pl  : Quad;
      Any : Boolean := False;
   begin
      if Result'Length /= 4 then
         raise Constraint_Error with "Result must have four outputs";
      end if;
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Thin_Naca4 (M.Value, P.Value, Alpha.Value, Pl, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         S       : constant Dual_Factors :=
           Factors_D (Mu.Var (Inp.Values (1), 1), Mu.Var (Inp.Values (2), 2));
         A_L0    : constant Dual := Gap_D (S) * (1.0 / Pi_L);
         Alpha_D : constant Dual := Mu.Var (Inp.Values (3), 3);
         Mode_0  : constant Dual := Alpha_D - Int_0 (S) * (1.0 / Pi_L);
         Mode_1  : constant Dual := Int_1 (S) * (2.0 / Pi_L);
         Mode_2  : constant Dual := Int_N (S, 2) * (2.0 / Pi_L);
         Outs    : constant Mu.Dual_Row (1 .. 4) :=
           [A_L0,
            (Alpha_D - A_L0) * (2.0 * Pi_L),
            -((Mode_0 + Mode_1 - Mode_2 * 0.5) * (Pi_L / 2.0)),
            (Mode_2 - Mode_1) * (Pi_L / 4.0)];
         Av      : Boolean;
      begin
         for K in 0 .. 3 loop
            declare
               G : constant Mu.Slopes := Mu.Clean (Outs (K + 1).G);
            begin
               Mu.Output
                 (Pl (K),
                  G,
                  G,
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
            end;
         end loop;
      end;
      if not Any then
         raise Unc.Unavailable_Output with "no output is available";
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Thin_Naca4;

   procedure Thin_Naca4
     (M, P, Alpha : Measured;
      Result      : out Unc.Result_List;
      Ok          : out Boolean;
      E           : out Error) is
   begin
      Thin_Naca4 (M, P, Alpha, Unc.Identity (3), Result, Ok, E);
   end Thin_Naca4;

   procedure Thin_Naca4_Fourier
     (M, P   : Measured;
      N      : Natural;
      Corr   : Correlation_Matrix;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error)
   is
      Inp : constant Mu.Inputs :=
        (Count   => 2,
         Names   => [Mu.Pad ("m"), Mu.Pad ("p"), Mu.Pad (""), Mu.Pad ("")],
         Values  => [Long_Float (M.Value), Long_Float (P.Value), 0.0, 0.0],
         Sds     => [Long_Float (M.Std_Dev), Long_Float (P.Std_Dev), 0.0, 0.0],
         Lo      => [0.0, 0.0, 0.0, 0.0],
         Hi      => [0.5, 1.0, 0.0, 0.0],
         Lo_Open => [False, True, False, False]);
      Pl  : Real;
      Av  : Boolean;
   begin
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Thin_Naca4_Fourier (M.Value, P.Value, N, Pl, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         S   : constant Dual_Factors :=
           Factors_D (Mu.Var (Inp.Values (1), 1), Mu.Var (Inp.Values (2), 2));
         I   : constant Dual := (if N = 1 then Int_1 (S) else Int_N (S, N));
         A_N : constant Dual := (I + I) * (1.0 / Pi_L);
         G   : constant Mu.Slopes := Mu.Clean (A_N.G);
      begin
         Mu.Output
           (Pl,
            G,
            G,
            0.0,
            0.0,
            False,
            0.0,
            [others => 0.0],
            "",
            "",
            Inp,
            Corr,
            Result,
            Av);
         if not Av then
            raise Unc.Unavailable_Output with "no output is available";
         end if;
      end;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Thin_Naca4_Fourier;

   procedure Thin_Naca4_Fourier
     (M, P   : Measured;
      N      : Natural;
      Result : out Measured_Result;
      Ok     : out Boolean;
      E      : out Error) is
   begin
      Thin_Naca4_Fourier (M, P, N, Unc.Identity (2), Result, Ok, E);
   end Thin_Naca4_Fourier;
end Ricemath_Aero_Basic.Thin_Airfoil;
