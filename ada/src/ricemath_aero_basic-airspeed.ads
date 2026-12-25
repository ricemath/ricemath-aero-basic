--  Native airspeed functions: src/airspeed.rs defines them (go/airspeed.go
--  guides). Units: Pa, K, m/s, kg/m^3; Mach and ratios have no unit.
--  Every procedure gives Ok = False and an Error value for a bad input.
--  The _at_altitude and _u forms of Rust are not here: the standard
--  atmosphere and Measured values are not in this package.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Airspeed with
    SPARK_Mode => Off  --  Float arithmetic and elementary functions.
is
   --  qc in Pa, gamma 1.4, both branches.
   procedure Impact_Pressure
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error);

   --  qc in Pa.
   procedure Impact_Pressure_Gamma
     (Mach, Static_Pressure, Gamma : Real;
      Result                       : out Real;
      Ok                           : out Boolean;
      E                            : out Error);

   --  Mach number, gamma 1.4.
   procedure Mach_From_Impact_Pressure
     (Qc, Static_Pressure : Real;
      Result              : out Real;
      Ok                  : out Boolean;
      E                   : out Error);

   --  Mach number.
   procedure Mach_From_Impact_Pressure_Gamma
     (Qc, Static_Pressure, Gamma : Real;
      Result                     : out Real;
      Ok                         : out Boolean;
      E                          : out Error);

   --  CAS in m/s.
   procedure Cas_From_Mach
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error);

   --  Mach number.
   procedure Mach_From_Cas
     (Cas, Static_Pressure : Real;
      Result               : out Real;
      Ok                   : out Boolean;
      E                    : out Error);

   --  TAS in m/s.
   procedure Tas_From_Mach
     (Mach, Temperature : Real;
      Result            : out Real;
      Ok                : out Boolean;
      E                 : out Error);

   --  Mach number.
   procedure Mach_From_Tas
     (Tas, Temperature : Real;
      Result           : out Real;
      Ok               : out Boolean;
      E                : out Error);

   --  CAS in m/s.
   procedure Cas_From_Tas
     (Tas, Static_Pressure, Temperature : Real;
      Result                            : out Real;
      Ok                                : out Boolean;
      E                                 : out Error);

   --  TAS in m/s.
   procedure Tas_From_Cas
     (Cas, Static_Pressure, Temperature : Real;
      Result                            : out Real;
      Ok                                : out Boolean;
      E                                 : out Error);

   --  EAS in m/s.
   procedure Eas_From_Mach
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error);

   --  EAS in m/s.
   procedure Eas_From_Tas
     (Tas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  TAS in m/s.
   procedure Tas_From_Eas
     (Eas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  EAS in m/s.
   procedure Eas_From_Cas
     (Cas, Static_Pressure : Real;
      Result               : out Real;
      Ok                   : out Boolean;
      E                    : out Error);

   --  q in Pa, gamma 1.4.
   procedure Dynamic_Pressure
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error);

   --  q in Pa.
   procedure Dynamic_Pressure_Gamma
     (Mach, Static_Pressure, Gamma : Real;
      Result                       : out Real;
      Ok                           : out Boolean;
      E                            : out Error);

   --  q = rho V^2 / 2 in Pa.
   procedure Dynamic_Pressure_From_Tas
     (Tas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  qc/q, 1 at Mach 0.
   procedure Compressibility_Ratio
     (Mach : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  K.
   procedure Total_Temperature
     (Static_Temperature, Mach, Recovery_Factor : Real;
      Result                                    : out Real;
      Ok                                        : out Boolean;
      E                                         : out Error);

   --  K.
   procedure Static_Temperature
     (Total_Temperature, Mach, Recovery_Factor : Real;
      Result                                   : out Real;
      Ok                                       : out Boolean;
      E                                        : out Error);

   --  m/s, 1852/3600.
   procedure Knots_To_Ms
     (Knots : Real; Result : out Real; Ok : out Boolean; E : out Error);

   --  m, 0.3048.
   procedure Feet_To_M
     (Feet : Real; Result : out Real; Ok : out Boolean; E : out Error);
end Ricemath_Aero_Basic.Airspeed;
