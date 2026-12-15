with Ada.Numerics.Generic_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Solve;

package body Ricemath_Aero_Basic.Naca5
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Slv is new Ricemath_Aero_Basic.Solve (Real);
   package Fn is new Ada.Numerics.Generic_Elementary_Functions (Real);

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
      A  : constant Real :=
        ((0.75 - 3.0 * M) + M * M * (3.0 - M)) * S1;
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
      M  : Real;
      Q  : Real;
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
end Ricemath_Aero_Basic.Naca5;
