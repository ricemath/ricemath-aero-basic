with Ada.Numerics.Generic_Elementary_Functions;
with Ricemath_Aero_Basic.Atmosphere;
with Ricemath_Aero_Basic.Float_Ops;
with Ricemath_Aero_Basic.Solve;

package body Ricemath_Aero_Basic.Airspeed
  with SPARK_Mode => Off
is
   package Ops is new Ricemath_Aero_Basic.Float_Ops (Real);
   package W is new Ada.Numerics.Generic_Elementary_Functions (Long_Float);
   package S is new Ricemath_Aero_Basic.Solve (Long_Float);
   package Atm is new Ricemath_Aero_Basic.Atmosphere (Long_Float);

   Air_Gamma : constant Long_Float := 1.4;
   Air_T0    : constant Long_Float := 288.15;
   Air_P0    : constant Long_Float := 101325.0;
   Air_R     : constant Long_Float := 8.31432 / 0.0289644;
   Max_Mach  : constant Long_Float := 10.0;

   function A0 return Long_Float
   is (W.Sqrt (Air_Gamma * Air_R * Air_T0));
   function Rho0 return Long_Float
   is (Air_P0 / (Air_R * Air_T0));
   function Sound (T : Long_Float) return Long_Float
   is (W.Sqrt (Air_Gamma * Air_R * T));

   --  log (1 + X) and exp (X) - 1 without loss for small X (the Kahan forms).
   function Log1p (X : Long_Float) return Long_Float is
      U : constant Long_Float := 1.0 + X;
   begin
      return (if U = 1.0 then X else W.Log (U) * X / (U - 1.0));
   end Log1p;

   function Expm1 (X : Long_Float) return Long_Float is
      U : constant Long_Float := W.Exp (X);
   begin
      if U = 1.0 then
         return X;
      elsif U - 1.0 = -1.0 then
         return -1.0;
      end if;
      return (U - 1.0) * X / W.Log (U);
   end Expm1;

   --  qc / P for Mach M: isentropic up to Mach 1, Rayleigh pitot above.
   function Qc_Ratio (M, G : Long_Float) return Long_Float is
      Ex : constant Long_Float := G / (G - 1.0);
      M2 : constant Long_Float := M * M;
      A  : Long_Float;
   begin
      if M <= 1.0 then
         return Expm1 (Ex * Log1p ((G - 1.0) / 2.0 * M2));
      end if;
      A := (G + 1.0) * (G + 1.0) * M2 / (4.0 * G * M2 - 2.0 * (G - 1.0));
      return W."**" (A, Ex) * (2.0 * G * M2 + 1.0 - G) / (G + 1.0) - 1.0;
   end Qc_Ratio;

   --  The Mach number for qc / P = X: closed form below Mach 1,
   --  else bisection.
   procedure Mach_Of_Ratio
     (X, G : Long_Float;
      Name : String;
      M    : out Long_Float;
      Ok   : out Boolean;
      E    : out Error)
   is
      Ex    : constant Long_Float := G / (G - 1.0);
      Limit : constant Long_Float := W."**" ((G + 1.0) / 2.0, Ex) - 1.0;

      function F (V : Long_Float) return Long_Float
      is (Qc_Ratio (V, G) - X);
      procedure Find is new S.Bisect (F);
   begin
      M := 0.0;
      Ok := True;
      if X <= Limit then
         M := W.Sqrt (2.0 / (G - 1.0) * Expm1 (Log1p (X) / Ex));
      elsif Qc_Ratio (Max_Mach, G) < X then
         Ok := False;
         E := Invalid (Name, "gives a Mach number above 10");
      else
         Find (1.0, Max_Mach, M, Ok, E);
      end if;
   end Mach_Of_Ratio;

   procedure Mach_From_Cas_64
     (Cas, P : Long_Float; M : out Long_Float; Ok : out Boolean; E : out Error)
   is
   begin
      M := 0.0;
      if Cas / A0 > Max_Mach then
         Ok := False;
         E := Invalid ("cas", "gives a Mach number above 10");
      else
         Mach_Of_Ratio
           (Qc_Ratio (Cas / A0, Air_Gamma) * Air_P0 / P,
            Air_Gamma,
            "cas",
            M,
            Ok,
            E);
      end if;
   end Mach_From_Cas_64;

   procedure Cas_From_Mach_64
     (M, P : Long_Float; Cas : out Long_Float; Ok : out Boolean; E : out Error)
   is
      R : Long_Float;
   begin
      Mach_Of_Ratio
        (Qc_Ratio (M, Air_Gamma) * P / Air_P0, Air_Gamma, "mach", R, Ok, E);
      Cas := A0 * R;
   end Cas_From_Mach_64;

   --  Gives V as the result when it is finite in Real, else Not_Finite.
   procedure Output
     (V : Long_Float; Result : out Real; Ok : in out Boolean; E : in out Error)
   is
   begin
      Result := 0.0;
      if not Ok then
         return;
      end if;
      if V /= V or else abs V > Long_Float (Real'Last) then
         Ok := False;
         E := (Kind => Not_Finite);
      else
         Result := Real (V);
      end if;
   end Output;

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

   procedure Positive
     (Name : String; V : Real; Ok : in out Boolean; E : in out Error) is
   begin
      if Ok then
         Ops.Check_Positive (Name, V, Ok, E);
      end if;
   end Positive;

   procedure Gamma_Ok (G : Real; Ok : in out Boolean; E : in out Error) is
   begin
      if Ok then
         Ops.Check_Finite ("gamma", G, Ok, E);
         if Ok and then G <= 1.0 then
            Ok := False;
            E := Invalid ("gamma", "must be greater than 1");
         end if;
      end if;
   end Gamma_Ok;

   procedure Recovery_Ok (R : Real; Ok : in out Boolean; E : in out Error) is
   begin
      if Ok then
         Ops.Check_In ("recovery_factor", R, 0.0, 1.0, Ok, E);
      end if;
   end Recovery_Ok;

   function Heat (T, M, R : Long_Float) return Long_Float
   is (T * (1.0 + R * (Air_Gamma - 1.0) / 2.0 * M * M));

   procedure Impact_Pressure
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error) is
   begin
      Impact_Pressure_Gamma (Mach, Static_Pressure, 1.4, Result, Ok, E);
   end Impact_Pressure;

   procedure Impact_Pressure_Gamma
     (Mach, Static_Pressure, Gamma : Real;
      Result                       : out Real;
      Ok                           : out Boolean;
      E                            : out Error) is
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      Positive ("static_pressure", Static_Pressure, Ok, E);
      Gamma_Ok (Gamma, Ok, E);
      Output
        (Long_Float (Static_Pressure)
         * Qc_Ratio (Long_Float (Mach), Long_Float (Gamma)),
         Result,
         Ok,
         E);
   end Impact_Pressure_Gamma;

   procedure Mach_From_Impact_Pressure
     (Qc, Static_Pressure : Real;
      Result              : out Real;
      Ok                  : out Boolean;
      E                   : out Error) is
   begin
      Mach_From_Impact_Pressure_Gamma
        (Qc, Static_Pressure, 1.4, Result, Ok, E);
   end Mach_From_Impact_Pressure;

   procedure Mach_From_Impact_Pressure_Gamma
     (Qc, Static_Pressure, Gamma : Real;
      Result                     : out Real;
      Ok                         : out Boolean;
      E                          : out Error)
   is
      M : Long_Float;
   begin
      Ok := True;
      Nonneg ("qc", Qc, Ok, E);
      Positive ("static_pressure", Static_Pressure, Ok, E);
      Gamma_Ok (Gamma, Ok, E);
      M := 0.0;
      if Ok then
         Mach_Of_Ratio
           (Long_Float (Qc) / Long_Float (Static_Pressure),
            Long_Float (Gamma),
            "qc",
            M,
            Ok,
            E);
      end if;
      Output (M, Result, Ok, E);
   end Mach_From_Impact_Pressure_Gamma;

   procedure Cas_From_Mach
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error)
   is
      V : Long_Float;
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      Positive ("static_pressure", Static_Pressure, Ok, E);
      V := 0.0;
      if Ok then
         Cas_From_Mach_64
           (Long_Float (Mach), Long_Float (Static_Pressure), V, Ok, E);
      end if;
      Output (V, Result, Ok, E);
   end Cas_From_Mach;

   procedure Mach_From_Cas
     (Cas, Static_Pressure : Real;
      Result               : out Real;
      Ok                   : out Boolean;
      E                    : out Error)
   is
      V : Long_Float;
   begin
      Ok := True;
      Nonneg ("cas", Cas, Ok, E);
      Positive ("static_pressure", Static_Pressure, Ok, E);
      V := 0.0;
      if Ok then
         Mach_From_Cas_64
           (Long_Float (Cas), Long_Float (Static_Pressure), V, Ok, E);
      end if;
      Output (V, Result, Ok, E);
   end Mach_From_Cas;

   procedure Tas_From_Mach
     (Mach, Temperature : Real;
      Result            : out Real;
      Ok                : out Boolean;
      E                 : out Error) is
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      Positive ("temperature", Temperature, Ok, E);
      Output
        (Long_Float (Mach) * Sound (Long_Float (Temperature)), Result, Ok, E);
   end Tas_From_Mach;

   procedure Mach_From_Tas
     (Tas, Temperature : Real;
      Result           : out Real;
      Ok               : out Boolean;
      E                : out Error) is
   begin
      Ok := True;
      Nonneg ("tas", Tas, Ok, E);
      Positive ("temperature", Temperature, Ok, E);
      Output
        (Long_Float (Tas) / Sound (Long_Float (Temperature)), Result, Ok, E);
   end Mach_From_Tas;

   procedure Cas_From_Tas
     (Tas, Static_Pressure, Temperature : Real;
      Result                            : out Real;
      Ok                                : out Boolean;
      E                                 : out Error)
   is
      V : Long_Float;
   begin
      Ok := True;
      Nonneg ("tas", Tas, Ok, E);
      Positive ("static_pressure", Static_Pressure, Ok, E);
      Positive ("temperature", Temperature, Ok, E);
      V := 0.0;
      if Ok then
         Cas_From_Mach_64
           (Long_Float (Tas) / Sound (Long_Float (Temperature)),
            Long_Float (Static_Pressure),
            V,
            Ok,
            E);
      end if;
      Output (V, Result, Ok, E);
   end Cas_From_Tas;

   procedure Tas_From_Cas
     (Cas, Static_Pressure, Temperature : Real;
      Result                            : out Real;
      Ok                                : out Boolean;
      E                                 : out Error)
   is
      V : Long_Float;
   begin
      Ok := True;
      Nonneg ("cas", Cas, Ok, E);
      Positive ("static_pressure", Static_Pressure, Ok, E);
      Positive ("temperature", Temperature, Ok, E);
      V := 0.0;
      if Ok then
         Mach_From_Cas_64
           (Long_Float (Cas), Long_Float (Static_Pressure), V, Ok, E);
         V := V * Sound (Long_Float (Temperature));
      end if;
      Output (V, Result, Ok, E);
   end Tas_From_Cas;

   procedure Eas_From_Mach
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error) is
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      Positive ("static_pressure", Static_Pressure, Ok, E);
      Output
        (A0
         * Long_Float (Mach)
         * W.Sqrt (Long_Float (Static_Pressure) / Air_P0),
         Result,
         Ok,
         E);
   end Eas_From_Mach;

   procedure Eas_From_Tas
     (Tas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
   begin
      Ok := True;
      Nonneg ("tas", Tas, Ok, E);
      Positive ("density", Density, Ok, E);
      Output
        (Long_Float (Tas) * W.Sqrt (Long_Float (Density) / Rho0),
         Result,
         Ok,
         E);
   end Eas_From_Tas;

   procedure Tas_From_Eas
     (Eas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
   begin
      Ok := True;
      Nonneg ("eas", Eas, Ok, E);
      Positive ("density", Density, Ok, E);
      Output
        (Long_Float (Eas) * W.Sqrt (Rho0 / Long_Float (Density)),
         Result,
         Ok,
         E);
   end Tas_From_Eas;

   procedure Eas_From_Cas
     (Cas, Static_Pressure : Real;
      Result               : out Real;
      Ok                   : out Boolean;
      E                    : out Error)
   is
      V : Long_Float;
   begin
      Ok := True;
      Nonneg ("cas", Cas, Ok, E);
      Positive ("static_pressure", Static_Pressure, Ok, E);
      V := 0.0;
      if Ok then
         Mach_From_Cas_64
           (Long_Float (Cas), Long_Float (Static_Pressure), V, Ok, E);
         V := A0 * V * W.Sqrt (Long_Float (Static_Pressure) / Air_P0);
      end if;
      Output (V, Result, Ok, E);
   end Eas_From_Cas;

   procedure Dynamic_Pressure
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error) is
   begin
      Dynamic_Pressure_Gamma (Mach, Static_Pressure, 1.4, Result, Ok, E);
   end Dynamic_Pressure;

   procedure Dynamic_Pressure_Gamma
     (Mach, Static_Pressure, Gamma : Real;
      Result                       : out Real;
      Ok                           : out Boolean;
      E                            : out Error) is
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      Positive ("static_pressure", Static_Pressure, Ok, E);
      Gamma_Ok (Gamma, Ok, E);
      Output
        (Long_Float (Gamma)
         / 2.0
         * Long_Float (Static_Pressure)
         * Long_Float (Mach)
         * Long_Float (Mach),
         Result,
         Ok,
         E);
   end Dynamic_Pressure_Gamma;

   procedure Dynamic_Pressure_From_Tas
     (Tas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
   begin
      Ok := True;
      Nonneg ("tas", Tas, Ok, E);
      Positive ("density", Density, Ok, E);
      Output
        (0.5 * Long_Float (Density) * Long_Float (Tas) * Long_Float (Tas),
         Result,
         Ok,
         E);
   end Dynamic_Pressure_From_Tas;

   procedure Compressibility_Ratio
     (Mach : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      V : Long_Float;
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      V := 1.0;
      if Ok and then Mach > 0.0 then
         V :=
           Qc_Ratio (Long_Float (Mach), Air_Gamma)
           / (Air_Gamma / 2.0 * Long_Float (Mach) * Long_Float (Mach));
      end if;
      Output (V, Result, Ok, E);
   end Compressibility_Ratio;

   procedure Total_Temperature
     (Static_Temperature, Mach, Recovery_Factor : Real;
      Result                                    : out Real;
      Ok                                        : out Boolean;
      E                                         : out Error) is
   begin
      Ok := True;
      Positive ("static_temperature", Static_Temperature, Ok, E);
      Nonneg ("mach", Mach, Ok, E);
      Recovery_Ok (Recovery_Factor, Ok, E);
      Output
        (Heat
           (Long_Float (Static_Temperature),
            Long_Float (Mach),
            Long_Float (Recovery_Factor)),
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
      Positive ("total_temperature", Total_Temperature, Ok, E);
      Nonneg ("mach", Mach, Ok, E);
      Recovery_Ok (Recovery_Factor, Ok, E);
      Output
        (Long_Float (Total_Temperature)
         / Heat (1.0, Long_Float (Mach), Long_Float (Recovery_Factor)),
         Result,
         Ok,
         E);
   end Static_Temperature;

   procedure Knots_To_Ms
     (Knots : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Ok := True;
      Ops.Check_Finite ("knots", Knots, Ok, E);
      Output (Long_Float (Knots) * 1852.0 / 3600.0, Result, Ok, E);
   end Knots_To_Ms;

   procedure Feet_To_M
     (Feet : Real; Result : out Real; Ok : out Boolean; E : out Error) is
   begin
      Ok := True;
      Ops.Check_Finite ("feet", Feet, Ok, E);
      Output (Long_Float (Feet) * 0.3048, Result, Ok, E);
   end Feet_To_M;

   --  The standard T and P at Altitude (the _at_altitude forms).
   procedure Air_At
     (Altitude : Real;
      T, P     : out Long_Float;
      Ok       : in out Boolean;
      E        : in out Error)
   is
      S   : Atm.State;
      Ok2 : Boolean;
   begin
      T := 0.0;
      P := 1.0;
      if not Ok then
         return;
      end if;
      Atm.Standard_Atmosphere (Long_Float (Altitude), S, Ok2, E);
      if not Ok2 then
         Ok := False;
         return;
      end if;
      T := S (0);
      P := S (1);
   end Air_At;

   procedure Cas_From_Mach_At_Altitude
     (Mach, Altitude : Real;
      Result         : out Real;
      Ok             : out Boolean;
      E              : out Error)
   is
      T, P, V : Long_Float;
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      Air_At (Altitude, T, P, Ok, E);
      V := 0.0;
      if Ok then
         Cas_From_Mach_64 (Long_Float (Mach), P, V, Ok, E);
      end if;
      Output (V, Result, Ok, E);
   end Cas_From_Mach_At_Altitude;

   procedure Mach_From_Cas_At_Altitude
     (Cas, Altitude : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      T, P, V : Long_Float;
   begin
      Ok := True;
      Nonneg ("cas", Cas, Ok, E);
      Air_At (Altitude, T, P, Ok, E);
      V := 0.0;
      if Ok then
         Mach_From_Cas_64 (Long_Float (Cas), P, V, Ok, E);
      end if;
      Output (V, Result, Ok, E);
   end Mach_From_Cas_At_Altitude;

   procedure Tas_From_Mach_At_Altitude
     (Mach, Altitude : Real;
      Result         : out Real;
      Ok             : out Boolean;
      E              : out Error)
   is
      T, P : Long_Float;
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      Air_At (Altitude, T, P, Ok, E);
      Output (Long_Float (Mach) * Sound (T), Result, Ok, E);
   end Tas_From_Mach_At_Altitude;

   procedure Tas_From_Cas_At_Altitude
     (Cas, Altitude : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      T, P, M : Long_Float;
   begin
      Ok := True;
      Nonneg ("cas", Cas, Ok, E);
      Air_At (Altitude, T, P, Ok, E);
      M := 0.0;
      if Ok then
         Mach_From_Cas_64 (Long_Float (Cas), P, M, Ok, E);
      end if;
      Output (M * Sound (T), Result, Ok, E);
   end Tas_From_Cas_At_Altitude;

   procedure Cas_From_Tas_At_Altitude
     (Tas, Altitude : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      T, P, V : Long_Float;
   begin
      Ok := True;
      Nonneg ("tas", Tas, Ok, E);
      Air_At (Altitude, T, P, Ok, E);
      V := 0.0;
      if Ok then
         Cas_From_Mach_64 (Long_Float (Tas) / Sound (T), P, V, Ok, E);
      end if;
      Output (V, Result, Ok, E);
   end Cas_From_Tas_At_Altitude;

   procedure Eas_From_Cas_At_Altitude
     (Cas, Altitude : Real; Result : out Real; Ok : out Boolean; E : out Error)
   is
      T, P, M : Long_Float;
   begin
      Ok := True;
      Nonneg ("cas", Cas, Ok, E);
      Air_At (Altitude, T, P, Ok, E);
      M := 0.0;
      if Ok then
         Mach_From_Cas_64 (Long_Float (Cas), P, M, Ok, E);
      end if;
      Output (A0 * M * W.Sqrt (P / Air_P0), Result, Ok, E);
   end Eas_From_Cas_At_Altitude;

   procedure Dynamic_Pressure_At_Altitude
     (Mach, Altitude : Real;
      Result         : out Real;
      Ok             : out Boolean;
      E              : out Error)
   is
      T, P : Long_Float;
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      Air_At (Altitude, T, P, Ok, E);
      Output
        (Air_Gamma / 2.0 * P * Long_Float (Mach) * Long_Float (Mach),
         Result,
         Ok,
         E);
   end Dynamic_Pressure_At_Altitude;
   procedure Impact_Pressure_At_Altitude
     (Mach, Altitude : Real;
      Result         : out Real;
      Ok             : out Boolean;
      E              : out Error)
   is
      T, P : Long_Float;
   begin
      Ok := True;
      Nonneg ("mach", Mach, Ok, E);
      Air_At (Altitude, T, P, Ok, E);
      Output (P * Qc_Ratio (Long_Float (Mach), Air_Gamma), Result, Ok, E);
   end Impact_Pressure_At_Altitude;
end Ricemath_Aero_Basic.Airspeed;
