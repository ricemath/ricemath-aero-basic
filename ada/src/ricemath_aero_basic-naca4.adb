with Ada.Numerics.Generic_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Solve;

package body Ricemath_Aero_Basic.Naca4
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Slv is new Ricemath_Aero_Basic.Solve (Real);
   package Fn is new Ada.Numerics.Generic_Elementary_Functions (Real);
   package Lf is new Ada.Numerics.Generic_Elementary_Functions (Long_Float);
   package Kl is new Ricemath_Aero_Basic.Constants (Long_Float);
   package Kr is new Ricemath_Aero_Basic.Constants (Real);

   procedure Check_T (T : Real; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_Positive ("t", T, Ok, E);
      if Ok and then T > 1.0 then
         Ok := False;
         E := Invalid ("t", "must be at most 1");
      end if;
   end Check_T;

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

   --  The half thickness without checks: Long_Float intermediates.
   function Thick (T, X : Real; Edge : Trailing_Edge) return Real is
      Tl : constant Long_Float := Long_Float (T);
      Xl : constant Long_Float := Long_Float (X);
      A4 : constant Long_Float := Kl.A4 (Edge);
   begin
      return
        Real
          (5.0
           * Tl
           * (0.2969 * Lf.Sqrt (Xl)
              + Xl * (-0.1260 + Xl * (-0.3516 + Xl * (0.2843 + Xl * A4)))));
   end Thick;

   function Camber_Of (M, P, X : Real) return Pair is
      Q : Real;
      C : Real;
   begin
      if M <= 0.0 then
         return [0.0, 0.0];
      elsif X < P then
         C := M / (P * P);
         return [C * (X * ((P + P) - X)), (C + C) * (P - X)];
      end if;
      Q := 1.0 - P;
      C := M / (Q * Q);
      return [C * ((1.0 - X) * (Q + (X - P))), (C + C) * (P - X)];
   end Camber_Of;

   procedure Thickness
     (T, X   : Real;
      Edge   : Trailing_Edge;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error) is
   begin
      Result := 0.0;
      Check_T (T, Ok, E);
      if Ok then
         Ops.Check_In ("x", X, 0.0, 1.0, Ok, E);
      end if;
      if Ok then
         Result := Thick (T, X, Edge);
      end if;
   end Thickness;

   procedure Camber
     (M, P, X : Real;
      Result  : out Pair;
      Ok      : out Boolean;
      E       : out Error) is
   begin
      Result := [0.0, 0.0];
      Check_Mp (M, P, Ok, E);
      if Ok then
         Ops.Check_In ("x", X, 0.0, 1.0, Ok, E);
      end if;
      if Ok then
         Result := Camber_Of (M, P, X);
         for V of Result loop
            if Ok then
               Ops.Finite (V, Ok, E);
            end if;
         end loop;
      end if;
   end Camber;

   procedure Surface
     (M, P, T, X : Real;
      Edge       : Trailing_Edge;
      Result     : out Surface_Result;
      Ok         : out Boolean;
      E          : out Error)
   is
      Mc : Pair;
      Yt : Real;
      H  : Real;
      A  : Real;
      B  : Real;
   begin
      Result := [others => 0.0];
      Check_Mp (M, P, Ok, E);
      if Ok then
         Check_T (T, Ok, E);
      end if;
      if Ok then
         Ops.Check_In ("x", X, 0.0, 1.0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      Mc := Camber_Of (M, P, X);
      for V of Mc loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
      if not Ok then
         return;
      end if;
      Yt := Thick (T, X, Edge);
      H := Ops.Hypot (1.0, Mc (1));
      A := Yt * Mc (1) / H;
      B := Yt / H;
      Result := [X - A, Mc (0) + B, X + A, Mc (0) - B];
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Surface;

   procedure Thickness_Max
     (T      : Real;
      Edge   : Trailing_Edge;
      Result : out Pair;
      Ok     : out Boolean;
      E      : out Error)
   is
      C0 : constant Long_Float := 0.148_45;
      C1 : constant Long_Float := -0.1260;
      C2 : constant Long_Float := -0.7032;
      C3 : constant Long_Float := 0.8529;
      Lo : constant Long_Float := 0.1;
      D4 : constant Real := Kr.D4 (Edge);

      function G (X : Real) return Real
      is (-(Real (C0)
            + Fn.Sqrt (X)
              * (Real (C1) + X * (Real (C2) + X * (Real (C3) + X * D4)))));

      procedure Find is new Slv.Bisect (G);
      Root : Real;
   begin
      Result := [0.0, 0.0];
      Check_T (T, Ok, E);
      if Ok then
         Find (Real (Lo), 0.5, Root, Ok, E);
      end if;
      if Ok then
         Result := [Root, Thick (T, Root, Edge)];
      end if;
   end Thickness_Max;
end Ricemath_Aero_Basic.Naca4;
