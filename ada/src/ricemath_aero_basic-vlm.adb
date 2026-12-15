with Ada.Numerics;
with Ada.Numerics.Generic_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Vlm
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Elementary is new Ada.Numerics.Generic_Elementary_Functions (Real);

   Pi_R      : constant Real := Real (Ada.Numerics.Pi);
   Limit     : constant Long_Float := 1.4;
   Sweep_Max : constant Real := Real (Limit);

   type Point is array (0 .. 1) of Real;

   --  The wing: root chord, taper and the tangent of the sweep.
   type Wing is record
      Cr    : Real;
      Taper : Real;
      Tl    : Real;
   end record;

   function Chord (W : Wing; Y : Real) return Real
   is (W.Cr * (1.0 - (1.0 - W.Taper) * abs Y));

   function At_Fraction (W : Wing; Y, F : Real) return Point
   is ([abs Y * W.Tl + Chord (W, Y) * F, Y]);

   function Edge_Y (K, N : Natural) return Real
   is (-1.0 + 2.0 * Real (K) / Real (N));

   function Ctrl_Y (I, N : Natural) return Real
   is (-1.0 + Real (2 * I + 1) / Real (N));

   --  The velocity factor of one trailing leg seen from P (leg start A).
   function Leg (P, A : Point; Fp : Real) return Real is
      Rx : constant Real := P (0) - A (0);
      Ry : constant Real := P (1) - A (1);
   begin
      return (Rx / Ops.Hypot (Rx, Ry) + 1.0) / (Fp * Ry);
   end Leg;

   --  The velocity w at P of the horseshoe with the bound segment A to B.
   function Horseshoe (P, A, B : Point) return Real is
      Fp  : constant Real := 4.0 * Pi_R;
      R0x : constant Real := B (0) - A (0);
      R0y : constant Real := B (1) - A (1);
      R1x : constant Real := P (0) - A (0);
      R1y : constant Real := P (1) - A (1);
      R2x : constant Real := P (0) - B (0);
      R2y : constant Real := P (1) - B (1);
      N1  : constant Real := Ops.Hypot (R1x, R1y);
      N2  : constant Real := Ops.Hypot (R2x, R2y);
      Cz  : constant Real := R1x * R2y - R1y * R2x;
      D   : constant Real :=
        R0x * (R1x / N1 - R2x / N2) + R0y * (R1y / N1 - R2y / N2);
   begin
      return D / (Fp * Cz) - Leg (P, A, Fp) + Leg (P, B, Fp);
   end Horseshoe;

   --  Row I holds the influence of every horseshoe, then the right side.
   procedure Fill
     (W : Wing; Alpha : Real; N : Positive; Sys : in out Lin.Real_Array) is
   begin
      for I in 0 .. N - 1 loop
         declare
            P    : constant Point := At_Fraction (W, Ctrl_Y (I, N), 0.75);
            Base : constant Natural := Sys'First + I * (N + 1);
         begin
            for K in 0 .. N - 1 loop
               Sys (Base + K) :=
                 Horseshoe
                   (P,
                    At_Fraction (W, Edge_Y (K, N), 0.25),
                    At_Fraction (W, Edge_Y (K + 1, N), 0.25));
            end loop;
            Sys (Base + N) := -Ops.Sin (Alpha);
         end;
      end loop;
   end Fill;

   --  The Trefftz plane sum of Gamma_i w_i dy of the solved system.
   function Trefftz (Sys : Lin.Real_Array; N : Positive; Dy : Real) return Real
   is
      Di : Real := 0.0;
   begin
      for I in 0 .. N - 1 loop
         declare
            Yi : constant Real := Ctrl_Y (I, N);
            Wi : Real := 0.0;
         begin
            for K in 0 .. N - 1 loop
               Wi :=
                 Wi
                 + Sys (Sys'First + K * (N + 1) + N)
                   * (1.0
                      / (Yi - Edge_Y (K + 1, N))
                      - 1.0 / (Yi - Edge_Y (K, N)))
                   / (Pi_R + Pi_R);
            end loop;
            Di := Di + Sys (Sys'First + I * (N + 1) + N) * Wi * Dy;
         end;
      end loop;
      return Di;
   end Trefftz;

   procedure Check
     (Aspect_Ratio, Taper, Sweep, Alpha : Real;
      N, Work_Length                    : Integer;
      Ok                                : out Boolean;
      E                                 : out Error) is
   begin
      Ops.Check_Positive ("aspect_ratio", Aspect_Ratio, Ok, E);
      if Ok then
         Ops.Check_In ("taper", Taper, 0.0, 10.0, Ok, E);
      end if;
      if Ok then
         Ops.Check_In ("sweep", Sweep, -Sweep_Max, Sweep_Max, Ok, E);
      end if;
      if Ok then
         Ops.Check_Finite ("alpha", Alpha, Ok, E);
      end if;
      if Ok and then (N mod 2 /= 0 or else N not in 2 .. 500) then
         Ok := False;
         E := Invalid ("n", "must be even and in 2..=500");
      end if;
      if Ok and then Work_Length < N * (N + 1) then
         Ok := False;
         E := Invalid ("work", "is shorter than n * (n + 1)");
      end if;
   end Check;

   procedure Vlm
     (Aspect_Ratio, Taper, Sweep, Alpha : Real;
      N                                 : Integer;
      Work                              : in out Lin.Real_Array;
      Result                            : out Pair;
      Ok                                : out Boolean;
      E                                 : out Error) is
   begin
      Result := [others => 0.0];
      Check (Aspect_Ratio, Taper, Sweep, Alpha, N, Work'Length, Ok, E);
      if not Ok then
         return;
      end if;
      declare
         Area : constant Real := 4.0 / Aspect_Ratio;
         W    : constant Wing :=
           (Cr    => Area / (1.0 + Taper),
            Taper => Taper,
            Tl    => Elementary.Tan (Sweep));
         Last : constant Natural := Work'First + N * (N + 1) - 1;
         Dy   : constant Real := 2.0 / Real (N);
         Tot  : Real := 0.0;
      begin
         Fill (W, Alpha, N, Work (Work'First .. Last));
         Lin.Solve_Dense (Work (Work'First .. Last), N, Ok, E);
         if not Ok then
            return;
         end if;
         for I in 0 .. N - 1 loop
            Tot := Tot + Work (Work'First + I * (N + 1) + N);
         end loop;
         Result :=
           [2.0 * Tot * Dy / Area,
            -Trefftz (Work (Work'First .. Last), N, Dy) / Area];
         for V of Result loop
            if Ok then
               Ops.Finite (V, Ok, E);
            end if;
         end loop;
      end;
   end Vlm;
end Ricemath_Aero_Basic.Vlm;
