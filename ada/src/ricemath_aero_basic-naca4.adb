with Ada.Numerics.Generic_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Solve;

package body Ricemath_Aero_Basic.Naca4
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Slv is new Ricemath_Aero_Basic.Solve (Real);
   package Cst is new Ricemath_Aero_Basic.Constants (Real);
   package Lf is new Ada.Numerics.Generic_Elementary_Functions (Long_Float);
   package Rf is new Ada.Numerics.Generic_Elementary_Functions (Real);

   A4_Open   : constant Long_Float := -0.1015;
   A4_Closed : constant Long_Float := -0.1036;

   procedure Check_T (T : Real; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_Positive ("t", T, Ok, E);
      if Ok and then T > 1.0 then
         Ok := False;
         E := Invalid ("t", "must be at most 1");
      end if;
   end Check_T;

   procedure Check_MP (M, P : Real; Ok : out Boolean; E : out Error) is
   begin
      Ops.Check_In ("m", M, 0.0, 0.5, Ok, E);
      if Ok then
         Ops.Check_In ("p", P, 0.0, 1.0, Ok, E);
      end if;
      if Ok and then (P >= 1.0 or else (M > 0.0 and then P <= 0.0)) then
         Ok := False;
         E := Invalid ("p", "must be in (0, 1) when m > 0, and below 1");
      end if;
   end Check_MP;

   --  The half thickness without checks; Long_Float intermediates.
   function Yt (T, X : Real; Edge : Trailing_Edge) return Real is
      Tl : constant Long_Float := Long_Float (T);
      Xl : constant Long_Float := Long_Float (X);
      A4 : constant Long_Float := (if Edge = Open then A4_Open else A4_Closed);
   begin
      return
        Real
          (5.0
           * Tl
           * (0.2969
              * Lf.Sqrt (Xl)
              + Xl * (-0.1260 + Xl * (-0.3516 + Xl * (0.2843 + Xl * A4)))));
   end Yt;

   function Camber_Raw (M, P, X : Real) return Pair is
   begin
      if M <= 0.0 then
         return [0.0, 0.0];
      elsif X < P then
         declare
            C : constant Real := M / (P * P);
         begin
            return [C * (X * ((P + P) - X)), (C + C) * (P - X)];
         end;
      else
         declare
            Q : constant Real := 1.0 - P;
            C : constant Real := M / (Q * Q);
         begin
            return [C * ((1.0 - X) * (Q + (X - P))), (C + C) * (P - X)];
         end;
      end if;
   end Camber_Raw;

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
         Result := Yt (T, X, Edge);
      end if;
   end Thickness;

   procedure Camber
     (M, P, X : Real; Result : out Pair; Ok : out Boolean; E : out Error) is
   begin
      Result := [0.0, 0.0];
      Check_MP (M, P, Ok, E);
      if Ok then
         Ops.Check_In ("x", X, 0.0, 1.0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      Result := Camber_Raw (M, P, X);
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Camber;

   procedure Surface
     (M, P, T, X : Real;
      Edge       : Trailing_Edge;
      Result     : out Quad;
      Ok         : out Boolean;
      E          : out Error) is
   begin
      Result := [others => 0.0];
      Check_MP (M, P, Ok, E);
      if Ok then
         Check_T (T, Ok, E);
      end if;
      if Ok then
         Ops.Check_In ("x", X, 0.0, 1.0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         Cm : constant Pair := Camber_Raw (M, P, X);
      begin
         Ops.Finite (Cm (0), Ok, E);
         if Ok then
            Ops.Finite (Cm (1), Ok, E);
         end if;
         if not Ok then
            return;
         end if;
         declare
            Yv : constant Real := Yt (T, X, Edge);
            H  : constant Real := Ops.Hypot (1.0, Cm (1));
            A  : constant Real := Yv * Cm (1) / H;
            B  : constant Real := Yv / H;
         begin
            Result := [X - A, Cm (0) + B, X + A, Cm (0) - B];
         end;
      end;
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
      D4 : constant Real := Cst.D4 (Edge);

      C1 : constant Real := Real (Long_Float'(0.14845));
      C2 : constant Real := Real (Long_Float'(-0.1260));
      C3 : constant Real := Real (Long_Float'(-0.7032));
      C4 : constant Real := Real (Long_Float'(0.8529));
      Lo : constant Real := Real (Long_Float'(0.1));

      function G (X : Real) return Real
      is (-(C1 + Rf.Sqrt (X) * (C2 + X * (C3 + X * (C4 + X * D4)))));

      procedure Find is new Slv.Bisect (G);
      X : Real;
   begin
      Result := [0.0, 0.0];
      Check_T (T, Ok, E);
      if not Ok then
         return;
      end if;
      Find (Lo, 0.5, X, Ok, E);
      if Ok then
         Result := [X, Yt (T, X, Edge)];
      end if;
   end Thickness_Max;
end Ricemath_Aero_Basic.Naca4;
