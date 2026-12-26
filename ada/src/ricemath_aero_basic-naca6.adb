with Ada.Numerics;
with Ada.Numerics.Long_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Multi;

package body Ricemath_Aero_Basic.Naca6
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Mu is new Ricemath_Aero_Basic.Multi (Unc);
   package Lf renames Ada.Numerics.Long_Elementary_Functions;

   Quarter : constant Real := 0.25;

   procedure Check_A (A : Real; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_Finite ("a", A, Ok, E);
      if Ok and then (A < 0.0 or else A >= 1.0) then
         Ok := False;
         E := Invalid ("a", "must be in [0, 1)");
      end if;
   end Check_A;

   procedure Check_A_Mean (A : Real; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_Finite ("a", A, Ok, E);
      if Ok and then (A < 0.0 or else A > 1.0) then
         Ok := False;
         E := Invalid ("a", "must be in [0, 1]");
      end if;
   end Check_A_Mean;

   function T_Ln (T : Real) return Real
   is (if T = 0.0 then 0.0 else T * Ops.Ln (T));

   function T2_Ln_Abs (T : Real) return Real
   is (if T = 0.0 then 0.0 else T * T * Ops.Ln (abs T));

   function G_H_Of (A : Real) return Pair is
      Oma  : constant Real := 1.0 - A;
      Ln_A : constant Real := (if A = 0.0 then 0.0 else Ops.Ln (A));
      G    : constant Real :=
        -(A * A * (0.5 * Ln_A - Quarter) + Quarter) / Oma;
      H    : constant Real :=
        (0.5 * Oma * Oma * Ops.Ln (Oma) - Quarter * Oma * Oma) / Oma + G;
   begin
      return [G, H];
   end G_H_Of;

   procedure Finish (Result : Pair; Ok : out Boolean; E : out Error) is
   begin
      Ok := True;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Finish;

   procedure Naca6_Mean_Line_G_H
     (A : Real; Result : out Pair; Ok : out Boolean; E : out Error) is
   begin
      Result := [0.0, 0.0];
      Check_A (A, Ok, E);
      if Ok then
         Result := G_H_Of (A);
         Finish (Result, Ok, E);
      end if;
   end Naca6_Mean_Line_G_H;

   procedure Naca6_Mean_Line
     (A, Design_Cl, X : Real;
      Result          : out Pair;
      Ok              : out Boolean;
      E               : out Error) is
   begin
      Result := [0.0, 0.0];
      Check_A_Mean (A, Ok, E);
      if Ok then
         Ops.Check_Positive ("design_cl", Design_Cl, Ok, E);
      end if;
      if Ok and then Design_Cl > 2.0 then
         Ok := False;
         E := Invalid ("design_cl", "must be in (0, 2]");
      end if;
      if Ok then
         Ops.Check_Positive ("x", X, Ok, E);
      end if;
      if Ok and then X > 1.0 then
         Ok := False;
         E := Invalid ("x", "must be in (0, 1]");
      end if;
      if not Ok then
         return;
      end if;
      if A = 1.0 then
         --  The limit A -> 1: yc = -(cl / 4 pi) [(1-x) ln(1-x) + x ln x].
         declare
            K   : constant Real := Design_Cl / (4.0 * Real (Ada.Numerics.Pi));
            Omx : constant Real := 1.0 - X;
            Lo  : constant Real := (if Omx = 0.0 then 0.0 else Ops.Ln (Omx));
         begin
            Result := [-K * (T_Ln (Omx) + T_Ln (X)), K * (Lo - Ops.Ln (X))];
         end;
         Finish (Result, Ok, E);
         return;
      end if;
      declare
         GH      : constant Pair := G_H_Of (A);
         Oma     : constant Real := 1.0 - A;
         Omx     : constant Real := 1.0 - X;
         Ax      : constant Real := A - X;
         Scale   : constant Real :=
           Design_Cl / (2.0 * Real (Ada.Numerics.Pi) * (A + 1.0));
         Bracket : constant Real :=
           (0.5
            * T2_Ln_Abs (Ax)
            - 0.5 * T2_Ln_Abs (Omx)
            + Quarter * Omx * Omx
            - Quarter * Ax * Ax)
           / Oma;
         Aln     : constant Real :=
           (if Ax = 0.0 then 0.0 else Ax * Ops.Ln (abs Ax));
         Oln     : constant Real :=
           (if Omx = 0.0 then 0.0 else Omx * Ops.Ln (Omx));
      begin
         Result :=
           [Scale * (Bracket - T_Ln (X) + GH (0) - GH (1) * X),
            Scale * ((Oln - Aln) / Oma - Ops.Ln (X) - 1.0 - GH (1))];
      end;
      Finish (Result, Ok, E);
   end Naca6_Mean_Line;

   --  Long_Float helpers of the measured forms (the formulas of
   --  src/naca6/uncertain_forms.rs). Big stands for an infinite slope.
   function Ln_Abs (T : Long_Float) return Long_Float
   is (if T = 0.0 then -Mu.Big else Lf.Log (abs T));

   function Tl (T : Long_Float) return Long_Float
   is (if T = 0.0 then 0.0 else T * Lf.Log (T));

   function Tl_Abs (T : Long_Float) return Long_Float
   is (if T = 0.0 then 0.0 else T * Lf.Log (abs T));

   procedure Gh_Slopes (A : Long_Float; V, D : out Mu.Slopes) is
      Oma : constant Long_Float := 1.0 - A;
      La  : constant Long_Float := (if A = 0.0 then 0.0 else Lf.Log (A));
      T   : constant Long_Float := A * A * (0.5 * La - 0.25);
      Dt  : constant Long_Float := A * La;
      G   : constant Long_Float := -(T + 0.25) / Oma;
      Dg  : constant Long_Float := -Dt / Oma - (T + 0.25) / (Oma * Oma);
      Lo  : constant Long_Float := Lf.Log (Oma);
   begin
      V := [G, 0.5 * Oma * Lo - 0.25 * Oma + G, 0.0, 0.0];
      D := [Dg, -0.5 * Lo - 0.25 + Dg, 0.0, 0.0];
   end Gh_Slopes;

   procedure Naca6_Mean_Line_G_H
     (A      : Measured;
      Corr   : Correlation_Matrix;
      Result : out Unc.Result_List;
      Ok     : out Boolean;
      E      : out Error)
   is
      Inp  : constant Mu.Inputs :=
        (Count   => 1,
         Names   => [Mu.Pad ("a"), others => Mu.Pad ("")],
         Values  => [Long_Float (A.Value), 0.0, 0.0, 0.0],
         Sds     => [Long_Float (A.Std_Dev), 0.0, 0.0, 0.0],
         Lo      => [0.0, 0.0, 0.0, 0.0],
         Hi      => [1.0, 0.0, 0.0, 0.0],
         Lo_Open => [others => False]);
      Pl   : Pair;
      V, D : Mu.Slopes;
      Any  : Boolean := False;
   begin
      if Result'Length /= 2 then
         raise Constraint_Error with "Result must have two outputs";
      end if;
      Mu.Check (Inp, Corr, Ok, E);
      if not Ok then
         return;
      end if;
      Naca6_Mean_Line_G_H (A.Value, Pl, Ok, E);
      if not Ok then
         return;
      end if;
      Gh_Slopes (Inp.Values (1), V, D);
      for K in 0 .. 1 loop
         declare
            Av : Boolean;
            G  : constant Mu.Slopes := Mu.Clean ([D (K + 1), 0.0, 0.0, 0.0]);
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
      if not Any then
         raise Unc.Unavailable_Output with "no output is available";
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Naca6_Mean_Line_G_H;

   procedure Naca6_Mean_Line_G_H
     (A      : Measured;
      Result : out Unc.Result_List;
      Ok     : out Boolean;
      E      : out Error) is
   begin
      Naca6_Mean_Line_G_H (A, Unc.Identity (1), Result, Ok, E);
   end Naca6_Mean_Line_G_H;

   procedure Naca6_Mean_Line
     (A, Design_Cl, X : Measured;
      Corr            : Correlation_Matrix;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error)
   is
      Inp : constant Mu.Inputs :=
        (Count   => 3,
         Names   =>
           [Mu.Pad ("a"), Mu.Pad ("design_cl"), Mu.Pad ("x"), Mu.Pad ("")],
         Values  =>
           [Long_Float (A.Value),
            Long_Float (Design_Cl.Value),
            Long_Float (X.Value),
            0.0],
         Sds     =>
           [Long_Float (A.Std_Dev),
            Long_Float (Design_Cl.Std_Dev),
            Long_Float (X.Std_Dev),
            0.0],
         Lo      => [0.0, 0.0, 0.0, 0.0],
         Hi      => [1.0, 2.0, 1.0, 0.0],
         Lo_Open => [False, True, True, False]);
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
      Naca6_Mean_Line (A.Value, Design_Cl.Value, X.Value, Pl, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         Av        : constant Long_Float := Inp.Values (1);
         Cl        : constant Long_Float := Inp.Values (2);
         Xv        : constant Long_Float := Inp.Values (3);
         Gv, Gd    : Mu.Slopes;
         Oma       : constant Long_Float := 1.0 - Av;
         Omx       : constant Long_Float := 1.0 - Xv;
         Ax        : constant Long_Float := Av - Xv;
         S         : constant Long_Float :=
           Cl / (2.0 * Ada.Numerics.Pi * (Av + 1.0));
         Ds        : constant Long_Float := -S / (Av + 1.0);
         Aln       : constant Long_Float := Tl_Abs (Ax);
         Oln       : constant Long_Float := Tl (Omx);
         Nn        : constant Long_Float :=
           0.5
           * Ax
           * Aln
           - 0.5 * Omx * Oln
           + 0.25 * Omx * Omx
           - 0.25 * Ax * Ax;
         Ln_Ox     : constant Long_Float :=
           (if Omx = 0.0 then -Mu.Big else Lf.Log (Omx));
         Y         : Long_Float;
         B         : Long_Float;
         Yc_G      : Mu.Slopes;
         Sl_G      : Mu.Slopes;
         Near_Seam : constant Boolean :=
           (Inp.Sds (1) > 0.0 or else Inp.Sds (3) > 0.0)
           and then abs (Xv - Av) <= 2.0 * (Inp.Sds (1) + Inp.Sds (3));
         Sg        : constant Mu.Slopes :=
           (if Inp.Sds (1) > 0.0
            then [1.0, 0.0, 0.0, 0.0]
            else [0.0, 0.0, 1.0, 0.0]);
         Av_Ok     : Boolean;
         Slope_Ok  : Boolean;
         Db_Da     : Long_Float;
      begin
         Gh_Slopes (Av, Gv, Gd);
         Y := Nn / Oma - Tl (Xv) + Gv (1) - Gv (2) * Xv;
         B := (Oln - Aln) / Oma - Lf.Log (Xv) - 1.0 - Gv (2);
         Db_Da :=
           -(Ln_Abs (Ax) + 1.0) / Oma + (Oln - Aln) / (Oma * Oma) - Gd (2);
         Yc_G :=
           Mu.Clean
             ([Ds
               * Y
               + S * (Aln / Oma + Nn / (Oma * Oma) + Gd (1) - Gd (2) * Xv),
               S * Y / Cl,
               S * B,
               0.0]);
         Sl_G :=
           Mu.Clean
             ([Ds * B + S * Db_Da,
               S * B / Cl,
               S * ((Ln_Abs (Ax) - Ln_Ox) / Oma - 1.0 / Xv),
               0.0]);
         Mu.Output
           (Pl (0),
            Yc_G,
            Yc_G,
            0.0,
            0.0,
            False,
            0.0,
            [others => 0.0],
            "",
            "",
            Inp,
            Corr,
            Result (Result'First),
            Av_Ok);
         if Near_Seam then
            Mu.Output
              (Pl (1),
               Sl_G,
               Sl_G,
               0.0,
               Mu.Big,
               True,
               0.0,
               Sg,
               "x",
               "no finite slope for input x near x = a",
               Inp,
               Corr,
               Result (Result'First + 1),
               Slope_Ok);
         else
            Mu.Output
              (Pl (1),
               Sl_G,
               Sl_G,
               0.0,
               0.0,
               False,
               0.0,
               [others => 0.0],
               "",
               "",
               Inp,
               Corr,
               Result (Result'First + 1),
               Slope_Ok);
         end if;
         Any := Av_Ok or else Slope_Ok;
      end;
      if not Any then
         raise Unc.Unavailable_Output with "no output is available";
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Naca6_Mean_Line;

   procedure Naca6_Mean_Line
     (A, Design_Cl, X : Measured;
      Result          : out Unc.Result_List;
      Ok              : out Boolean;
      E               : out Error) is
   begin
      Naca6_Mean_Line (A, Design_Cl, X, Unc.Identity (3), Result, Ok, E);
   end Naca6_Mean_Line;
end Ricemath_Aero_Basic.Naca6;
