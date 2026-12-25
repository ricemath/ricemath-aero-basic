with Ada.Numerics.Long_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;

package body Ricemath_Aero_Basic.Viscosity
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Fn renames Ada.Numerics.Long_Elementary_Functions;

   --  Air of the 1976 standard, as in src/atmosphere.rs.
   Air_Gamma : constant Long_Float := 1.4;
   Air_R     : constant Long_Float := 8.31432 / 0.0289644;

   --  A positive input; Ok stays False after the first error.
   procedure Positive
     (Name : String; V : Real; Ok : in out Boolean; E : in out Error) is
   begin
      if Ok then
         Ops.Check_Positive (Name, V, Ok, E);
      end if;
   end Positive;

   procedure Nonneg
     (Name : String; V : Real; Ok : in out Boolean; E : in out Error) is
   begin
      if Ok then
         Ops.Check_Finite (Name, V, Ok, E);
         if Ok and then V < 0.0 then
            Ok := False;
            E := Invalid (Name, "must be 0 or more");
         end if;
      end if;
   end Nonneg;

   procedure Give
     (V : Long_Float; Result : out Real; Ok : in out Boolean; E : in out Error)
   is
   begin
      Result := 0.0;
      if not Ok then
         return;
      end if;
      Ok := abs V <= Long_Float (Real'Last);
      if Ok then
         Result := Real (V);
         Ops.Finite (Result, Ok, E);
      else
         E := (Kind => Not_Finite);
      end if;
   end Give;

   procedure Sutherland_Viscosity
     (T, Mu_Ref, T_Ref, S : Real;
      Result              : out Real;
      Ok                  : out Boolean;
      E                   : out Error)
   is
      R : constant Long_Float := Long_Float (T) / Long_Float (T_Ref);
   begin
      Ok := True;
      Positive ("t", T, Ok, E);
      Positive ("mu_ref", Mu_Ref, Ok, E);
      Positive ("t_ref", T_Ref, Ok, E);
      Nonneg ("s", S, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give
        (Long_Float (Mu_Ref)
         * R
         * Fn.Sqrt (R)
         * (Long_Float (T_Ref) + Long_Float (S))
         / (Long_Float (T) + Long_Float (S)),
         Result,
         Ok,
         E);
   end Sutherland_Viscosity;

   procedure Kinematic_Viscosity
     (Mu, Density : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
   begin
      Ok := True;
      Positive ("mu", Mu, Ok, E);
      Positive ("density", Density, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (Long_Float (Mu) / Long_Float (Density), Result, Ok, E);
   end Kinematic_Viscosity;

   procedure Reynolds_Number
     (Density, Speed, Length, Mu : Real;
      Result                     : out Real;
      Ok                         : out Boolean;
      E                          : out Error) is
   begin
      Ok := True;
      Positive ("density", Density, Ok, E);
      Nonneg ("speed", Speed, Ok, E);
      Positive ("length", Length, Ok, E);
      Positive ("mu", Mu, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give
        (Long_Float (Density)
         * Long_Float (Speed)
         * Long_Float (Length)
         / Long_Float (Mu),
         Result,
         Ok,
         E);
   end Reynolds_Number;

   procedure Reynolds_Per_Length
     (Mach, Static_Pressure, Temperature, Mu : Real;
      Result                                 : out Real;
      Ok                                     : out Boolean;
      E                                      : out Error)
   is
      T : constant Long_Float := Long_Float (Temperature);
      P : constant Long_Float := Long_Float (Static_Pressure);
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      Positive ("static_pressure", Static_Pressure, Ok, E);
      Positive ("temperature", Temperature, Ok, E);
      Positive ("mu", Mu, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give
        (P
         / (Air_R * T)
         * Long_Float (Mach)
         * Fn.Sqrt (Air_Gamma * Air_R * T)
         / Long_Float (Mu),
         Result,
         Ok,
         E);
   end Reynolds_Per_Length;
end Ricemath_Aero_Basic.Viscosity;
