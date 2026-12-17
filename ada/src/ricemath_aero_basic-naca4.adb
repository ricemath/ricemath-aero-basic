with Ada.Numerics.Long_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Naca4
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Cst is new Ricemath_Aero_Basic.Constants (Long_Float);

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

   --  The thickness is evaluated in Long_Float, as in Rust.
   function Thickness (T, X : Real; Edge : Trailing_Edge) return Real is
      Tt : constant Long_Float := Long_Float (T);
      Xx : constant Long_Float := Long_Float (X);
      A4 : constant Long_Float := Cst.A4 (Edge);
   begin
      return
        Real
          (5.0
           * Tt
           * (0.2969
              * Ada.Numerics.Long_Elementary_Functions.Sqrt (Xx)
              + Xx * (-0.1260 + Xx * (-0.3516 + Xx * (0.2843 + Xx * A4)))));
   end Thickness;

   --  Camber: [yc, slope].
   procedure Camber (M, P, X : Real; Yc, Slope : out Real) is
   begin
      if M <= 0.0 then
         Yc := 0.0;
         Slope := 0.0;
      elsif X < P then
         declare
            C : constant Real := M / (P * P);
         begin
            Yc := C * (X * ((P + P) - X));
            Slope := (C + C) * (P - X);
         end;
      else
         declare
            Q : constant Real := 1.0 - P;
            C : constant Real := M / (Q * Q);
         begin
            Yc := C * ((1.0 - X) * (Q + (X - P)));
            Slope := (C + C) * (P - X);
         end;
      end if;
   end Camber;

   procedure Surface
     (M, P, T, X : Real;
      Edge       : Trailing_Edge;
      Result     : out Quad;
      Ok         : out Boolean;
      E          : out Error)
   is
      Yc, Slope : Real;
   begin
      Result := [others => 0.0];
      Check_Mp (M, P, Ok, E);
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
      if not Ok then
         return;
      end if;
      Camber (M, P, X, Yc, Slope);
      Ops.Finite (Yc, Ok, E);
      if Ok then
         Ops.Finite (Slope, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         Yt : constant Real := Thickness (T, X, Edge);
         H  : constant Real := Ops.Hypot (1.0, Slope);
         A  : constant Real := Yt * Slope / H;
         B  : constant Real := Yt / H;
      begin
         Result := [X - A, Yc + B, X + A, Yc - B];
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Surface;
end Ricemath_Aero_Basic.Naca4;
