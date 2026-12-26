with Ada.Numerics;
with Ada.Numerics.Long_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Naca6;
with Ricemath_Aero_Basic.Naca6_Coeffs;

package body Ricemath_Aero_Basic.Naca6_Thickness
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package N6 is new Ricemath_Aero_Basic.Naca6 (Real);
   package Lf renames Ada.Numerics.Long_Elementary_Functions;

   subtype List is Ricemath_Aero_Basic.Naca6_Coeffs.List;
   type Four is array (1 .. 4) of Long_Float;
   type Three is array (1 .. 3) of Long_Float;

   Pi : constant Long_Float := Ada.Numerics.Pi;

   function Coeffs_Of (F : Family) return List
   is (Ricemath_Aero_Basic.Naca6_Coeffs.Table (Family'Pos (F)));

   --  [X, Y, dX/dphi, dY/dphi] of the conformal map at Phi.
   function Map_Point (A : List; R, Phi : Long_Float) return Four is
      Psi, Eps, Dpsi, Deps : Long_Float := 0.0;
      Nf                   : Long_Float := 0.0;
   begin
      for An of A loop
         Psi := Psi + An * Lf.Cos (Nf * Phi);
         Eps := Eps + An * Lf.Sin (Nf * Phi);
         Dpsi := Dpsi - An * Nf * Lf.Sin (Nf * Phi);
         Deps := Deps + An * Nf * Lf.Cos (Nf * Phi);
         Nf := Nf + 1.0;
      end loop;
      Psi := R * Psi;
      Eps := R * Eps;
      Dpsi := R * Dpsi;
      Deps := R * Deps;
      declare
         Sp   : constant Long_Float := Lf.Sin (Phi - Eps);
         Cp   : constant Long_Float := Lf.Cos (Phi - Eps);
         Sh   : constant Long_Float := Lf.Sinh (Psi);
         Ch   : constant Long_Float := Lf.Cosh (Psi);
         Dang : constant Long_Float := 1.0 - Deps;
      begin
         return
           [2.0 * Ch * Cp,
            2.0 * Sh * Sp,
            2.0 * (Sh * Dpsi * Cp - Ch * Sp * Dang),
            2.0 * (Ch * Dpsi * Sp + Sh * Cp * Dang)];
      end;
   end Map_Point;

   --  The first value is X(0), the second the chord length.
   function Chord (A : List; R : Long_Float) return Long_Float is
      X0 : constant Long_Float := Map_Point (A, R, 0.0) (1);
      X1 : constant Long_Float := Map_Point (A, R, Pi) (1);
   begin
      return X0 - X1;
   end Chord;

   --  [x, y, slope] in chord units at Phi.
   function Section_At (A : List; R, Phi : Long_Float) return Three is
      X0 : constant Long_Float := Map_Point (A, R, 0.0) (1);
      C  : constant Long_Float := Chord (A, R);
      P  : constant Four := Map_Point (A, R, Phi);
   begin
      return [(X0 - P (1)) / C, P (2) / C, P (4) / (-P (3))];
   end Section_At;

   --  Position Phi and value of the largest y (golden section).
   procedure Max_Y (A : List; R : Long_Float; Phi, Y : out Long_Float) is
      G      : constant Long_Float := 0.6180339887498949;
      Lo     : Long_Float := 0.0;
      Hi     : Long_Float := Pi;
      C      : Long_Float := Hi - G * (Hi - Lo);
      D      : Long_Float := Lo + G * (Hi - Lo);
      Ch     : constant Long_Float := Chord (A, R);
      Fc, Fd : Long_Float;

      function Ys (P : Long_Float) return Long_Float
      is (Map_Point (A, R, P) (2) / Ch);
   begin
      Fc := Ys (C);
      Fd := Ys (D);
      for K in 1 .. 90 loop
         if Fc > Fd then
            Hi := D;
            D := C;
            Fd := Fc;
            C := Hi - G * (Hi - Lo);
            Fc := Ys (C);
         else
            Lo := C;
            C := D;
            Fc := Fd;
            D := Lo + G * (Hi - Lo);
            Fd := Ys (D);
         end if;
      end loop;
      Phi := (Lo + Hi) / 2.0;
      Y := Ys (Phi);
   end Max_Y;

   function Half_Max (A : List; R : Long_Float) return Long_Float is
      P, Y : Long_Float;
   begin
      Max_Y (A, R, P, Y);
      return Y;
   end Half_Max;

   --  The number R for the full thickness T (Illinois regula falsi).
   procedure Solve_R
     (A  : List;
      T  : Long_Float;
      R  : out Long_Float;
      Ok : out Boolean;
      E  : out Error)
   is
      Lo       : Long_Float := 0.0;
      Hi       : Long_Float := 1.0E-3;
      Flo, Fhi : Long_Float;
      Fr       : Long_Float;
      Side     : Integer := 0;
      K        : Natural := 0;
   begin
      Ok := True;
      E := (Kind => Not_Finite);
      R := Hi;
      while 2.0 * Half_Max (A, Hi) - T < 0.0 loop
         Lo := Hi;
         Hi := Hi * 2.0;
         K := K + 1;
         if K > 40 then
            Ok := False;
            E := (Kind => Not_Converged, Steps => 40);
            return;
         end if;
      end loop;
      Flo := 2.0 * Half_Max (A, Lo) - T;
      Fhi := 2.0 * Half_Max (A, Hi) - T;
      R := Hi;
      for Step in 1 .. 200 loop
         R := (Lo * Fhi - Hi * Flo) / (Fhi - Flo);
         Fr := 2.0 * Half_Max (A, R) - T;
         exit when abs Fr < 1.0E-16;
         if Fr * Fhi > 0.0 then
            Hi := R;
            Fhi := Fr;
            if Side = -1 then
               Flo := Flo * 0.5;
            end if;
            Side := -1;
         else
            Lo := R;
            Flo := Fr;
            if Side = 1 then
               Fhi := Fhi * 0.5;
            end if;
            Side := 1;
         end if;
         exit when abs (Hi - Lo) < 1.0E-16 * Hi;
      end loop;
   end Solve_R;

   procedure Check_T (T : Real; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_In ("t", T, 0.06, 0.21, Ok, E);
   end Check_T;

   procedure Naca6_Thickness
     (F      : Family;
      T, X   : Real;
      Result : out Pair;
      Ok     : out Boolean;
      E      : out Error)
   is
      A : constant List := Coeffs_Of (F);
      R : Long_Float;
   begin
      Result := [0.0, 0.0];
      Check_T (T, Ok, E);
      if Ok then
         Ops.Check_In ("x", X, 0.0, 1.0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      Solve_R (A, Long_Float (T), R, Ok, E);
      if not Ok then
         return;
      end if;
      if X <= 0.0 then
         Result := [0.0, Real'Last];
         return;
      end if;
      declare
         Xf : constant Long_Float := Long_Float (X);
         Lo : Long_Float := 0.0;
         Hi : Long_Float := Pi;
         S  : Three;
      begin
         if Xf >= 1.0 then
            S := Section_At (A, R, Pi);
            S (2) := 0.0;
         else
            for K in 1 .. 80 loop
               if Section_At (A, R, (Lo + Hi) / 2.0) (1) < Xf then
                  Lo := (Lo + Hi) / 2.0;
               else
                  Hi := (Lo + Hi) / 2.0;
               end if;
            end loop;
            S := Section_At (A, R, (Lo + Hi) / 2.0);
         end if;
         Result := [Real (S (2)), Real (S (3))];
      end;
      Ops.Finite (Result (0), Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Naca6_Thickness;

   procedure Naca6_Thickness_Max
     (F : Family; Result : out Real; Ok : out Boolean; E : out Error)
   is
      A    : constant List := Coeffs_Of (F);
      R    : Long_Float;
      P, Y : Long_Float;
   begin
      Result := 0.0;
      Solve_R (A, 0.12, R, Ok, E);
      if Ok then
         Max_Y (A, R, P, Y);
         Result := Real (Section_At (A, R, P) (1));
      end if;
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Naca6_Thickness_Max;

   procedure Naca6_Leading_Edge_Radius
     (F      : Family;
      T      : Real;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error)
   is
      A                 : constant List := Coeffs_Of (F);
      R                 : Long_Float;
      Psi0, E1, S2, Nf  : Long_Float := 0.0;
   begin
      Result := 0.0;
      Check_T (T, Ok, E);
      if not Ok then
         return;
      end if;
      Solve_R (A, Long_Float (T), R, Ok, E);
      if not Ok then
         return;
      end if;
      for An of A loop
         Psi0 := Psi0 + An;
         E1 := E1 + Nf * An;
         S2 := S2 + Nf * Nf * An;
         Nf := Nf + 1.0;
      end loop;
      Psi0 := R * Psi0;
      E1 := R * E1;
      S2 := R * S2;
      declare
         Ch  : constant Long_Float := 2.0 * Lf.Cosh (Psi0) + 2.0;
         K   : constant Long_Float := (1.0 - E1) * (1.0 - E1);
         Sh  : constant Long_Float := Lf.Sinh (Psi0);
         Rad : constant Long_Float :=
           2.0 * Sh * Sh * K / ((Sh * S2 + Lf.Cosh (Psi0) * K) * Ch);
      begin
         Result := Real (Rad);
      end;
      Ops.Finite (Result, Ok, E);
   exception
      when Constraint_Error =>
         Ok := False;
         E := (Kind => Not_Finite);
   end Naca6_Leading_Edge_Radius;

   procedure Naca6_Surface
     (F                  : Family;
      T, A, Design_Cl, X : Real;
      Result             : out Quad;
      Ok                 : out Boolean;
      E                  : out Error)
   is
      Mean  : N6.Pair;
      Thick : Pair;
   begin
      Result := [others => 0.0];
      Check_T (T, Ok, E);
      if not Ok then
         return;
      end if;
      N6.Naca6_Mean_Line (A, Design_Cl, X, Mean, Ok, E);
      if not Ok then
         return;
      end if;
      Naca6_Thickness (F, T, X, Thick, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         Yt : constant Real := Thick (0);
         Sl : constant Real := Mean (1);
         H  : constant Real := Ops.Hypot (1.0, Sl);
         D  : constant Real := Yt * Sl / H;
      begin
         Result := [X - D, Mean (0) + Yt / H, X + D, Mean (0) - Yt / H];
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Naca6_Surface;
end Ricemath_Aero_Basic.Naca6_Thickness;
