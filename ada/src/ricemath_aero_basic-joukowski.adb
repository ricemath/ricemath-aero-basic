with Ada.Numerics;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Solve;

package body Ricemath_Aero_Basic.Joukowski
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Slv is new Ricemath_Aero_Basic.Solve (Real);

   Pi_L    : constant Long_Float := Ada.Numerics.Pi;
   Pi_R    : constant Real := Real (Pi_L);
   Half_Pi : constant Real := Real (Pi_L / 2.0);

   procedure Check_Offsets
     (Mux, Muy : Real; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_In ("mux", Mux, 0.0, 0.5, Ok, E);
      if Ok then
         Ops.Check_In ("muy", Muy, 0.0, 0.5, Ok, E);
      end if;
   end Check_Offsets;

   function Circle (Mux, Muy, R, Theta : Real) return Pair
   is ([R * Ops.Cos (Theta) - Mux, Muy + R * Ops.Sin (Theta)]);

   function Map (Xi, Eta : Real) return Pair is
      D : constant Real := Xi * Xi + Eta * Eta;
   begin
      return [Xi + Xi / D, Eta - Eta / D];
   end Map;

   procedure Point
     (Mux, Muy, Theta : Real;
      Result          : out Pair;
      Ok              : out Boolean;
      E               : out Error) is
   begin
      Result := [0.0, 0.0];
      Check_Offsets (Mux, Muy, Ok, E);
      if Ok then
         Ops.Check_Finite ("theta", Theta, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         R : constant Real := Ops.Hypot (1.0 + Mux, Muy);
         C : constant Pair := Circle (Mux, Muy, R, Theta);
      begin
         Result := Map (C (0), C (1));
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Point;

   procedure Lift
     (Mux, Muy, Alpha : Real;
      Result          : out Lift_Result;
      Ok              : out Boolean;
      E               : out Error)
   is
      R     : Real;
      Gamma : Real;
      Theta : Real;
      Chord : Real;

      --  dx/dtheta of the mapped surface.
      function Dx (Th : Real) return Real is
         C    : constant Pair := Circle (Mux, Muy, R, Th);
         Dxi  : constant Real := -R * Ops.Sin (Th);
         Deta : constant Real := R * Ops.Cos (Th);
         Rho  : constant Real := C (0) * C (0) + C (1) * C (1);
         Drho : constant Real := 2.0 * (C (0) * Dxi + C (1) * Deta);
      begin
         return Dxi + (Dxi * Rho - C (0) * Drho) / (Rho * Rho);
      end Dx;

      procedure Find is new Slv.Bisect (Dx);
   begin
      Result := [others => 0.0];
      Check_Offsets (Mux, Muy, Ok, E);
      if Ok then
         Ops.Check_Finite ("alpha", Alpha, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      R := Ops.Hypot (1.0 + Mux, Muy);
      Gamma := 4.0 * Pi_R * R * Ops.Sin (Alpha + Ops.Atan2 (Muy, 1.0 + Mux));
      Find (Half_Pi, 3.0 * Half_Pi, Theta, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         C : constant Pair := Circle (Mux, Muy, R, Theta);
         P : constant Pair := Map (C (0), C (1));
      begin
         Chord := 2.0 - P (0);
      end;
      Result := [(Gamma + Gamma) / Chord, Chord, Gamma];
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Lift;

   procedure Cp
     (Mux, Muy, Alpha, Theta : Real;
      Result                 : out Real;
      Ok                     : out Boolean;
      E                      : out Error) is
   begin
      Result := 0.0;
      Check_Offsets (Mux, Muy, Ok, E);
      if Ok then
         Ops.Check_Finite ("alpha", Alpha, Ok, E);
      end if;
      if Ok then
         Ops.Check_Finite ("theta", Theta, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         R    : constant Real := Ops.Hypot (1.0 + Mux, Muy);
         C    : constant Pair := Circle (Mux, Muy, R, Theta);
         Xi   : constant Real := C (0);
         Eta  : constant Real := C (1);
         Beta : constant Real := Ops.Atan2 (Muy, 1.0 + Mux);
         Q    : constant Real :=
           2.0 * (Ops.Sin (Theta - Alpha) + Ops.Sin (Alpha + Beta));
         D    : constant Real :=
           Ops.Hypot ((Xi * Xi - Eta * Eta) - 1.0, 2.0 * Xi * Eta)
           / (Xi * Xi + Eta * Eta);
         V    : constant Real := Q / D;
      begin
         Result := 1.0 - V * V;
      end;
      Ops.Finite (Result, Ok, E);
   end Cp;
end Ricemath_Aero_Basic.Joukowski;
