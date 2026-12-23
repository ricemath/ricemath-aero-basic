with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Naca4;

package body Ricemath_Aero_Basic.Naca5_Reflexed
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package N4 is new Ricemath_Aero_Basic.Naca4 (Real);

   procedure Naca5_Reflex_Constants
     (Designation : Integer;
      Result      : out Triple;
      Ok          : out Boolean;
      E           : out Error)
   is
      P, M, K1 : Long_Float;
   begin
      Result := [others => 0.0];
      Ok := True;
      case Designation is
         when 221    =>
            P := 0.10;
            M := 0.1300;
            K1 := 51.99;

         when 231    =>
            P := 0.15;
            M := 0.2170;
            K1 := 15.793;

         when 241    =>
            P := 0.20;
            M := 318.0 / 1000.0;
            K1 := 6.520;

         when 251    =>
            P := 0.25;
            M := 0.4410;
            K1 := 3.191;

         when others =>
            Ok := False;
            E := Invalid ("designation", "must be one of 221, 231, 241, 251");
            return;
      end case;
      Result :=
        [Real (M),
         Real (K1),
         Real
           ((3.0 * (M - P) * (M - P) - M * M * M)
            / ((1.0 - M) * (1.0 - M) * (1.0 - M)))];
   end Naca5_Reflex_Constants;

   procedure Naca5_Reflex_Camber
     (Designation : Integer;
      Design_Cl   : Real;
      X           : Real;
      Result      : out Pair;
      Ok          : out Boolean;
      E           : out Error)
   is
      C : Triple;
   begin
      Result := [0.0, 0.0];
      Naca5_Reflex_Constants (Designation, C, Ok, E);
      if Ok then
         Ops.Check_Positive ("design_cl", Design_Cl, Ok, E);
      end if;
      if Ok and then Design_Cl > 2.0 then
         Ok := False;
         E := Invalid ("design_cl", "must be in (0, 2]");
      end if;
      if Ok then
         Ops.Check_In ("x", X, 0.0, 1.0, Ok, E);
      end if;
      if not Ok then
         return;
      end if;
      declare
         M      : constant Real := C (0);
         K1     : constant Real := C (1) * (Design_Cl / 0.3);
         Ratio  : constant Real := C (2);
         A      : constant Real := X - M;
         Om     : constant Real := 1.0 - M;
         Common : constant Real := Ratio * Om * Om * Om + M * M * M;
         Cube   : constant Real :=
           (if X < M then A * A * A else Ratio * (A * A * A));
         Sq     : constant Real := (if X < M then A * A else Ratio * (A * A));
      begin
         Result :=
           [K1 / 6.0 * (Cube - Common * X + M * M * M),
            K1 / 6.0 * (3.0 * Sq - Common)];
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Naca5_Reflex_Camber;

   procedure Naca5_Reflex_Surface
     (Designation : Integer;
      Design_Cl   : Real;
      T           : Real;
      X           : Real;
      Edge        : Trailing_Edge;
      Result      : out Quad;
      Ok          : out Boolean;
      E           : out Error)
   is
      Mean : Pair;
   begin
      Result := [others => 0.0];
      Naca5_Reflex_Camber (Designation, Design_Cl, X, Mean, Ok, E);
      if Ok then
         Ops.Check_Positive ("t", T, Ok, E);
      end if;
      if Ok and then T > 1.0 then
         Ok := False;
         E := Invalid ("t", "must be at most 1");
      end if;
      if not Ok then
         return;
      end if;
      declare
         Yt : constant Real := N4.Thickness (T, X, Edge);
         H  : constant Real := Ops.Hypot (1.0, Mean (1));
         A  : constant Real := Yt * Mean (1) / H;
         B  : constant Real := Yt / H;
      begin
         Result := [X - A, Mean (0) + B, X + A, Mean (0) - B];
      end;
      for V of Result loop
         if Ok then
            Ops.Finite (V, Ok, E);
         end if;
      end loop;
   end Naca5_Reflex_Surface;
end Ricemath_Aero_Basic.Naca5_Reflexed;
