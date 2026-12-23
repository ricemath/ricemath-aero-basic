with Ada.Numerics;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Naca6
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);

   Quarter : constant Real := 0.25;

   procedure Check_A (A : Real; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_Finite ("a", A, Ok, E);
      if Ok and then (A < 0.0 or else A >= 1.0) then
         Ok := False;
         E := Invalid ("a", "must be in [0, 1)");
      end if;
   end Check_A;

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
      Check_A (A, Ok, E);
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
end Ricemath_Aero_Basic.Naca6;
