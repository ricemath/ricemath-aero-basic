--  Airspeed conversions and impact pressure (src/airspeed.rs is the
--  definition; go/airspeed.go guides).
--  Units: Pa, K, m/s, kg/m^3. Mach and ratios have no unit. All work is done
--  in Long_Float and the result is rounded once to Real. Every result is one
--  number, so no result record is needed. The _at_altitude forms take a
--  geopotential altitude in m (-5000 to 84852) and use the standard
--  atmosphere of Ricemath_Aero_Basic.Atmosphere. Not offered: the Measured
--  (_u) forms.
--  Errors: Invalid_Input for a pressure, temperature or density <= 0, a Mach
--  number, qc or speed < 0, gamma <= 1, a recovery factor outside 0 to 1, or a
--  Mach number above 10 in the inverse of the impact pressure.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Airspeed with
    SPARK_Mode => Off  --  Float arithmetic.
is
   --  Gives the qc in Pa, gamma 1.4 (both branches).
   procedure Impact_Pressure
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error);
   --  Gives the qc in Pa.
   procedure Impact_Pressure_Gamma
     (Mach, Static_Pressure, Gamma : Real;
      Result                       : out Real;
      Ok                           : out Boolean;
      E                            : out Error);
   --  Gives the Mach number, gamma 1.4.
   procedure Mach_From_Impact_Pressure
     (Qc, Static_Pressure : Real;
      Result              : out Real;
      Ok                  : out Boolean;
      E                   : out Error);
   --  Gives the Mach number.
   procedure Mach_From_Impact_Pressure_Gamma
     (Qc, Static_Pressure, Gamma : Real;
      Result                     : out Real;
      Ok                         : out Boolean;
      E                          : out Error);
   --  Gives the calibrated airspeed in m/s.
   procedure Cas_From_Mach
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error);
   --  Gives the Mach number.
   procedure Mach_From_Cas
     (Cas, Static_Pressure : Real;
      Result               : out Real;
      Ok                   : out Boolean;
      E                    : out Error);
   --  Gives the true airspeed in m/s.
   procedure Tas_From_Mach
     (Mach, Temperature : Real;
      Result            : out Real;
      Ok                : out Boolean;
      E                 : out Error);
   --  Gives the Mach number.
   procedure Mach_From_Tas
     (Tas, Temperature : Real;
      Result           : out Real;
      Ok               : out Boolean;
      E                : out Error);
   --  Gives the calibrated airspeed in m/s.
   procedure Cas_From_Tas
     (Tas, Static_Pressure, Temperature : Real;
      Result                            : out Real;
      Ok                                : out Boolean;
      E                                 : out Error);
   --  Gives the true airspeed in m/s.
   procedure Tas_From_Cas
     (Cas, Static_Pressure, Temperature : Real;
      Result                            : out Real;
      Ok                                : out Boolean;
      E                                 : out Error);
   --  Gives the equivalent airspeed in m/s.
   procedure Eas_From_Mach
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error);
   --  Gives the equivalent airspeed in m/s.
   procedure Eas_From_Tas
     (Tas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error);
   --  Gives the true airspeed in m/s.
   procedure Tas_From_Eas
     (Eas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error);
   --  Gives the equivalent airspeed in m/s.
   procedure Eas_From_Cas
     (Cas, Static_Pressure : Real;
      Result               : out Real;
      Ok                   : out Boolean;
      E                    : out Error);
   --  Gives the q in Pa, gamma 1.4.
   procedure Dynamic_Pressure
     (Mach, Static_Pressure : Real;
      Result                : out Real;
      Ok                    : out Boolean;
      E                     : out Error);
   --  Gives the q in Pa.
   procedure Dynamic_Pressure_Gamma
     (Mach, Static_Pressure, Gamma : Real;
      Result                       : out Real;
      Ok                           : out Boolean;
      E                            : out Error);
   --  Gives the q in Pa.
   procedure Dynamic_Pressure_From_Tas
     (Tas, Density : Real; Result : out Real; Ok : out Boolean; E : out Error);
   --  Gives the qc/q, 1 at Mach 0.
   procedure Compressibility_Ratio
     (Mach : Real; Result : out Real; Ok : out Boolean; E : out Error);
   --  Gives the total temperature in K.
   procedure Total_Temperature
     (Static_Temperature, Mach, Recovery_Factor : Real;
      Result                                    : out Real;
      Ok                                        : out Boolean;
      E                                         : out Error);
   --  Gives the static temperature in K.
   procedure Static_Temperature
     (Total_Temperature, Mach, Recovery_Factor : Real;
      Result                                   : out Real;
      Ok                                       : out Boolean;
      E                                        : out Error);
   --  Gives the m/s, factor 1852/3600.
   procedure Knots_To_Ms
     (Knots : Real; Result : out Real; Ok : out Boolean; E : out Error);
   --  Gives the metres, factor 0.3048.
   procedure Feet_To_M
     (Feet : Real; Result : out Real; Ok : out Boolean; E : out Error);
   --  Gives the calibrated airspeed in m/s (Altitude in m).
   procedure Cas_From_Mach_At_Altitude
     (Mach, Altitude : Real;
      Result         : out Real;
      Ok             : out Boolean;
      E              : out Error);
   --  Gives the Mach number (Altitude in m).
   procedure Mach_From_Cas_At_Altitude
     (Cas, Altitude : Real;
      Result        : out Real;
      Ok            : out Boolean;
      E             : out Error);
   --  Gives the true airspeed in m/s (Altitude in m).
   procedure Tas_From_Mach_At_Altitude
     (Mach, Altitude : Real;
      Result         : out Real;
      Ok             : out Boolean;
      E              : out Error);
   --  Gives the true airspeed in m/s (Altitude in m).
   procedure Tas_From_Cas_At_Altitude
     (Cas, Altitude : Real;
      Result        : out Real;
      Ok            : out Boolean;
      E             : out Error);
   --  Gives the calibrated airspeed in m/s (Altitude in m).
   procedure Cas_From_Tas_At_Altitude
     (Tas, Altitude : Real;
      Result        : out Real;
      Ok            : out Boolean;
      E             : out Error);
   --  Gives the equivalent airspeed in m/s (Altitude in m).
   procedure Eas_From_Cas_At_Altitude
     (Cas, Altitude : Real;
      Result        : out Real;
      Ok            : out Boolean;
      E             : out Error);
   --  Gives the q in Pa, gamma 1.4 (Altitude in m).
   procedure Dynamic_Pressure_At_Altitude
     (Mach, Altitude : Real;
      Result         : out Real;
      Ok             : out Boolean;
      E              : out Error);
   --  Gives the qc in Pa (Altitude in m).
   procedure Impact_Pressure_At_Altitude
     (Mach, Altitude : Real;
      Result         : out Real;
      Ok             : out Boolean;
      E              : out Error);
end Ricemath_Aero_Basic.Airspeed;
