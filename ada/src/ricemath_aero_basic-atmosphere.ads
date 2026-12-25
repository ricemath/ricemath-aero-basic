--  The 1976 standard atmosphere to 84852 m (geopotential), the altitude
--  maps, the pressure and density altitudes and the Prandtl-Glauert
--  correction (src/atmosphere.rs is the definition; go/atmosphere.go guides).
--  Units: altitudes in m, K, Pa, kg/m^3, m/s. All work is done in Long_Float
--  and the result is rounded once to Real. R is 8.31432 J/(mol K) (the
--  standard, not CODATA).
--  Errors: Invalid_Input for an altitude that is not finite or outside
--  -5000 to 84852 m, a pressure or density outside the range of the model,
--  r0 <= 0, z <= -r0, h >= r0, or a Mach number outside 0 to 1 (1 excluded);
--  Not_Finite for a result that is not finite in Real.

generic
   type Real is digits <>;
package Ricemath_Aero_Basic.Atmosphere with
    SPARK_Mode => Off  --  Float arithmetic and math functions.
is
   --  T in K, P in Pa, Rho in kg/m^3, A (speed of sound) in m/s.
   type State is array (0 .. 3) of Real;

   --  Gives [T, P, rho, a] at the geopotential altitude H in m.
   procedure Standard_Atmosphere
     (H      : Real;
      Result : out State;
      Ok     : out Boolean;
      E      : out Error);
   --  Gives H = r0 z / (r0 + z) in m.
   procedure Geopotential_Altitude
     (Z, R0  : Real;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error);
   --  Gives z = r0 H / (r0 - H) in m.
   procedure Geometric_Altitude
     (H, R0  : Real;
      Result : out Real;
      Ok     : out Boolean;
      E      : out Error);
   --  Gives the geopotential altitude in m of the standard pressure P (Pa).
   procedure Pressure_Altitude
     (P : Real; Result : out Real; Ok : out Boolean; E : out Error);
   --  Gives the geopotential altitude in m of the standard density Rho.
   procedure Density_Altitude
     (Rho : Real; Result : out Real; Ok : out Boolean; E : out Error);
   --  Gives value / sqrt (1 - M^2); Mach in [0, 1).
   procedure Prandtl_Glauert
     (Value, Mach : Real;
      Result      : out Real;
      Ok          : out Boolean;
      E           : out Error);
end Ricemath_Aero_Basic.Atmosphere;
