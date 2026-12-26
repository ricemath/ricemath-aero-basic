--  Airspeed conversions and impact pressure (src/airspeed.rs is the
--  definition; go/airspeed.go guides).
--  Units: Pa, K, m/s, kg/m^3. Mach and ratios have no unit. All work is done
--  in Long_Float and the result is rounded once to Real. Every result is one
--  number, so no result record is needed. The _at_altitude forms take a
--  geopotential altitude in m (-5000 to 84852) and use the standard
--  atmosphere of Ricemath_Aero_Basic.Atmosphere. The Measured forms are
--  Mach_From_Impact_Pressure, Cas_From_Mach, Tas_From_Cas and
--  Total_Temperature (the _u forms of the C header).
--  Errors: Invalid_Input for a pressure, temperature or density <= 0, a Mach
--  number, qc or speed < 0, gamma <= 1, a recovery factor outside 0 to 1, or a
--  Mach number above 10 in the inverse of the impact pressure.

with Ricemath_Aero_Basic.Uncertain;

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Airspeed with
    SPARK_Mode => Off  --  Float arithmetic.
is
   --  Measured inputs and results (see the uncertainty section of
   --  docs/ada.md). The plain calls do not use them.
   package Unc is new Ricemath_Aero_Basic.Uncertain (Real);
   subtype Measured is Unc.Measured;
   subtype Measured_Result is Unc.Measured_Result;
   subtype Correlation_Matrix is Unc.Matrix;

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
   --  Measured forms: the value is the plain result; the standard deviation
   --  is first order (src/airspeed.rs, the _u forms). A call without Corr
   --  takes uncorrelated inputs. Mach 0 gives an unavailable result when an
   --  input has a deviation (the slope is not finite).
   procedure Mach_From_Impact_Pressure
     (Qc, Static_Pressure : Measured;
      Corr                : Correlation_Matrix;
      Result              : out Measured_Result;
      Ok                  : out Boolean;
      E                   : out Error);
   procedure Mach_From_Impact_Pressure
     (Qc, Static_Pressure : Measured;
      Result              : out Measured_Result;
      Ok                  : out Boolean;
      E                   : out Error);
   procedure Cas_From_Mach
     (Mach, Static_Pressure : Measured;
      Corr                  : Correlation_Matrix;
      Result                : out Measured_Result;
      Ok                    : out Boolean;
      E                     : out Error);
   procedure Cas_From_Mach
     (Mach, Static_Pressure : Measured;
      Result                : out Measured_Result;
      Ok                    : out Boolean;
      E                     : out Error);
   procedure Tas_From_Cas
     (Cas, Static_Pressure, Temperature : Measured;
      Corr                              : Correlation_Matrix;
      Result                            : out Measured_Result;
      Ok                                : out Boolean;
      E                                 : out Error);
   procedure Tas_From_Cas
     (Cas, Static_Pressure, Temperature : Measured;
      Result                            : out Measured_Result;
      Ok                                : out Boolean;
      E                                 : out Error);
   procedure Total_Temperature
     (Static_Temperature, Mach, Recovery_Factor : Measured;
      Corr                                      : Correlation_Matrix;
      Result                                    : out Measured_Result;
      Ok                                        : out Boolean;
      E                                         : out Error);
   procedure Total_Temperature
     (Static_Temperature, Mach, Recovery_Factor : Measured;
      Result                                    : out Measured_Result;
      Ok                                        : out Boolean;
      E                                         : out Error);
end Ricemath_Aero_Basic.Airspeed;
