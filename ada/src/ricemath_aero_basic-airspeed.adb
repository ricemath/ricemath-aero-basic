with Ada.Numerics.Long_Elementary_Functions;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Solve;

package body Ricemath_Aero_Basic.Airspeed
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package Solve_L is new Ricemath_Aero_Basic.Solve (Long_Float);
   package Fn renames Ada.Numerics.Long_Elementary_Functions;

   --  Sea level air of the 1976 standard, as in src/atmosphere.rs.
   Air_Gamma : constant Long_Float := 1.4;
   Air_T0    : constant Long_Float := 288.15;
   Air_P0    : constant Long_Float := 101_325.0;
   Air_R     : constant Long_Float := 8.31432 / 0.0289644;
   Mach_Max  : constant Long_Float := 10.0;

   function A0 return Long_Float
   is (Fn.Sqrt (Air_Gamma * Air_R * Air_T0));

   function Rho0 return Long_Float
   is (Air_P0 / (Air_R * Air_T0));

   function Sound (T : Long_Float) return Long_Float
   is (Fn.Sqrt (Air_Gamma * Air_R * T));

   --  Log (1 + X) and Exp (X) - 1 without loss for small X (Kahan's forms).
   function Log1p (X : Long_Float) return Long_Float is
      U : constant Long_Float := 1.0 + X;
   begin
      return (if U = 1.0 then X else Fn.Log (U) * X / (U - 1.0));
   end Log1p;

   function Expm1 (X : Long_Float) return Long_Float is
      U : constant Long_Float := Fn.Exp (X);
   begin
      if U = 1.0 then
         return X;
      elsif U - 1.0 = -1.0 then
         return -1.0;
      end if;
      return (U - 1.0) * X / Fn.Log (U);
   end Expm1;

   --  qc / P for a Mach number: isentropic up to Mach 1, Rayleigh above.
   function Qc_Ratio (M, G : Long_Float) return Long_Float is
      E  : constant Long_Float := G / (G - 1.0);
      M2 : constant Long_Float := M * M;
      A  : Long_Float;
   begin
      if M <= 1.0 then
         return Expm1 (E * Log1p ((G - 1.0) / 2.0 * M2));
      end if;
      A := (G + 1.0) * (G + 1.0) * M2 / (4.0 * G * M2 - 2.0 * (G - 1.0));
      return Fn."**" (A, E) * (2.0 * G * M2 + 1.0 - G) / (G + 1.0) - 1.0;
   end Qc_Ratio;

   --  The Mach number for a ratio qc / P: closed form, else bisection.
   procedure Mach_Of_Ratio
     (X, G   : Long_Float;
      Name   : String;
      Result : out Long_Float;
      Ok     : out Boolean;
      E      : out Error)
   is
      Ex    : constant Long_Float := G / (G - 1.0);
      Limit : constant Long_Float := Fn."**" ((G + 1.0) / 2.0, Ex) - 1.0;

      function F (M : Long_Float) return Long_Float
      is (Qc_Ratio (M, G) - X);

      procedure Search is new Solve_L.Bisect (F);
   begin
      Result := 0.0;
      Ok := True;
      if X <= Limit then
         Result := Fn.Sqrt (2.0 / (G - 1.0) * Expm1 (Log1p (X) / Ex));
      elsif Qc_Ratio (Mach_Max, G) < X then
         Ok := False;
         E := Invalid (Name, "gives a Mach number above 10");
      else
         Search (1.0, Mach_Max, Result, Ok, E);
      end if;
   end Mach_Of_Ratio;

   procedure Mach_From_Cas_64
     (Cas, P : Long_Float;
      Result : out Long_Float;
      Ok     : out Boolean;
      E      : out Error) is
   begin
      if Cas / A0 > Mach_Max then
         Result := 0.0;
         Ok := False;
         E := Invalid ("cas", "gives a Mach number above 10");
      else
         Mach_Of_Ratio
           (Qc_Ratio (Cas / A0, Air_Gamma) * Air_P0 / P,
            Air_Gamma,
            "cas",
            Result,
            Ok,
            E);
      end if;
   end Mach_From_Cas_64;

   procedure Cas_From_Mach_64
     (M, P   : Long_Float;
      Result : out Long_Float;
      Ok     : out Boolean;
      E      : out Error) is
   begin
      Mach_Of_Ratio
        (Qc_Ratio (M, Air_Gamma) * P / Air_P0,
         Air_Gamma,
         "mach",
         Result,
         Ok,
         E);
      Result := A0 * Result;
   end Cas_From_Mach_64;

   --  The input rules of the Rust functions.
   type Rule is (Positive_Rule, Nonneg_Rule, Gamma_Rule, Recovery_Rule);

   procedure Check
     (R : Rule; Name : String; V : Real; Ok : in out Boolean; E : in out Error)
   is
   begin
      if not Ok then
         return;
      end if;
      case R is
         when Positive_Rule =>
            Ops.Check_Positive (Name, V, Ok, E);

         when Nonneg_Rule   =>
            Ops.Check_Finite (Name, V, Ok, E);
            if Ok and then V < 0.0 then
               Ok := False;
               E := Invalid (Name, "must be 0 or more");
            end if;

         when Gamma_Rule    =>
            Ops.Check_Finite (Name, V, Ok, E);
            if Ok and then V <= 1.0 then
               Ok := False;
               E := Invalid (Name, "must be greater than 1");
            end if;

         when Recovery_Rule =>
            Ops.Check_Finite (Name, V, Ok, E);
            if Ok and then (V < 0.0 or else V > 1.0) then
               Ok := False;
               E := Invalid (Name, "must be from 0 to 1");
            end if;
      end case;
   end Check;

   function L (V : Real) return Long_Float
   is (Long_Float (V));

   --  Gives the float64 value V as Real, or the Not_Finite error.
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

   procedure Impact_Pressure_Gamma
     (Mach, Static_Pressure, Gamma : Real;
      Result                       : out Real;
      Ok                           : out Boolean;
      E                            : out Error) is
   begin
      Ok := True;
      Check (Nonneg_Rule, "mach", Mach, Ok, E);
      Check (Positive_Rule, "static_pressure", Static_Pressure, Ok, E);
      Check (Gamma_Rule, "gamma", Gamma, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give
        (L (Static_Pressure) * Qc_Ratio (L (Mach), L (Gamma)), Result, Ok, E);
   end Impact_Pressure_Gamma;

   procedure Impact_Pressure
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error) is
   begin
      Impact_Pressure_Gamma
        (Mach, Static_Pressure, Real (Air_Gamma), Result, Ok, E);
   end Impact_Pressure;

   procedure Mach_From_Impact_Pressure_Gamma
     (Qc, Static_Pressure, Gamma : Real;
      Result                     : out Real;
      Ok                         : out Boolean;
      E                          : out Error)
   is
      M : Long_Float := 0.0;
   begin
      Ok := True;
      Check (Nonneg_Rule, "qc", Qc, Ok, E);
      Check (Positive_Rule, "static_pressure", Static_Pressure, Ok, E);
      Check (Gamma_Rule, "gamma", Gamma, Ok, E);
      if Ok then
         Mach_Of_Ratio
           (L (Qc) / L (Static_Pressure), L (Gamma), "qc", M, Ok, E);
      end if;
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (M, Result, Ok, E);
   end Mach_From_Impact_Pressure_Gamma;

   procedure Mach_From_Impact_Pressure
     (Qc, Static_Pressure : Real;
      Result              : out Real;
      Ok                  : out Boolean;
      E                   : out Error) is
   begin
      Mach_From_Impact_Pressure_Gamma
        (Qc, Static_Pressure, Real (Air_Gamma), Result, Ok, E);
   end Mach_From_Impact_Pressure;

   procedure Cas_From_Mach
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error)
   is
      V : Long_Float := 0.0;
   begin
      Ok := True;
      Check (Nonneg_Rule, "mach", Mach, Ok, E);
      Check (Positive_Rule, "static_pressure", Static_Pressure, Ok, E);
      if Ok then
         Cas_From_Mach_64 (L (Mach), L (Static_Pressure), V, Ok, E);
      end if;
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (V, Result, Ok, E);
   end Cas_From_Mach;

   procedure Mach_From_Cas
     (Cas, Static_Pressure : Real;
      Result               : out Real;
      Ok                   : out Boolean;
      E                    : out Error)
   is
      V : Long_Float := 0.0;
   begin
      Ok := True;
      Check (Nonneg_Rule, "cas", Cas, Ok, E);
      Check (Positive_Rule, "static_pressure", Static_Pressure, Ok, E);
      if Ok then
         Mach_From_Cas_64 (L (Cas), L (Static_Pressure), V, Ok, E);
      end if;
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (V, Result, Ok, E);
   end Mach_From_Cas;

   procedure Tas_From_Mach
     (Mach, Temperature : Real;
      Result            : out Real;
      Ok                : out Boolean;
      E                 : out Error) is
   begin
      Ok := True;
      Check (Nonneg_Rule, "mach", Mach, Ok, E);
      Check (Positive_Rule, "temperature", Temperature, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (L (Mach) * Sound (L (Temperature)), Result, Ok, E);
   end Tas_From_Mach;

   procedure Mach_From_Tas
     (Tas, Temperature : Real;
      Result           : out Real;
      Ok               : out Boolean;
      E                : out Error) is
   begin
      Ok := True;
      Check (Nonneg_Rule, "tas", Tas, Ok, E);
      Check (Positive_Rule, "temperature", Temperature, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (L (Tas) / Sound (L (Temperature)), Result, Ok, E);
   end Mach_From_Tas;

   procedure Cas_From_Tas
     (Tas, Static_Pressure, Temperature : Real;
      Result                            : out Real;
      Ok                                : out Boolean;
      E                                 : out Error)
   is
      V : Long_Float := 0.0;
   begin
      Ok := True;
      Check (Nonneg_Rule, "tas", Tas, Ok, E);
      Check (Positive_Rule, "static_pressure", Static_Pressure, Ok, E);
      Check (Positive_Rule, "temperature", Temperature, Ok, E);
      if Ok then
         Cas_From_Mach_64
           (L (Tas) / Sound (L (Temperature)), L (Static_Pressure), V, Ok, E);
      end if;
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (V, Result, Ok, E);
   end Cas_From_Tas;

   procedure Tas_From_Cas
     (Cas, Static_Pressure, Temperature : Real;
      Result                            : out Real;
      Ok                                : out Boolean;
      E                                 : out Error)
   is
      M : Long_Float := 0.0;
   begin
      Ok := True;
      Check (Nonneg_Rule, "cas", Cas, Ok, E);
      Check (Positive_Rule, "static_pressure", Static_Pressure, Ok, E);
      Check (Positive_Rule, "temperature", Temperature, Ok, E);
      if Ok then
         Mach_From_Cas_64 (L (Cas), L (Static_Pressure), M, Ok, E);
      end if;
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (M * Sound (L (Temperature)), Result, Ok, E);
   end Tas_From_Cas;

   procedure Eas_From_Mach
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error) is
   begin
      Ok := True;
      Check (Nonneg_Rule, "mach", Mach, Ok, E);
      Check (Positive_Rule, "static_pressure", Static_Pressure, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give
        (A0 * L (Mach) * Fn.Sqrt (L (Static_Pressure) / Air_P0),
         Result,
         Ok,
         E);
   end Eas_From_Mach;

   procedure Eas_From_Tas
     (Tas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
   begin
      Ok := True;
      Check (Nonneg_Rule, "tas", Tas, Ok, E);
      Check (Positive_Rule, "density", Density, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (L (Tas) * Fn.Sqrt (L (Density) / Rho0), Result, Ok, E);
   end Eas_From_Tas;

   procedure Tas_From_Eas
     (Eas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
   begin
      Ok := True;
      Check (Nonneg_Rule, "eas", Eas, Ok, E);
      Check (Positive_Rule, "density", Density, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (L (Eas) * Fn.Sqrt (Rho0 / L (Density)), Result, Ok, E);
   end Tas_From_Eas;

   procedure Eas_From_Cas
     (Cas, Static_Pressure : Real;
      Result               : out Real;
      Ok                   : out Boolean;
      E                    : out Error)
   is
      M : Long_Float := 0.0;
   begin
      Ok := True;
      Check (Nonneg_Rule, "cas", Cas, Ok, E);
      Check (Positive_Rule, "static_pressure", Static_Pressure, Ok, E);
      if Ok then
         Mach_From_Cas_64 (L (Cas), L (Static_Pressure), M, Ok, E);
      end if;
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (A0 * M * Fn.Sqrt (L (Static_Pressure) / Air_P0), Result, Ok, E);
   end Eas_From_Cas;

   procedure Dynamic_Pressure_Gamma
     (Mach, Static_Pressure, Gamma : Real;
      Result                       : out Real;
      Ok                           : out Boolean;
      E                            : out Error) is
   begin
      Ok := True;
      Check (Nonneg_Rule, "mach", Mach, Ok, E);
      Check (Positive_Rule, "static_pressure", Static_Pressure, Ok, E);
      Check (Gamma_Rule, "gamma", Gamma, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give
        (L (Gamma) / 2.0 * L (Static_Pressure) * L (Mach) * L (Mach),
         Result,
         Ok,
         E);
   end Dynamic_Pressure_Gamma;

   procedure Dynamic_Pressure
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error) is
   begin
      Dynamic_Pressure_Gamma
        (Mach, Static_Pressure, Real (Air_Gamma), Result, Ok, E);
   end Dynamic_Pressure;

   procedure Dynamic_Pressure_From_Tas
     (Tas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
   begin
      Ok := True;
      Check (Nonneg_Rule, "tas", Tas, Ok, E);
      Check (Positive_Rule, "density", Density, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (L (Density) * L (Tas) * L (Tas) * 0.5, Result, Ok, E);
   end Dynamic_Pressure_From_Tas;

   procedure Compressibility_Ratio
     (Mach : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      M : constant Long_Float := L (Mach);
   begin
      Ok := True;
      Check (Nonneg_Rule, "mach", Mach, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give
        ((if M = 0.0
          then 1.0
          else Qc_Ratio (M, Air_Gamma) / (Air_Gamma / 2.0 * M * M)),
         Result,
         Ok,
         E);
   end Compressibility_Ratio;

   function Heat (T, M, R : Long_Float) return Long_Float
   is (T * (1.0 + R * (Air_Gamma - 1.0) / 2.0 * M * M));

   procedure Total_Temperature
     (Static_Temperature, Mach, Recovery_Factor : Real;
      Result                                    : out Real;
      Ok                                        : out Boolean;
      E                                         : out Error) is
   begin
      Ok := True;
      Check (Positive_Rule, "static_temperature", Static_Temperature, Ok, E);
      Check (Nonneg_Rule, "mach", Mach, Ok, E);
      Check (Recovery_Rule, "recovery_factor", Recovery_Factor, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give
        (Heat (L (Static_Temperature), L (Mach), L (Recovery_Factor)),
         Result,
         Ok,
         E);
   end Total_Temperature;

   procedure Static_Temperature
     (Total_Temperature, Mach, Recovery_Factor : Real;
      Result                                   : out Real;
      Ok                                       : out Boolean;
      E                                        : out Error) is
   begin
      Ok := True;
      Check (Positive_Rule, "total_temperature", Total_Temperature, Ok, E);
      Check (Nonneg_Rule, "mach", Mach, Ok, E);
      Check (Recovery_Rule, "recovery_factor", Recovery_Factor, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give
        (L (Total_Temperature) / Heat (1.0, L (Mach), L (Recovery_Factor)),
         Result,
         Ok,
         E);
   end Static_Temperature;

   procedure Knots_To_Ms
     (Knots : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Ok := True;
      Ops.Check_Finite ("knots", Knots, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (L (Knots) * 1852.0 / 3600.0, Result, Ok, E);
   end Knots_To_Ms;

   procedure Feet_To_M
     (Feet : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Ok := True;
      Ops.Check_Finite ("feet", Feet, Ok, E);
      if not Ok then
         Result := 0.0;
         return;
      end if;
      Give (L (Feet) * 0.3048, Result, Ok, E);
   end Feet_To_M;
end Ricemath_Aero_Basic.Airspeed;
